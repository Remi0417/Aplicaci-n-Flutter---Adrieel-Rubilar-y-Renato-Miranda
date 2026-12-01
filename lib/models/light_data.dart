import 'dart:convert';

/// Classification of the analog LDR sensor reading (0 to 1023).
enum LightLevel {
  oscuro,
  tenue,
  brillante;

  /// Canonical uppercase label displayed in the UI and MQTT JSON.
  String get label {
    switch (this) {
      case LightLevel.oscuro:
        return 'OSCURO';
      case LightLevel.tenue:
        return 'TENUE';
      case LightLevel.brillante:
        return 'BRILLANTE';
    }
  }

  /// Analog value range associated with each classification.
  String get rangeLabel {
    switch (this) {
      case LightLevel.oscuro:
        return '0 - 300';
      case LightLevel.tenue:
        return '301 - 700';
      case LightLevel.brillante:
        return '701 - 1023';
    }
  }

  /// Short Spanish description of the luminosity level.
  String get description {
    switch (this) {
      case LightLevel.oscuro:
        return 'Baja iluminación ambiental';
      case LightLevel.tenue:
        return 'Iluminación moderada';
      case LightLevel.brillante:
        return 'Alta luminosidad detectada';
    }
  }

  /// Classifies an analog reading (0..1023) according to project thresholds.
  static LightLevel fromValue(int value) {
    if (value <= 300) {
      return LightLevel.oscuro;
    }
    if (value <= 700) {
      return LightLevel.tenue;
    }
    return LightLevel.brillante;
  }

  /// Parses a string label into a [LightLevel] if it matches one of the three states.
  static LightLevel? tryParse(String? raw) {
    if (raw == null) return null;
    switch (raw.trim().toUpperCase()) {
      case 'OSCURO':
        return LightLevel.oscuro;
      case 'TENUE':
        return LightLevel.tenue;
      case 'BRILLANTE':
        return LightLevel.brillante;
      default:
        return null;
    }
  }
}

/// Represents a single LDR luminosity measurement received via MQTT.
class LightData {
  static const int minReading = 0;
  static const int maxReading = 1023;

  final int luz;
  final LightLevel level;
  final String estado;
  final DateTime timestamp;
  final String topic;

  const LightData({
    required this.luz,
    required this.level,
    required this.estado,
    required this.timestamp,
    required this.topic,
  });

  /// Proportional value in [0.0, 1.0] based on the 0-1023 analog range.
  double get normalizedProgress =>
      luz.clamp(minReading, maxReading) / maxReading;

  /// Parses an MQTT JSON payload such as `{"luz":500,"estado":"TENUE"}`.
  ///
  /// Throws a [FormatException] if the JSON is malformed or missing a valid `luz` value.
  factory LightData.fromMqttPayload(
    String payload, {
    required String topic,
    DateTime? timestamp,
  }) {
    final cleanedPayload = payload.replaceAll('\u0000', '').trim();
    if (cleanedPayload.isEmpty) {
      throw const FormatException('El mensaje MQTT está vacío.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(cleanedPayload);
    } on FormatException catch (e) {
      throw FormatException('JSON inválido recibido: ${e.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'El mensaje MQTT debe ser un objeto JSON válido.',
      );
    }

    final rawLuz = decoded['luz'];
    final num? numericLuz = rawLuz is num
        ? rawLuz
        : (rawLuz is String ? num.tryParse(rawLuz.trim()) : null);
    if (numericLuz == null || !numericLuz.isFinite) {
      throw const FormatException(
        'El campo numérico "luz" es obligatorio y debe ser válido.',
      );
    }

    final parsedLuz = numericLuz.round().clamp(minReading, maxReading);
    final rawEstado = decoded['estado'];
    final parsedLevel =
        LightLevel.tryParse(rawEstado is String ? rawEstado : null) ??
        LightLevel.fromValue(parsedLuz);

    return LightData(
      luz: parsedLuz,
      level: parsedLevel,
      estado: parsedLevel.label,
      timestamp: timestamp ?? DateTime.now(),
      topic: topic,
    );
  }

  /// Formats [timestamp] as `dd/MM/yyyy HH:mm:ss`.
  String get formattedDateTime => formatDateTime(timestamp);

  /// Formats [timestamp] as `dd/MM/yyyy`.
  String get formattedDate => formatDate(timestamp);

  /// Formats [timestamp] as `HH:mm:ss`.
  String get formattedTime => formatTime(timestamp);

  static String formatDateTime(DateTime dt) =>
      '${formatDate(dt)} ${formatTime(dt)}';

  static String formatDate(DateTime dt) {
    final local = dt.toLocal();
    return '${_twoDigits(local.day)}/${_twoDigits(local.month)}/${local.year}';
  }

  static String formatTime(DateTime dt) {
    final local = dt.toLocal();
    return '${_twoDigits(local.hour)}:${_twoDigits(local.minute)}:${_twoDigits(local.second)}';
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
