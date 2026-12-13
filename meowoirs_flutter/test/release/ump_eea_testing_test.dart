import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/legal/legal_document.dart';
import 'package:meowoirs/features/legal/legal_document_viewer.dart';
import 'package:meowoirs/services/ads/ad_config.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:meowoirs/services/ads/ump_debug_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeInitStatus implements InitializationStatus {
  @override
  Map<String, AdapterStatus> get adapterStatuses => const {};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final adMgr = AdManager.instance;

  setUp(adMgr.resetForTesting);
  tearDown(adMgr.resetForTesting);

  group('UmpDebugConfig & Release/Profile safety guards', () {
    test('1. Default repository constants do not enable EEA debug mode or fabricate hashes', () {
      expect(UmpDebugConfig.enableEeaTestGeography, isFalse);
      expect(UmpDebugConfig.testDeviceHashedIds, isEmpty);

      final defaultParams = UmpDebugConfig.buildConsentRequestParameters(
        isDebugBuild: true,
      );
      expect(defaultParams.consentDebugSettings, isNull);
      expect(
        UmpDebugConfig.isEeaTestGeographyActiveFor(isDebugBuild: true),
        isFalse,
      );
    });

    test('2. Empty, blank, or placeholder device IDs never fabricate debug geography', () {
      final cleaned = UmpDebugConfig.effectiveTestDeviceHashedIds(
        testDeviceIdsOverride: const ['', '   ', '<PASTE_HASH_HERE>'],
      );
      expect(cleaned, isEmpty);

      final params = UmpDebugConfig.buildConsentRequestParameters(
        isDebugBuild: true,
        enableOverride: true,
        testDeviceIdsOverride: const ['', '<PASTE_HASH_HERE>'],
      );
      expect(params.consentDebugSettings, isNull);
    });

    test('3. Release/Profile builds NEVER attach EEA debug geography even if flag and hash are supplied', () {
      final releaseParams = UmpDebugConfig.buildConsentRequestParameters(
        isDebugBuild: false,
        enableOverride: true,
        testDeviceIdsOverride: const ['REAL_DEVICE_HASH_ABC'],
      );
      expect(releaseParams.consentDebugSettings, isNull);
      expect(
        UmpDebugConfig.isEeaTestGeographyActiveFor(
          isDebugBuild: false,
          enableOverride: true,
          testDeviceIdsOverride: const ['REAL_DEVICE_HASH_ABC'],
        ),
        isFalse,
      );
      expect(
        UmpDebugConfig.diagnosticStatusFor(
          isDebugBuild: false,
          enableOverride: true,
          testDeviceIdsOverride: const ['REAL_DEVICE_HASH_ABC'],
        ),
        'DISABLED (Release/Profile Production UMP)',
      );
    });

    test('4. Debug build with EEA enabled and real device hash sets DebugGeography.debugGeographyEea', () {
      final debugParams = UmpDebugConfig.buildConsentRequestParameters(
        isDebugBuild: true,
        enableOverride: true,
        testDeviceIdsOverride: const ['  DEVICE_HASH_XYZ  '],
      );
      expect(debugParams.consentDebugSettings, isNotNull);
      expect(
        debugParams.consentDebugSettings!.debugGeography,
        DebugGeography.debugGeographyEea,
      );
      expect(
        debugParams.consentDebugSettings!.testIdentifiers,
        const ['DEVICE_HASH_XYZ'],
      );
      expect(
        UmpDebugConfig.isEeaTestGeographyActiveFor(
          isDebugBuild: true,
          enableOverride: true,
          testDeviceIdsOverride: const ['DEVICE_HASH_XYZ'],
        ),
        isTrue,
      );
    });
  });

  group('EEA UMP consent lifecycle (automated simulation)', () {
    test('5. Fresh EEA consent flow sends DebugGeography.debugGeographyEea, presents form, and initializes ads only after consent', () async {
      ConsentRequestParameters? capturedParams;
      var formLoadShowCalls = 0;
      var sdkInitCalls = 0;
      var bannerLoadCalls = 0;
      var interstitialLoadCalls = 0;

      var status = ConsentStatus.required;
      var privacyStatus = PrivacyOptionsRequirementStatus.notRequired;
      var canRequest = false;

      adMgr.configureForTesting(
        isSupportedPlatform: true,
        isDebugMode: true,
        enableEeaTestGeography: true,
        testDeviceHashedIds: const ['LOGCAT_HASH_01'],
        canRequestAdsFetcher: () async => canRequest,
        consentStatusFetcher: () async => status,
        privacyOptionsStatusFetcher: () async => privacyStatus,
        requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) {
          capturedParams = params;
          onSuccess();
        },
        loadAndShowConsentFormRunner: (onDismissed) async {
          formLoadShowCalls++;
          // User accepts EEA consent in the presented form.
          status = ConsentStatus.obtained;
          privacyStatus = PrivacyOptionsRequirementStatus.required;
          canRequest = true;
          onDismissed(null);
        },
        mobileAdsInitializer: () async {
          sdkInitCalls++;
          return _FakeInitStatus();
        },
        bannerLoadExecutor: () {
          bannerLoadCalls++;
          adMgr.completeBannerLoadForTesting(success: true);
        },
        interstitialLoadExecutor: () {
          interstitialLoadCalls++;
          adMgr.completeInterstitialLoadForTesting(success: true);
        },
      );

      final capturedLogs = <String>[];
      final origDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) capturedLogs.add(message);
      };
      try {
        adMgr.preloadBanner();
        expect(adMgr.bannerNetworkRequestSent, isFalse);

        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
      } finally {
        debugPrint = origDebugPrint;
      }

      expect(capturedParams?.consentDebugSettings, isNotNull);
      expect(
        capturedParams!.consentDebugSettings!.debugGeography,
        DebugGeography.debugGeographyEea,
      );
      expect(
        capturedParams!.consentDebugSettings!.testIdentifiers,
        const ['LOGCAT_HASH_01'],
      );
      expect(formLoadShowCalls, 1);
      expect(sdkInitCalls, 1);
      expect(bannerLoadCalls, 1);
      expect(interstitialLoadCalls, 1);
      expect(adMgr.lastConsentInfoUpdateSucceeded, isTrue);
      expect(adMgr.lastConsentFormRequired, isTrue);
      expect(adMgr.lastConsentFormPresented, isTrue);
      expect(adMgr.canRequestAds, isTrue);
      expect(
        capturedLogs.any((l) => l.contains('eeaTestGeographyActive=true')),
        isTrue,
      );
      expect(
        capturedLogs.any((l) => l.contains('formPresented=true')),
        isTrue,
      );
      expect(
        capturedLogs.any((l) => l.contains('Banner load attempted')),
        isTrue,
      );
    });

    test('6. Rejecting consent in EEA form keeps canRequestAds=false and blocks SDK init and all ad requests', () async {
      var sdkInitCalls = 0;
      var bannerLoadCalls = 0;
      var interstitialLoadCalls = 0;

      adMgr.configureForTesting(
        isSupportedPlatform: true,
        isDebugMode: true,
        enableEeaTestGeography: true,
        testDeviceHashedIds: const ['LOGCAT_HASH_01'],
        canRequestAdsFetcher: () async => false,
        consentStatusFetcher: () async => ConsentStatus.obtained,
        privacyOptionsStatusFetcher: () async =>
            PrivacyOptionsRequirementStatus.required,
        requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) =>
            onSuccess(),
        loadAndShowConsentFormRunner: (onDismissed) async {
          onDismissed(null);
        },
        mobileAdsInitializer: () async {
          sdkInitCalls++;
          return _FakeInitStatus();
        },
        bannerLoadExecutor: () => bannerLoadCalls++,
        interstitialLoadExecutor: () => interstitialLoadCalls++,
      );

      await adMgr.initializeAdsIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
      );
      adMgr.preloadBanner();
      adMgr.preloadInterstitial();

      expect(sdkInitCalls, 0);
      expect(bannerLoadCalls, 0);
      expect(interstitialLoadCalls, 0);
      expect(adMgr.isMobileAdsInitialized, isFalse);
      expect(adMgr.canRequestAds, isFalse);
      expect(adMgr.initializationState, AdInitializationState.waitingForConsent);
    });

    test('7. UMP update failure never forces consent or canRequestAds=true', () async {
      var sdkInitCalls = 0;
      var canRequest = false;

      adMgr.configureForTesting(
        isSupportedPlatform: true,
        isDebugMode: true,
        canRequestAdsFetcher: () async => canRequest,
        consentStatusFetcher: () async => ConsentStatus.unknown,
        privacyOptionsStatusFetcher: () async =>
            PrivacyOptionsRequirementStatus.unknown,
        requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) {
          onFailure(FormError(errorCode: 2, message: 'Network unavailable'));
        },
        mobileAdsInitializer: () async {
          sdkInitCalls++;
          return _FakeInitStatus();
        },
      );

      await adMgr.initializeAdsIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
      );

      expect(adMgr.lastConsentInfoUpdateSucceeded, isFalse);
      expect(adMgr.canRequestAds, isFalse);
      expect(adMgr.umpConsentStatus, ConsentStatus.unknown);
      expect(sdkInitCalls, 0);
    });

    test('8. Persisted EEA consent across simulated restart allows init without re-showing form', () async {
      var formCalls = 0;
      var sdkInitCalls = 0;

      // Fresh AdManager state on cold restart, with UMP SDK retaining `obtained`.
      adMgr.configureForTesting(
        isSupportedPlatform: true,
        isDebugMode: true,
        enableEeaTestGeography: true,
        testDeviceHashedIds: const ['LOGCAT_HASH_01'],
        canRequestAdsFetcher: () async => true,
        consentStatusFetcher: () async => ConsentStatus.obtained,
        privacyOptionsStatusFetcher: () async =>
            PrivacyOptionsRequirementStatus.required,
        requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) =>
            onSuccess(),
        loadAndShowConsentFormRunner: (onDismissed) async {
          formCalls++;
          onDismissed(null);
        },
        mobileAdsInitializer: () async {
          sdkInitCalls++;
          return _FakeInitStatus();
        },
        bannerLoadExecutor: () => adMgr.completeBannerLoadForTesting(success: true),
        interstitialLoadExecutor: () =>
            adMgr.completeInterstitialLoadForTesting(success: true),
      );

      await adMgr.initializeAdsIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
      );

      expect(formCalls, 1); // loadAndShowConsentFormIfRequired invoked by UMP
      expect(adMgr.lastConsentFormRequired, isFalse);
      expect(adMgr.lastConsentFormPresented, isFalse);
      expect(sdkInitCalls, 1);
      expect(adMgr.isMobileAdsInitialized, isTrue);
    });

    testWidgets('9. Privacy Options reopening shows form when required and handles consent withdrawal', (tester) async {
      var canRequest = true;
      var status = ConsentStatus.obtained;
      var privacyStatus = PrivacyOptionsRequirementStatus.required;
      var showOptionsCalls = 0;

      adMgr.configureForTesting(
        isSupportedPlatform: true,
        isDebugMode: true,
        canRequestAdsFetcher: () async => canRequest,
        consentStatusFetcher: () async => status,
        privacyOptionsStatusFetcher: () async => privacyStatus,
        requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) =>
            onSuccess(),
        loadAndShowConsentFormRunner: (onDismissed) async => onDismissed(null),
        showPrivacyOptionsFormRunner: (onDismissed) async {
          showOptionsCalls++;
          // User revokes consent in the privacy options dialog.
          canRequest = false;
          status = ConsentStatus.required;
          onDismissed(null);
        },
        mobileAdsInitializer: () async => _FakeInitStatus(),
        bannerLoadExecutor: () => adMgr.completeBannerLoadForTesting(success: true),
        interstitialLoadExecutor: () =>
            adMgr.completeInterstitialLoadForTesting(success: true),
      );

      await adMgr.initializeAdsIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
      );
      adMgr.preloadBanner();
      expect(adMgr.bannerState, BannerState.loaded);

      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: LegalDocumentViewerDialog(
              document: LegalDocument.privacyPolicy,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      var completed = false;
      bool? callbackAvailable;
      String? callbackError;
      await adMgr.showPrivacyOptions(
        onComplete: (available, error) {
          completed = true;
          callbackAvailable = available;
          callbackError = error;
        },
      );
      for (var i = 0; i < 20 && !completed; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }

      expect(completed, isTrue);
      expect(callbackAvailable, isTrue);
      expect(callbackError, isNull);
      expect(showOptionsCalls, 1);
      expect(adMgr.canRequestAds, isFalse);
      expect(adMgr.bannerState, BannerState.idle);
      expect(adMgr.isInterstitialLoaded, isFalse);
    });
  });

  group('Debug-only reset guard & data preservation', () {
    test('10. resetConsentForDiagnostics is strictly blocked in Release/Profile builds', () async {
      var resetCalls = 0;
      adMgr.configureForTesting(
        isSupportedPlatform: true,
        isDebugMode: false, // Simulate Release/Profile build
        consentResetRunner: () async => resetCalls++,
      );

      final result = await adMgr.resetConsentForDiagnostics();

      expect(result, isNotNull);
      expect(result, contains('disabled in non-debug builds'));
      expect(resetCalls, 0);
      expect(adMgr.consentResetThisSession, isFalse);
    });

    test('11. UMP reset in Debug clears only UMP state and preserves Legal 1.2 & Drift SQLite data', () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefsRepo = PreferencesRepository(sp);
      await prefsRepo.completeOnboarding(AppConfig.currentLegalVersion);
      final legalAtBefore = prefsRepo.getAcceptedLegalAt();

      final db = MeowoirsDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftMeowoirsRepository(
        catDao: db.catDao,
        memoryDao: db.memoryDao,
        preferencesRepository: prefsRepo,
      );
      await repo.addCat(
        const Cat(id: 'cat-1', name: 'Mochi', type: CatType.home, createdAt: 10),
      );
      await repo.addMemory(
        const Memory(
          id: 'mem-1',
          catId: 'cat-1',
          catName: 'Mochi',
          catMood: 'happy',
          note: 'Sunbeam nap',
          createdAt: 20,
        ),
      );

      var resetCalls = 0;
      adMgr.configureForTesting(
        isSupportedPlatform: true,
        isDebugMode: true,
        canRequestAdsFetcher: () async => false,
        consentStatusFetcher: () async => ConsentStatus.unknown,
        privacyOptionsStatusFetcher: () async =>
            PrivacyOptionsRequirementStatus.unknown,
        consentResetRunner: () async => resetCalls++,
      );

      final error = await adMgr.resetConsentForDiagnostics();

      expect(error, isNull);
      expect(resetCalls, 1);
      // Legal 1.2, onboarding, and SQLite records remain completely untouched.
      expect(prefsRepo.isOnboardingCompleted(), isTrue);
      expect(
        prefsRepo.hasAcceptedRequiredLegalVersion(AppConfig.currentLegalVersion),
        isTrue,
      );
      expect(prefsRepo.getAcceptedLegalAt(), legalAtBefore);
      expect((await db.select(db.catsTable).get()).length, 1);
      expect((await db.select(db.memoriesTable).get()).length, 1);
    });

    test('12. Production AdMob IDs and manifest configuration remain completely unchanged', () {
      expect(
        AdConfig.productionAppId,
        'ca-app-pub-5877011177866406~4355156867',
      );
      expect(
        AdConfig.productionBannerId,
        'ca-app-pub-5877011177866406/2930394553',
      );
      expect(
        AdConfig.productionInterstitialId,
        'ca-app-pub-5877011177866406/2195897382',
      );
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains(r'${admobAppId}'));
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(gradle, contains(AdConfig.productionAppId));
      expect(gradle, contains(AdConfig.androidTestAppId));
      expect(manifest, contains('MobileAdsInitProvider'));
      expect(manifest, contains('tools:node="remove"'));
    });
  });
}
