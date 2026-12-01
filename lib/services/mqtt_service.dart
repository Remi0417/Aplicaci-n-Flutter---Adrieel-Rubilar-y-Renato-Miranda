import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import '../models/light_data.dart';

/// Represents the current lifecycle state of the MQTT connection.
enum MqttConnectionPhase { disconnected, connecting, connected, reconnecting }

/// Manages the MQTT TCP connection, subscription to `inacap/luz`,
/// real-time message parsing, automatic reconnection, and message history.
class MqttService extends ChangeNotifier {
  static const String broker = 'demo.tbmq.io';
  static const int port = 1883;
  static const String username = 'demo';
  static const String password = '';
  static const String topic = 'inacap/luzita';
  static const int maxHistoryItems = 50;
  static const Duration _reconnectRetryDelay = Duration(seconds: 5);

  final String clientId;

  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>?
  _updatesSubscription;
  Timer? _reconnectTimer;

  MqttConnectionPhase _connectionPhase = MqttConnectionPhase.disconnected;
  LightData? _currentData;
  final List<LightData> _history = <LightData>[];
  int _messageCount = 0;
  String? _lastError;
  String? _lastPayloadWarning;
  bool _isConnecting = false;
  bool _disposed = false;

  MqttService({String? clientId}) : clientId = clientId ?? _generateClientId();

  static String _generateClientId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final suffix = Random().nextInt(99999).toString().padLeft(5, '0');
    return 'lumen_iot_${timestamp}_$suffix';
  }

  MqttConnectionPhase get connectionPhase => _connectionPhase;

  bool get isConnected => _connectionPhase == MqttConnectionPhase.connected;

  LightData? get currentData => _currentData;

  List<LightData> get history => List<LightData>.unmodifiable(_history);

  int get messageCount => _messageCount;

  String? get lastError => _lastError;

  String? get lastPayloadWarning => _lastPayloadWarning;

  /// Connects to `demo.tbmq.io:1883` over MQTT TCP and subscribes to `inacap/luz`.
  Future<void> connect() async {
    if (_disposed || _isConnecting || isConnected) return;

    _isConnecting = true;
    _cancelReconnectTimer();
    _setPhase(
      _connectionPhase == MqttConnectionPhase.reconnecting
          ? MqttConnectionPhase.reconnecting
          : MqttConnectionPhase.connecting,
    );

    await _cleanupClient();

    final client = MqttServerClient.withPort(broker, clientId, port)
      ..logging(on: false)
      ..setProtocolV311()
      ..keepAlivePeriod = 20
      ..connectTimeoutPeriod = 5000
      ..connectionTimeout = 5000
      ..autoReconnect = true
      ..resubscribeOnAutoReconnect = true
      ..onConnected = _handleConnected
      ..onDisconnected = _handleDisconnected
      ..onAutoReconnect = _handleAutoReconnect
      ..onAutoReconnected = _handleAutoReconnected;

    client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .authenticateAs(username, password)
        .withWillQos(MqttQos.atMostOnce);

    _client = client;

    try {
      final status = await client.connect(username, password);
      if (_disposed) {
        await _cleanupClient();
        return;
      }

      if (status?.state == MqttConnectionState.connected) {
        _lastError = null;
        _setPhase(MqttConnectionPhase.connected);
        _subscribeToLightTopic(client);
      } else {
        _lastError =
            'No se pudo conectar al broker (${status?.returnCode ?? 'sin respuesta'}).';
        _setPhase(MqttConnectionPhase.disconnected);
        _scheduleReconnect();
      }
    } catch (e) {
      if (_disposed) return;
      _lastError = 'Error de conexión MQTT: $e';
      _setPhase(MqttConnectionPhase.disconnected);
      await _cleanupClient();
      _scheduleReconnect();
    } finally {
      _isConnecting = false;
    }
  }

  /// Forces a fresh connection attempt immediately when disconnected.
  Future<void> reconnect() async {
    if (_disposed || _isConnecting) return;
    _cancelReconnectTimer();
    if (isConnected) return;
    _setPhase(MqttConnectionPhase.reconnecting);
    await connect();
  }

  void _subscribeToLightTopic(MqttServerClient client) {
    _updatesSubscription?.cancel();
    _updatesSubscription = client.updates?.listen(
      _onMessagesReceived,
      onError: (Object error) {
        debugPrint('LUMEN IoT stream error: $error');
      },
    );

    try {
      if (client.getSubscriptionsStatus(topic) ==
          MqttSubscriptionStatus.doesNotExist) {
        client.subscribe(topic, MqttQos.atLeastOnce);
      }
    } catch (e) {
      _lastError = 'Error al suscribirse a $topic: $e';
      _notifySafely();
    }
  }

  void _onMessagesReceived(List<MqttReceivedMessage<MqttMessage>> messages) {
    for (final received in messages) {
      final message = received.payload;
      if (message is! MqttPublishMessage) continue;

      final payloadText = utf8.decode(
        message.payload.message,
        allowMalformed: true,
      );
      processMessagePayload(payloadText, topicName: received.topic);
    }
  }

  /// Parses an incoming payload string and updates dashboard state and history.
  @visibleForTesting
  void processMessagePayload(
    String payload, {
    String topicName = topic,
    DateTime? timestamp,
  }) {
    if (_disposed) return;

    try {
      final parsed = LightData.fromMqttPayload(
        payload,
        topic: topicName,
        timestamp: timestamp,
      );
      _currentData = parsed;
      _messageCount++;
      _lastPayloadWarning = null;
      _history.insert(0, parsed);
      if (_history.length > maxHistoryItems) {
        _history.removeRange(maxHistoryItems, _history.length);
      }
      _notifySafely();
    } on FormatException catch (e) {
      _lastPayloadWarning = e.message;
      debugPrint('LUMEN IoT payload descartado: ${e.message}');
      _notifySafely();
    } catch (e) {
      _lastPayloadWarning = 'Error al procesar el mensaje recibido.';
      debugPrint('LUMEN IoT error inesperado procesando payload: $e');
      _notifySafely();
    }
  }

  void _handleConnected() {
    if (_disposed) return;
    _cancelReconnectTimer();
    _lastError = null;
    _setPhase(MqttConnectionPhase.connected);
  }

  void _handleDisconnected() {
    if (_disposed) return;
    _setPhase(MqttConnectionPhase.disconnected);
    _scheduleReconnect();
  }

  void _handleAutoReconnect() {
    if (_disposed) return;
    _setPhase(MqttConnectionPhase.reconnecting);
    // Guard timer in case mqtt_client auto-reconnect stalls while offline.
    _scheduleReconnect(delay: const Duration(seconds: 12));
  }

  void _handleAutoReconnected() {
    if (_disposed) return;
    _cancelReconnectTimer();
    _lastError = null;
    _setPhase(MqttConnectionPhase.connected);
    final client = _client;
    if (client != null && (_updatesSubscription == null)) {
      _subscribeToLightTopic(client);
    }
  }

  void _scheduleReconnect({Duration delay = _reconnectRetryDelay}) {
    if (_disposed) return;
    _cancelReconnectTimer();
    _reconnectTimer = Timer(delay, () {
      if (_disposed || isConnected || _isConnecting) return;
      _setPhase(MqttConnectionPhase.reconnecting);
      connect();
    });
  }

  void _cancelReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  void _setPhase(MqttConnectionPhase phase) {
    if (_connectionPhase == phase) return;
    _connectionPhase = phase;
    _notifySafely();
  }

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> _cleanupClient() async {
    await _updatesSubscription?.cancel();
    _updatesSubscription = null;
    _disconnectAndClearClient();
  }

  void _disconnectAndClearClient() {
    final existing = _client;
    _client = null;
    if (existing != null) {
      existing.onConnected = null;
      existing.onDisconnected = null;
      existing.onAutoReconnect = null;
      existing.onAutoReconnected = null;
      try {
        existing.disconnect();
      } catch (_) {
        // Ignore errors while tearing down an already closed socket.
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelReconnectTimer();
    _updatesSubscription?.cancel();
    _updatesSubscription = null;
    _disconnectAndClearClient();
    super.dispose();
  }
}
