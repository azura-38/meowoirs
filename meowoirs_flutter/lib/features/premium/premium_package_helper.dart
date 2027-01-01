import 'package:purchases_flutter/purchases_flutter.dart';

import '../../services/purchases/revenuecat_config.dart';

/// Canonical subscription tier derived from a RevenueCat [Package].
enum PremiumPlanTier { monthly, threeMonths, sixMonths, other }

/// Pure helper inspecting RevenueCat [Package] metadata, genuine store
/// free-trial eligibility, default plan selection, and platform-aware store
/// subscription management URLs.
class PremiumPackageHelper {
  const PremiumPackageHelper._();

  static const String androidSubscriptionsFallbackUrl =
      'https://play.google.com/store/account/subscriptions?package=com.limanex.meowoirs';

  static const String iosSubscriptionsFallbackUrl =
      'https://apps.apple.com/account/subscriptions';

  /// Maps a RevenueCat [Package] to its canonical plan tier.
  static PremiumPlanTier tierForPackage(Package package) {
    if (package.identifier == RevenueCatConfig.monthlyPackageId ||
        package.packageType == PackageType.monthly) {
      return PremiumPlanTier.monthly;
    }
    if (package.identifier == RevenueCatConfig.threeMonthPackageId ||
        package.packageType == PackageType.threeMonth) {
      return PremiumPlanTier.threeMonths;
    }
    if (package.identifier == RevenueCatConfig.sixMonthPackageId ||
        package.packageType == PackageType.sixMonth) {
      return PremiumPlanTier.sixMonths;
    }
    return PremiumPlanTier.other;
  }

  /// Returns genuine store free-trial duration in days ONLY when:
  /// 1. The package is the Monthly plan (3-day trial applies to monthly only),
  /// 2. AND the store product exposes a free introductory phase (`freePhase`
  ///    or 0-price `introductoryPrice`) to the current user.
  ///
  /// Returns `null` when the user is ineligible or the plan has no trial.
  static int? eligibleFreeTrialDays(Package package) {
    if (tierForPackage(package) != PremiumPlanTier.monthly) {
      return null;
    }

    final product = package.storeProduct;

    final freePhase = product.defaultOption?.freePhase;
    if (freePhase != null) {
      final period = freePhase.billingPeriod;
      if (period != null && period.value > 0) {
        final days = _daysForPeriod(unit: period.unit, value: period.value);
        if (days != null && days > 0) {
          return days;
        }
      }
    }

    final intro = product.introductoryPrice;
    if (intro != null && intro.price == 0.0 && intro.periodNumberOfUnits > 0) {
      final cycles = intro.cycles > 0 ? intro.cycles : 1;
      final days = _daysForPeriod(
        unit: intro.periodUnit,
        value: intro.periodNumberOfUnits * cycles,
      );
      if (days != null && days > 0) {
        return days;
      }
    }

    return null;
  }

  /// True strictly when [eligibleFreeTrialDays] returns a positive day count.
  static bool isFreeTrialEligible(Package package) =>
      eligibleFreeTrialDays(package) != null;

  /// Chooses the default package to preselect on the Paywall.
  /// Prefers Monthly (`$rc_monthly`), falling back to the first available package.
  static Package? resolveDefaultPackage(List<Package> packages) {
    if (packages.isEmpty) {
      return null;
    }
    for (final package in packages) {
      if (tierForPackage(package) == PremiumPlanTier.monthly) {
        return package;
      }
    }
    return packages.first;
  }

  /// Resolves the store subscription management URL, preferring RevenueCat's
  /// [CustomerInfo.managementURL] and falling back to Android/iOS store URLs.
  static Uri resolveSubscriptionManagementUri({
    CustomerInfo? customerInfo,
    RevenueCatPlatform? platform,
  }) {
    final rawManagement = customerInfo?.managementURL?.trim();
    if (rawManagement != null && rawManagement.isNotEmpty) {
      final parsed = Uri.tryParse(rawManagement);
      if (parsed != null &&
          (parsed.scheme == 'https' || parsed.scheme == 'http')) {
        return parsed;
      }
    }
    final resolvedPlatform = platform ?? RevenueCatConfig.currentPlatform();
    if (resolvedPlatform == RevenueCatPlatform.ios) {
      return Uri.parse(iosSubscriptionsFallbackUrl);
    }
    return Uri.parse(androidSubscriptionsFallbackUrl);
  }

  static int? _daysForPeriod({required PeriodUnit unit, required int value}) {
    return switch (unit) {
      PeriodUnit.day => value,
      PeriodUnit.week => value * 7,
      PeriodUnit.month => value * 30,
      PeriodUnit.year => value * 365,
      PeriodUnit.unknown => null,
    };
  }
}
