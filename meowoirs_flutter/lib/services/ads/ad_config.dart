import 'dart:io';

import 'package:flutter/foundation.dart';

/// Immutable container for environment-specific AdMob configuration.
class AdEnvironmentConfig {
  final String appId;
  final String bannerAdUnitId;
  final String interstitialAdUnitId;
  final bool isTestAds;
  final String environmentName;

  const AdEnvironmentConfig({
    required this.appId,
    required this.bannerAdUnitId,
    required this.interstitialAdUnitId,
    required this.isTestAds,
    required this.environmentName,
  });

  /// True only when all required AdMob identifiers for this environment are
  /// populated (e.g. prevents unconfigured iOS Release builds from issuing
  /// ad requests with empty or cross-platform Android identifiers).
  bool get isConfigured =>
      appId.isNotEmpty &&
      bannerAdUnitId.isNotEmpty &&
      interstitialAdUnitId.isNotEmpty;
}

/// Centralized AdMob configuration for Meowoirs.
/// Strictly segregates TEST ad units for DEBUG and PROFILE modes,
/// PRODUCTION ad units for RELEASE mode, and Android vs iOS identifiers.
class AdConfig {
  AdConfig._();

  /// Set only for a personal/internal release bundle. Defaults to production.
  static const bool internalTestingBuild = bool.fromEnvironment(
    'MEOWOIRS_INTERNAL_TEST',
    defaultValue: false,
  );

  // ==================================================
  // 1. PRODUCTION ADMOB CREDENTIALS (PLATFORM-SEPARATED)
  // ==================================================
  // Android production credentials (immutable)
  static const String androidProductionAppId =
      'ca-app-pub-5877011177866406~4355156867';
  static const String androidProductionBannerId =
      'ca-app-pub-5877011177866406/2930394553';
  static const String androidProductionInterstitialId =
      'ca-app-pub-5877011177866406/2195897382';

  // Legacy aliases preserved for Android backward compatibility
  static const String productionAppId = androidProductionAppId;
  static const String productionBannerId = androidProductionBannerId;
  static const String productionInterstitialId =
      androidProductionInterstitialId;

  // iOS production credentials — injected via --dart-define in Codemagic
  // (`ADMOB_IOS_APP_ID`, `ADMOB_IOS_BANNER_ID`, `ADMOB_IOS_INTERSTITIAL_ID`).
  // Default to empty string so unconfigured iOS Release builds fail closed.
  static const String iosProductionAppId = String.fromEnvironment(
    'ADMOB_IOS_APP_ID',
    defaultValue: '',
  );
  static const String iosProductionBannerId = String.fromEnvironment(
    'ADMOB_IOS_BANNER_ID',
    defaultValue: '',
  );
  static const String iosProductionInterstitialId = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL_ID',
    defaultValue: '',
  );

  // ==================================================
  // 2. GOOGLE OFFICIAL TEST AD UNITS (DEBUG / PROFILE)
  // ==================================================
  static const String testBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String testInterstitialId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String androidTestAppId =
      'ca-app-pub-3940256099942544~3347511713';

  static const String iosTestAppId = 'ca-app-pub-3940256099942544~1458002511';
  static const String iosTestBannerId =
      'ca-app-pub-3940256099942544/2934735716';
  static const String iosTestInterstitialId =
      'ca-app-pub-3940256099942544/4411468910';

  // ==================================================
  // 3. STATIC ENVIRONMENT CONFIGURATIONS
  // ==================================================
  static const AdEnvironmentConfig debugConfig = AdEnvironmentConfig(
    appId: androidProductionAppId,
    bannerAdUnitId: testBannerId,
    interstitialAdUnitId: testInterstitialId,
    isTestAds: true,
    environmentName: 'TEST',
  );

  static const AdEnvironmentConfig profileConfig = AdEnvironmentConfig(
    appId: androidProductionAppId,
    bannerAdUnitId: testBannerId,
    interstitialAdUnitId: testInterstitialId,
    isTestAds: true,
    environmentName: 'TEST',
  );

  static const AdEnvironmentConfig releaseConfig = AdEnvironmentConfig(
    appId: androidProductionAppId,
    bannerAdUnitId: androidProductionBannerId,
    interstitialAdUnitId: androidProductionInterstitialId,
    isTestAds: false,
    environmentName: 'PRODUCTION',
  );

  static const AdEnvironmentConfig internalReleaseConfig = AdEnvironmentConfig(
    appId: androidTestAppId,
    bannerAdUnitId: testBannerId,
    interstitialAdUnitId: testInterstitialId,
    isTestAds: true,
    environmentName: 'INTERNAL_TEST',
  );

  static const AdEnvironmentConfig iosDebugConfig = AdEnvironmentConfig(
    appId: iosTestAppId,
    bannerAdUnitId: iosTestBannerId,
    interstitialAdUnitId: iosTestInterstitialId,
    isTestAds: true,
    environmentName: 'TEST',
  );

  static const AdEnvironmentConfig iosProfileConfig = AdEnvironmentConfig(
    appId: iosTestAppId,
    bannerAdUnitId: iosTestBannerId,
    interstitialAdUnitId: iosTestInterstitialId,
    isTestAds: true,
    environmentName: 'TEST',
  );

  static const AdEnvironmentConfig iosReleaseConfig = AdEnvironmentConfig(
    appId: iosProductionAppId,
    bannerAdUnitId: iosProductionBannerId,
    interstitialAdUnitId: iosProductionInterstitialId,
    isTestAds: false,
    environmentName: 'PRODUCTION',
  );

  /// Resolves the environment configuration deterministically based on compile-time flags
  /// and target platform.
  static AdEnvironmentConfig resolve({
    bool isRelease = kReleaseMode,
    bool isProfile = kProfileMode,
    bool? isInternalTest,
    bool? isIOS,
  }) {
    final useInternalTestAds = isInternalTest ?? internalTestingBuild;
    final effectiveIsIOS = isIOS ?? (!kIsWeb && Platform.isIOS);
    if (effectiveIsIOS) {
      if (isRelease) {
        return useInternalTestAds ? iosDebugConfig : iosReleaseConfig;
      } else if (isProfile) {
        return iosProfileConfig;
      } else {
        return iosDebugConfig;
      }
    }
    if (isRelease) {
      return useInternalTestAds ? internalReleaseConfig : releaseConfig;
    } else if (isProfile) {
      return profileConfig;
    } else {
      return debugConfig;
    }
  }

  /// Active environment configuration for current runtime build mode and platform.
  static AdEnvironmentConfig get current => resolve();

  /// Whether the active platform/build configuration has valid non-empty AdMob IDs.
  static bool get isCurrentPlatformConfigured => current.isConfigured;

  /// Deterministic configuration readiness check for a given platform and build mode.
  static bool isConfiguredFor({
    bool isRelease = kReleaseMode,
    bool isProfile = kProfileMode,
    required bool isIOS,
  }) => resolve(
    isRelease: isRelease,
    isProfile: isProfile,
    isIOS: isIOS,
  ).isConfigured;

  // ==================================================
  // 4. CENTRALIZED GETTERS EXPOSED TO APPLICATION
  // ==================================================

  /// AdMob Application ID for the active platform/environment.
  static String get appId => current.appId;
  static const String applicationId = androidProductionAppId;

  /// Active Banner Ad Unit ID based on compile-time build mode and platform.
  static String get bannerAdUnitId => current.bannerAdUnitId;

  /// Active Interstitial Ad Unit ID based on compile-time build mode and platform.
  static String get interstitialAdUnitId => current.interstitialAdUnitId;

  /// True if current build uses Google test ad units.
  static bool get isTestAds => current.isTestAds;

  /// Environment name: 'TEST' for DEBUG & PROFILE, 'PRODUCTION' for RELEASE.
  static String get environmentName => current.environmentName;

  // Platform aliases preserved without cross-platform Android ID reuse on iOS
  static const String androidBannerAdUnitId = androidProductionBannerId;
  static const String iosBannerAdUnitId = iosProductionBannerId;
  static const String androidInterstitialAdUnitId =
      androidProductionInterstitialId;
  static const String iosInterstitialAdUnitId = iosProductionInterstitialId;

  // ==================================================
  // 5. INTERSTITIAL FREQUENCY RULES
  // ==================================================
  /// Minimum launch count required before any interstitial can be considered (never on 1-4).
  static const int minLaunchThreshold = 5;

  /// Maximum launch count in an interstitial trigger cycle.
  static const int maxLaunchThreshold = 7;
}
