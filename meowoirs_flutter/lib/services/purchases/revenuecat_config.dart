import 'dart:io';

import 'package:flutter/foundation.dart';

/// Supported native store platforms for RevenueCat SDK initialization.
enum RevenueCatPlatform { android, ios, unsupported }

/// Centralized build-time configuration and product catalog constants for
/// RevenueCat in MEOWOIRS.
///
/// Only Public SDK Keys (`goog_` for Android, `appl_` for future iOS) are
/// accepted via `--dart-define`. Secret keys (`sk_`) are strictly rejected and
/// full keys are never written to logs.
class RevenueCatConfig {
  RevenueCatConfig._();

  /// Android Public SDK Key injected via `--dart-define=REVENUECAT_ANDROID_API_KEY=...`.
  static const String androidPublicSdkKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_API_KEY',
    defaultValue: '',
  );

  /// iOS Public SDK Key placeholder for future Cloud macOS builds via
  /// `--dart-define=REVENUECAT_IOS_API_KEY=...`.
  static const String iosPublicSdkKey = String.fromEnvironment(
    'REVENUECAT_IOS_API_KEY',
    defaultValue: '',
  );

  /// Entitlement identifier configured in RevenueCat.
  static const String premiumEntitlementId = 'premium';

  /// Default offering identifier configured in RevenueCat.
  static const String defaultOfferingId = 'default';

  /// Canonical RevenueCat package identifiers.
  static const String monthlyPackageId = r'$rc_monthly';
  static const String threeMonthPackageId = r'$rc_three_month';
  static const String sixMonthPackageId = r'$rc_six_month';

  static const List<String> supportedPackageIds = <String>[
    monthlyPackageId,
    threeMonthPackageId,
    sixMonthPackageId,
  ];

  /// Store product identifiers in Google Play Console / App Store Connect.
  static const String monthlyProductId = 'monthly';
  static const String threeMonthProductId = 'three_month';
  static const String sixMonthProductId = 'six_month';

  /// Expected Android Public SDK Key prefix.
  static const String androidKeyPrefix = 'goog_';

  /// Expected iOS Public SDK Key prefix.
  static const String iosKeyPrefix = 'appl_';

  /// Rejected RevenueCat Secret API Key prefix.
  static const String secretKeyPrefix = 'sk_';

  /// Resolves the current runtime platform safely (including web).
  static RevenueCatPlatform currentPlatform() {
    if (kIsWeb) {
      return RevenueCatPlatform.unsupported;
    }
    if (Platform.isAndroid) {
      return RevenueCatPlatform.android;
    }
    if (Platform.isIOS) {
      return RevenueCatPlatform.ios;
    }
    return RevenueCatPlatform.unsupported;
  }

  /// Validates that [key] is a non-empty Public SDK Key matching [platform]
  /// and never a RevenueCat secret (`sk_`) key.
  static bool isValidPublicSdkKey(
    String key, {
    required RevenueCatPlatform platform,
  }) {
    final trimmed = key.trim();
    if (trimmed.isEmpty) {
      return false;
    }
    if (trimmed.startsWith(secretKeyPrefix)) {
      return false;
    }
    return switch (platform) {
      RevenueCatPlatform.android =>
        trimmed.startsWith(androidKeyPrefix) &&
            trimmed.length > androidKeyPrefix.length,
      RevenueCatPlatform.ios =>
        trimmed.startsWith(iosKeyPrefix) &&
            trimmed.length > iosKeyPrefix.length,
      RevenueCatPlatform.unsupported => false,
    };
  }

  /// Resolves the active platform's Public SDK Key from build-time environment
  /// variables or test overrides, returning `null` if missing or invalid.
  static String? resolvePublicSdkKey({
    RevenueCatPlatform? platform,
    String? androidKeyOverride,
    String? iosKeyOverride,
  }) {
    final resolvedPlatform = platform ?? currentPlatform();
    final rawKey = switch (resolvedPlatform) {
      RevenueCatPlatform.android => androidKeyOverride ?? androidPublicSdkKey,
      RevenueCatPlatform.ios => iosKeyOverride ?? iosPublicSdkKey,
      RevenueCatPlatform.unsupported => '',
    }.trim();

    if (!isValidPublicSdkKey(rawKey, platform: resolvedPlatform)) {
      return null;
    }
    return rawKey;
  }

  /// Returns a redacted representation safe for diagnostics and logs.
  static String redactApiKey(String? key) {
    final trimmed = key?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '<missing>';
    }
    if (trimmed.startsWith(secretKeyPrefix)) {
      return 'sk_*** (rejected)';
    }
    if (trimmed.startsWith(androidKeyPrefix)) {
      return 'goog_***';
    }
    if (trimmed.startsWith(iosKeyPrefix)) {
      return 'appl_***';
    }
    return '***';
  }
}
