import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

/// Internal-test-only launch configuration for capturing App Store Connect
/// IAP Review Screenshots on the iOS Simulator.
///
/// SECURITY / PRODUCTION SAFETY:
/// - Doubly gated: requires the compile-time `MEOWOIRS_INTERNAL_TEST=true`
///   dart-define (present ONLY in the simulator preview build, never in the
///   release IPA) AND a launch-time simulator environment variable
///   (`MEOWOIRS_PREVIEW_PAYWALL_PLAN` passed via `SIMCTL_CHILD_` prefix) on
///   iOS. Production builds ignore both — every getter resolves to
///   inactive/empty.
/// - Does NOT add any hidden route or bypass: it reuses the existing
///   `/premium` route and [PremiumPaywallScreen] parameters; it only seeds
///   the same onboarding + Legal Version consent a user would grant
///   manually, so the real paywall can be opened without UI automation.
/// - Never alters prices, packages, store config, or the purchase flow.
class PreviewScreenshotConfig {
  PreviewScreenshotConfig._();

  static const bool internalTestBuild = bool.fromEnvironment(
    'MEOWOIRS_INTERNAL_TEST',
    defaultValue: false,
  );

  /// Environment variable (simctl `SIMCTL_CHILD_` prefix) selecting the plan
  /// to preselect on the paywall: `monthly`, `3months` or `6months`.
  static const String planEnvironmentVariable = 'MEOWOIRS_PREVIEW_PAYWALL_PLAN';

  /// Compile-time fallback for the same plan selector. Used when the launch
  /// environment is unavailable (e.g. `flutter test integration_test -d`),
  /// still gated by [internalTestBuild] + iOS.
  static const String _planDefine = String.fromEnvironment(
    'MEOWOIRS_PREVIEW_PAYWALL_PLAN',
  );

  /// Scroll offset that frames the three plan cards, the trial disclosure /
  /// renewal notice and the purchase CTA cleanly on the iPhone 16 Pro
  /// simulator (402x874 pt, 1206x2622 px): it skips the decorative hero and
  /// benefits sections (above the fold on the real device layout) and starts
  /// in the gap just above the first plan card. Measured against the
  /// production paywall layout; see the IAP screenshots report for geometry.
  static const double paywallScrollOffset = 1112;

  static String get _planEnv {
    if (!internalTestBuild || kIsWeb || !Platform.isIOS) return '';
    final fromEnv = Platform.environment[planEnvironmentVariable] ?? '';
    if (fromEnv.isNotEmpty) return fromEnv;
    return _planDefine;
  }

  /// True only when launched in the internal-test simulator build with a
  /// recognized plan name.
  static bool get isPaywallCaptureMode => initialSelectedPackageId != null;

  /// RevenueCat package identifier to preselect on the paywall, or null when
  /// not in capture mode.
  static String? get initialSelectedPackageId => switch (_planEnv) {
    'monthly' => r'$rc_monthly',
    '3months' => r'$rc_three_month',
    '6months' => r'$rc_six_month',
    _ => null,
  };
}
