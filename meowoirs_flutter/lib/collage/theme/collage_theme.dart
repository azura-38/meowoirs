import 'package:flutter/material.dart';

class CollageTheme {
  static const Color canvasBg = Color(0xFF111214);
  static const Color surface = Color(0xFF181A1E);
  static const Color elevated = Color(0xFF202329);
  static const Color ink = Color(0xFFF5F4F0);
  static const Color muted = Color(0xFF9CA3AF);
  static const Color accent = Color(0xFFE5A93C);

  static ThemeData darkTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.dark,
      surface: surface,
      primary: accent,
      onPrimary: canvasBg,
      onSurface: ink,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvasBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        thumbColor: accent,
        inactiveTrackColor: Colors.white.withValues(alpha: 0.16),
        trackHeight: 3,
      ),
    );
  }
}
