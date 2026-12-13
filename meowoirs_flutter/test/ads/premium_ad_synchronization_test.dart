import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:meowoirs/services/ads/launch_counter_manager.dart';
import 'package:meowoirs/services/ads/meowoirs_banner_ad.dart';
import 'package:meowoirs/services/purchases/ad_entitlement_bridge.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeInitStatus extends Fake implements InitializationStatus {}

class _FakeSyncBannerAd extends Fake implements BannerAd {
  _FakeSyncBannerAd({
    required this.id,
    required this.size,
    required this.listener,
    required this.mountedIds,
  });

  final int id;
  @override
  final AdSize size;
  @override
  final BannerAdListener listener;
  final Set<int> mountedIds;
  bool disposed = false;

  @override
  Future<void> load() async {}

  void completeLoad() {
    listener.onAdLoaded?.call(this);
  }

  @override
  Future<void> dispose() async {
    if (mountedIds.contains(id)) {
      throw FlutterError('BannerAd $id disposed while AdWidget still mounted');
    }
    disposed = true;
  }
}

class _FakeSyncInterstitialAd extends Fake implements InterstitialAd {
  int showCalls = 0;
  int disposeCalls = 0;

  @override
  Future<void> show() async {
    showCalls++;
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
  }
}

class _SyncFakeRevenueCatClient implements RevenueCatClient {
  int configureCalls = 0;
  int getCustomerInfoCalls = 0;
  int invalidateCacheCalls = 0;
  Object? configureError;
  Object? getCustomerInfoError;
  Completer<CustomerInfo>? pendingCustomerInfoCompleter;

  CustomerInfo customerInfo = _buildCustomerInfo(premiumActive: false);
  Offerings offerings = _buildOfferings();
  final Set<CustomerInfoUpdateListener> listeners =
      <CustomerInfoUpdateListener>{};

  void emitCustomerInfo(CustomerInfo info) {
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
    configureCalls++;
    if (configureError != null) {
      throw configureError!;
    }
  }

  @override
  Future<CustomerInfo> getCustomerInfo() async {
    getCustomerInfoCalls++;
    if (pendingCustomerInfoCompleter != null) {
      return pendingCustomerInfoCompleter!.future;
    }
    if (getCustomerInfoError != null) {
      throw getCustomerInfoError!;
    }
    return customerInfo;
  }

  @override
  Future<void> invalidateCustomerInfoCache() async {
    invalidateCacheCalls++;
  }

  @override
  Future<Offerings> getOfferings() async => offerings;

  @override
  Future<bool> isConfigured() async =>
      configureCalls > 0 && configureError == null;

  @override
  Future<PurchaseResult> purchasePackage(Package package) async {
    customerInfo = _buildCustomerInfo(premiumActive: true);
    return PurchaseResult(
      customerInfo,
      StoreTransaction(
        'txn_${package.identifier}',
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

CustomerInfo _buildCustomerInfo({
  required bool premiumActive,
  bool willRenew = true,
  PeriodType periodType = PeriodType.normal,
  String? unsubscribeDetectedAt,
  String? billingIssueDetectedAt,
  String requestDate = '2026-12-09T12:00:00Z',
}) {
  final map = <String, EntitlementInfo>{};
  if (premiumActive) {
    map['premium'] = EntitlementInfo(
      'premium',
      true,
      willRenew,
      '2026-12-09T12:00:00Z',
      '2026-12-09T12:00:00Z',
      'monthly',
      true,
      periodType: periodType,
      unsubscribeDetectedAt: unsubscribeDetectedAt,
      billingIssueDetectedAt: billingIssueDetectedAt,
    );
  }
  return CustomerInfo(
    EntitlementInfos(map, map),
    const <String, String?>{},
    premiumActive ? const <String>['monthly'] : const <String>[],
    premiumActive ? const <String>['monthly'] : const <String>[],
    const <StoreTransaction>[],
    '2026-12-09T00:00:00Z',
    'rc_sync_user',
    const <String, String?>{},
    requestDate,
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
  final offering = Offering(
    RevenueCatConfig.defaultOfferingId,
    'Default',
    const <String, Object>{},
    <Package>[monthly],
    monthly: monthly,
  );
  return Offerings(<String, Offering>{'default': offering}, current: offering);
}

Future<LaunchCounterManager> _buildEligibleLaunchCounter() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final prefs = await SharedPreferences.getInstance();
  final manager = LaunchCounterManager(prefs);
  for (var i = 1; i <= 7; i++) {
    manager.recordGenuineLaunch('session_$i');
  }
  return manager;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _SyncFakeRevenueCatClient rcClient;
  late RevenueCatService rcService;
  late AdEntitlementBridge bridge;
  late int bannerLoadAttempts;
  late int interstitialLoadAttempts;
  late int interstitialShowCalls;
  late int mobileAdsInitCalls;

  setUp(() async {
    AdManager.instance.resetForTesting();
    bannerLoadAttempts = 0;
    interstitialLoadAttempts = 0;
    interstitialShowCalls = 0;
    mobileAdsInitCalls = 0;

    rcClient = _SyncFakeRevenueCatClient();
    rcService = RevenueCatService(
      client: rcClient,
      platformResolver: () => RevenueCatPlatform.android,
      androidApiKeyOverride: 'goog_test_ad_sync_key',
    );
    bridge = AdEntitlementBridge();

    final launchCounter = await _buildEligibleLaunchCounter();
    AdManager.instance.setLaunchCounterManager(launchCounter);
    AdManager.instance.configureForTesting(
      isSupportedPlatform: true,
      isAdConfigReady: true,
      canRequestAdsFetcher: () async => true,
      consentStatusFetcher: () async => ConsentStatus.obtained,
      privacyOptionsStatusFetcher: () async =>
          PrivacyOptionsRequirementStatus.notRequired,
      requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) {
        onSuccess();
      },
      mobileAdsInitializer: () async {
        mobileAdsInitCalls++;
        return _FakeInitStatus();
      },
      bannerLoadExecutor: () {
        bannerLoadAttempts++;
      },
      interstitialLoadExecutor: () {
        interstitialLoadAttempts++;
      },
      interstitialShowExecutor: () {
        interstitialShowCalls++;
      },
      interstitialShowDelay: const Duration(milliseconds: 20),
      appLifecycleState: AppLifecycleState.resumed,
    );
  });

  tearDown(() {
    bridge.detach();
    rcService.dispose();
    AdManager.instance.resetForTesting();
  });

  group('Phase 2.1 Premium State & AdManager Synchronization', () {
    test(
      '1. Cold-start unknown/loading blocks ad requests until free is confirmed',
      () async {
        final customerInfoCompleter = Completer<CustomerInfo>();
        rcClient.pendingCustomerInfoCompleter = customerInfoCompleter;

        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );

        // Before RevenueCat starts: unknown blocks ads
        expect(
          AdManager.instance.premiumEntitlementState,
          PremiumEntitlementState.unknown,
        );
        expect(AdManager.instance.canLoadBannerAds, isFalse);
        expect(AdManager.instance.canRequestRewardedAds, isFalse);

        // AdManager initializes first while RevenueCat is still resolving
        await AdManager.instance.requestConsentAndInitialize();
        AdManager.instance.preloadBanner();
        AdManager.instance.preloadInterstitial();

        expect(bannerLoadAttempts, 0);
        expect(interstitialLoadAttempts, 0);

        // RevenueCat enters initializing/hydrating state -> still loading -> 0 ads
        final initFuture = rcService.initialize();
        await pumpEventQueue();
        expect(
          AdManager.instance.premiumEntitlementState,
          PremiumEntitlementState.loading,
        );
        expect(bannerLoadAttempts, 0);
        expect(interstitialLoadAttempts, 0);

        // Resolve as free user -> deferred banner + interstitial load cleanly
        customerInfoCompleter.complete(
          _buildCustomerInfo(premiumActive: false),
        );
        await initFuture;
        await pumpEventQueue();

        expect(
          AdManager.instance.premiumEntitlementState,
          PremiumEntitlementState.free,
        );
        expect(AdManager.instance.canLoadBannerAds, isTrue);
        expect(AdManager.instance.canRequestRewardedAds, isTrue);
        expect(bannerLoadAttempts, 1);
        expect(interstitialLoadAttempts, 1);
      },
    );

    test(
      '2. Cold start resolving to Premium never flashes or requests any ads (Case: Premium resolves after AdManager init)',
      () async {
        final customerInfoCompleter = Completer<CustomerInfo>();
        rcClient.pendingCustomerInfoCompleter = customerInfoCompleter;

        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await AdManager.instance.requestConsentAndInitialize();
        AdManager.instance.preloadBanner();
        AdManager.instance.preloadInterstitial();
        AdManager.instance.checkAndShowLaunchInterstitial(currentRoute: '/');

        final initFuture = rcService.initialize();
        customerInfoCompleter.complete(_buildCustomerInfo(premiumActive: true));
        await initFuture;
        await pumpEventQueue();

        expect(
          AdManager.instance.premiumEntitlementState,
          PremiumEntitlementState.premium,
        );
        expect(AdManager.instance.isPremiumAdFree, isTrue);
        expect(AdManager.instance.canLoadBannerAds, isFalse);
        expect(AdManager.instance.canRequestRewardedAds, isFalse);
        expect(bannerLoadAttempts, 0);
        expect(interstitialLoadAttempts, 0);
        expect(interstitialShowCalls, 0);
      },
    );

    test(
      '3. Premium resolving before AdManager init skips MobileAds initialization and all ad formats',
      () async {
        rcClient.customerInfo = _buildCustomerInfo(premiumActive: true);
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );

        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();
        AdManager.instance.preloadBanner();
        AdManager.instance.preloadInterstitial();
        AdManager.instance.checkAndShowLaunchInterstitial(currentRoute: '/');
        await Future<void>.delayed(const Duration(milliseconds: 40));

        expect(mobileAdsInitCalls, 0);
        expect(bannerLoadAttempts, 0);
        expect(interstitialLoadAttempts, 0);
        expect(interstitialShowCalls, 0);
        expect(AdManager.instance.canRequestRewardedAds, isFalse);
      },
    );

    test(
      '4. Purchase, pending interstitial cancellation, and loaded-banner teardown (Cases A & B)',
      () async {
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();

        AdManager.instance.preloadBanner();
        AdManager.instance.completeBannerLoadForTesting(success: true);
        expect(AdManager.instance.bannerState, BannerState.loaded);

        final fakeInterstitial = _FakeSyncInterstitialAd();
        AdManager.instance.attachLoadedInterstitialForTesting(fakeInterstitial);
        AdManager.instance.checkAndShowLaunchInterstitial(currentRoute: '/');
        expect(AdManager.instance.isInterstitialShowPending, isTrue);

        // User completes Premium purchase while banner is loaded & interstitial timer is pending
        final outcome = await rcService.purchaseMonthly();
        await pumpEventQueue();
        await Future<void>.delayed(const Duration(milliseconds: 40));

        expect(outcome.isSuccess, isTrue);
        expect(AdManager.instance.isPremiumAdFree, isTrue);
        expect(AdManager.instance.bannerState, BannerState.idle);
        expect(AdManager.instance.isInterstitialLoaded, isFalse);
        expect(AdManager.instance.isInterstitialShowPending, isFalse);
        expect(fakeInterstitial.disposeCalls, 1);
        expect(fakeInterstitial.showCalls, 0);

        // Restore purchase also keeps ads suppressed
        rcClient.customerInfo = _buildCustomerInfo(premiumActive: false);
        rcClient.emitCustomerInfo(_buildCustomerInfo(premiumActive: false));
        await pumpEventQueue();
        expect(AdManager.instance.isEntitlementPermittingAds, isTrue);

        rcClient.customerInfo = _buildCustomerInfo(premiumActive: true);
        final restoreOutcome = await rcService.restorePurchases();
        await pumpEventQueue();
        expect(restoreOutcome.status, RevenueCatRestoreStatus.restoredPremium);
        expect(AdManager.instance.isPremiumAdFree, isTrue);
        expect(AdManager.instance.canLoadBannerAds, isFalse);
      },
    );

    test(
      '5. Entitlement expiration restores free-user UMP-gated ads cleanly (Case C & UMP independence)',
      () async {
        rcClient.customerInfo = _buildCustomerInfo(premiumActive: true);
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();

        expect(AdManager.instance.isPremiumAdFree, isTrue);
        expect(mobileAdsInitCalls, 0);

        // Entitlement expires -> free user becomes eligible again (UMP still required)
        rcClient.emitCustomerInfo(_buildCustomerInfo(premiumActive: false));
        await pumpEventQueue();

        expect(
          AdManager.instance.premiumEntitlementState,
          PremiumEntitlementState.free,
        );
        expect(mobileAdsInitCalls, 1);
        expect(AdManager.instance.canLoadBannerAds, isTrue);

        // Even for a free user, UMP revocation (canRequestAds == false) blocks ads
        AdManager.instance.configureForTesting(
          isSupportedPlatform: true,
          isAdConfigReady: true,
          canRequestAdsFetcher: () async => false,
          consentStatusFetcher: () async => ConsentStatus.required,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
        );
        await AdManager.instance.refreshConsentDiagnostics();
        expect(AdManager.instance.canLoadBannerAds, isFalse);
        expect(AdManager.instance.canRequestRewardedAds, isFalse);
      },
    );

    test(
      '6. Network failure (error state) blocks ads without ad burst and recovers on app resume (Cases D & E)',
      () async {
        var now = DateTime.utc(2026, 12, 9, 12, 0, 0);
        final recoveringService = RevenueCatService(
          client: rcClient,
          platformResolver: () => RevenueCatPlatform.android,
          androidApiKeyOverride: 'goog_test_resume_recovery_key',
          clock: () => now,
          resumeRefreshThrottle: const Duration(seconds: 15),
        );
        addTearDown(recoveringService.dispose);

        rcClient.configureError = PlatformException(
          code: '${PurchasesErrorCode.networkError.index}',
          message: 'Offline at startup',
        );

        bridge.attach(
          revenueCatService: recoveringService,
          adManager: AdManager.instance,
        );
        await AdManager.instance.requestConsentAndInitialize();

        final status = await recoveringService.initialize();
        await pumpEventQueue();

        expect(status, RevenueCatInitializationStatus.failed);
        expect(
          AdManager.instance.premiumEntitlementState,
          PremiumEntitlementState.error,
        );
        expect(AdManager.instance.canLoadBannerAds, isFalse);
        expect(bannerLoadAttempts, 0);
        expect(interstitialLoadAttempts, 0);

        // Network recovers and app returns to foreground -> resumes & confirms Premium
        rcClient.configureError = null;
        rcClient.customerInfo = _buildCustomerInfo(premiumActive: true);
        now = now.add(const Duration(seconds: 20));
        await recoveringService.handleAppLifecycleStateChange(
          AppLifecycleState.resumed,
        );
        await pumpEventQueue();

        expect(recoveringService.isInitialized, isTrue);
        expect(
          AdManager.instance.premiumEntitlementState,
          PremiumEntitlementState.premium,
        );
        expect(bannerLoadAttempts, 0);
        expect(interstitialLoadAttempts, 0);
      },
    );

    test(
      '7. Attaching bridge repeatedly and resuming lifecycle creates no duplicate listeners',
      () async {
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await rcService.initialize();
        await pumpEventQueue();

        expect(rcClient.listeners.length, 1);

        var stateUpdates = 0;
        void listener() => stateUpdates++;
        AdManager.instance.premiumEntitlementStateNotifier.addListener(
          listener,
        );
        addTearDown(
          () => AdManager.instance.premiumEntitlementStateNotifier
              .removeListener(listener),
        );

        rcClient.emitCustomerInfo(_buildCustomerInfo(premiumActive: true));
        await pumpEventQueue();
        expect(stateUpdates, 1);
      },
    );

    test(
      '8. In-flight banner/interstitial load completing after Premium activates is discarded',
      () async {
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();

        AdManager.instance.preloadBanner();
        AdManager.instance.preloadInterstitial();
        expect(bannerLoadAttempts, 1);
        expect(interstitialLoadAttempts, 1);

        // Premium activates while both ads are still loading
        rcClient.emitCustomerInfo(_buildCustomerInfo(premiumActive: true));
        await pumpEventQueue();

        AdManager.instance.completeBannerLoadForTesting(success: true);
        AdManager.instance.completeInterstitialLoadForTesting(success: true);

        expect(AdManager.instance.bannerState, BannerState.idle);
        expect(AdManager.instance.isInterstitialLoaded, isFalse);
      },
    );

    testWidgets(
      '9. MeowoirsBannerAd unmounts AdWidget cleanly before disposing BannerAd when Premium activates',
      (tester) async {
        final createdAds = <_FakeSyncBannerAd>[];
        final mountedAdIds = <int>{};
        var nextId = 1;

        AdManager.instance.configureForTesting(
          isSupportedPlatform: true,
          isAdConfigReady: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.notRequired,
          requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) {
            onSuccess();
          },
          loadAndShowConsentFormRunner: (onConsentFormDismissed) async {
            onConsentFormDismissed(null);
          },
          mobileAdsInitializer: () async => _FakeInitStatus(),
          bannerAdFactory:
              ({
                required adUnitId,
                required size,
                required request,
                required listener,
              }) {
                final ad = _FakeSyncBannerAd(
                  id: nextId++,
                  size: size,
                  listener: listener,
                  mountedIds: mountedAdIds,
                );
                createdAds.add(ad);
                return ad;
              },
          adWidgetBuilder: (ad) {
            final fake = ad as _FakeSyncBannerAd;
            mountedAdIds.add(fake.id);
            return _TrackedAdSlot(
              adId: fake.id,
              onUnmount: () => mountedAdIds.remove(fake.id),
            );
          },
        );

        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();

        await tester.pumpWidget(
          MaterialApp(
            theme: MeowoirsTheme.lightTheme,
            home: const Scaffold(body: Center(child: MeowoirsBannerAd())),
          ),
        );
        await tester.pump();

        expect(createdAds.length, 1);
        createdAds.first.completeLoad();
        await tester.pump();
        expect(mountedAdIds.contains(createdAds.first.id), isTrue);

        // Premium becomes active while banner widget is mounted on screen
        rcClient.emitCustomerInfo(_buildCustomerInfo(premiumActive: true));
        await tester.pump();
        await tester.pump();

        expect(mountedAdIds, isEmpty);
        expect(createdAds.first.disposed, isTrue);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      '10. Canceled-but-not-expired subscription keeps ads suppressed until entitlement expires',
      () async {
        rcClient.customerInfo = _buildCustomerInfo(premiumActive: true);
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();

        expect(AdManager.instance.isPremiumAdFree, isTrue);
        expect(AdManager.instance.canLoadBannerAds, isFalse);

        // User cancels in Google Play, but billing period has not ended yet.
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            willRenew: false,
            unsubscribeDetectedAt: '2026-12-10T10:00:00Z',
          ),
        );
        await pumpEventQueue();

        expect(
          AdManager.instance.premiumEntitlementState,
          PremiumEntitlementState.premium,
        );
        expect(AdManager.instance.isPremiumAdFree, isTrue);
        expect(AdManager.instance.canLoadBannerAds, isFalse);
        expect(AdManager.instance.canRequestRewardedAds, isFalse);

        // Billing period ends -> entitlement expires -> ads re-enable.
        rcClient.emitCustomerInfo(_buildCustomerInfo(premiumActive: false));
        await pumpEventQueue();

        expect(
          AdManager.instance.premiumEntitlementState,
          PremiumEntitlementState.free,
        );
        expect(AdManager.instance.isPremiumAdFree, isFalse);
        expect(AdManager.instance.canLoadBannerAds, isTrue);
      },
    );

    test(
      '11. Premium resolving mid-AdManager.initialize() during UMP check aborts MobileAds initialization',
      () async {
        final canRequestCompleter = Completer<bool>();
        AdManager.instance.configureForTesting(
          isSupportedPlatform: true,
          isAdConfigReady: true,
          canRequestAdsFetcher: () => canRequestCompleter.future,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.notRequired,
          mobileAdsInitializer: () async {
            mobileAdsInitCalls++;
            return _FakeInitStatus();
          },
          bannerLoadExecutor: () => bannerLoadAttempts++,
          interstitialLoadExecutor: () => interstitialLoadAttempts++,
        );

        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await rcService.initialize();

        // Start AdManager.initialize() while user is still free, paused on UMP check.
        final initFuture = AdManager.instance.initialize();
        await pumpEventQueue();

        // Premium resolves mid-check before canRequestAds completes.
        rcClient.emitCustomerInfo(_buildCustomerInfo(premiumActive: true));
        await pumpEventQueue();

        canRequestCompleter.complete(true);
        await initFuture;

        expect(AdManager.instance.isPremiumAdFree, isTrue);
        expect(mobileAdsInitCalls, 0);
        expect(bannerLoadAttempts, 0);
        expect(interstitialLoadAttempts, 0);
      },
    );

    test(
      '12. Full subscription lifecycle ad behavior: Free -> Trial -> Paid -> Canceled -> Billing Issue -> Expired -> Restored',
      () async {
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();

        expect(AdManager.instance.canLoadBannerAds, isTrue);
        expect(AdManager.instance.canRequestRewardedAds, isTrue);

        // Trial
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            periodType: PeriodType.trial,
            requestDate: '2026-12-10T12:00:00Z',
          ),
        );
        await pumpEventQueue();
        expect(AdManager.instance.isPremiumAdFree, isTrue);
        expect(AdManager.instance.canLoadBannerAds, isFalse);
        expect(AdManager.instance.canRequestRewardedAds, isFalse);

        // Paid conversion
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            periodType: PeriodType.normal,
            requestDate: '2026-12-13T12:00:00Z',
          ),
        );
        await pumpEventQueue();
        expect(AdManager.instance.canLoadBannerAds, isFalse);

        // Canceled (still active)
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            willRenew: false,
            unsubscribeDetectedAt: '2026-12-15T12:00:00Z',
            requestDate: '2026-12-15T12:00:00Z',
          ),
        );
        await pumpEventQueue();
        expect(AdManager.instance.canLoadBannerAds, isFalse);

        // Billing issue / grace period (still active)
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            billingIssueDetectedAt: '2027-01-09T12:00:00Z',
            requestDate: '2027-01-09T12:00:00Z',
          ),
        );
        await pumpEventQueue();
        expect(AdManager.instance.canLoadBannerAds, isFalse);

        // Expired -> ads restore
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: false,
            requestDate: '2027-01-16T12:00:00Z',
          ),
        );
        await pumpEventQueue();
        expect(AdManager.instance.isPremiumAdFree, isFalse);
        expect(AdManager.instance.canLoadBannerAds, isTrue);
        expect(AdManager.instance.canRequestRewardedAds, isTrue);

        // Restored -> ads suppressed again
        rcClient.customerInfo = _buildCustomerInfo(
          premiumActive: true,
          requestDate: '2027-01-17T12:00:00Z',
        );
        await rcService.restorePurchases();
        await pumpEventQueue();
        expect(AdManager.instance.isPremiumAdFree, isTrue);
        expect(AdManager.instance.canLoadBannerAds, isFalse);
        expect(AdManager.instance.canRequestRewardedAds, isFalse);
      },
    );

    testWidgets(
      '13. MeowoirsBannerAd widget full round-trip: Free (loaded) -> Premium (unmounted & disposed) -> Expired (reloads cleanly)',
      (tester) async {
        final createdAds = <_FakeSyncBannerAd>[];
        final mountedAdIds = <int>{};
        var nextAdId = 1;

        AdManager.instance.configureForTesting(
          isSupportedPlatform: true,
          isAdConfigReady: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.notRequired,
          requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) {
            onSuccess();
          },
          loadAndShowConsentFormRunner: (onConsentFormDismissed) async {
            onConsentFormDismissed(null);
          },
          mobileAdsInitializer: () async => _FakeInitStatus(),
          bannerAdFactory:
              ({
                required String adUnitId,
                required AdSize size,
                required AdRequest request,
                required BannerAdListener listener,
              }) {
                final ad = _FakeSyncBannerAd(
                  id: nextAdId++,
                  size: size,
                  listener: listener,
                  mountedIds: mountedAdIds,
                );
                createdAds.add(ad);
                return ad;
              },
          adWidgetBuilder: (ad) {
            final fake = ad as _FakeSyncBannerAd;
            mountedAdIds.add(fake.id);
            return _TrackedAdSlot(
              adId: fake.id,
              onUnmount: () => mountedAdIds.remove(fake.id),
            );
          },
        );

        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();

        await tester.pumpWidget(
          MaterialApp(
            theme: MeowoirsTheme.lightTheme,
            home: const Scaffold(body: Center(child: MeowoirsBannerAd())),
          ),
        );
        await tester.pump();

        expect(createdAds.length, 1);
        createdAds[0].completeLoad();
        await tester.pump();
        expect(mountedAdIds, contains(createdAds[0].id));

        // Premium activates -> AdWidget unmounts cleanly and BannerAd 1 is disposed.
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            requestDate: '2026-12-10T12:00:00Z',
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(mountedAdIds, isEmpty);
        expect(createdAds[0].disposed, isTrue);

        // Subscription expires -> MeowoirsBannerAd automatically reloads BannerAd 2.
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: false,
            requestDate: '2027-01-10T12:00:00Z',
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(createdAds.length, 2);
        createdAds[1].completeLoad();
        await tester.pump();
        expect(mountedAdIds, contains(createdAds[1].id));
        expect(tester.takeException(), isNull);
      },
    );
  });
}

class _TrackedAdSlot extends StatefulWidget {
  const _TrackedAdSlot({required this.adId, required this.onUnmount});

  final int adId;
  final VoidCallback onUnmount;

  @override
  State<_TrackedAdSlot> createState() => _TrackedAdSlotState();
}

class _TrackedAdSlotState extends State<_TrackedAdSlot> {
  @override
  void dispose() {
    widget.onUnmount();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 50,
      key: Key('tracked_ad_${widget.adId}'),
    );
  }
}
