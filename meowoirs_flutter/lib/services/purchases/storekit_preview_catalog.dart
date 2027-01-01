import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:purchases_flutter/purchases_flutter.dart';

import 'revenuecat_config.dart';

/// Local StoreKit-backed preview catalog for the MEOWOIRS iOS Simulator
/// Preview build.
///
/// A StoreKit Configuration file (`.storekit`) bound to the Xcode scheme only
/// applies when the app is launched FROM Xcode. The distributed Simulator
/// Preview ZIP is installed and launched via `simctl`, where no scheme — and
/// therefore no StoreKit test configuration — is involved, so RevenueCat
/// `getOfferings()` resolves no packages there.
///
/// This catalog fills that gap WITHOUT touching the production flow:
/// - Active ONLY in `MEOWOIRS_INTERNAL_TEST=true` builds running on iOS
///   (production and Android builds can never see preview prices).
/// - Used ONLY as a fallback when real RevenueCat offerings resolve empty;
///   whenever the real store/RevenueCat returns packages, those win.
/// - Preview packages are marked synthetic ([isPreviewPackage]); the paywall
///   refuses to purchase them, so no real (or test) purchase is ever started
///   and no Premium entitlement can be granted from the preview catalog.
///
/// Prices, periods, and the 3-day monthly introductory free trial mirror
/// `ios/Runner/MeowoirsStoreKitPreview.storekit` exactly.
class StoreKitPreviewCatalog {
  StoreKitPreviewCatalog._();

  /// Internal-test build flag injected via
  /// `--dart-define=MEOWOIRS_INTERNAL_TEST=true` (iOS Simulator Preview).
  static const bool internalTestBuild = bool.fromEnvironment(
    'MEOWOIRS_INTERNAL_TEST',
    defaultValue: false,
  );

  /// True only for internal-test iOS builds (the Simulator Preview).
  static bool get isPreviewMode =>
      internalTestBuild && !kIsWeb && Platform.isIOS;

  /// iOS App Store product identifiers (mirror of the .storekit file).
  static const String monthlyStoreProductId =
      'com.limanex.meowoirs.premium.monthly';
  static const String threeMonthStoreProductId =
      'com.limanex.meowoirs.premium.3months';
  static const String sixMonthStoreProductId =
      'com.limanex.meowoirs.premium.6months';

  static const String _previewCurrencyCode = 'USD';
  static const String _previewOfferingId = 'default';

  /// Synthetic Monthly package: $4.99 / 1 month with a 3-day free trial.
  static final Package monthlyPreview = Package(
    RevenueCatConfig.monthlyPackageId,
    PackageType.monthly,
    StoreProduct(
      monthlyStoreProductId,
      'MEOWOIRS Premium Monthly (StoreKit preview)',
      'Premium Monthly',
      4.99,
      '\$4.99',
      _previewCurrencyCode,
      introductoryPrice: IntroductoryPrice(
        0.0,
        '\$0.00',
        'P3D',
        1,
        PeriodUnit.day,
        3,
      ),
      subscriptionPeriod: 'P1M',
    ),
    PresentedOfferingContext(_previewOfferingId, null, null),
  );

  /// Synthetic 3-Month package: $13.50 / 3 months, no trial.
  static final Package threeMonthPreview = Package(
    RevenueCatConfig.threeMonthPackageId,
    PackageType.threeMonth,
    StoreProduct(
      threeMonthStoreProductId,
      'MEOWOIRS Premium 3 Months (StoreKit preview)',
      'Premium 3 Months',
      13.50,
      '\$13.50',
      _previewCurrencyCode,
      subscriptionPeriod: 'P3M',
    ),
    PresentedOfferingContext(_previewOfferingId, null, null),
  );

  /// Synthetic 6-Month package: $26.00 / 6 months, no trial.
  static final Package sixMonthPreview = Package(
    RevenueCatConfig.sixMonthPackageId,
    PackageType.sixMonth,
    StoreProduct(
      sixMonthStoreProductId,
      'MEOWOIRS Premium 6 Months (StoreKit preview)',
      'Premium 6 Months',
      26.00,
      '\$26.00',
      _previewCurrencyCode,
      subscriptionPeriod: 'P6M',
    ),
    PresentedOfferingContext(_previewOfferingId, null, null),
  );

  /// The three preview packages in canonical paywall order.
  static List<Package> get previewPackages => List<Package>.unmodifiable([
    monthlyPreview,
    threeMonthPreview,
    sixMonthPreview,
  ]);

  /// Whether [package] is one of this catalog's synthetic preview packages.
  static bool isPreviewPackage(Package package) =>
      identical(package, monthlyPreview) ||
      identical(package, threeMonthPreview) ||
      identical(package, sixMonthPreview);

  /// Resolves the package list the paywall should display.
  ///
  /// - Non-preview builds (production, Android): always [realPackages].
  /// - Preview builds: real RevenueCat packages whenever they resolve
  ///   non-empty; otherwise the local preview catalog.
  static List<Package> effectivePackages(
    List<Package> realPackages, {
    bool? previewMode,
  }) {
    final mode = previewMode ?? isPreviewMode;
    if (!mode || realPackages.isNotEmpty) {
      return realPackages;
    }
    return previewPackages;
  }
}
