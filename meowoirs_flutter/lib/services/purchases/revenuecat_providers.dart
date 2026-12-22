import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'revenuecat_service.dart';
import 'storekit_preview_catalog.dart';

/// Singleton [RevenueCatService] provider. Override in tests with an isolated
/// [RevenueCatService] backed by an in-memory [RevenueCatClient].
final revenueCatServiceProvider = Provider<RevenueCatService>((ref) {
  return RevenueCatService.instance;
});

/// StateNotifier coordinating reactive [RevenueCatState] updates and exposing
/// explicit subscription lifecycle actions to UI and domain layers.
class RevenueCatController extends StateNotifier<RevenueCatState> {
  RevenueCatController(this._service) : super(_service.state) {
    _subscription = _service.stateStream.listen((nextState) {
      if (mounted && nextState != state) {
        state = nextState;
      }
    });
  }

  final RevenueCatService _service;
  StreamSubscription<RevenueCatState>? _subscription;

  Future<RevenueCatInitializationStatus> initialize({String? apiKey}) =>
      _service.initialize(apiKey: apiKey);

  Future<void> refresh({bool forceRefresh = false}) =>
      _service.refreshAll(forceRefresh: forceRefresh);

  Future<CustomerInfo?> refreshCustomerInfo({bool forceRefresh = false}) =>
      _service.refreshCustomerInfo(forceRefresh: forceRefresh);

  Future<Offering?> refreshOfferings() =>
      _service.getCurrentOffering(refresh: true);

  Future<RevenueCatPurchaseOutcome> purchasePackage(Package package) =>
      _service.purchasePackage(package);

  Future<RevenueCatPurchaseOutcome> purchaseMonthly() =>
      _service.purchaseMonthly();

  Future<RevenueCatPurchaseOutcome> purchaseThreeMonth() =>
      _service.purchaseThreeMonth();

  Future<RevenueCatPurchaseOutcome> purchaseSixMonth() =>
      _service.purchaseSixMonth();

  Future<RevenueCatRestoreOutcome> restorePurchases() =>
      _service.restorePurchases();

  @override
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    super.dispose();
  }
}

/// Primary Riverpod state provider for RevenueCat subscription state.
final revenueCatControllerProvider =
    StateNotifierProvider<RevenueCatController, RevenueCatState>((ref) {
      final service = ref.watch(revenueCatServiceProvider);
      return RevenueCatController(service);
    });

/// Selected initialization status (rebuilds only when initialization status changes).
final revenueCatInitializationStatusProvider =
    Provider<RevenueCatInitializationStatus>((ref) {
      return ref.watch(
        revenueCatControllerProvider.select((s) => s.initializationStatus),
      );
    });

/// Whether the RevenueCat SDK is configured and ready.
final revenueCatIsInitializedProvider = Provider<bool>((ref) {
  return ref.watch(revenueCatControllerProvider.select((s) => s.isInitialized));
});

/// Latest [CustomerInfo] snapshot (rebuilds only when CustomerInfo changes).
final revenueCatCustomerInfoProvider = Provider<CustomerInfo?>((ref) {
  return ref.watch(revenueCatControllerProvider.select((s) => s.customerInfo));
});

/// Authoritative `premium` entitlement status for MEOWOIRS.
final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(
    revenueCatControllerProvider.select((s) => s.isPremiumActive),
  );
});

/// Five-state entitlement resolution status (`unknown`, `loading`, `premium`,
/// `free`, `error`) used for cold-start-safe ad eligibility synchronization.
final premiumEntitlementStateProvider = Provider<PremiumEntitlementState>((
  ref,
) {
  return ref.watch(
    revenueCatControllerProvider.select((s) => s.premiumEntitlementState),
  );
});

/// Current RevenueCat [Offering] (typically `'default'`).
final revenueCatCurrentOfferingProvider = Provider<Offering?>((ref) {
  return ref.watch(
    revenueCatControllerProvider.select((s) => s.currentOffering),
  );
});

/// Canonical packages available for purchase (`$rc_monthly`, `$rc_three_month`, `$rc_six_month`).
final revenueCatAvailablePackagesProvider = Provider<List<Package>>((ref) {
  return ref.watch(
    revenueCatControllerProvider.select((s) => s.availablePackages),
  );
});

/// Whether the StoreKit preview catalog fallback may activate. Resolves the
/// compile-time `MEOWOIRS_INTERNAL_TEST` flag restricted to iOS; overridable
/// in tests to exercise the fallback wiring end to end.
final storekitPreviewModeProvider = Provider<bool>((ref) {
  return StoreKitPreviewCatalog.isPreviewMode;
});

/// Package list the Premium paywall displays.
///
/// Production and Android builds always show the real RevenueCat packages.
/// In `MEOWOIRS_INTERNAL_TEST=true` iOS Simulator Preview builds, when real
/// RevenueCat offerings resolve empty (no App Store products on a plain
/// simulator), this falls back to the local [StoreKitPreviewCatalog] so the
/// three subscription tiers remain visible. Preview packages are synthetic
/// and can never be purchased — the paywall blocks them before touching
/// RevenueCat.
final revenueCatDisplayPackagesProvider = Provider<List<Package>>((ref) {
  final real = ref.watch(revenueCatAvailablePackagesProvider);
  if (!ref.watch(storekitPreviewModeProvider) || real.isNotEmpty) {
    return real;
  }
  return StoreKitPreviewCatalog.previewPackages;
});

/// Whether a purchase or restore operation is currently in progress.
final revenueCatIsBusyProvider = Provider<bool>((ref) {
  return ref.watch(revenueCatControllerProvider.select((s) => s.isBusy));
});

/// Latest structured billing error, if any.
final revenueCatLastErrorProvider = Provider<RevenueCatFailure?>((ref) {
  return ref.watch(revenueCatControllerProvider.select((s) => s.lastError));
});
