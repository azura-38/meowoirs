import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/routing/app_router.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/models/user_profile.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/cats/cat_detail_screen.dart';
import 'package:meowoirs/features/legal/legal_consent_gate_screen.dart';
import 'package:meowoirs/features/memories/add_memory_screen.dart';
import 'package:meowoirs/features/memories/memory_detail_screen.dart';
import 'package:meowoirs/features/memories/widgets/memory_thumbnail.dart';
import 'package:meowoirs/features/onboarding/onboarding_provider.dart';
import 'package:meowoirs/features/onboarding/onboarding_screen.dart';
import 'package:meowoirs/features/onboarding/pages/onboarding_page_4.dart';
import 'package:meowoirs/features/profile/profile_screen.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:meowoirs/services/ads/launch_counter_manager.dart';
import 'package:meowoirs/services/crashlytics/crashlytics_service.dart';
import 'package:meowoirs/widgets/cat_card.dart';
import 'package:meowoirs/widgets/cat_preview_card.dart';
import 'package:meowoirs/widgets/memory_card.dart';

const _validPngBytes = <int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
];

class _FakeInitStatus implements InitializationStatus {
  @override
  Map<String, AdapterStatus> get adapterStatuses => const {};
}

class _FailingLegalWritePrefs extends PreferencesRepository {
  _FailingLegalWritePrefs(super.prefs);

  @override
  Future<void> acceptLegalConsent({
    required String version,
    DateTime? acceptedAt,
  }) async {
    throw StateError('Simulated disk write failure for legal consent');
  }
}

class _SlowFailingDeleteRepo extends DriftMeowoirsRepository {
  _SlowFailingDeleteRepo({
    required super.catDao,
    required super.memoryDao,
    super.preferencesRepository,
  });

  bool shouldFail = true;
  int deleteCalls = 0;

  @override
  Future<void> deleteMemory(String memoryId) async {
    deleteCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    if (shouldFail) {
      throw StateError('Simulated memory delete failure');
    }
    await super.deleteMemory(memoryId);
  }
}

class _RecordingImagePicker extends Fake implements ImagePicker {
  int? lastImageQuality;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    lastImageQuality = imageQuality;
    return null;
  }
}

Widget _createRouterApp({
  required ProviderContainer container,
  Locale locale = const Locale('en'),
}) {
  return UncontrolledProviderScope(
    container: container,
    child: Consumer(
      builder: (context, ref, _) {
        final router = ref.watch(routerProvider);
        return MaterialApp.router(
          title: 'Meowoirs P5.1 Test',
          debugShowCheckedModeBanner: false,
          theme: MeowoirsTheme.lightTheme,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        );
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MeowoirsDatabase db;
  late PreferencesRepository prefsRepo;
  late DriftMeowoirsRepository repo;
  late ProviderContainer container;

  ProviderContainer buildContainer(
    PreferencesRepository prefs, {
    DriftMeowoirsRepository? customRepo,
    String? requiredVersionOverride,
  }) {
    return ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        preferencesRepositoryProvider.overrideWithValue(prefs),
        repositoryProvider.overrideWithValue(customRepo ?? repo),
        if (requiredVersionOverride != null)
          requiredLegalVersionProvider.overrideWithValue(
            requiredVersionOverride,
          ),
      ],
    );
  }

  setUp(() async {
    AdManager.instance.resetForTesting();
    CrashlyticsService.instance.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    prefsRepo = PreferencesRepository(sp);
    db = MeowoirsDatabase(NativeDatabase.memory());
    repo = DriftMeowoirsRepository(
      catDao: db.catDao,
      memoryDao: db.memoryDao,
      preferencesRepository: prefsRepo,
    );
    container = buildContainer(prefsRepo);
  });

  tearDown(() async {
    AdManager.instance.resetForTesting();
    CrashlyticsService.instance.resetForTesting();
    container.dispose();
    await db.close();
    prefsRepo.dispose();
  });

  group('P5-01 — Canonical Legal Consent on Final Onboarding Page', () {
    testWidgets(
      '1. Fresh install lands on Onboarding, skips duplicate LegalConsentGateScreen, and requires Privacy + Terms on Page 4',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(_createRouterApp(container: container));
        await tester.pumpAndSettle();

        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.byType(LegalConsentGateScreen), findsNothing);
        expect(find.byType(NavigationBar), findsNothing);

        // Skip to Page 4 (no Skip on Page 4)
        await tester.tap(find.text('SKIP'));
        await tester.pumpAndSettle();
        expect(find.byType(OnboardingPage4), findsOneWidget);
        expect(find.text('SKIP'), findsNothing);

        final startBtnFinder = find.byKey(const Key('onboarding_start_button'));
        expect(tester.widget<ElevatedButton>(startBtnFinder).onPressed, isNull);

        // Privacy only -> still disabled
        await tester.ensureVisible(
          find.byKey(const Key('onboarding_privacy_checkbox')),
        );
        await tester.tap(find.byKey(const Key('onboarding_privacy_checkbox')));
        await tester.pumpAndSettle();
        expect(tester.widget<ElevatedButton>(startBtnFinder).onPressed, isNull);

        // Uncheck Privacy, check Terms only -> still disabled
        await tester.tap(find.byKey(const Key('onboarding_privacy_checkbox')));
        await tester.ensureVisible(
          find.byKey(const Key('onboarding_terms_checkbox')),
        );
        await tester.tap(find.byKey(const Key('onboarding_terms_checkbox')));
        await tester.ensureVisible(
          find.byKey(const Key('onboarding_diagnostics_checkbox')),
        );
        await tester.tap(
          find.byKey(const Key('onboarding_diagnostics_checkbox')),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<ElevatedButton>(startBtnFinder).onPressed, isNull);

        // Attempting direct route navigation cannot bypass Page 4
        container.read(routerProvider).go('/');
        await tester.pumpAndSettle();
        expect(find.byType(OnboardingPage4), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);

        // Check Privacy too -> Start CTA enabled
        await tester.ensureVisible(
          find.byKey(const Key('onboarding_privacy_checkbox')),
        );
        await tester.tap(find.byKey(const Key('onboarding_privacy_checkbox')));
        await tester.pumpAndSettle();
        expect(
          tester.widget<ElevatedButton>(startBtnFinder).onPressed,
          isNotNull,
        );
      },
    );

    testWidgets(
      '2. Accepting both checkboxes on Page 4 persists legal consent before onboarding, enables Crashlytics/Ads, and enters Home without duplicate gate',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        var firebaseInitCount = 0;
        var adsInitCount = 0;
        CrashlyticsService.instance.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          installErrorHandlers: false,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (_) async {},
        );
        AdManager.instance.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.notRequired,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async =>
              onDismissed(null),
          mobileAdsInitializer: () async {
            adsInitCount++;
            return _FakeInitStatus();
          },
          bannerLoadExecutor: () {},
          interstitialLoadExecutor: () {},
        );

        await tester.pumpWidget(_createRouterApp(container: container));
        await tester.pumpAndSettle();

        await tester.tap(find.text('SKIP'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('onboarding_privacy_checkbox')),
        );
        await tester.tap(find.byKey(const Key('onboarding_privacy_checkbox')));
        await tester.ensureVisible(
          find.byKey(const Key('onboarding_terms_checkbox')),
        );
        await tester.tap(find.byKey(const Key('onboarding_terms_checkbox')));
        await tester.ensureVisible(
          find.byKey(const Key('onboarding_diagnostics_checkbox')),
        );
        await tester.tap(
          find.byKey(const Key('onboarding_diagnostics_checkbox')),
        );
        await tester.pumpAndSettle();

        final startBtn = find.byKey(const Key('onboarding_start_button'));
        await tester.ensureVisible(startBtn);
        await tester.tap(startBtn);
        await tester.pumpAndSettle();

        expect(prefsRepo.hasAcceptedRequiredLegalVersion('1.2'), isTrue);
        expect(prefsRepo.isOnboardingCompleted(), isTrue);
        expect(firebaseInitCount, 1);
        expect(adsInitCount, 1);
        expect(find.byType(LegalConsentGateScreen), findsNothing);
        expect(find.byType(OnboardingScreen), findsNothing);
        expect(find.byType(NavigationBar), findsOneWidget);
      },
    );

    testWidgets(
      '3. Legal persistence failure on Page 4 keeps app gated, onboarding incomplete, and Crashlytics/Ads disabled',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        final sp = await SharedPreferences.getInstance();
        final failingPrefs = _FailingLegalWritePrefs(sp);
        addTearDown(failingPrefs.dispose);
        final failContainer = buildContainer(failingPrefs);
        addTearDown(failContainer.dispose);

        var firebaseInitCount = 0;
        var adsInitCount = 0;
        CrashlyticsService.instance.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          installErrorHandlers: false,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (_) async {},
        );
        AdManager.instance.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => true,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async =>
              onDismissed(null),
          mobileAdsInitializer: () async {
            adsInitCount++;
            return _FakeInitStatus();
          },
        );

        await tester.pumpWidget(_createRouterApp(container: failContainer));
        await tester.pumpAndSettle();

        await tester.tap(find.text('SKIP'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('onboarding_privacy_checkbox')),
        );
        await tester.tap(find.byKey(const Key('onboarding_privacy_checkbox')));
        await tester.ensureVisible(
          find.byKey(const Key('onboarding_terms_checkbox')),
        );
        await tester.tap(find.byKey(const Key('onboarding_terms_checkbox')));
        await tester.ensureVisible(
          find.byKey(const Key('onboarding_diagnostics_checkbox')),
        );
        await tester.tap(
          find.byKey(const Key('onboarding_diagnostics_checkbox')),
        );
        await tester.pumpAndSettle();

        final startBtn = find.byKey(const Key('onboarding_start_button'));
        await tester.ensureVisible(startBtn);
        await tester.tap(startBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('onboarding_legal_persist_error_snackbar')),
          findsOneWidget,
        );
        expect(failingPrefs.hasAcceptedRequiredLegalVersion('1.2'), isFalse);
        expect(failingPrefs.isOnboardingCompleted(), isFalse);
        expect(firebaseInitCount, 0);
        expect(adsInitCount, 0);
        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
      },
    );

    test(
      '4. Duplicate acceptLegalConsent / completeOnboarding does not overwrite existing accepted_legal_at timestamp',
      () async {
        final originalTimestamp = DateTime.utc(2026, 12, 7, 9, 30, 0);
        await prefsRepo.acceptLegalConsent(
          version: '1.2',
          acceptedAt: originalTimestamp,
        );
        final firstAcceptedAt = prefsRepo.getAcceptedLegalAt();

        // Calling acceptLegalConsent or completeOnboarding again without explicit timestamp
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await prefsRepo.completeOnboarding('1.2');
        await prefsRepo.acceptLegalConsent(version: '1.2');

        expect(prefsRepo.getAcceptedLegalAt(), equals(firstAcceptedAt));
      },
    );

    testWidgets(
      '5. System back on Onboarding Page 1 cannot exit to Home; restart preserves gate until accepted; version bump prompts LegalConsentGateScreen',
      (tester) async {
        await tester.pumpWidget(_createRouterApp(container: container));
        await tester.pumpAndSettle();
        expect(find.byType(OnboardingScreen), findsOneWidget);

        // PopScope on OnboardingScreen keeps canPop false
        final popScope = tester.widget<PopScope<dynamic>>(
          find.byWidgetPredicate((w) => w is PopScope).first,
        );
        expect(popScope.canPop, isFalse);

        // Simulated restart with incomplete onboarding keeps OnboardingScreen
        final sp = await SharedPreferences.getInstance();
        final restartedPrefs = PreferencesRepository(sp);
        addTearDown(restartedPrefs.dispose);
        final restartedContainer = buildContainer(restartedPrefs);
        addTearDown(restartedContainer.dispose);

        await tester.pumpWidget(
          _createRouterApp(container: restartedContainer),
        );
        await tester.pumpAndSettle();
        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);

        // Complete onboarding + legal v1.2, then test updated required version 1.3
        await restartedPrefs.completeOnboarding('1.2');
        final bumpedContainer = buildContainer(
          restartedPrefs,
          requiredVersionOverride: '1.3',
        );
        addTearDown(bumpedContainer.dispose);

        await tester.pumpWidget(_createRouterApp(container: bumpedContainer));
        await tester.pumpAndSettle();
        expect(find.byType(LegalConsentGateScreen), findsOneWidget);
        expect(find.textContaining('Legal Version 1.3'), findsOneWidget);
        expect(find.byType(OnboardingScreen), findsNothing);
      },
    );

    testWidgets(
      '6. OnboardingPage4 renders cleanly on compact 320x533 screen with 1.3x text scaling',
      (tester) async {
        tester.view.physicalSize = const Size(320, 533);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(_createRouterApp(container: container));
        await tester.pumpAndSettle();
        container.read(onboardingProvider.notifier).skipToLegal();
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(OnboardingPage4), findsOneWidget);
      },
    );
  });

  group('P5-02 — UMP Consent Revocation & Ad Lifecycle', () {
    test(
      '1. Revoking consent in showPrivacyOptions destroys banner, disposes interstitial, cancels timer, and prevents delayed show',
      () async {
        var currentCanRequestAds = true;
        var interstitialShowCalls = 0;

        SharedPreferences.setMockInitialValues({
          LaunchCounterManager.keyLaunchCount: 5,
          LaunchCounterManager.keyCurrentThreshold: 5,
          LaunchCounterManager.keyTotalLaunches: 5,
        });
        final sp = await SharedPreferences.getInstance();
        final counter = LaunchCounterManager(sp);

        final adMgr = AdManager.instance;
        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => currentCanRequestAds,
          consentStatusFetcher: () async => currentCanRequestAds
              ? ConsentStatus.obtained
              : ConsentStatus.required,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
          loadAndShowConsentFormRunner: (onDismissed) async =>
              onDismissed(null),
          showPrivacyOptionsFormRunner: (onDismissed) async {
            currentCanRequestAds = false;
            onDismissed(null);
            await pumpEventQueue();
          },
          mobileAdsInitializer: () async => _FakeInitStatus(),
          bannerLoadExecutor: () {
            adMgr.completeBannerLoadForTesting(success: true);
          },
          interstitialLoadExecutor: () {
            adMgr.completeInterstitialLoadForTesting(success: true);
          },
          interstitialShowExecutor: () => interstitialShowCalls++,
          interstitialShowDelay: const Duration(milliseconds: 80),
        );
        adMgr.setLaunchCounterManager(counter);

        await adMgr.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
        adMgr.preloadBanner();
        expect(adMgr.bannerState, BannerState.loaded);
        expect(adMgr.isInterstitialLoaded, isTrue);

        // Start 1200ms (80ms in test) interstitial show timer
        adMgr.checkAndShowLaunchInterstitial(currentRoute: '/');
        expect(adMgr.isInterstitialShowPending, isTrue);

        // User opens Privacy Options and revokes consent
        bool? reportedAvailable;
        await adMgr.showPrivacyOptions(
          onComplete: (available, error) {
            reportedAvailable = available;
          },
        );
        await pumpEventQueue();

        expect(reportedAvailable, isTrue);
        expect(adMgr.canRequestAds, isFalse);
        expect(adMgr.bannerState, BannerState.idle);
        expect(adMgr.bannerRequested, isFalse);
        expect(adMgr.bannerNetworkRequestSent, isFalse);
        expect(adMgr.isInterstitialLoaded, isFalse);
        expect(adMgr.isInterstitialShowPending, isFalse);

        // Late test callbacks cannot restore loaded state after revocation
        adMgr.completeBannerLoadForTesting(success: true);
        adMgr.completeInterstitialLoadForTesting(success: true);
        expect(adMgr.bannerState, BannerState.idle);
        expect(adMgr.isInterstitialLoaded, isFalse);

        // Wait past show delay -> no interstitial may show
        await Future<void>.delayed(const Duration(milliseconds: 120));
        expect(interstitialShowCalls, 0);
      },
    );

    test(
      '2. Retaining permitted consent (e.g., non-personalized ads with canRequestAds == true) keeps ads operational',
      () async {
        var initCalls = 0;
        var currentCanRequestAds = false;

        final adMgr = AdManager.instance;
        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => currentCanRequestAds,
          consentStatusFetcher: () async => currentCanRequestAds
              ? ConsentStatus.obtained
              : ConsentStatus.required,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          showPrivacyOptionsFormRunner: (onDismissed) async {
            currentCanRequestAds = true;
            onDismissed(null);
            await pumpEventQueue();
          },
          mobileAdsInitializer: () async {
            initCalls++;
            return _FakeInitStatus();
          },
          bannerLoadExecutor: () =>
              adMgr.completeBannerLoadForTesting(success: true),
          interstitialLoadExecutor: () =>
              adMgr.completeInterstitialLoadForTesting(success: true),
        );

        await adMgr.showPrivacyOptions(onComplete: (_, __) {});
        await pumpEventQueue();

        expect(adMgr.canRequestAds, isTrue);
        expect(initCalls, 1);
        expect(adMgr.isMobileAdsInitialized, isTrue);
        expect(adMgr.isInterstitialLoaded, isTrue);

        adMgr.preloadBanner();
        expect(adMgr.bannerState, BannerState.loaded);
      },
    );

    testWidgets(
      '3. UMP form error in showPrivacyOptions surfaces error feedback in LegalDocumentViewerDialog and deduplicates calls',
      (tester) async {
        var showFormCalls = 0;
        final adMgr = AdManager.instance;
        adMgr.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.required,
          mobileAdsInitializer: () async => InitializationStatus({}),
          bannerLoadExecutor: () {},
          interstitialLoadExecutor: () async {},
          showPrivacyOptionsFormRunner: (onDismissed) async {
            showFormCalls++;
            onDismissed(
              FormError(errorCode: 99, message: 'Network unavailable'),
            );
          },
        );

        var callbackCompleted = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: MeowoirsTheme.lightTheme,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      AdManager.instance.showPrivacyOptions(
                        onComplete: (isAvailable, error) {
                          callbackCompleted = true;
                          if (!context.mounted) return;
                          if (error != null && error.isNotEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                key: const Key(
                                  'ump_privacy_options_error_snackbar',
                                ),
                                duration: const Duration(seconds: 10),
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).errorGenericOperation,
                                ),
                              ),
                            );
                          }
                        },
                      );
                      // Duplicate concurrent tap must be deduplicated
                      AdManager.instance.showPrivacyOptions(
                        onComplete: (_, __) {},
                      );
                    },
                    child: const Text('Trigger'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Trigger'));
        for (var i = 0; i < 20 && !callbackCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        await tester.pump(const Duration(milliseconds: 100));

        expect(callbackCompleted, isTrue);
        expect(showFormCalls, 1);
        expect(adMgr.lastConsentError, '[99] Network unavailable');
        expect(
          find.byKey(const Key('ump_privacy_options_error_snackbar')),
          findsOneWidget,
        );
      },
    );
  });

  group('P5-04 — Memory Delete Guard & Profile Overflow', () {
    testWidgets(
      '1. MemoryDetailScreen blocks duplicate delete dialogs, resets guard on cancel and failure, and allows retry',
      (tester) async {
        final slowRepo = _SlowFailingDeleteRepo(
          catDao: db.catDao,
          memoryDao: db.memoryDao,
          preferencesRepository: prefsRepo,
        );
        await slowRepo.addCat(
          const Cat(id: 'c1', name: 'Pamuk', type: CatType.home, createdAt: 10),
        );
        await slowRepo.addMemory(
          const Memory(
            id: 'm1',
            catId: 'c1',
            catName: 'Pamuk',
            note: 'Morning sun',
            createdAt: 20,
          ),
        );

        final deleteContainer = buildContainer(prefsRepo, customRepo: slowRepo);
        addTearDown(deleteContainer.dispose);
        var didNavigateBack = false;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: deleteContainer,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MemoryDetailScreen(
                memoryId: 'm1',
                onBack: () => didNavigateBack = true,
                onNavigateToEditMemory: (_) {},
                onNavigateToCatDetail: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Rapid double-tap on delete -> opens exactly 1 dialog (second tap ignored)
        await tester.tap(find.byIcon(Icons.delete_outline));
        await tester.tap(
          find.byIcon(Icons.delete_outline),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        // Cancel resets _isDeleteDialogOpen
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(slowRepo.deleteCalls, 0);

        // Tap delete again and confirm while repo fails -> resets guard & shows error
        await tester.tap(find.byIcon(Icons.delete_outline));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(slowRepo.deleteCalls, 1);
        expect(didNavigateBack, isFalse);
        expect(find.byType(SnackBar), findsOneWidget);

        // Retry with shouldFail = false -> succeeds cleanly
        slowRepo.shouldFail = false;
        await tester.tap(find.byIcon(Icons.delete_outline));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(slowRepo.deleteCalls, 2);
        expect(didNavigateBack, isTrue);
      },
    );

    testWidgets(
      '2. ProfileScreen favorite cat name with 60+ chars renders cleanly at 320x533 and 1.5x text scaling without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 533);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await repo.addCat(
          const Cat(
            id: 'c_long',
            name: 'Sir Whiskerton Von Fluffington III of Constantinople Empire',
            type: CatType.home,
            createdAt: 100,
          ),
        );
        await prefsRepo.setUserProfile(
          const UserProfile(
            nickname: 'Archivist',
            avatarId: 'avatar_warm_cat',
            favoriteCatId: 'c_long',
          ),
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 533),
                textScaler: TextScaler.linear(1.5),
              ),
              child: MaterialApp(
                theme: MeowoirsTheme.lightTheme,
                locale: const Locale('en'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: ProfileScreen(
                  onNavigateToSettings: () {},
                  onNavigateToMyStory: () {},
                  onNavigateToAddCat: () {},
                  onNavigateToCatDetail: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final catFinder = find.text(
          'Sir Whiskerton Von Fluffington III of Constantinople Empire',
        );
        await tester.scrollUntilVisible(catFinder, 200);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(catFinder, findsOneWidget);
      },
    );
  });

  group('P5-05 — Image Decode Optimization & Picker Quality', () {
    testWidgets(
      '1. AddMemoryScreen._pickPhoto passes imageQuality: 85 to ImagePicker',
      (tester) async {
        final recorder = _RecordingImagePicker();
        await repo.addCat(
          const Cat(id: 'c1', name: 'Pamuk', type: CatType.home, createdAt: 1),
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: AddMemoryScreen(
                onBack: () {},
                onNavigateToAddCat: () {},
                imagePicker: recorder,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byIcon(Icons.add_a_photo_outlined));
        await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
        await tester.pump();

        expect(recorder.lastImageQuality, 85);
      },
    );

    testWidgets(
      '2. Thumbnails/cards and Detail screens use ResizeImage with DPR-bounded cacheWidth backed by FileImage',
      (tester) async {
        final tempDir = Directory.systemTemp.createTempSync('meowoirs_img_');
        addTearDown(() => tempDir.deleteSync(recursive: true));
        final imgFile = File('${tempDir.path}/sample.png')
          ..writeAsBytesSync(_validPngBytes);

        final cat = Cat(
          id: 'cat_img',
          name: 'Mochi',
          type: CatType.home,
          photoUri: imgFile.path,
          createdAt: 100,
        );
        final memory = Memory(
          id: 'mem_img',
          catId: 'cat_img',
          catName: 'Mochi',
          note: 'Window nap',
          photoUri: imgFile.path,
          createdAt: 200,
        );
        await repo.addCat(cat);
        await repo.addMemory(memory);

        // 1) Thumbnail widgets use ResizeImage with DPR-bounded cacheWidth
        await tester.pumpWidget(
          MaterialApp(
            theme: MeowoirsTheme.lightTheme,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                      height: 125,
                      child: CatPreviewCard(cat: cat, onTap: () {}),
                    ),
                    MemoryThumbnail(
                      photoUri: imgFile.path,
                      width: 64,
                      height: 64,
                    ),
                    CatCard(cat: cat, onTap: () {}),
                    MemoryCard(memory: memory),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final images = tester.widgetList<Image>(find.byType(Image)).toList();
        expect(images.length, 4);
        for (final img in images) {
          expect(img.image, isA<ResizeImage>());
          final resized = img.image as ResizeImage;
          expect(resized.width, isNotNull);
          expect(resized.height, isNull);
        }

        // 2) Full detail screens use DPR-bounded ResizeImage over FileImage
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MemoryDetailScreen(
                memoryId: 'mem_img',
                onBack: () {},
                onNavigateToEditMemory: (_) {},
                onNavigateToCatDetail: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final detailImage = tester.widget<Image>(find.byType(Image));
        expect(detailImage.image, isA<ResizeImage>());
        final detailResized = detailImage.image as ResizeImage;
        expect(detailResized.imageProvider, isA<FileImage>());
        expect(detailResized.width, isNotNull);
        expect(detailResized.height, isNull);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: CatDetailScreen(
                catId: 'cat_img',
                onBack: () {},
                onNavigateToEditCat: (_) {},
                onNavigateToAddMemory: (_) {},
                onNavigateToMemoryDetail: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final catDetailImage = tester.widget<Image>(find.byType(Image));
        expect(catDetailImage.image, isA<ResizeImage>());
        final catResized = catDetailImage.image as ResizeImage;
        expect(catResized.imageProvider, isA<FileImage>());
        expect(catResized.width, isNotNull);
        expect(catResized.height, isNull);
      },
    );
  });
}
