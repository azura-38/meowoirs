import 'package:flutter/material.dart';

/// MEOWOIRS motion & surface design tokens, translated 1:1 from the Astryx
/// design system (Core 0.7.17) so the Flutter app shares one motion language
/// with the Astryx-based web surfaces.
///
/// Source of truth:
///   - durations:  fast 175ms (micro) / medium 410ms (entrance-exit) /
///                 slow 975ms (continuous); exit uses the fast band.
///   - easing:     standard, entrance and move all use
///                 cubic-bezier(0.24, 1, 0.4, 1); exit uses
///                 cubic-bezier(0.3, 0, 0.6, 0.6).
///   - radius:     inner 4 / element 8 / container 12 / page 28 (4dp base).
///   - shadow:     low / med / high layered soft elevation.
///
/// Always prefer these constants over ad-hoc durations, curves, radii, and
/// shadows so motion and surfaces stay consistent app-wide.
abstract final class AstryxMotion {
  // ── Durations ──────────────────────────────────────────────────────────
  /// Micro-interactions: presses, chips, toggles, dot morphs.
  static const Duration fastMin = Duration(milliseconds: 130);

  /// Default micro-interaction duration.
  static const Duration fast = Duration(milliseconds: 175);

  static const Duration fastMax = Duration(milliseconds: 230);

  /// Entrance / exit transitions: page switches, sheets, staggered content.
  static const Duration mediumMin = Duration(milliseconds: 310);

  /// Default entrance/exit duration.
  static const Duration medium = Duration(milliseconds: 410);

  static const Duration mediumMax = Duration(milliseconds: 550);

  /// Continuous or theatrical motion: hero reveals, long cascades.
  static const Duration slowMin = Duration(milliseconds: 730);

  static const Duration slow = Duration(milliseconds: 975);

  static const Duration slowMax = Duration(milliseconds: 1300);

  /// Exits resolve in the fast band so leaving feels snappy.
  static const Duration exit = fast;

  // ── Easing ─────────────────────────────────────────────────────────────
  /// cubic-bezier(0.24, 1, 0.4, 1) — decisive deceleration for anything
  /// entering or moving on screen.
  static const Cubic easeStandard = Cubic(0.24, 1.0, 0.4, 1.0);

  /// Alias kept for readability at entrance call sites.
  static const Cubic easeEntrance = easeStandard;

  /// Alias kept for readability at movement call sites.
  static const Cubic easeMove = easeStandard;

  /// cubic-bezier(0.3, 0, 0.6, 0.6) — gentle acceleration for exits.
  static const Cubic easeExit = Cubic(0.3, 0.0, 0.6, 0.6);

  // ── Radius ─────────────────────────────────────────────────────────────
  static const double radiusInner = 4;
  static const double radiusElement = 8;
  static const double radiusContainer = 12;
  static const double radiusPage = 28;

  static final BorderRadius borderRadiusInner = BorderRadius.circular(
    radiusInner,
  );
  static final BorderRadius borderRadiusElement = BorderRadius.circular(
    radiusElement,
  );
  static final BorderRadius borderRadiusContainer = BorderRadius.circular(
    radiusContainer,
  );
  static final BorderRadius borderRadiusPage = BorderRadius.circular(
    radiusPage,
  );

  // ── Shadows ────────────────────────────────────────────────────────────
  /// Low elevation: resting cards, chips.
  static const List<BoxShadow> shadowLow = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 1),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 8),
  ];

  /// Medium elevation: raised cards, floating panels.
  static const List<BoxShadow> shadowMed = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 12),
  ];

  /// High elevation: sheets, dialogs, heroes.
  static const List<BoxShadow> shadowHigh = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 2),
    BoxShadow(color: Color(0x33000000), offset: Offset(0, 8), blurRadius: 24),
  ];

  // ── Spacing (4dp base, Astryx steps) ───────────────────────────────────
  static const double space0_5 = 2;
  static const double space1 = 4;
  static const double space1_5 = 6;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 20;
  static const double space6 = 24;
  static const double space7 = 28;
  static const double space8 = 32;
  static const double space10 = 40;
  static const double space12 = 48;
}
