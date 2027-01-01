import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Debug-only Google UMP EEA/UK physical-device test configuration.
///
/// Production/Profile guarantee:
/// Every helper in this class checks [kDebugMode] (or explicit [isDebugBuild]).
/// Release and Profile builds ALWAYS build an empty [ConsentRequestParameters]
/// (`consentDebugSettings == null`) so normal production UMP behavior can never
/// be altered.
class UmpDebugConfig {
  UmpDebugConfig._();

  // =========================================================================
  // PHYSICAL DEVICE EEA TEST CONFIGURATION (DEBUG BUILDS ONLY)
  // =========================================================================
  // How to test EEA/UK GDPR consent on your physical Android phone:
  //
  // Option A — Paste directly here (only takes effect in Debug builds):
  //   1. Set `enableEeaTestGeography = true` (or pass `--dart-define=UMP_TEST_EEA=true`).
  //   2. Run the app in Debug mode once on your physical device and inspect Logcat for:
  //      `Use new ConsentDebugSettings.Builder().addTestDeviceHashedId("<YOUR_HASH>")`
  //   3. Paste `<YOUR_HASH>` into `testDeviceHashedIds` below, e.g.:
  //      `static const List<String> testDeviceHashedIds = <String>['YOUR_LOGCAT_HASH_HERE'];`
  //   4. Reset any prior UMP consent via Debug Center -> "Reset UMP Consent State"
  //      (or uninstall/clear app data), then cold-restart the Debug app.
  //
  // Option B — Without editing source files:
  //   `flutter run --debug --dart-define=UMP_TEST_EEA=true --dart-define=UMP_TEST_DEVICE_ID=<YOUR_HASH>`
  // =========================================================================

  /// Set to `true` locally when running controlled EEA tests in Debug mode,
  /// or leave `false` and pass `--dart-define=UMP_TEST_EEA=true`.
  static const bool enableEeaTestGeography = false;

  /// Insert the UMP hashed test device ID(s) printed by Logcat here.
  /// Must remain empty in production source; never fabricate a placeholder ID.
  static const List<String> testDeviceHashedIds = <String>[
    // '<PASTE_LOGCAT_UMP_HASHED_DEVICE_ID_HERE>',
  ];

  /// Optional comma-separated compile-time device hashes for `--dart-define`.
  static const String _envTestDeviceIds = String.fromEnvironment(
    'UMP_TEST_DEVICE_ID',
  );

  /// Optional compile-time toggle for `--dart-define=UMP_TEST_EEA=true`.
  static const bool _envEnableEeaTest = bool.fromEnvironment('UMP_TEST_EEA');

  /// Returns whether EEA test geography was requested via constant or env.
  static bool isEeaTestGeographyEnabled({bool? enableOverride}) {
    if (enableOverride != null) return enableOverride;
    return enableEeaTestGeography || _envEnableEeaTest;
  }

  /// Returns valid trimmed non-empty hashed device IDs configured for Debug UMP.
  static List<String> effectiveTestDeviceHashedIds({
    List<String>? testDeviceIdsOverride,
  }) {
    final raw = <String>[
      ...(testDeviceIdsOverride ?? testDeviceHashedIds),
      if (testDeviceIdsOverride == null && _envTestDeviceIds.isNotEmpty)
        ..._envTestDeviceIds.split(','),
    ];
    final cleaned = <String>[];
    final seen = <String>{};
    for (final entry in raw) {
      final trimmed = entry.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed.startsWith('<') && trimmed.endsWith('>')) continue;
      if (seen.add(trimmed)) {
        cleaned.add(trimmed);
      }
    }
    return List.unmodifiable(cleaned);
  }

  /// True strictly when running in a Debug build, EEA test mode is enabled,
  /// and at least one physical-device hashed ID is configured.
  static bool isEeaTestGeographyActiveFor({
    required bool isDebugBuild,
    bool? enableOverride,
    List<String>? testDeviceIdsOverride,
  }) {
    if (!isDebugBuild) return false;
    if (!isEeaTestGeographyEnabled(enableOverride: enableOverride)) {
      return false;
    }
    return effectiveTestDeviceHashedIds(
      testDeviceIdsOverride: testDeviceIdsOverride,
    ).isNotEmpty;
  }

  /// Builds [ConsentRequestParameters] for `ConsentInformation.requestConsentInfoUpdate`.
  ///
  /// When [isDebugBuild] is `false` (Release or Profile), this unconditionally
  /// returns default production [ConsentRequestParameters] with no debug geography.
  static ConsentRequestParameters buildConsentRequestParameters({
    bool isDebugBuild = kDebugMode,
    bool? enableOverride,
    List<String>? testDeviceIdsOverride,
  }) {
    if (!isDebugBuild) {
      return ConsentRequestParameters();
    }
    if (!isEeaTestGeographyEnabled(enableOverride: enableOverride)) {
      return ConsentRequestParameters();
    }
    final ids = effectiveTestDeviceHashedIds(
      testDeviceIdsOverride: testDeviceIdsOverride,
    );
    if (ids.isEmpty) {
      return ConsentRequestParameters();
    }
    return ConsentRequestParameters(
      consentDebugSettings: ConsentDebugSettings(
        debugGeography: DebugGeography.debugGeographyEea,
        testIdentifiers: ids,
      ),
    );
  }

  /// Safe diagnostic status label for logs and Debug Center Section 6.
  static String diagnosticStatusFor({
    required bool isDebugBuild,
    bool? enableOverride,
    List<String>? testDeviceIdsOverride,
  }) {
    if (!isDebugBuild) {
      return 'DISABLED (Release/Profile Production UMP)';
    }
    if (!isEeaTestGeographyEnabled(enableOverride: enableOverride)) {
      return 'DISABLED (Production UMP)';
    }
    final ids = effectiveTestDeviceHashedIds(
      testDeviceIdsOverride: testDeviceIdsOverride,
    );
    if (ids.isEmpty) {
      return 'ENABLED — ADD HASHED DEVICE ID';
    }
    return 'ACTIVE (Debug EEA, ${ids.length} test device(s))';
  }
}
