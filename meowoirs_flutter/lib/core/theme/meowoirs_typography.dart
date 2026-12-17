import 'package:flutter/material.dart';

/// Meowoirs Typography System.
///
/// Aligned with the AI Studio design reference:
/// - Display & headline roles use **EB Garamond** (serif) — the reference
///   `--font-display-*` / `--font-headline-*` tokens.
/// - Title, body & label roles use **Plus Jakarta Sans** (sans-serif) — the
///   reference `--font-title-*` / `--font-body-*` / `--font-label-*` tokens.
///
/// Both families are bundled as offline-first variable font assets, so
/// [FontWeight] maps onto the variable `wght` axis without any runtime font
/// fetching. Exact weights, sizes, line heights, and letter spacings are
/// preserved from the Kotlin production reference.
class MeowoirsTypography {
  MeowoirsTypography._();

  static const String _serifFamily = 'EB Garamond';
  static const String _sansFamily = 'Plus Jakarta Sans';

  static TextStyle _baseStyle({
    required double fontSize,
    required double lineHeight,
    required FontWeight fontWeight,
    required double letterSpacing,
    Color? color,
    String? fontFamily,
  }) {
    return TextStyle(
      fontFamily: fontFamily ?? _sansFamily,
      fontSize: fontSize,
      height: lineHeight / fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextTheme createTextTheme([Color? textColor]) {
    return TextTheme(
      displayLarge: _baseStyle(
        fontSize: 34,
        lineHeight: 42,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        fontFamily: _serifFamily,
        color: textColor,
      ),
      displayMedium: _baseStyle(
        fontSize: 28,
        lineHeight: 36,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        fontFamily: _serifFamily,
        color: textColor,
      ),
      displaySmall: _baseStyle(
        fontSize: 24,
        lineHeight: 32,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        fontFamily: _serifFamily,
        color: textColor,
      ),
      headlineLarge: _baseStyle(
        fontSize: 22,
        lineHeight: 30,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        fontFamily: _serifFamily,
        color: textColor,
      ),
      headlineMedium: _baseStyle(
        fontSize: 20,
        lineHeight: 28,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        fontFamily: _serifFamily,
        color: textColor,
      ),
      headlineSmall: _baseStyle(
        fontSize: 18,
        lineHeight: 26,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        fontFamily: _serifFamily,
        color: textColor,
      ),
      titleLarge: _baseStyle(
        fontSize: 17,
        lineHeight: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: textColor,
      ),
      titleMedium: _baseStyle(
        fontSize: 15,
        lineHeight: 22,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        color: textColor,
      ),
      titleSmall: _baseStyle(
        fontSize: 14,
        lineHeight: 20,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        color: textColor,
      ),
      bodyLarge: _baseStyle(
        fontSize: 16,
        lineHeight: 25,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        color: textColor,
      ),
      bodyMedium: _baseStyle(
        fontSize: 14,
        lineHeight: 22,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        color: textColor,
      ),
      bodySmall: _baseStyle(
        fontSize: 12,
        lineHeight: 18,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        color: textColor,
      ),
      labelLarge: _baseStyle(
        fontSize: 14,
        lineHeight: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: textColor,
      ),
      labelMedium: _baseStyle(
        fontSize: 12,
        lineHeight: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        color: textColor,
      ),
      labelSmall: _baseStyle(
        fontSize: 11,
        lineHeight: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: textColor,
      ),
    );
  }
}
