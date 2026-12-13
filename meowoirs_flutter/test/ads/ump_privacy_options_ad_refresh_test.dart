import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:meowoirs/services/ads/launch_counter_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  group('UMP Privacy Options Ad Cache Refresh & Revenue Protection', () {
    test(
      '1-3. Disposes loaded banner & interstitial on privacy options update, keeps SDK initialized, and reloads when canRequestAds == true',
      () async {
        var initCalls = 0;
        var bannerLoads = 0;
        var interstitialLoads = 0;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async => onDismissed(null),
          showPrivacyOptionsFormRunner: (onDismissed) async {
            onDismissed(null);
            await pumpEventQueue();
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

        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
        adMgr.preloadBanner();

        expect(initCalls, 1);
        expect(bannerLoads, 1);
        expect(interstitialLoads, 1);
        expect(adMgr.bannerState, BannerState.loaded);
        expect(adMgr.interstitialState, InterstitialLoadState.loaded);
        expect(adMgr.bannerDisposeCount, 0);
        expect(adMgr.interstitialDisposeCount, 0);

        final bannerGenBefore = adMgr.bannerRequestGeneration;
        final interstitialGenBefore = adMgr.interstitialRequestGeneration;

        bool? available;
        String? error;
        await adMgr.showPrivacyOptions(
          onComplete: (isAvailable, err) {
            available = isAvailable;
            error = err;
          },
        );
        await pumpEventQueue();

        expect(available, isTrue);
        expect(error, isNull);
        expect(adMgr.canRequestAds, isTrue);
        expect(initCalls, 1); // MobileAds SDK must NOT re-initialize
        expect(adMgr.bannerDisposeCount, 1);
        expect(adMgr.interstitialDisposeCount, 1);
        expect(bannerLoads, 2);
        expect(interstitialLoads, 2);
        expect(adMgr.bannerRequestGeneration, greaterThan(bannerGenBefore));
        expect(
          adMgr.interstitialRequestGeneration,
          greaterThan(interstitialGenBefore),
        );
        expect(adMgr.bannerState, BannerState.loaded);
        expect(adMgr.interstitialState, InterstitialLoadState.loaded);
      },
    );

    test(
      '4. Continues requesting non-personalized/limited ads after personalization opt-out when UMP keeps canRequestAds == true',
      () async {
        var initCalls = 0;
        var bannerLoads = 0;
        var interstitialLoads = 0;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async => onDismissed(null),
          showPrivacyOptionsFormRunner: (onDismissed) async {
            // User opted out of personalization / TCF consent purposes, while UMP
            // reports CONSENT_SIGNAL_SUFFICIENT (canRequestAds remains true).
            onDismissed(null);
            await pumpEventQueue();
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

        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
        adMgr.preloadBanner();

        await adMgr.showPrivacyOptions(onComplete: (_, __) {});
        await pumpEventQueue();

        expect(initCalls, 1);
        expect(adMgr.canRequestAds, isTrue);
        expect(adMgr.bannerDisposeCount, 1);
        expect(adMgr.interstitialDisposeCount, 1);
        expect(bannerLoads, 2);
        expect(interstitialLoads, 2);
        expect(adMgr.bannerState, BannerState.loaded);
        expect(adMgr.isInterstitialLoaded, isTrue);
      },
    );

    test(
      '5. Revoking ad permission (canRequestAds == false) clears cached ads and sends zero new ad requests',
      () async {
        var canRequest = true;
        var bannerLoads = 0;
        var interstitialLoads = 0;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => canRequest,
          consentStatusFetcher: () async =>
              canRequest ? ConsentStatus.obtained : ConsentStatus.required,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async => onDismissed(null),
          showPrivacyOptionsFormRunner: (onDismissed) async {
            canRequest = false;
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
        );

        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
        adMgr.preloadBanner();
        expect(bannerLoads, 1);
        expect(interstitialLoads, 1);

        await adMgr.showPrivacyOptions(onComplete: (_, __) {});
        await pumpEventQueue();

        expect(adMgr.canRequestAds, isFalse);
        expect(adMgr.bannerDisposeCount, 1);
        expect(adMgr.interstitialDisposeCount, 1);
        expect(bannerLoads, 1);
        expect(interstitialLoads, 1);
        expect(adMgr.bannerState, BannerState.idle);
        expect(adMgr.isInterstitialLoaded, isFalse);
      },
    );

    test(
      '6. Old scheduled interstitial is cancelled and never shown after Privacy Options changes even if canRequestAds stays true',
      () async {
        var interstitialShowCalls = 0;
        var interstitialLoads = 0;

        SharedPreferences.setMockInitialValues({
          LaunchCounterManager.keyLaunchCount: 5,
          LaunchCounterManager.keyCurrentThreshold: 5,
          LaunchCounterManager.keyTotalLaunches: 5,
        });
        final sp = await SharedPreferences.getInstance();
        final counter = LaunchCounterManager(sp);

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async => onDismissed(null),
          showPrivacyOptionsFormRunner: (onDismissed) async {
            onDismissed(null);
            await pumpEventQueue();
          },
          mobileAdsInitializer: () async => _FakeInitStatus(),
          bannerLoadExecutor: () =>
              adMgr.completeBannerLoadForTesting(success: true),
          interstitialLoadExecutor: () {
            interstitialLoads++;
            if (interstitialLoads == 1) {
              adMgr.completeInterstitialLoadForTesting(success: true);
            }
            // Second request remains loading; old ad must never be shown.
          },
          interstitialShowExecutor: () => interstitialShowCalls++,
          interstitialShowDelay: const Duration(milliseconds: 60),
        );
        adMgr.setLaunchCounterManager(counter);

        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
        expect(adMgr.isInterstitialLoaded, isTrue);

        adMgr.checkAndShowLaunchInterstitial(currentRoute: '/');
        expect(adMgr.isInterstitialShowPending, isTrue);

        await adMgr.showPrivacyOptions(onComplete: (_, __) {});
        await pumpEventQueue();

        expect(adMgr.isInterstitialShowPending, isFalse);
        expect(adMgr.interstitialDisposeCount, 1);
        expect(adMgr.interstitialState, InterstitialLoadState.loading);

        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(interstitialShowCalls, 0);
      },
    );

    test(
      '7. Stale async banner and interstitial callbacks from prior generations cannot overwrite new state after privacy options update',
      () async {
        var bannerLoads = 0;
        var interstitialLoads = 0;
        int? staleBannerGen;
        int? staleInterstitialGen;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async => onDismissed(null),
          showPrivacyOptionsFormRunner: (onDismissed) async {
            onDismissed(null);
            await pumpEventQueue();
          },
          mobileAdsInitializer: () async => _FakeInitStatus(),
          bannerLoadExecutor: () {
            bannerLoads++;
            if (bannerLoads == 1) {
              staleBannerGen = adMgr.bannerRequestGeneration;
            }
          },
          interstitialLoadExecutor: () {
            interstitialLoads++;
            if (interstitialLoads == 1) {
              staleInterstitialGen = adMgr.interstitialRequestGeneration;
            }
          },
        );

        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
        adMgr.preloadBanner();

        expect(staleBannerGen, isNotNull);
        expect(staleInterstitialGen, isNotNull);
        expect(adMgr.bannerState, BannerState.loading);
        expect(adMgr.interstitialState, InterstitialLoadState.loading);

        // User updates privacy choices while gen 1 requests are still in flight.
        await adMgr.showPrivacyOptions(onComplete: (_, __) {});
        await pumpEventQueue();

        expect(bannerLoads, 2);
        expect(interstitialLoads, 2);
        final activeBannerGen = adMgr.bannerRequestGeneration;
        final activeInterstitialGen = adMgr.interstitialRequestGeneration;
        expect(activeBannerGen, greaterThan(staleBannerGen!));
        expect(activeInterstitialGen, greaterThan(staleInterstitialGen!));

        // Late gen-1 failure and success callbacks must be completely ignored.
        adMgr.completeBannerLoadForTesting(
          success: false,
          errorCode: 9,
          errorMessage: 'Stale error',
          requestGeneration: staleBannerGen,
        );
        adMgr.completeInterstitialLoadForTesting(
          success: true,
          requestGeneration: staleInterstitialGen,
        );
        expect(adMgr.bannerState, BannerState.loading);
        expect(adMgr.lastBannerErrorCode, isNull);
        expect(adMgr.interstitialState, InterstitialLoadState.loading);

        // Active gen-2 callbacks apply normally.
        adMgr.completeBannerLoadForTesting(
          success: true,
          requestGeneration: activeBannerGen,
        );
        adMgr.completeInterstitialLoadForTesting(
          success: true,
          requestGeneration: activeInterstitialGen,
        );
        expect(adMgr.bannerState, BannerState.loaded);
        expect(adMgr.interstitialState, InterstitialLoadState.loaded);
      },
    );

    test(
      '8. Ad load failure (e.g. No fill) after privacy update does not count as consent denial',
      () async {
        var bannerLoads = 0;
        var interstitialLoads = 0;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async => onDismissed(null),
          showPrivacyOptionsFormRunner: (onDismissed) async {
            onDismissed(null);
            await pumpEventQueue();
          },
          mobileAdsInitializer: () async => _FakeInitStatus(),
          bannerLoadExecutor: () {
            bannerLoads++;
            adMgr.completeBannerLoadForTesting(
              success: bannerLoads == 1,
              errorCode: 3,
              errorMessage: 'No fill',
            );
          },
          interstitialLoadExecutor: () {
            interstitialLoads++;
            adMgr.completeInterstitialLoadForTesting(
              success: interstitialLoads == 1,
              errorCode: 3,
              errorMessage: 'No fill',
            );
          },
        );

        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
        adMgr.preloadBanner();

        await adMgr.showPrivacyOptions(onComplete: (_, __) {});
        await pumpEventQueue();

        expect(adMgr.bannerState, BannerState.failed);
        expect(adMgr.lastBannerErrorCode, 3);
        expect(adMgr.interstitialState, InterstitialLoadState.failed);
        expect(adMgr.lastInterstitialErrorCode, 3);
        expect(adMgr.canRequestAds, isTrue);
        expect(adMgr.umpConsentStatus, ConsentStatus.obtained);
        expect(adMgr.isMobileAdsInitialized, isTrue);
      },
    );

    test(
      '9. Normal app startup initializes once and loads banner/interstitial once with zero unnecessary disposes',
      () async {
        var initCalls = 0;
        var bannerLoads = 0;
        var interstitialLoads = 0;

        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async => onDismissed(null),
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

        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
        adMgr.preloadBanner();

        expect(initCalls, 1);
        expect(bannerLoads, 1);
        expect(interstitialLoads, 1);
        expect(adMgr.bannerDisposeCount, 0);
        expect(adMgr.interstitialDisposeCount, 0);
        expect(adMgr.bannerState, BannerState.loaded);
        expect(adMgr.interstitialState, InterstitialLoadState.loaded);
      },
    );
  });
}
