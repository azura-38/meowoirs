import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';

class _FakeInitStatus extends Fake implements InitializationStatus {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AdManager adMgr;

  setUp(() {
    adMgr = AdManager.instance;
    adMgr.resetForTesting();
  });

  tearDown(() {
    adMgr.resetForTesting();
  });

  group('UMP Consent Timeout & Late Callback Recovery', () {
    test(
      '1. Interactive consent form open longer than network timeout does NOT abort or lock ad revenue',
      () async {
        var canRequest = false;
        var consentStatus = ConsentStatus.required;
        var privacyStatus = PrivacyOptionsRequirementStatus.notRequired;
        var initCalls = 0;
        var bannerLoads = 0;
        var interstitialLoads = 0;
        var onCompleteCalls = 0;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          consentTimeout: const Duration(milliseconds: 30),
          canRequestAdsFetcher: () async => canRequest,
          consentStatusFetcher: () async => consentStatus,
          privacyOptionsStatusFetcher: () async => privacyStatus,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) {
            onSuccess();
          },
          loadAndShowConsentFormRunner: (onDismissed) async {
            // User reads GDPR form longer than the 30ms info-update timeout.
            await Future<void>.delayed(const Duration(milliseconds: 110));
            canRequest = true;
            consentStatus = ConsentStatus.obtained;
            privacyStatus = PrivacyOptionsRequirementStatus.required;
            onDismissed(null);
          },
          mobileAdsInitializer: () async {
            initCalls++;
            return _FakeInitStatus();
          },
          bannerLoadExecutor: () {
            bannerLoads++;
            adMgr.completeBannerLoadForTesting(success: true);
          },
          interstitialLoadExecutor: () {
            interstitialLoads++;
            adMgr.completeInterstitialLoadForTesting(success: true);
          },
        );

        adMgr.preloadBanner();
        await adMgr.requestConsentAndInitialize(
          onComplete: () => onCompleteCalls++,
        );

        expect(onCompleteCalls, 1);
        expect(adMgr.lastConsentError, isNull);
        expect(adMgr.lastConsentInfoUpdateSucceeded, isTrue);
        expect(adMgr.canRequestAds, isTrue);
        expect(adMgr.umpConsentStatus, ConsentStatus.obtained);
        expect(
          adMgr.privacyOptionsStatus,
          PrivacyOptionsRequirementStatus.required,
        );
        expect(initCalls, 1);
        expect(adMgr.isMobileAdsInitialized, isTrue);
        expect(bannerLoads, 1);
        expect(interstitialLoads, 1);
        expect(adMgr.bannerState, BannerState.loaded);
        expect(adMgr.interstitialState, InterstitialLoadState.loaded);
      },
    );

    test(
      '2. Late requestConsentInfoUpdate completion after network timeout still resolves consent, initializes SDK once, and loads ads',
      () async {
        var canRequest = false;
        var consentStatus = ConsentStatus.unknown;
        var initCalls = 0;
        var bannerLoads = 0;
        var interstitialLoads = 0;
        var onCompleteCalls = 0;
        late void Function() deferredInfoSuccess;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          consentTimeout: const Duration(milliseconds: 25),
          canRequestAdsFetcher: () async => canRequest,
          consentStatusFetcher: () async => consentStatus,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) {
            deferredInfoSuccess = onSuccess;
          },
          loadAndShowConsentFormRunner: (onDismissed) async {
            canRequest = true;
            consentStatus = ConsentStatus.obtained;
            onDismissed(null);
          },
          mobileAdsInitializer: () async {
            initCalls++;
            return _FakeInitStatus();
          },
          bannerLoadExecutor: () {
            bannerLoads++;
            adMgr.completeBannerLoadForTesting(success: true);
          },
          interstitialLoadExecutor: () {
            interstitialLoads++;
            adMgr.completeInterstitialLoadForTesting(success: true);
          },
        );

        adMgr.preloadBanner();
        await adMgr.requestConsentAndInitialize(
          onComplete: () => onCompleteCalls++,
        );

        // Timed out cleanly during slow network without hanging startup.
        expect(onCompleteCalls, 1);
        expect(adMgr.lastConsentError, contains('-2'));
        expect(adMgr.canRequestAds, isFalse);
        expect(initCalls, 0);
        expect(bannerLoads, 0);

        // Network info-update finishes later and user accepts consent.
        deferredInfoSuccess();
        await Future<void>.delayed(const Duration(milliseconds: 30));

        // onComplete must NOT fire twice, and ads recover seamlessly.
        expect(onCompleteCalls, 1);
        expect(adMgr.lastConsentError, isNull);
        expect(adMgr.lastConsentInfoUpdateSucceeded, isTrue);
        expect(adMgr.canRequestAds, isTrue);
        expect(initCalls, 1);
        expect(adMgr.isMobileAdsInitialized, isTrue);
        expect(bannerLoads, 1);
        expect(interstitialLoads, 1);
      },
    );

    test(
      '3. MobileAds.initialize is invoked at most once across pre-check, concurrent calls, and consent completion',
      () async {
        var initCalls = 0;
        final initCompleter = Completer<InitializationStatus>();
        late void Function() deferredSuccess;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          consentTimeout: const Duration(milliseconds: 100),
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.notRequired,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) {
            deferredSuccess = onSuccess;
          },
          loadAndShowConsentFormRunner: (onDismissed) async {
            onDismissed(null);
          },
          mobileAdsInitializer: () {
            initCalls++;
            return initCompleter.future;
          },
          bannerLoadExecutor: () =>
              adMgr.completeBannerLoadForTesting(success: true),
          interstitialLoadExecutor: () =>
              adMgr.completeInterstitialLoadForTesting(success: true),
        );

        final f1 = adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
        final f2 = adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
        final f3 = adMgr.initialize();

        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(initCalls, 1);

        initCompleter.complete(_FakeInitStatus());
        deferredSuccess();

        await Future.wait([f1, f2, f3]);
        expect(initCalls, 1);
        expect(adMgr.isMobileAdsInitialized, isTrue);
      },
    );

    test(
      '4. canRequestAds == false blocks SDK init and all ad network requests even after update succeeds',
      () async {
        var initCalls = 0;
        var bannerLoads = 0;
        var interstitialLoads = 0;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => false,
          consentStatusFetcher: () async => ConsentStatus.required,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async {
            onDismissed(null);
          },
          mobileAdsInitializer: () async {
            initCalls++;
            return _FakeInitStatus();
          },
          bannerLoadExecutor: () => bannerLoads++,
          interstitialLoadExecutor: () => interstitialLoads++,
        );

        await adMgr.requestConsentAndInitialize();
        adMgr.preloadBanner();
        adMgr.preloadInterstitial();

        expect(adMgr.canRequestAds, isFalse);
        expect(initCalls, 0);
        expect(bannerLoads, 0);
        expect(interstitialLoads, 0);
      },
    );

    test(
      '5-6. Non-personalized/limited consent keeps canRequestAds == true and Privacy Options change clears stale cache',
      () async {
        var bannerLoads = 0;
        var interstitialLoads = 0;
        var bannerGenBeforePrivacyChange = 0;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async {
            await Future<void>.delayed(const Duration(milliseconds: 40));
            onDismissed(null);
          },
          showPrivacyOptionsFormRunner: (onDismissed) async {
            onDismissed(null);
            await pumpEventQueue();
          },
          mobileAdsInitializer: () async => _FakeInitStatus(),
          bannerLoadExecutor: () {
            bannerLoads++;
            adMgr.completeBannerLoadForTesting(success: true);
          },
          interstitialLoadExecutor: () {
            interstitialLoads++;
            adMgr.completeInterstitialLoadForTesting(success: true);
          },
          consentTimeout: const Duration(milliseconds: 15),
        );

        adMgr.preloadBanner();
        await adMgr.requestConsentAndInitialize();

        expect(bannerLoads, 1);
        expect(interstitialLoads, 1);
        bannerGenBeforePrivacyChange = adMgr.bannerRequestGeneration;

        bool? available;
        await adMgr.showPrivacyOptions(
          onComplete: (isAvail, _) => available = isAvail,
        );

        expect(available, isTrue);
        expect(adMgr.bannerDisposeCount, 1);
        expect(adMgr.interstitialDisposeCount, 1);
        expect(
          adMgr.bannerRequestGeneration,
          greaterThan(bannerGenBeforePrivacyChange),
        );
        expect(bannerLoads, 2);
        expect(interstitialLoads, 2);
      },
    );

    test(
      '7. Stale consent callback after resetForTesting() is safely ignored via generation guard',
      () async {
        late void Function() staleOnSuccess;
        var secondRunLoads = 0;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          consentTimeout: const Duration(milliseconds: 50),
          canRequestAdsFetcher: () async => false,
          consentStatusFetcher: () async => ConsentStatus.required,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) {
            staleOnSuccess = onSuccess;
          },
          loadAndShowConsentFormRunner: (onDismissed) async {
            onDismissed(null);
          },
          mobileAdsInitializer: () async => _FakeInitStatus(),
          bannerLoadExecutor: () =>
              adMgr.completeBannerLoadForTesting(success: true),
          interstitialLoadExecutor: () =>
              adMgr.completeInterstitialLoadForTesting(success: true),
        );

        unawaited(adMgr.requestConsentAndInitialize());
        await Future<void>.delayed(const Duration(milliseconds: 10));

        adMgr.resetForTesting();
        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => false,
          consentStatusFetcher: () async => ConsentStatus.required,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          mobileAdsInitializer: () async => _FakeInitStatus(),
          bannerLoadExecutor: () => secondRunLoads++,
          interstitialLoadExecutor: () => secondRunLoads++,
        );

        // Fire the old generation's callback; must be ignored cleanly.
        staleOnSuccess();
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(adMgr.isMobileAdsInitialized, isFalse);
        expect(secondRunLoads, 0);
      },
    );
  });
}
