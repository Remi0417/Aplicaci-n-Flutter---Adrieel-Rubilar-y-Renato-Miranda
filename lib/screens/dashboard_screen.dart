import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/light_data.dart';
import '../services/mqtt_service.dart';
import '../theme/lumen_theme.dart';
import '../widgets/connection_status.dart';
import '../widgets/light_indicator.dart';

/// Main telemetry dashboard displaying real-time LDR readings from Arduino UNO R4 WiFi.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MqttService>(
      builder: (context, mqtt, _) {
        final LightData? data = mqtt.currentData;
        final style = LumenTheme.styleForLevel(data?.level);

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                const SizedBox(height: 16),
                ConnectionStatus(
                  phase: mqtt.connectionPhase,
                  broker: MqttService.broker,
                  port: MqttService.port,
                  topic: MqttService.topic,
                  errorMessage: mqtt.lastError,
                  onRetry: mqtt.reconnect,
                ),
                const SizedBox(height: 18),
                _buildHeroCard(data, style),
                if (mqtt.lastPayloadWarning != null) ...[
                  const SizedBox(height: 12),
                  _buildWarningBanner(mqtt.lastPayloadWarning!),
                ],
                const SizedBox(height: 16),
                _buildMetricsRow(data, mqtt.messageCount),
                const SizedBox(height: 16),
                _buildThresholdsCard(data?.level),
                const SizedBox(height: 12),
                _buildClientInfoFooter(mqtt.clientId),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: LumenTheme.primaryYellow.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: LumenTheme.primaryYellow.withValues(alpha: 0.45),
            ),
          ),
          child: const Icon(
            Icons.lightbulb_rounded,
            color: LumenTheme.primaryYellow,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LUMEN IoT',
                style: TextStyle(
                  color: LumenTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
              Text(
                'Monitor de Sensor LDR • Arduino UNO R4 WiFi',
                style: TextStyle(
                  color: LumenTheme.textSecondary,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard(LightData? data, LightVisualStyle style) {
    final bool hasData = data != null;
    final double progress = data?.normalizedProgress ?? 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'LUMINOSIDAD ACTUAL',
                  style: TextStyle(
                    color: LumenTheme.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                _StateBadge(
                  label: hasData ? data.estado : 'SIN DATOS',
                  style: style,
                ),
              ],
            ),
            const SizedBox(height: 22),
            LightIndicator(
              level: data?.level,
              rawValue: data?.luz,
            ),
            const SizedBox(height: 20),
            if (hasData) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${data.luz}',
                    style: const TextStyle(
                      color: LumenTheme.textPrimary,
                      fontSize: 54,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '/ 1023',
                    style: TextStyle(
                      color: LumenTheme.textSecondary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Lectura analógica • ${data.level.description}',
                style: const TextStyle(
                  color: LumenTheme.textSecondary,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ] else ...[
              const Text(
                '--',
                style: TextStyle(
                  color: LumenTheme.textSecondary,
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Esperando datos del sensor...',
                style: TextStyle(
                  color: LumenTheme.warmWhite,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 22),
            _buildAnalogProgressBar(progress, style, hasData),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalogProgressBar(
    double progress,
    LightVisualStyle style,
    bool hasData,
  ) {
    final int percent = (progress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Escala analógica (0 - 1023)',
              style: TextStyle(
                color: LumenTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              hasData ? '$percent%' : '--%',
              style: TextStyle(
                color: hasData ? style.accent : LumenTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 12,
            color: LumenTheme.surfaceElevated,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, animatedValue, _) {
                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: animatedValue.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: LinearGradient(
                        colors: [
                          style.accent.withValues(alpha: 0.75),
                          hasData ? LumenTheme.warmWhite : style.accent,
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '0',
              style: TextStyle(color: LumenTheme.textSecondary, fontSize: 11),
            ),
            Text(
              '300',
              style: TextStyle(color: LumenTheme.textSecondary, fontSize: 11),
            ),
            Text(
              '700',
              style: TextStyle(color: LumenTheme.textSecondary, fontSize: 11),
            ),
            Text(
              '1023',
              style: TextStyle(color: LumenTheme.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricsRow(LightData? data, int messageCount) {
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            icon: Icons.schedule_rounded,
            label: 'Último mensaje',
            value: data != null ? data.formattedTime : 'Sin datos',
            subtitle: data != null ? data.formattedDate : 'Esperando lectura',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MetricCard(
            icon: Icons.mark_chat_read_rounded,
            label: 'Mensajes recibidos',
            value: '$messageCount',
            subtitle: 'Tópico ${MqttService.topic}',
          ),
        ),
      ],
    );
  }

  Widget _buildThresholdsCard(LightLevel? activeLevel) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RANGOS DE CLASIFICACIÓN',
              style: TextStyle(
                color: LumenTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: LightLevel.values.map((level) {
                final style = LumenTheme.styleForLevel(level);
                final isActive = level == activeLevel;

                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(
                      right: level == LightLevel.brillante ? 0 : 8,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? style.badgeBackground
                          : LumenTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isActive
                            ? style.accent
                            : LumenTheme.borderSubtle,
                        width: isActive ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          style.icon,
                          size: 18,
                          color: isActive
                              ? style.accent
                              : LumenTheme.textSecondary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          level.label,
                          style: TextStyle(
                            color: isActive
                                ? LumenTheme.textPrimary
                                : LumenTheme.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          level.rangeLabel,
                          style: const TextStyle(
                            color: LumenTheme.textSecondary,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningBanner(String warning) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2010),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFFBBF24),
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              warning,
              style: const TextStyle(
                color: Color(0xFFFDE68A),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientInfoFooter(String clientId) {
    return Center(
      child: Text(
        'Client ID: $clientId',
        style: const TextStyle(
          color: LumenTheme.textSecondary,
          fontSize: 11,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _StateBadge extends StatelessWidget {
  final String label;
  final LightVisualStyle style;

  const _StateBadge({required this.label, required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: style.badgeBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: style.accent.withValues(alpha: 0.6)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: style.accent,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String subtitle;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 17, color: LumenTheme.primaryYellow),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: LumenTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                color: LumenTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: LumenTheme.textSecondary,
                fontSize: 11.5,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
