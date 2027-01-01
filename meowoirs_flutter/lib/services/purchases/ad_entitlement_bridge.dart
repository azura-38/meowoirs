import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ads/ad_manager.dart';
import 'revenuecat_providers.dart';
import 'revenuecat_service.dart';

/// Centralized advertising eligibility policy driven strictly by RevenueCat
/// [PremiumEntitlementState] (`premium` entitlement) and Google UMP consent.
class AdEntitlementPolicy {
  const AdEntitlementPolicy._();

  /// Unified eligibility rule: ads may be requested/shown strictly when UMP
  /// permits ads AND entitlement is resolved to [PremiumEntitlementState.free].
  ///
  /// When [premiumState] is `unknown`, `loading`, `premium`, or `error`, ads
  /// remain blocked so Premium users never experience cold-start ad flashes.
  static bool isEligibleForAds({
    required bool consentAllowsAds,
    required PremiumEntitlementState premiumState,
  }) => consentAllowsAds && premiumState == PremiumEntitlementState.free;

  /// Banner ads are suppressed while `premium` entitlement is active.
  static bool shouldSuppressBannerAds({required bool isPremiumActive}) =>
      isPremiumActive;

  /// Interstitial ads are suppressed while `premium` entitlement is active.
  static bool shouldSuppressInterstitialAds({required bool isPremiumActive}) =>
      isPremiumActive;

  /// Rewarded ads must never be displayed to active `premium` users.
  static bool shouldSuppressRewardedAds({required bool isPremiumActive}) =>
      isPremiumActive;
}

/// One-way observer synchronizing [RevenueCatService] entitlement resolution
/// state into [AdManager] without introducing circular imports or duplicated
/// `CustomerInfo` listeners.
class AdEntitlementBridge {
  AdEntitlementBridge();

  static final AdEntitlementBridge instance = AdEntitlementBridge();

  RevenueCatService? _revenueCatService;
  AdManager? _adManager;
  StreamSubscription<RevenueCatState>? _subscription;

  bool get isAttached => _subscription != null;

  /// Attaches [revenueCatService] to [adManager] idempotently.
  ///
  /// Immediately pushes the current [PremiumEntitlementState] (typically
  /// `unknown` at cold start) so [AdManager] blocks ad requests until
  /// RevenueCat resolves. Re-attaching the same instances is a no-op.
  void attach({
    required RevenueCatService revenueCatService,
    required AdManager adManager,
  }) {
    if (identical(_revenueCatService, revenueCatService) &&
        identical(_adManager, adManager) &&
        _subscription != null) {
      return;
    }

    detach();

    _revenueCatService = revenueCatService;
    _adManager = adManager;
    adManager.updatePremiumEntitlementState(
      revenueCatService.state.premiumEntitlementState,
    );

    _subscription = revenueCatService.stateStream.listen((nextState) {
      _adManager?.updatePremiumEntitlementState(
        nextState.premiumEntitlementState,
      );
    });
  }

  /// Cancels the active subscription and releases references.
  void detach() {
    _subscription?.cancel();
    _subscription = null;
    _revenueCatService = null;
    _adManager = null;
  }
}

/// Riverpod selector returning `true` when passive/rewarded ads should be
/// suppressed for an active `premium` user.
final shouldSuppressPassiveAdsProvider = Provider<bool>((ref) {
  final isPremium = ref.watch(isPremiumProvider);
  return AdEntitlementPolicy.shouldSuppressBannerAds(
    isPremiumActive: isPremium,
  );
});

/// Riverpod selector returning `true` only when entitlement resolution is
/// confirmed as [PremiumEntitlementState.free].
final isAdEligibleByEntitlementProvider = Provider<bool>((ref) {
  final entitlementState = ref.watch(premiumEntitlementStateProvider);
  return entitlementState == PremiumEntitlementState.free;
});
