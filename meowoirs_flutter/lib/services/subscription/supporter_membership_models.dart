import 'package:flutter/foundation.dart';

/// Canonical configuration constants for RevenueCat & Supporter Pack membership.
class SupporterMembershipConfig {
  SupporterMembershipConfig._();

  /// Internal RevenueCat entitlement identifier (preserved as `'premium'`).
  static const String entitlementId = 'premium';

  /// Customer-facing product identity.
  static const String customerFacingName = 'Supporter Pack';

  /// Standard RevenueCat package identifiers.
  static const String monthlyPackageId = r'$rc_monthly';
  static const String threeMonthPackageId = r'$rc_three_month';
  static const String sixMonthPackageId = r'$rc_six_month';

  /// Google Play subscription management deep link.
  static const String googlePlaySubscriptionManagementUrl =
      'https://play.google.com/store/account/subscriptions?package=com.limanex.meowoirs';

  /// Public RevenueCat Android API key injected at build time via
  /// `--dart-define=REVENUECAT_ANDROID_API_KEY=...`.
  /// Never fabricated or hardcoded to a fictitious key.
  static const String revenueCatAndroidApiKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_API_KEY',
    defaultValue: '',
  );
}

/// Billing duration tiers supported by Supporter Pack offerings.
enum SupporterPackageDuration {
  monthly,
  threeMonths,
  sixMonths,
}

/// Represents a localized subscription package returned by RevenueCat / store billing.
///
/// UI components must always display [localizedPriceString] directly from this model
/// and never hardcode price numbers or invent savings percentages.
@immutable
class SupporterPackageOffering {
  const SupporterPackageOffering({
    required this.packageIdentifier,
    required this.productIdentifier,
    required this.duration,
    required this.localizedTitle,
    required this.localizedPriceString,
    required this.currencyCode,
    required this.rawPriceAmount,
    this.hasFreeTrial = false,
    this.freeTrialDays = 0,
  });

  /// RevenueCat package identifier (e.g., `$rc_monthly`, `$rc_three_month`, `$rc_six_month`).
  final String packageIdentifier;

  /// Store product / base plan identifier returned by RevenueCat.
  final String productIdentifier;

  /// Billing cycle duration.
  final SupporterPackageDuration duration;

  /// Store-provided localized title.
  final String localizedTitle;

  /// Store-provided localized price string (e.g., from `storeProduct.priceString`).
  final String localizedPriceString;

  /// ISO 4217 currency code returned by the store.
  final String currencyCode;

  /// Raw numeric price returned by the store for sorting/diagnostics only.
  final double rawPriceAmount;

  /// True ONLY when the underlying store product genuinely reports an active
  /// introductory free trial offer to the current user.
  final bool hasFreeTrial;

  /// Number of free trial days reported by the store product (e.g. 3 for monthly).
  final int freeTrialDays;

  /// True only if a genuine free trial is available on this package.
  bool get isEligibleForFreeTrialDisplay =>
      hasFreeTrial &&
      freeTrialDays > 0 &&
      duration == SupporterPackageDuration.monthly;
}

/// Lifecycle state of the user's `premium` (Supporter Pack) entitlement.
enum SupporterEntitlementStatus {
  /// User has never subscribed or has no entitlement record.
  inactive,

  /// User has an active `premium` entitlement.
  active,

  /// User previously held `premium`, and the subscription has expired.
  expired,
}

/// Outcomes of a purchase or restore operation through RevenueCat.
enum SupporterPurchaseOutcomeStatus {
  success,
  cancelled,
  storeUnavailable,
  networkError,
  configurationMissing,
  failed,
}

/// Result returned from [SupporterMembershipService.purchasePackage] or
/// [SupporterMembershipService.restorePurchases].
@immutable
class SupporterPurchaseResult {
  const SupporterPurchaseResult({
    required this.status,
    required this.entitlementStatus,
    this.errorMessage,
    this.errorCode,
  });

  final SupporterPurchaseOutcomeStatus status;
  final SupporterEntitlementStatus entitlementStatus;
  final String? errorMessage;
  final String? errorCode;

  bool get isSuccess =>
      status == SupporterPurchaseOutcomeStatus.success &&
      entitlementStatus == SupporterEntitlementStatus.active;
}

/// Immutable state snapshot of Supporter Pack membership and available store offerings.
@immutable
class SupporterMembershipState {
  const SupporterMembershipState({
    this.entitlementStatus = SupporterEntitlementStatus.inactive,
    this.availablePackages = const [],
    this.selectedPackageId,
    this.isInitialized = false,
    this.isLoadingOfferings = false,
    this.isPurchasing = false,
    this.isRestoring = false,
    this.isStoreAvailable = false,
    this.expirationDateUtc,
    this.activeProductIdentifier,
    this.lastErrorMessage,
    this.lastOutcomeStatus,
  });

  final SupporterEntitlementStatus entitlementStatus;
  final List<SupporterPackageOffering> availablePackages;
  final String? selectedPackageId;
  final bool isInitialized;
  final bool isLoadingOfferings;
  final bool isPurchasing;
  final bool isRestoring;
  final bool isStoreAvailable;
  final DateTime? expirationDateUtc;
  final String? activeProductIdentifier;
  final String? lastErrorMessage;
  final SupporterPurchaseOutcomeStatus? lastOutcomeStatus;

  /// True when the `premium` entitlement is currently active.
  bool get isActiveSupporter =>
      entitlementStatus == SupporterEntitlementStatus.active;

  /// True when the user previously held `premium` and it has expired.
  bool get isExpiredSupporter =>
      entitlementStatus == SupporterEntitlementStatus.expired;

  /// Returns the currently selected package offering, or the monthly/first package.
  SupporterPackageOffering? get selectedPackage {
    if (availablePackages.isEmpty) return null;
    if (selectedPackageId != null) {
      for (final pkg in availablePackages) {
        if (pkg.packageIdentifier == selectedPackageId) {
          return pkg;
        }
      }
    }
    for (final pkg in availablePackages) {
      if (pkg.duration == SupporterPackageDuration.monthly) {
        return pkg;
      }
    }
    return availablePackages.first;
  }

  SupporterMembershipState copyWith({
    SupporterEntitlementStatus? entitlementStatus,
    List<SupporterPackageOffering>? availablePackages,
    String? selectedPackageId,
    bool? isInitialized,
    bool? isLoadingOfferings,
    bool? isPurchasing,
    bool? isRestoring,
    bool? isStoreAvailable,
    DateTime? expirationDateUtc,
    bool clearExpirationDate = false,
    String? activeProductIdentifier,
    bool clearActiveProduct = false,
    String? lastErrorMessage,
    bool clearLastError = false,
    SupporterPurchaseOutcomeStatus? lastOutcomeStatus,
    bool clearLastOutcome = false,
  }) {
    return SupporterMembershipState(
      entitlementStatus: entitlementStatus ?? this.entitlementStatus,
      availablePackages: availablePackages ?? this.availablePackages,
      selectedPackageId: selectedPackageId ?? this.selectedPackageId,
      isInitialized: isInitialized ?? this.isInitialized,
      isLoadingOfferings: isLoadingOfferings ?? this.isLoadingOfferings,
      isPurchasing: isPurchasing ?? this.isPurchasing,
      isRestoring: isRestoring ?? this.isRestoring,
      isStoreAvailable: isStoreAvailable ?? this.isStoreAvailable,
      expirationDateUtc: clearExpirationDate
          ? null
          : (expirationDateUtc ?? this.expirationDateUtc),
      activeProductIdentifier: clearActiveProduct
          ? null
          : (activeProductIdentifier ?? this.activeProductIdentifier),
      lastErrorMessage:
          clearLastError ? null : (lastErrorMessage ?? this.lastErrorMessage),
      lastOutcomeStatus: clearLastOutcome
          ? null
          : (lastOutcomeStatus ?? this.lastOutcomeStatus),
    );
  }
}
