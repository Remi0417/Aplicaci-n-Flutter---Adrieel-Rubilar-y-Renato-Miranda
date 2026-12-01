import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/light_data.dart';
import '../services/mqtt_service.dart';
import '../theme/lumen_theme.dart';

/// Displays up to the last 50 MQTT readings received from `inacap/luz`.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MqttService>(
      builder: (context, mqtt, _) {
        final List<LightData> items = mqtt.history;

        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Historial de lecturas',
                            style: TextStyle(
                              color: LumenTheme.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Últimos ${MqttService.maxHistoryItems} mensajes MQTT recibidos',
                            style: TextStyle(
                              color: LumenTheme.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: LumenTheme.surfaceCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: LumenTheme.borderSubtle),
                      ),
                      child: Text(
                        '${items.length} / ${MqttService.maxHistoryItems}',
                        style: const TextStyle(
                          color: LumenTheme.primaryYellow,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) =>
                            _HistoryTile(item: items[index]),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: LumenTheme.surfaceCard,
                shape: BoxShape.circle,
                border: Border.all(color: LumenTheme.borderSubtle),
              ),
              child: const Icon(
                Icons.history_toggle_off_rounded,
                size: 32,
                color: LumenTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Esperando datos del sensor...',
              style: TextStyle(
                color: LumenTheme.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            const Text(
              'Cuando el Arduino publique en ${MqttService.topic}, '
              'los registros aparecerán aquí.',
              style: TextStyle(
                color: LumenTheme.textSecondary,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final LightData item;

  const _HistoryTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final style = LumenTheme.styleForLevel(item.level);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: style.badgeBackground,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: style.accent.withValues(alpha: 0.45),
                ),
              ),
              child: Icon(style.icon, color: style.accent, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${item.luz}',
                        style: const TextStyle(
                          color: LumenTheme.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        '/ 1023',
                        style: TextStyle(
                          color: LumenTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: style.badgeBackground,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.estado,
                          style: TextStyle(
                            color: style.accent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.topic_outlined,
                        size: 13,
                        color: LumenTheme.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.topic,
                        style: const TextStyle(
                          color: LumenTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.formattedTime,
                  style: const TextStyle(
                    color: LumenTheme.warmWhite,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.formattedDate,
                  style: const TextStyle(
                    color: LumenTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
