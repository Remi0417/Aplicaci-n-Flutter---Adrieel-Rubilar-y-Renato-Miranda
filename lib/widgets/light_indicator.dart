import 'package:material_ui/material_ui.dart';

import '../models/light_data.dart';
import '../theme/lumen_theme.dart';

/// Visual radial indicator that adapts its glow, color, and icon to the LDR state.
class LightIndicator extends StatelessWidget {
  final LightLevel? level;
  final int? rawValue;

  const LightIndicator({
    super.key,
    required this.level,
    required this.rawValue,
  });

  @override
  Widget build(BuildContext context) {
    final style = LumenTheme.styleForLevel(level);
    final double intensity = rawValue == null
        ? 0.0
        : (rawValue!.clamp(0, LightData.maxReading) / LightData.maxReading);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      width: 148,
      height: 148,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            style.softGlow.withValues(alpha: 0.25 + (0.45 * intensity)),
            LumenTheme.surfaceElevated,
          ],
          stops: const [0.15, 1.0],
        ),
        border: Border.all(
          color: style.accent.withValues(alpha: level == null ? 0.35 : 0.75),
          width: 2,
        ),
        boxShadow: level == null
            ? null
            : [
                BoxShadow(
                  color: style.softGlow,
                  blurRadius: 18 + (18 * intensity),
                  spreadRadius: 2 + (4 * intensity),
                ),
              ],
      ),
      child: Center(
        child: Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: LumenTheme.background.withValues(alpha: 0.72),
            border: Border.all(
              color: style.accent.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: Icon(
                  style.icon,
                  key: ValueKey<LightLevel?>(level),
                  size: 42,
                  color: level == LightLevel.brillante
                      ? LumenTheme.warmWhite
                      : style.accent,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                level?.label ?? 'EN ESPERA',
                style: TextStyle(
                  color: style.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
