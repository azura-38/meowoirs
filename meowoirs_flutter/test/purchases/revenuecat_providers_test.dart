import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/services/purchases/ad_entitlement_bridge.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class _FakeProviderRevenueCatClient implements RevenueCatClient {
  bool configured = false;
  int purchaseCalls = 0;
  Completer<PurchaseResult>? pendingPurchaseCompleter;
  CustomerInfo customerInfo = _buildCustomerInfo(premiumActive: false);
  Offerings offerings = _buildOfferings();
  final Set<CustomerInfoUpdateListener> listeners =
      <CustomerInfoUpdateListener>{};

  void emitUpdate(CustomerInfo info) {
    customerInfo = info;
    for (final listener in List<CustomerInfoUpdateListener>.from(listeners)) {
      listener(info);
    }
  }

  @override
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) {
    listeners.add(listener);
  }

  @override
  void removeCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) {
    listeners.remove(listener);
  }

  @override
  Future<void> configure(PurchasesConfiguration configuration) async {
    configured = true;
  }

  @override
  Future<CustomerInfo> getCustomerInfo() async => customerInfo;

  @override
  Future<void> invalidateCustomerInfoCache() async {}

  @override
  Future<Offerings> getOfferings() async => offerings;

  @override
  Future<bool> isConfigured() async => configured;

  @override
  Future<PurchaseResult> purchasePackage(Package package) async {
    purchaseCalls++;
    if (pendingPurchaseCompleter != null) {
      return pendingPurchaseCompleter!.future;
    }
    customerInfo = _buildCustomerInfo(premiumActive: true);
    return PurchaseResult(
      customerInfo,
      StoreTransaction(
        'txn_1',
        package.storeProduct.identifier,
        '2026-12-09T12:00:00Z',
      ),
    );
  }

  @override
  Future<CustomerInfo> restorePurchases() async => customerInfo;

  @override
  Future<void> setLogLevel(LogLevel level) async {}
}

CustomerInfo _buildCustomerInfo({required bool premiumActive}) {
  final map = <String, EntitlementInfo>{};
  if (premiumActive) {
    map['premium'] = const EntitlementInfo(
      'premium',
      true,
      true,
      '2026-12-09T12:00:00Z',
      '2026-12-09T12:00:00Z',
      'monthly',
      true,
    );
  }
  return CustomerInfo(
    EntitlementInfos(map, map),
    const <String, String?>{},
    premiumActive ? const <String>['monthly'] : const <String>[],
    premiumActive ? const <String>['monthly'] : const <String>[],
    const <StoreTransaction>[],
    '2026-12-09T00:00:00Z',
    'rc_provider_user',
    const <String, String?>{},
    '2026-12-09T12:00:00Z',
  );
}

Offerings _buildOfferings() {
  final monthly = Package(
    RevenueCatConfig.monthlyPackageId,
    PackageType.monthly,
    const StoreProduct(
      RevenueCatConfig.monthlyProductId,
      'Monthly',
      'Meowoirs Monthly',
      4.99,
      r'$4.99',
      'USD',
      productCategory: ProductCategory.subscription,
    ),
    const PresentedOfferingContext('default', null, null),
  );
  final threeMonth = Package(
    RevenueCatConfig.threeMonthPackageId,
    PackageType.threeMonth,
    const StoreProduct(
      RevenueCatConfig.threeMonthProductId,
      'Three Month',
      'Meowoirs 3 Months',
      13.50,
      r'$13.50',
      'USD',
      productCategory: ProductCategory.subscription,
    ),
    const PresentedOfferingContext('default', null, null),
  );
  final sixMonth = Package(
    RevenueCatConfig.sixMonthPackageId,
    PackageType.sixMonth,
    const StoreProduct(
      RevenueCatConfig.sixMonthProductId,
      'Six Month',
      'Meowoirs 6 Months',
      26.00,
      r'$26.00',
      'USD',
      productCategory: ProductCategory.subscription,
    ),
    const PresentedOfferingContext('default', null, null),
  );

  final offering = Offering(
    RevenueCatConfig.defaultOfferingId,
    'Default offering',
    const <String, Object>{},
    <Package>[monthly, threeMonth, sixMonth],
    monthly: monthly,
    threeMonth: threeMonth,
    sixMonth: sixMonth,
  );
  return Offerings(<String, Offering>{'default': offering}, current: offering);
}

void main() {
  test(
    'Riverpod providers expose initialized state, offerings, and reactive premium updates',
    () async {
      final client = _FakeProviderRevenueCatClient();
      final service = RevenueCatService(
        client: client,
        platformResolver: () => RevenueCatPlatform.android,
        androidApiKeyOverride: 'goog_test_provider_key_999',
      );
      addTearDown(service.dispose);

      final container = ProviderContainer(
        overrides: <Override>[
          revenueCatServiceProvider.overrideWithValue(service),
        ],
      );
      addTearDown(container.dispose);

      var premiumBuildCount = 0;
      container.listen<bool>(
        isPremiumProvider,
        (_, __) => premiumBuildCount++,
        fireImmediately: false,
      );

      expect(container.read(revenueCatIsInitializedProvider), isFalse);
      expect(container.read(isPremiumProvider), isFalse);
      expect(
        container.read(premiumEntitlementStateProvider),
        PremiumEntitlementState.unknown,
      );
      expect(container.read(isAdEligibleByEntitlementProvider), isFalse);
      expect(container.read(shouldSuppressPassiveAdsProvider), isFalse);

      final controller = container.read(revenueCatControllerProvider.notifier);
      await controller.initialize();
      await pumpEventQueue();

      expect(container.read(revenueCatIsInitializedProvider), isTrue);
      expect(
        container.read(premiumEntitlementStateProvider),
        PremiumEntitlementState.free,
      );
      expect(container.read(isAdEligibleByEntitlementProvider), isTrue);
      expect(
        container.read(revenueCatCurrentOfferingProvider)?.identifier,
        'default',
      );
      expect(container.read(revenueCatAvailablePackagesProvider).length, 3);
      // Premium stayed false throughout init, so selector listener should not fire.
      expect(premiumBuildCount, 0);

      await controller.purchaseMonthly();
      await pumpEventQueue();

      expect(container.read(isPremiumProvider), isTrue);
      expect(
        container.read(premiumEntitlementStateProvider),
        PremiumEntitlementState.premium,
      );
      expect(container.read(isAdEligibleByEntitlementProvider), isFalse);
      expect(container.read(shouldSuppressPassiveAdsProvider), isTrue);
      expect(premiumBuildCount, 1);

      client.emitUpdate(_buildCustomerInfo(premiumActive: false));
      await pumpEventQueue();

      expect(container.read(isPremiumProvider), isFalse);
      expect(
        container.read(premiumEntitlementStateProvider),
        PremiumEntitlementState.free,
      );
      expect(container.read(shouldSuppressPassiveAdsProvider), isFalse);
      expect(premiumBuildCount, 2);
    },
  );

  test(
    'AdEntitlementPolicy enforces unified consent+free eligibility and suppresses all ad formats for premium',
    () {
      expect(
        AdEntitlementPolicy.isEligibleForAds(
          consentAllowsAds: true,
          premiumState: PremiumEntitlementState.unknown,
        ),
        isFalse,
      );
      expect(
        AdEntitlementPolicy.isEligibleForAds(
          consentAllowsAds: true,
          premiumState: PremiumEntitlementState.loading,
        ),
        isFalse,
      );
      expect(
        AdEntitlementPolicy.isEligibleForAds(
          consentAllowsAds: true,
          premiumState: PremiumEntitlementState.error,
        ),
        isFalse,
      );
      expect(
        AdEntitlementPolicy.isEligibleForAds(
          consentAllowsAds: true,
          premiumState: PremiumEntitlementState.premium,
        ),
        isFalse,
      );
      expect(
        AdEntitlementPolicy.isEligibleForAds(
          consentAllowsAds: false,
          premiumState: PremiumEntitlementState.free,
        ),
        isFalse,
      );
      expect(
        AdEntitlementPolicy.isEligibleForAds(
          consentAllowsAds: true,
          premiumState: PremiumEntitlementState.free,
        ),
        isTrue,
      );
      expect(
        AdEntitlementPolicy.shouldSuppressBannerAds(isPremiumActive: false),
        isFalse,
      );
      expect(
        AdEntitlementPolicy.shouldSuppressBannerAds(isPremiumActive: true),
        isTrue,
      );
      expect(
        AdEntitlementPolicy.shouldSuppressInterstitialAds(
          isPremiumActive: true,
        ),
        isTrue,
      );
      expect(
        AdEntitlementPolicy.shouldSuppressRewardedAds(isPremiumActive: true),
        isTrue,
      );
      expect(
        AdEntitlementPolicy.shouldSuppressRewardedAds(isPremiumActive: false),
        isFalse,
      );
    },
  );

  test(
    'revenueCatIsBusyProvider tracks in-flight purchase and prevents duplicate taps',
    () async {
      final client = _FakeProviderRevenueCatClient();
      final service = RevenueCatService(
        client: client,
        platformResolver: () => RevenueCatPlatform.android,
        androidApiKeyOverride: 'goog_test_provider_key_busy',
      );
      addTearDown(service.dispose);

      final container = ProviderContainer(
        overrides: <Override>[
          revenueCatServiceProvider.overrideWithValue(service),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(revenueCatControllerProvider.notifier);
      await controller.initialize();
      await pumpEventQueue();

      final completer = Completer<PurchaseResult>();
      client.pendingPurchaseCompleter = completer;

      expect(container.read(revenueCatIsBusyProvider), isFalse);

      final first = controller.purchaseMonthly();
      await pumpEventQueue();
      expect(container.read(revenueCatIsBusyProvider), isTrue);

      final second = await controller.purchaseMonthly();
      expect(second.status, RevenueCatPurchaseStatus.alreadyInProgress);
      expect(client.purchaseCalls, 1);

      final info = _buildCustomerInfo(premiumActive: true);
      client.customerInfo = info;
      completer.complete(
        PurchaseResult(
          info,
          const StoreTransaction('txn_busy', 'monthly', '2026-12-09T12:10:00Z'),
        ),
      );

      final outcome = await first;
      await pumpEventQueue();
      expect(outcome.isSuccess, isTrue);
      expect(container.read(revenueCatIsBusyProvider), isFalse);
      expect(container.read(isPremiumProvider), isTrue);
    },
  );
}
