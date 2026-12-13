import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../ads/ad_entitlement_state.dart';
import 'revenuecat_config.dart';

export '../ads/ad_entitlement_state.dart';

/// Initialization lifecycle state of the RevenueCat subscription foundation.
enum RevenueCatInitializationStatus {
  uninitialized,
  initializing,
  initialized,
  disabledMissingConfig,
  unsupportedPlatform,
  failed,
}

/// Typed failure categories for safe UI messaging and diagnostics without
/// leaking raw SDK credentials or sensitive internal data.
enum RevenueCatErrorType {
  missingConfiguration,
  unsupportedPlatform,
  notInitialized,
  networkError,
  storeUnavailable,
  purchaseCancelled,
  productAlreadyOwned,
  invalidCredentials,
  configurationError,
  paymentPending,
  operationAlreadyInProgress,
  unknown,
}

/// Structured, immutable error descriptor surfaced by [RevenueCatService].
@immutable
class RevenueCatFailure {
  const RevenueCatFailure({
    required this.type,
    required this.message,
    this.code,
  });

  final RevenueCatErrorType type;
  final String message;
  final String? code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RevenueCatFailure &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          message == other.message &&
          code == other.code;

  @override
  int get hashCode => Object.hash(type, message, code);

  @override
  String toString() =>
      'RevenueCatFailure(type: $type, code: $code, message: $message)';
}

/// Result status for package purchase calls.
enum RevenueCatPurchaseStatus {
  purchasedWithPremium,
  purchasedPendingEntitlement,
  paymentPending,
  cancelled,
  alreadyOwned,
  alreadyInProgress,
  networkError,
  storeUnavailable,
  notInitialized,
  failed,
}

/// Outcome returned by [RevenueCatService.purchasePackage] and convenience helpers.
@immutable
class RevenueCatPurchaseOutcome {
  const RevenueCatPurchaseOutcome({
    required this.status,
    required this.isPremiumActive,
    this.customerInfo,
    this.error,
  });

  final RevenueCatPurchaseStatus status;
  final CustomerInfo? customerInfo;
  final bool isPremiumActive;
  final RevenueCatFailure? error;

  bool get isSuccess => status == RevenueCatPurchaseStatus.purchasedWithPremium;

  bool get isPending =>
      status == RevenueCatPurchaseStatus.paymentPending ||
      status == RevenueCatPurchaseStatus.purchasedPendingEntitlement;

  bool get isCancelled => status == RevenueCatPurchaseStatus.cancelled;

  bool get isFailure =>
      !isSuccess &&
      !isPending &&
      !isCancelled &&
      status != RevenueCatPurchaseStatus.alreadyInProgress;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RevenueCatPurchaseOutcome &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          customerInfo == other.customerInfo &&
          isPremiumActive == other.isPremiumActive &&
          error == other.error;

  @override
  int get hashCode => Object.hash(status, customerInfo, isPremiumActive, error);
}

/// Result status for purchase restoration calls.
enum RevenueCatRestoreStatus {
  restoredPremium,
  noActivePurchases,
  alreadyInProgress,
  networkError,
  storeUnavailable,
  notInitialized,
  failed,
}

/// Outcome returned by [RevenueCatService.restorePurchases].
@immutable
class RevenueCatRestoreOutcome {
  const RevenueCatRestoreOutcome({
    required this.status,
    required this.isPremiumActive,
    this.customerInfo,
    this.error,
  });

  final RevenueCatRestoreStatus status;
  final CustomerInfo? customerInfo;
  final bool isPremiumActive;
  final RevenueCatFailure? error;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RevenueCatRestoreOutcome &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          customerInfo == other.customerInfo &&
          isPremiumActive == other.isPremiumActive &&
          error == other.error;

  @override
  int get hashCode => Object.hash(status, customerInfo, isPremiumActive, error);
}

/// Immutable snapshot of RevenueCat SDK, offering, and entitlement state.
@immutable
class RevenueCatState {
  RevenueCatState({
    this.initializationStatus = RevenueCatInitializationStatus.uninitialized,
    this.customerInfo,
    this.currentOffering,
    List<Package> availablePackages = const <Package>[],
    this.isBusy = false,
    this.lastError,
    this.lastUpdatedAt,
  }) : availablePackages = List<Package>.unmodifiable(availablePackages);

  final RevenueCatInitializationStatus initializationStatus;
  final CustomerInfo? customerInfo;
  final Offering? currentOffering;
  final List<Package> availablePackages;
  final bool isBusy;
  final RevenueCatFailure? lastError;
  final DateTime? lastUpdatedAt;

  /// True once the RevenueCat SDK has completed configuration.
  bool get isInitialized =>
      initializationStatus == RevenueCatInitializationStatus.initialized;

  /// Active `premium` entitlement from [customerInfo], strictly sourced from
  /// `customerInfo.entitlements.active['premium']` with `isActive == true`.
  EntitlementInfo? get activePremiumEntitlement {
    final entitlement =
        customerInfo?.entitlements.active[RevenueCatConfig.premiumEntitlementId];
    if (entitlement != null && entitlement.isActive) {
      return entitlement;
    }
    return null;
  }

  /// Strictly derives premium status from the active `premium` entitlement in
  /// [customerInfo].
  bool get isPremiumActive => activePremiumEntitlement != null;

  /// Authoritative entitlement resolution state consumed by `AdManager` and UI.
  /// Never inferred from local preferences.
  PremiumEntitlementState get premiumEntitlementState {
    switch (initializationStatus) {
      case RevenueCatInitializationStatus.uninitialized:
        return PremiumEntitlementState.unknown;
      case RevenueCatInitializationStatus.initializing:
        return PremiumEntitlementState.loading;
      case RevenueCatInitializationStatus.initialized:
        if (customerInfo != null) {
          return isPremiumActive
              ? PremiumEntitlementState.premium
              : PremiumEntitlementState.free;
        }
        return lastError != null
            ? PremiumEntitlementState.error
            : PremiumEntitlementState.loading;
      case RevenueCatInitializationStatus.disabledMissingConfig:
      case RevenueCatInitializationStatus.unsupportedPlatform:
        return PremiumEntitlementState.free;
      case RevenueCatInitializationStatus.failed:
        return PremiumEntitlementState.error;
    }
  }

  /// Canonical `$rc_monthly` package from the active offering, if available.
  Package? get monthlyPackage => _findPackage(
    packageId: RevenueCatConfig.monthlyPackageId,
    packageType: PackageType.monthly,
    offeringShortcut: currentOffering?.monthly,
  );

  /// Canonical `$rc_three_month` package from the active offering, if available.
  Package? get threeMonthPackage => _findPackage(
    packageId: RevenueCatConfig.threeMonthPackageId,
    packageType: PackageType.threeMonth,
    offeringShortcut: currentOffering?.threeMonth,
  );

  /// Canonical `$rc_six_month` package from the active offering, if available.
  Package? get sixMonthPackage => _findPackage(
    packageId: RevenueCatConfig.sixMonthPackageId,
    packageType: PackageType.sixMonth,
    offeringShortcut: currentOffering?.sixMonth,
  );

  Package? _findPackage({
    required String packageId,
    required PackageType packageType,
    required Package? offeringShortcut,
  }) {
    for (final package in availablePackages) {
      if (package.identifier == packageId) {
        return package;
      }
    }
    if (offeringShortcut != null) {
      return offeringShortcut;
    }
    for (final package in availablePackages) {
      if (package.packageType == packageType) {
        return package;
      }
    }
    return null;
  }

  /// Creates an updated copy while keeping unspecified fields unchanged.
  RevenueCatState copyWith({
    RevenueCatInitializationStatus? initializationStatus,
    CustomerInfo? customerInfo,
    bool clearCustomerInfo = false,
    Offering? currentOffering,
    bool clearOffering = false,
    List<Package>? availablePackages,
    bool? isBusy,
    RevenueCatFailure? lastError,
    bool clearError = false,
    DateTime? lastUpdatedAt,
  }) {
    return RevenueCatState(
      initializationStatus: initializationStatus ?? this.initializationStatus,
      customerInfo: clearCustomerInfo
          ? null
          : (customerInfo ?? this.customerInfo),
      currentOffering: clearOffering
          ? null
          : (currentOffering ?? this.currentOffering),
      availablePackages: availablePackages ?? this.availablePackages,
      isBusy: isBusy ?? this.isBusy,
      lastError: clearError ? null : (lastError ?? this.lastError),
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RevenueCatState &&
          runtimeType == other.runtimeType &&
          initializationStatus == other.initializationStatus &&
          customerInfo == other.customerInfo &&
          currentOffering == other.currentOffering &&
          listEquals(availablePackages, other.availablePackages) &&
          isBusy == other.isBusy &&
          lastError == other.lastError &&
          lastUpdatedAt == other.lastUpdatedAt;

  @override
  int get hashCode => Object.hash(
    initializationStatus,
    customerInfo,
    currentOffering,
    Object.hashAll(availablePackages),
    isBusy,
    lastError,
    lastUpdatedAt,
  );
}
