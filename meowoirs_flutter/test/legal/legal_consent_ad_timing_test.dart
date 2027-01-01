import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/routing/app_router.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/legal/legal_consent_gate_screen.dart';
import 'package:meowoirs/features/onboarding/onboarding_screen.dart';
import 'package:meowoirs/main.dart' as app_entry;
import 'package:meowoirs/services/ads/ad_manager.dart';

class _FakeInitStatus implements InitializationStatus {
  @override
  Map<String, AdapterStatus> get adapterStatuses => const {};
}

class _FailingConsentPreferencesRepository extends PreferencesRepository {
  _FailingConsentPreferencesRepository(super.prefs);

  @override
  Future<void> acceptLegalConsent({
    required String version,
    DateTime? acceptedAt,
  }) async {
    throw StateError('Simulated disk write failure');
  }
}

Widget _createApp({required ProviderContainer container}) {
  return UncontrolledProviderScope(
    container: container,
    child: Consumer(
      builder: (context, ref, _) {
        final router = ref.watch(routerProvider);
        return MaterialApp.router(
          title: 'Meowoirs P1.1 Ad Timing Test',
          debugShowCheckedModeBanner: false,
          theme: MeowoirsTheme.lightTheme,
          darkTheme: MeowoirsTheme.darkTheme,
          locale: const Locale('en'),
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

  final adManager = AdManager.instance;
  late MeowoirsDatabase db;
  late PreferencesRepository prefsRepo;
  late DriftMeowoirsRepository repo;
  late ProviderContainer container;

  late int umpRequestCount;
  late int mobileAdsInitCount;
  late int bannerLoadCount;
  late int interstitialLoadCount;

  void configureAdManagerStubs() {
    adManager.configureForTesting(
      isSupportedPlatform: true,
      canRequestAdsFetcher: () async => true,
      consentStatusFetcher: () async => ConsentStatus.obtained,
      privacyOptionsStatusFetcher: () async =>
          PrivacyOptionsRequirementStatus.notRequired,
      requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) {
        umpRequestCount++;
        onSuccess();
      },
      loadAndShowConsentFormRunner: (onDismissed) async {
        onDismissed(null);
      },
      mobileAdsInitializer: () async {
        mobileAdsInitCount++;
        return _FakeInitStatus();
      },
      bannerLoadExecutor: () {
        bannerLoadCount++;
        adManager.completeBannerLoadForTesting(success: true);
      },
      interstitialLoadExecutor: () {
        interstitialLoadCount++;
        adManager.completeInterstitialLoadForTesting(success: true);
      },
    );
  }

  ProviderContainer buildContainer(PreferencesRepository prefs) {
    return ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        preferencesRepositoryProvider.overrideWithValue(prefs),
        repositoryProvider.overrideWithValue(repo),
      ],
    );
  }

  setUp(() async {
    adManager.resetForTesting();
    umpRequestCount = 0;
    mobileAdsInitCount = 0;
    bannerLoadCount = 0;
    interstitialLoadCount = 0;
    configureAdManagerStubs();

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
    adManager.resetForTesting();
    container.dispose();
    await db.close();
    prefsRepo.dispose();
  });

  group('Phase P1.1 — UMP & AdMob Initialization Gated Behind Legal v1.3', () {
    testWidgets(
      'Scenario 1 — Fresh Install: blocks UMP/AdMob through Onboarding until Page 4 Privacy Policy + Terms v1.3 are accepted, then initializes once',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await app_entry.initializeStartupAdsIfLegallyConsented(prefsRepo);
        await tester.pumpWidget(_createApp(container: container));
        await tester.pumpAndSettle();

        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.byType(LegalConsentGateScreen), findsNothing);
        expect(umpRequestCount, 0);
        expect(mobileAdsInitCount, 0);
        expect(bannerLoadCount, 0);
        expect(interstitialLoadCount, 0);
        expect(adManager.hasStartedConsentFlow, isFalse);
        expect(adManager.isMobileAdsInitialized, isFalse);

        // Skip to Page 4 and accept both documents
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
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('onboarding_start_button')),
        );
        await tester.tap(find.byKey(const Key('onboarding_start_button')));
        await tester.pumpAndSettle();

        expect(prefsRepo.hasAcceptedRequiredLegalVersion('1.2'), isTrue);
        expect(prefsRepo.isOnboardingCompleted(), isTrue);
        expect(umpRequestCount, 1);
        expect(mobileAdsInitCount, 1);
        expect(adManager.hasStartedConsentFlow, isTrue);
        expect(adManager.isMobileAdsInitialized, isTrue);
        expect(find.byType(LegalConsentGateScreen), findsNothing);
        expect(find.byType(OnboardingScreen), findsNothing);
        expect(find.byType(NavigationBar), findsOneWidget);
      },
    );

    testWidgets(
      'Scenario 2 — Existing User With Legal Version 1.2: skips consent gate and initializes ads normally on startup',
      (tester) async {
        await prefsRepo.completeOnboarding('1.2');

        await app_entry.initializeStartupAdsIfLegallyConsented(prefsRepo);
        await tester.pumpWidget(_createApp(container: container));
        await tester.pumpAndSettle();

        expect(find.byType(LegalConsentGateScreen), findsNothing);
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(umpRequestCount, 1);
        expect(mobileAdsInitCount, 1);
        expect(adManager.isMobileAdsInitialized, isTrue);
      },
    );

    testWidgets(
      'Scenario 3 — Existing User With Prior Legal Version 1.4: shows Legal v1.2 gate and blocks UMP/AdMob until acceptance',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': '1.4',
        });
        final sp = await SharedPreferences.getInstance();
        final legacyPrefs = PreferencesRepository(sp);
        addTearDown(legacyPrefs.dispose);
        final legacyContainer = buildContainer(legacyPrefs);
        addTearDown(legacyContainer.dispose);

        await app_entry.initializeStartupAdsIfLegallyConsented(legacyPrefs);
        await tester.pumpWidget(_createApp(container: legacyContainer));
        await tester.pumpAndSettle();

        // Blocked before acceptance
        expect(find.byType(LegalConsentGateScreen), findsOneWidget);
        expect(umpRequestCount, 0);
        expect(mobileAdsInitCount, 0);
        expect(adManager.isMobileAdsInitialized, isFalse);

        // Accept both
        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_privacy_checkbox')),
        );
        await tester.tap(
          find.byKey(const Key('legal_consent_privacy_checkbox')),
        );
        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_terms_checkbox')),
        );
        await tester.tap(find.byKey(const Key('legal_consent_terms_checkbox')));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_accept_button')),
        );
        await tester.tap(find.byKey(const Key('legal_consent_accept_button')));
        await tester.pumpAndSettle();

        expect(legacyPrefs.hasAcceptedRequiredLegalVersion('1.2'), isTrue);
        expect(umpRequestCount, 1);
        expect(mobileAdsInitCount, 1);
        expect(adManager.isMobileAdsInitialized, isTrue);
        expect(find.byType(NavigationBar), findsOneWidget);
      },
    );

    testWidgets(
      'Scenario 4 — Partial Acceptance: keeps Accept & Continue disabled and AdManager blocked',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': '1.1',
        });
        final sp = await SharedPreferences.getInstance();
        final legacyPrefs = PreferencesRepository(sp);
        addTearDown(legacyPrefs.dispose);
        final legacyContainer = buildContainer(legacyPrefs);
        addTearDown(legacyContainer.dispose);

        await app_entry.initializeStartupAdsIfLegallyConsented(legacyPrefs);
        await tester.pumpWidget(_createApp(container: legacyContainer));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_privacy_checkbox')),
        );
        await tester.tap(
          find.byKey(const Key('legal_consent_privacy_checkbox')),
        );
        await tester.pumpAndSettle();

        final acceptBtn = tester.widget<ElevatedButton>(
          find.descendant(
            of: find.byKey(const Key('legal_consent_accept_button')),
            matching: find.byType(ElevatedButton),
          ),
        );
        expect(acceptBtn.onPressed, isNull);
        expect(umpRequestCount, 0);
        expect(mobileAdsInitCount, 0);
        expect(adManager.hasStartedConsentFlow, isFalse);
      },
    );

    testWidgets(
      'Scenario 5 — Consent Persistence Failure: stays legally gated, shows error feedback, and does not initialize ads',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': '1.1',
        });
        final sp = await SharedPreferences.getInstance();
        final failingPrefs = _FailingConsentPreferencesRepository(sp);
        addTearDown(failingPrefs.dispose);
        final failingContainer = buildContainer(failingPrefs);
        addTearDown(failingContainer.dispose);

        await app_entry.initializeStartupAdsIfLegallyConsented(failingPrefs);
        await tester.pumpWidget(_createApp(container: failingContainer));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_privacy_checkbox')),
        );
        await tester.tap(
          find.byKey(const Key('legal_consent_privacy_checkbox')),
        );
        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_terms_checkbox')),
        );
        await tester.tap(find.byKey(const Key('legal_consent_terms_checkbox')));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_accept_button')),
        );
        await tester.tap(find.byKey(const Key('legal_consent_accept_button')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('legal_consent_persist_error_snackbar')),
          findsOneWidget,
        );
        expect(find.byType(LegalConsentGateScreen), findsOneWidget);
        expect(failingPrefs.hasAcceptedRequiredLegalVersion('1.2'), isFalse);
        expect(umpRequestCount, 0);
        expect(mobileAdsInitCount, 0);
        expect(adManager.hasStartedConsentFlow, isFalse);

        // Retry button remains enabled
        final retryBtn = tester.widget<ElevatedButton>(
          find.descendant(
            of: find.byKey(const Key('legal_consent_accept_button')),
            matching: find.byType(ElevatedButton),
          ),
        );
        expect(retryBtn.onPressed, isNotNull);
      },
    );

    test(
      'Scenario 6 — Initialization Duplication: concurrent and sequential calls execute UMP and MobileAds init at most once',
      () async {
        final consentCompleter = Completer<void>();
        adManager.configureForTesting(
          isSupportedPlatform: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.notRequired,
          requestConsentInfoUpdateRunner: (params, onSuccess, onFailure) {
            umpRequestCount++;
            consentCompleter.future.then((_) => onSuccess());
          },
          loadAndShowConsentFormRunner: (onDismissed) async {
            onDismissed(null);
          },
          mobileAdsInitializer: () async {
            mobileAdsInitCount++;
            return _FakeInitStatus();
          },
          bannerLoadExecutor: () {
            bannerLoadCount++;
            adManager.completeBannerLoadForTesting(success: true);
          },
          interstitialLoadExecutor: () {
            interstitialLoadCount++;
            adManager.completeInterstitialLoadForTesting(success: true);
          },
        );

        await prefsRepo.acceptLegalConsent(version: '1.2');

        // Concurrent calls (e.g. startup + legal acceptance overlap)
        final f1 = app_entry.initializeStartupAdsIfLegallyConsented(prefsRepo);
        final f2 = adManager.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );
        final f3 = adManager.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );

        consentCompleter.complete();
        await Future.wait([f1, f2, f3]);

        // Sequential calls afterward
        await app_entry.initializeStartupAdsIfLegallyConsented(prefsRepo);
        await adManager.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
        );

        expect(umpRequestCount, 1);
        expect(mobileAdsInitCount, 1);
        expect(adManager.isMobileAdsInitialized, isTrue);
      },
    );
  });
}
