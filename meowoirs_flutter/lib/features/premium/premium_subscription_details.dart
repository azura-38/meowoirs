import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../services/purchases/revenuecat_config.dart';
import 'premium_package_helper.dart';

/// Display status of the active `premium` entitlement, derived strictly from
/// RevenueCat [EntitlementInfo] flags.
enum PremiumSubscriptionStatus {
  /// Paid period, auto-renew on.
  activeRenewing,

  /// Store free-trial period, auto-renew on.
  trial,

  /// User canceled; access continues until [PremiumSubscriptionDetails.expirationDate].
  cancelled,

  /// Active but not set to renew (e.g. promotional / prepaid grant).
  nonRenewing,

  /// Store reported a billing issue (grace period / account hold).
  billingIssue,
}

/// Immutable, display-ready snapshot of the active Premium subscription.
///
/// Every field is taken from real RevenueCat / store data. Fields that the
/// store did not report are `null` — nothing is estimated or synthesized.
@immutable
class PremiumSubscriptionDetails {
  const PremiumSubscriptionDetails({
    required this.status,
    required this.willRenew,
    this.tier,
    this.expirationDate,
    this.renewalPriceString,
  });

  /// Resolved plan tier, or `null` when the product cannot be mapped.
  final PremiumPlanTier? tier;

  final PremiumSubscriptionStatus status;

  final bool willRenew;

  /// Store expiration date (local time). When [willRenew] is true this is the
  /// next renewal date; otherwise it is the date access ends.
  final DateTime? expirationDate;

  /// Localized store price of the matching package in the current offering,
  /// only populated when the subscription will renew and the exact product
  /// (and Google Play base plan, if reported) was found in the offering.
  final String? renewalPriceString;

  /// True when at least one displayable field is missing.
  bool get hasMissingFields =>
      tier == null ||
      expirationDate == null ||
      (willRenew && renewalPriceString == null);

  /// Builds details from the active `premium` entitlement in [customerInfo].
  /// Returns `null` when Premium is not active.
  static PremiumSubscriptionDetails? fromCustomerInfo(
    CustomerInfo? customerInfo, {
    List<Package> packages = const <Package>[],
  }) {
    final entitlement =
        customerInfo?.entitlements.active[RevenueCatConfig.premiumEntitlementId];
    if (entitlement == null || !entitlement.isActive) {
      return null;
    }

    final matchedPackage = matchPackage(entitlement, packages);
    final tier = matchedPackage != null
        ? PremiumPackageHelper.tierForPackage(matchedPackage)
        : _tierForProductId(
            entitlement.productIdentifier,
            productPlanIdentifier: entitlement.productPlanIdentifier,
          );

    final rawExpiration = entitlement.expirationDate;
    final expiration = rawExpiration == null
        ? null
        : DateTime.tryParse(rawExpiration)?.toLocal();

    return PremiumSubscriptionDetails(
      tier: tier == PremiumPlanTier.other ? null : tier,
      status: statusFor(entitlement),
      willRenew: entitlement.willRenew,
      expirationDate: expiration,
      renewalPriceString: entitlement.willRenew
          ? matchedPackage?.storeProduct.priceString
          : null,
    );
  }

  /// Maps entitlement flags to a [PremiumSubscriptionStatus].
  static PremiumSubscriptionStatus statusFor(EntitlementInfo entitlement) {
    if (entitlement.billingIssueDetectedAt != null) {
      return PremiumSubscriptionStatus.billingIssue;
    }
    if (!entitlement.willRenew) {
      return entitlement.unsubscribeDetectedAt != null
          ? PremiumSubscriptionStatus.cancelled
          : PremiumSubscriptionStatus.nonRenewing;
    }
    if (entitlement.periodType == PeriodType.trial) {
      return PremiumSubscriptionStatus.trial;
    }
    return PremiumSubscriptionStatus.activeRenewing;
  }

  /// Finds the offering package matching the entitlement's product.
  ///
  /// Google Play store products are identified as `subscriptionId:basePlanId`
  /// while [EntitlementInfo.productIdentifier] may be the bare subscription id
  /// (with the base plan in [EntitlementInfo.productPlanIdentifier]). When a
  /// base plan is known on both sides it must match, so a price from a
  /// different base plan is never shown.
  static Package? matchPackage(
    EntitlementInfo entitlement,
    List<Package> packages,
  ) {
    final entitlementParts = _splitProductId(entitlement.productIdentifier);
    final entitlementSubId = entitlementParts.$1;
    final entitlementPlanId =
        entitlement.productPlanIdentifier ?? entitlementParts.$2;

    final subMatches = <Package>[];
    for (final package in packages) {
      final productId = package.storeProduct.identifier;
      if (productId == entitlement.productIdentifier &&
          entitlementPlanId == null) {
        return package;
      }
      final (subId, planId) = _splitProductId(productId);
      if (subId != entitlementSubId) continue;
      if (entitlementPlanId != null && planId != null) {
        if (planId == entitlementPlanId) return package;
        continue;
      }
      subMatches.add(package);
    }

    if (entitlementPlanId == null && subMatches.length == 1) {
      return subMatches.single;
    }
    return null;
  }

  static (String, String?) _splitProductId(String productId) {
    final index = productId.indexOf(':');
    if (index < 0) return (productId, null);
    return (productId.substring(0, index), productId.substring(index + 1));
  }

  static PremiumPlanTier _tierForProductId(
    String productId, {
    String? productPlanIdentifier,
  }) {
    final (subId, embeddedPlanId) = _splitProductId(productId);
    final direct = _tierForToken(subId);
    if (direct != PremiumPlanTier.other) return direct;
    final planToken = productPlanIdentifier ?? embeddedPlanId;
    if (planToken != null) {
      return _tierForToken(planToken);
    }
    return PremiumPlanTier.other;
  }

  static PremiumPlanTier _tierForToken(String token) {
    return switch (token) {
      RevenueCatConfig.monthlyProductId => PremiumPlanTier.monthly,
      RevenueCatConfig.threeMonthProductId => PremiumPlanTier.threeMonths,
      RevenueCatConfig.sixMonthProductId => PremiumPlanTier.sixMonths,
      _ => PremiumPlanTier.other,
    };
  }
}
