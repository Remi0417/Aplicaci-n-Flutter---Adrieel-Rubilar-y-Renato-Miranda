import 'package:material_ui/material_ui.dart';

import '../services/mqtt_service.dart';
import '../theme/lumen_theme.dart';

/// Displays the live MQTT broker connection state and retry action when offline.
class ConnectionStatus extends StatelessWidget {
  final MqttConnectionPhase phase;
  final String broker;
  final int port;
  final String topic;
  final String? errorMessage;
  final VoidCallback? onRetry;

  const ConnectionStatus({
    super.key,
    required this.phase,
    required this.broker,
    required this.port,
    required this.topic,
    this.errorMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final _StatusMeta meta = _metaForPhase(phase);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: LumenTheme.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: meta.color.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StatusBeacon(
                color: meta.color,
                isActive: phase == MqttConnectionPhase.connected,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          meta.label,
                          style: TextStyle(
                            color: meta.color,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: LumenTheme.surfaceElevated,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'MQTT TCP',
                            style: TextStyle(
                              color: LumenTheme.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$broker:$port  •  $topic',
                      style: const TextStyle(
                        color: LumenTheme.textSecondary,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (phase == MqttConnectionPhase.disconnected && onRetry != null)
                IconButton(
                  onPressed: onRetry,
                  tooltip: 'Reintentar conexión',
                  style: IconButton.styleFrom(
                    backgroundColor: LumenTheme.surfaceElevated,
                    foregroundColor: LumenTheme.primaryYellow,
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                )
              else if (phase == MqttConnectionPhase.connecting ||
                  phase == MqttConnectionPhase.reconnecting)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: LumenTheme.primaryYellow,
                  ),
                )
              else
                Icon(
                  Icons.wifi_tethering_rounded,
                  color: meta.color,
                  size: 20,
                ),
            ],
          ),
          if (errorMessage != null && phase == MqttConnectionPhase.disconnected)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                errorMessage!,
                style: const TextStyle(
                  color: Color(0xFFFCA5A5),
                  fontSize: 11.5,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }

  _StatusMeta _metaForPhase(MqttConnectionPhase phase) {
    switch (phase) {
      case MqttConnectionPhase.connected:
        return const _StatusMeta(
          label: 'Conectado',
          color: LumenTheme.statusConnected,
        );
      case MqttConnectionPhase.connecting:
        return const _StatusMeta(
          label: 'Conectando...',
          color: LumenTheme.statusConnecting,
        );
      case MqttConnectionPhase.reconnecting:
        return const _StatusMeta(
          label: 'Reconectando...',
          color: LumenTheme.statusConnecting,
        );
      case MqttConnectionPhase.disconnected:
        return const _StatusMeta(
          label: 'Desconectado',
          color: LumenTheme.statusDisconnected,
        );
    }
  }
}

class _StatusMeta {
  final String label;
  final Color color;

  const _StatusMeta({required this.label, required this.color});
}

class _StatusBeacon extends StatelessWidget {
  final Color color;
  final bool isActive;

  const _StatusBeacon({required this.color, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.55),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
    );
  }
}
