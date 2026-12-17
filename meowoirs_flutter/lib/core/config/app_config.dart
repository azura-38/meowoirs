import 'package:flutter/foundation.dart';

/// Central configuration constants for Meowoirs.
/// Direct parity with AppConfig.kt.
class AppConfig {
  AppConfig._();

  /// Primary support and privacy contact email.
  static const String supportEmail = 'limanexsoftware@outlook.com';

  /// Hosted public URL for the Privacy Policy.
  static const String privacyPolicyUrl =
      'https://limanexstudio.com/privacy/meowoirs';

  /// Hosted public URL for the Terms of Service.
  static const String termsOfServiceUrl =
      'https://limanexstudio.com/terms/meowoirs';

  /// Hosted public URL for the Legal & Veterinary Health Disclaimer.
  static const String disclaimerUrl =
      'https://limanexstudio.com/disclaimer/meowoirs';

  /// Hosted public URL for the Turkish KVKK disclosure notice.
  static const String kvkkNoticeUrl = 'https://limanexstudio.com/kvkk/meowoirs';

  /// Hosted public URL for the GDPR Privacy Notice (EU / EEA / UK).
  static const String gdprNoticeUrl = 'https://limanexstudio.com/gdpr/meowoirs';

  /// Configured Google Play listing URL for VitaCase (from LIMANEX website configuration).
  static const String vitaCasePlayStoreUrl =
      'https://play.google.com/store/apps/details?id=com.limanex.vitacase';

  /// Fallback public LIMANEX web page for VitaCase when store links are unavailable.
  static const String vitaCaseWebUrl =
      'https://limanexstudio.com/apps/vitacase';

  /// Current version of the legal terms and privacy policy.
  static const String currentLegalVersion = '1.2';

  /// Pre-publication placeholder used until the actual release date is finalized.
  static const String pendingLegalEffectiveDatePlaceholder =
      'To be determined before publication';

  /// Effective date of the active legal documents (subject to actual publication date).
  /// Updated on publication day without changing [currentLegalVersion].
  static const String currentLegalEffectiveDate = '9 December 2026';

  /// True only when [currentLegalEffectiveDate] has been finalized to an actual
  /// publication date rather than [pendingLegalEffectiveDatePlaceholder].
  static bool get hasFinalizedLegalEffectiveDate =>
      isFinalizedLegalEffectiveDate(currentLegalEffectiveDate);

  /// Pure helper validating whether [effectiveDate] is a finalized date rather
  /// than blank or the pre-publication placeholder.
  static bool isFinalizedLegalEffectiveDate(String effectiveDate) {
    final trimmed = effectiveDate.trim();
    return trimmed.isNotEmpty &&
        trimmed != pendingLegalEffectiveDatePlaceholder;
  }

  /// Application version name.
  static const String versionName = '0.1.8';

  /// Application build number (must be verified/bumped against Play Console's
  /// highest existing versionCode before final AAB upload).
  static const int versionCode = 16;

  /// Debug panel configuration flag. Never sufficient on its own: access also
  /// requires a Debug build (see [isDebugCenterAccessible]).
  static const bool meowoirsDebugPanelEnabled = true;

  /// Test-only override of the build mode used by [isDebugCenterAccessible].
  /// Always null in production code paths.
  @visibleForTesting
  static bool? debugBuildOverrideForTesting;

  /// Whether the Diagnostic Debug Center may be opened.
  /// Requires BOTH a Debug build (`kDebugMode`) and [meowoirsDebugPanelEnabled],
  /// so Release and Profile builds can never unlock it.
  static bool get isDebugCenterAccessible => isDebugCenterAccessibleFor(
    isDebugBuild: debugBuildOverrideForTesting ?? kDebugMode,
  );

  /// Pure gate evaluation used by [isDebugCenterAccessible] and tests.
  static bool isDebugCenterAccessibleFor({
    required bool isDebugBuild,
    bool panelEnabled = meowoirsDebugPanelEnabled,
  }) => isDebugBuild && panelEnabled;
}
