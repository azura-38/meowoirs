import 'dart:async';

import 'package:flutter/material.dart';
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

class _InFlightBannerAd extends Fake implements BannerAd {
  _InFlightBannerAd({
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

  void completeLoadSuccess() {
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

class _FakeInterstitialAd extends Fake implements InterstitialAd {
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

class _FakeRevenueCatClient implements RevenueCatClient {
  int configureCalls = 0;
  int getCustomerInfoCalls = 0;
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
  Future<void> invalidateCustomerInfoCache() async {}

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
  String requestDate = '2026-12-09T12:00:00Z',
}) {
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
    'rc_fail_closed_user',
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
    manager.recordGenuineLaunch('fc_session_$i');
  }
  return manager;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeRevenueCatClient rcClient;
  late RevenueCatService rcService;
  late AdEntitlementBridge bridge;
  late int mobileAdsInitCalls;
  late int umpRequestCalls;
  late int privacyOptionsFormCalls;
  late int bannerLoadAttempts;
  late int interstitialLoadAttempts;
  late int interstitialShowCalls;
  late bool umpCanRequestAds;
  late ConsentStatus umpStatus;
  late PrivacyOptionsRequirementStatus privacyOptionsStatus;
  late bool failMobileAdsInit;

  setUp(() async {
    AdManager.instance.resetForTesting();
    mobileAdsInitCalls = 0;
    umpRequestCalls = 0;
    privacyOptionsFormCalls = 0;
    bannerLoadAttempts = 0;
    interstitialLoadAttempts = 0;
    interstitialShowCalls = 0;
    umpCanRequestAds = true;
    umpStatus = ConsentStatus.obtained;
    privacyOptionsStatus = PrivacyOptionsRequirementStatus.notRequired;
    failMobileAdsInit = false;

    rcClient = _FakeRevenueCatClient();
    rcService = RevenueCatService(
      client: rcClient,
      platformResolver: () => RevenueCatPlatform.android,
      androidApiKeyOverride: 'goog_test_fail_closed_key',
    );
    bridge = AdEntitlementBridge();

    final launchCounter = await _buildEligibleLaunchCounter();
    AdManager.instance.setLaunchCounterManager(launchCounter);
    AdManager.instance.configureForTesting(
      isSupportedPlatform: true,
      isAdConfigReady: true,
      canRequestAdsFetcher: () async => umpCanRequestAds,
      consentStatusFetcher: () async => umpStatus,
      privacyOptionsStatusFetcher: () async => privacyOptionsStatus,
      requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) {
        umpRequestCalls++;
        onSuccess();
      },
      loadAndShowConsentFormRunner: (onConsentFormDismissed) async {
        onConsentFormDismissed(null);
      },
      showPrivacyOptionsFormRunner: (onConsentFormDismissed) async {
        privacyOptionsFormCalls++;
        onConsentFormDismissed(null);
      },
      mobileAdsInitializer: () async {
        mobileAdsInitCalls++;
        if (failMobileAdsInit) {
          throw StateError('Simulated MobileAds initialization failure');
        }
        return _FakeInitStatus();
      },
      bannerLoadExecutor: () => bannerLoadAttempts++,
      interstitialLoadExecutor: () => interstitialLoadAttempts++,
      interstitialShowExecutor: () => interstitialShowCalls++,
      interstitialShowDelay: const Duration(milliseconds: 20),
      appLifecycleState: AppLifecycleState.resumed,
    );
  });

  tearDown(() {
    bridge.detach();
    rcService.dispose();
    AdManager.instance.resetForTesting();
  });

  group('Phase 3.0 Task 5 — AdMob Fail-Closed Entitlement Gates', () {
    test('1. Free + UMP true -> MobileAds.initialize() runs exactly once', () async {
      rcClient.customerInfo = _buildCustomerInfo(premiumActive: false);
      bridge.attach(revenueCatService: rcService, adManager: AdManager.instance);

      await rcService.initialize();
      await AdManager.instance.requestConsentAndInitialize();
      await AdManager.instance.initialize();
      AdManager.instance.preloadBanner();
      AdManager.instance.preloadInterstitial();

      expect(
        AdManager.instance.premiumEntitlementState,
        PremiumEntitlementState.free,
      );
      expect(AdManager.instance.isMobileAdsInitialized, isTrue);
      expect(AdManager.instance.canLoadBannerAds, isTrue);
      expect(mobileAdsInitCalls, 1);
      expect(umpRequestCalls, 1);
      expect(bannerLoadAttempts, 1);
      expect(interstitialLoadAttempts, 1);
    });

    test('2. Free + UMP false -> MobileAds.initialize() never runs', () async {
      umpCanRequestAds = false;
      umpStatus = ConsentStatus.required;
      rcClient.customerInfo = _buildCustomerInfo(premiumActive: false);
      bridge.attach(revenueCatService: rcService, adManager: AdManager.instance);

      await rcService.initialize();
      await AdManager.instance.requestConsentAndInitialize();
      await AdManager.instance.initialize();
      AdManager.instance.preloadBanner();
      AdManager.instance.preloadInterstitial();
      AdManager.instance.checkAndShowLaunchInterstitial(currentRoute: '/');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(AdManager.instance.isMobileAdsInitialized, isFalse);
      expect(AdManager.instance.canLoadBannerAds, isFalse);
      expect(mobileAdsInitCalls, 0);
      expect(bannerLoadAttempts, 0);
      expect(interstitialLoadAttempts, 0);
      expect(interstitialShowCalls, 0);
    });

    test(
      '3. Premium + UMP true -> MobileAds.initialize() never runs while UMP privacy flow still updates',
      () async {
        privacyOptionsStatus = PrivacyOptionsRequirementStatus.required;
        rcClient.customerInfo = _buildCustomerInfo(premiumActive: true);
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );

        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();
        await AdManager.instance.initialize();

        bool? privacyOptionsAvailable;
        await AdManager.instance.showPrivacyOptions(
          onComplete: (available, error) {
            privacyOptionsAvailable = available;
          },
        );
        await pumpEventQueue();
        AdManager.instance.preloadBanner();
        AdManager.instance.preloadInterstitial();

        expect(umpRequestCalls, 1);
        expect(privacyOptionsAvailable, isTrue);
        expect(privacyOptionsFormCalls, 1);
        expect(AdManager.instance.isPremiumAdFree, isTrue);
        expect(AdManager.instance.isMobileAdsInitialized, isFalse);
        expect(mobileAdsInitCalls, 0);
        expect(bannerLoadAttempts, 0);
        expect(interstitialLoadAttempts, 0);
      },
    );

    test(
      '4. Unknown + UMP true -> MobileAds.initialize() never runs (including Privacy Options dismiss)',
      () async {
        privacyOptionsStatus = PrivacyOptionsRequirementStatus.required;
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );

        expect(
          AdManager.instance.premiumEntitlementState,
          PremiumEntitlementState.unknown,
        );

        await AdManager.instance.requestConsentAndInitialize();
        await AdManager.instance.initialize();
        await AdManager.instance.showPrivacyOptions(onComplete: (_, _) {});
        AdManager.instance.preloadBanner();
        AdManager.instance.preloadInterstitial();
        AdManager.instance.checkAndShowLaunchInterstitial(currentRoute: '/');

        expect(umpRequestCalls, 1);
        expect(privacyOptionsFormCalls, 1);
        expect(AdManager.instance.canRequestAds, isTrue);
        expect(AdManager.instance.isMobileAdsInitialized, isFalse);
        expect(mobileAdsInitCalls, 0);
        expect(bannerLoadAttempts, 0);
        expect(interstitialLoadAttempts, 0);
      },
    );

    test('5. Loading + UMP true -> MobileAds.initialize() never runs', () async {
      final customerInfoCompleter = Completer<CustomerInfo>();
      rcClient.pendingCustomerInfoCompleter = customerInfoCompleter;
      bridge.attach(revenueCatService: rcService, adManager: AdManager.instance);

      final initFuture = rcService.initialize();
      await pumpEventQueue();
      expect(
        AdManager.instance.premiumEntitlementState,
        PremiumEntitlementState.loading,
      );

      await AdManager.instance.requestConsentAndInitialize();
      await AdManager.instance.initialize();
      AdManager.instance.preloadBanner();
      AdManager.instance.preloadInterstitial();

      expect(AdManager.instance.isMobileAdsInitialized, isFalse);
      expect(mobileAdsInitCalls, 0);
      expect(bannerLoadAttempts, 0);
      expect(interstitialLoadAttempts, 0);

      // Clean up pending future as Premium
      customerInfoCompleter.complete(_buildCustomerInfo(premiumActive: true));
      await initFuture;
      await pumpEventQueue();
      expect(mobileAdsInitCalls, 0);
    });

    test('6. Error + UMP true -> MobileAds.initialize() never runs', () async {
      rcClient.configureError = StateError('Simulated network error');
      bridge.attach(revenueCatService: rcService, adManager: AdManager.instance);

      await rcService.initialize();
      await pumpEventQueue();
      expect(
        AdManager.instance.premiumEntitlementState,
        PremiumEntitlementState.error,
      );

      await AdManager.instance.requestConsentAndInitialize();
      await AdManager.instance.initialize();
      AdManager.instance.preloadBanner();
      AdManager.instance.preloadInterstitial();

      expect(AdManager.instance.isMobileAdsInitialized, isFalse);
      expect(AdManager.instance.canLoadBannerAds, isFalse);
      expect(mobileAdsInitCalls, 0);
      expect(bannerLoadAttempts, 0);
      expect(interstitialLoadAttempts, 0);
    });

    test(
      '7. Premium -> Free transition initializes MobileAds once when UMP true, stays blocked when UMP false',
      () async {
        // Case A: UMP true
        rcClient.customerInfo = _buildCustomerInfo(premiumActive: true);
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );

        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();
        AdManager.instance.preloadBanner();
        expect(mobileAdsInitCalls, 0);
        expect(bannerLoadAttempts, 0);

        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: false,
            requestDate: '2026-12-20T12:00:00Z',
          ),
        );
        await pumpEventQueue();

        expect(
          AdManager.instance.premiumEntitlementState,
          PremiumEntitlementState.free,
        );
        expect(AdManager.instance.isMobileAdsInitialized, isTrue);
        expect(AdManager.instance.canLoadBannerAds, isTrue);
        expect(mobileAdsInitCalls, 1);
        expect(interstitialLoadAttempts, 1);
        AdManager.instance.preloadBanner();
        expect(bannerLoadAttempts, 1);
      },
    );

    test(
      '7b. Premium -> Free transition keeps MobileAds uninitialized when UMP canRequestAds is false',
      () async {
        umpCanRequestAds = false;
        umpStatus = ConsentStatus.required;
        rcClient.customerInfo = _buildCustomerInfo(premiumActive: true);
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );

        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();
        expect(mobileAdsInitCalls, 0);

        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: false,
            requestDate: '2026-12-20T12:00:00Z',
          ),
        );
        await pumpEventQueue();

        expect(AdManager.instance.isMobileAdsInitialized, isFalse);
        expect(mobileAdsInitCalls, 0);
        expect(bannerLoadAttempts, 0);
      },
    );

    test(
      '8. Free -> Premium cleans up loaded ads and blocks further requests while preserving SDK initialized flag',
      () async {
        rcClient.customerInfo = _buildCustomerInfo(premiumActive: false);
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );

        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();
        expect(AdManager.instance.isMobileAdsInitialized, isTrue);
        expect(mobileAdsInitCalls, 1);

        AdManager.instance.preloadBanner();
        AdManager.instance.completeBannerLoadForTesting(success: true);
        expect(AdManager.instance.bannerState, BannerState.loaded);

        final fakeInterstitial = _FakeInterstitialAd();
        AdManager.instance.attachLoadedInterstitialForTesting(fakeInterstitial);
        AdManager.instance.checkAndShowLaunchInterstitial(currentRoute: '/');
        expect(AdManager.instance.isInterstitialShowPending, isTrue);

        // Transition to Premium -> cleanup & suppress; SDK stays marked initialized
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            requestDate: '2026-12-21T12:00:00Z',
          ),
        );
        await pumpEventQueue();
        await Future<void>.delayed(const Duration(milliseconds: 35));

        expect(AdManager.instance.isMobileAdsInitialized, isTrue);
        expect(AdManager.instance.isPremiumAdFree, isTrue);
        expect(AdManager.instance.canLoadBannerAds, isFalse);
        expect(AdManager.instance.bannerState, BannerState.idle);
        expect(AdManager.instance.isInterstitialLoaded, isFalse);
        expect(AdManager.instance.isInterstitialShowPending, isFalse);
        expect(fakeInterstitial.disposeCalls, 1);
        expect(fakeInterstitial.showCalls, 0);

        final priorBannerAttempts = bannerLoadAttempts;
        final priorInterstitialAttempts = interstitialLoadAttempts;
        AdManager.instance.preloadBanner();
        AdManager.instance.preloadInterstitial();
        AdManager.instance.checkAndShowLaunchInterstitial(currentRoute: '/');
        await Future<void>.delayed(const Duration(milliseconds: 35));

        expect(bannerLoadAttempts, priorBannerAttempts);
        expect(interstitialLoadAttempts, priorInterstitialAttempts);
        expect(interstitialShowCalls, 0);
        expect(mobileAdsInitCalls, 1);
      },
    );

    test(
      '9. Concurrent UMP resolution and entitlement transition to free initialize MobileAds at most once (single-flight)',
      () async {
        final sdkInitCompleter = Completer<InitializationStatus>();
        void Function()? deferredConsentSuccess;

        AdManager.instance.configureForTesting(
          isSupportedPlatform: true,
          isAdConfigReady: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.notRequired,
          requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) {
            umpRequestCalls++;
            deferredConsentSuccess = onSuccess;
          },
          loadAndShowConsentFormRunner: (onConsentFormDismissed) async {
            onConsentFormDismissed(null);
          },
          mobileAdsInitializer: () {
            mobileAdsInitCalls++;
            return sdkInitCompleter.future;
          },
          bannerLoadExecutor: () => bannerLoadAttempts++,
          interstitialLoadExecutor: () => interstitialLoadAttempts++,
        );

        final rcCompleter = Completer<CustomerInfo>();
        rcClient.pendingCustomerInfoCompleter = rcCompleter;
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );

        final rcInitFuture = rcService.initialize();
        final consentFuture = AdManager.instance.requestConsentAndInitialize();
        await pumpEventQueue();

        // While UMP update & RC are both in flight, neither has initialized MobileAds.
        expect(mobileAdsInitCalls, 0);

        // Complete RC (-> free) and UMP success callback concurrently.
        rcCompleter.complete(_buildCustomerInfo(premiumActive: false));
        deferredConsentSuccess?.call();
        // Extra explicit concurrent initialize call while first future is in-flight.
        final extraInitFuture = AdManager.instance.initialize();
        await pumpEventQueue();

        expect(mobileAdsInitCalls, 1);

        sdkInitCompleter.complete(_FakeInitStatus());
        await Future.wait<void>(<Future<void>>[
          rcInitFuture,
          consentFuture,
          extraInitFuture,
        ]);

        expect(AdManager.instance.isMobileAdsInitialized, isTrue);
        expect(mobileAdsInitCalls, 1);
      },
    );

    testWidgets(
      '10. In-flight async BannerAd load completing after Free -> Premium is disposed and never mounted/shown',
      (tester) async {
        final createdAds = <_InFlightBannerAd>[];
        final mountedIds = <int>{};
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
          mobileAdsInitializer: () async {
            mobileAdsInitCalls++;
            return _FakeInitStatus();
          },
          bannerAdFactory:
              ({
                required String adUnitId,
                required AdSize size,
                required AdRequest request,
                required BannerAdListener listener,
              }) {
                final ad = _InFlightBannerAd(
                  id: nextId++,
                  size: size,
                  listener: listener,
                  mountedIds: mountedIds,
                );
                createdAds.add(ad);
                return ad;
              },
          adWidgetBuilder: (ad) {
            final fake = ad as _InFlightBannerAd;
            mountedIds.add(fake.id);
            return SizedBox(key: Key('mounted_banner_${fake.id}'));
          },
        );

        rcClient.customerInfo = _buildCustomerInfo(premiumActive: false);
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
        final inFlightAd = createdAds.single;
        expect(inFlightAd.disposed, isFalse);

        // User buys Premium WHILE the banner load request is still in-flight!
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            requestDate: '2026-12-22T12:00:00Z',
          ),
        );
        await tester.pump();

        // Now the network callback completes asynchronously -> must dispose, never mount!
        inFlightAd.completeLoadSuccess();
        await tester.pump();

        expect(inFlightAd.disposed, isTrue);
        expect(mountedIds, isEmpty);
        expect(AdManager.instance.bannerState, BannerState.idle);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      '10b. In-flight interstitial load completing after Free -> Premium is discarded and never shown',
      () async {
        rcClient.customerInfo = _buildCustomerInfo(premiumActive: false);
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();

        AdManager.instance.preloadInterstitial();
        expect(AdManager.instance.isLoadingInterstitial, isTrue);
        final genDuringLoad = AdManager.instance.interstitialRequestGeneration;

        // Premium activates while interstitial load is in-flight
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            requestDate: '2026-12-22T12:00:00Z',
          ),
        );
        await pumpEventQueue();

        // Even if the stale load callback attempts to complete: discarded!
        AdManager.instance.completeInterstitialLoadForTesting(
          success: true,
          requestGeneration: genDuringLoad,
        );
        AdManager.instance.completeInterstitialLoadForTesting(success: true);
        AdManager.instance.checkAndShowLaunchInterstitial(currentRoute: '/');
        await Future<void>.delayed(const Duration(milliseconds: 35));

        expect(AdManager.instance.isInterstitialLoaded, isFalse);
        expect(interstitialShowCalls, 0);
      },
    );

    test(
      '11. Pending MobileAds initialization retry timer is cancelled on transition away from free',
      () async {
        failMobileAdsInit = true;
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
          mobileAdsInitializer: () async {
            mobileAdsInitCalls++;
            if (failMobileAdsInit) {
              throw StateError('Transient MobileAds init failure');
            }
            return _FakeInitStatus();
          },
          initRetryDelays: const <int>[40, 80],
        );

        rcClient.customerInfo = _buildCustomerInfo(premiumActive: false);
        bridge.attach(
          revenueCatService: rcService,
          adManager: AdManager.instance,
        );
        await rcService.initialize();
        await AdManager.instance.requestConsentAndInitialize();

        final callsBeforeTransition = mobileAdsInitCalls;
        expect(callsBeforeTransition, greaterThanOrEqualTo(1));
        expect(
          AdManager.instance.initializationState,
          AdInitializationState.initializationFailed,
        );

        // Transition to non-free state (Premium) -> cancels scheduled retry timer
        rcClient.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            requestDate: '2026-12-23T12:00:00Z',
          ),
        );
        await pumpEventQueue();

        failMobileAdsInit = false;
        await Future<void>.delayed(const Duration(milliseconds: 110));

        expect(mobileAdsInitCalls, callsBeforeTransition);
        expect(AdManager.instance.isMobileAdsInitialized, isFalse);
      },
    );

    test(
      '11b. Scheduled init retry timer does not run when entitlement becomes unknown/loading/error',
      () async {
        failMobileAdsInit = true;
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
          mobileAdsInitializer: () async {
            mobileAdsInitCalls++;
            if (failMobileAdsInit) {
              throw StateError('Transient init error');
            }
            return _FakeInitStatus();
          },
          initRetryDelays: const <int>[30, 60],
        );

        AdManager.instance.updatePremiumEntitlementState(
          PremiumEntitlementState.free,
        );
        await AdManager.instance.requestConsentAndInitialize();
        final callsBeforeNonFree = mobileAdsInitCalls;
        expect(callsBeforeNonFree, greaterThanOrEqualTo(1));

        // Transition free -> error cancels retry timer and blocks retries
        AdManager.instance.updatePremiumEntitlementState(
          PremiumEntitlementState.error,
        );
        failMobileAdsInit = false;
        await Future<void>.delayed(const Duration(milliseconds: 90));

        expect(mobileAdsInitCalls, callsBeforeNonFree);
        expect(AdManager.instance.isMobileAdsInitialized, isFalse);

        // Same for loading & unknown
        AdManager.instance.updatePremiumEntitlementState(
          PremiumEntitlementState.loading,
        );
        await AdManager.instance.initialize();
        AdManager.instance.updatePremiumEntitlementState(
          PremiumEntitlementState.unknown,
        );
        await AdManager.instance.initialize();
        expect(mobileAdsInitCalls, callsBeforeNonFree);
        expect(AdManager.instance.isMobileAdsInitialized, isFalse);
      },
    );
  });
}
