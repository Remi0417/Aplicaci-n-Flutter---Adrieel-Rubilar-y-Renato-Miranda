import 'package:material_ui/material_ui.dart';

import '../models/light_data.dart';

/// Visual tokens for a given [LightLevel].
class LightVisualStyle {
  final Color accent;
  final Color softGlow;
  final Color badgeBackground;
  final IconData icon;

  const LightVisualStyle({
    required this.accent,
    required this.softGlow,
    required this.badgeBackground,
    required this.icon,
  });
}

/// Centralized Material 3 dark theme and lighting palette for LUMEN IoT.
class LumenTheme {
  LumenTheme._();

  static const Color background = Color(0xFF0A0D14);
  static const Color surfaceCard = Color(0xFF131823);
  static const Color surfaceElevated = Color(0xFF1A202E);
  static const Color borderSubtle = Color(0xFF232B3D);
  static const Color primaryYellow = Color(0xFFFACC15);
  static const Color warmWhite = Color(0xFFFEF9C3);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);

  static const Color statusConnected = Color(0xFF22C55E);
  static const Color statusConnecting = Color(0xFFFACC15);
  static const Color statusDisconnected = Color(0xFFEF4444);

  static const LightVisualStyle idleStyle = LightVisualStyle(
    accent: Color(0xFF64748B),
    softGlow: Color(0x2264748B),
    badgeBackground: Color(0xFF1E2536),
    icon: Icons.sensors_rounded,
  );

  /// Returns consistent colors and iconography for [level], or an idle style when null.
  static LightVisualStyle styleForLevel(LightLevel? level) {
    switch (level) {
      case LightLevel.oscuro:
        return const LightVisualStyle(
          accent: Color(0xFF94A3B8),
          softGlow: Color(0x336366F1),
          badgeBackground: Color(0xFF1E2438),
          icon: Icons.dark_mode_rounded,
        );
      case LightLevel.tenue:
        return const LightVisualStyle(
          accent: Color(0xFFF59E0B),
          softGlow: Color(0x44F59E0B),
          badgeBackground: Color(0xFF2B2214),
          icon: Icons.wb_twilight_rounded,
        );
      case LightLevel.brillante:
        return const LightVisualStyle(
          accent: primaryYellow,
          softGlow: Color(0x66FACC15),
          badgeBackground: Color(0xFF2E2A12),
          icon: Icons.wb_sunny_rounded,
        );
      case null:
        return idleStyle;
    }
  }

  static ThemeData buildDarkTheme() {
    const colorScheme = ColorScheme.dark(
      primary: primaryYellow,
      onPrimary: Color(0xFF141102),
      secondary: warmWhite,
      onSecondary: Color(0xFF141102),
      surface: surfaceCard,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: borderSubtle,
      error: statusDisconnected,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      cardTheme: CardThemeData(
        color: surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderSubtle, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceCard,
        indicatorColor: primaryYellow.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? primaryYellow : textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? primaryYellow : textSecondary,
            size: 24,
          );
        }),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(color: textSecondary),
      ),
    );
  }
}
