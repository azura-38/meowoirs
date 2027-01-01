import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/routing/app_router.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/legal/legal_consent_gate_screen.dart';
import 'package:meowoirs/features/onboarding/onboarding_provider.dart';
import 'package:meowoirs/features/onboarding/onboarding_screen.dart';
import 'package:meowoirs/main.dart' as app_entry;
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:meowoirs/services/crashlytics/crashlytics_service.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingDiagnosticsWritePrefs extends PreferencesRepository {
  _FailingDiagnosticsWritePrefs(super.prefs);

  @override
  Future<void> setDiagnosticsConsentEnabled(bool enabled) async {
    throw StateError('Simulated diagnostics write failure');
  }
}

class _FakeInitStatus implements InitializationStatus {
  @override
  Map<String, AdapterStatus> get adapterStatuses =>
      const <String, AdapterStatus>{};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final crashlytics = CrashlyticsService.instance;
  late FlutterExceptionHandler? savedFlutterOnError;
  late bool Function(Object, StackTrace)? savedPlatformOnError;

  setUp(() {
    AdManager.instance.resetForTesting();
    crashlytics.resetForTesting();
    savedFlutterOnError = FlutterError.onError;
    savedPlatformOnError = PlatformDispatcher.instance.onError;
  });

  tearDown(() {
    AdManager.instance.resetForTesting();
    FlutterError.onError = savedFlutterOnError;
    PlatformDispatcher.instance.onError = savedPlatformOnError;
    crashlytics.resetForTesting();
  });

  group('Group A — Legal Gate & Onboarding partial diagnostics persistence failure', () {
    testWidgets(
      'LegalConsentGateScreen completes legal acceptance and runs RevenueCat & Ads even when diagnostics write fails, keeping diagnostics false & notifying user',
      (tester) async {
        SharedPreferences.setMockInitialValues({'onboarding_completed': true});
        final prefs = await SharedPreferences.getInstance();
        final failingPrefs = _FailingDiagnosticsWritePrefs(prefs);
        addTearDown(failingPrefs.dispose);

        final db = MeowoirsDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = DriftMeowoirsRepository(
          catDao: db.catDao,
          memoryDao: db.memoryDao,
          preferencesRepository: failingPrefs,
        );

        var firebaseInitCount = 0;
        var umpChecks = 0;
        var adsInitCount = 0;
        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: false,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (_) async {},
        );
        AdManager.instance.configureForTesting(
          isSupportedPlatform: true,
          isAdConfigReady: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.notRequired,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) {
            umpChecks++;
            onSuccess();
          },
          loadAndShowConsentFormRunner: (onDismissed) async =>
              onDismissed(null),
          mobileAdsInitializer: () async {
            adsInitCount++;
            return _FakeInitStatus();
          },
          bannerLoadExecutor: () {},
          interstitialLoadExecutor: () {},
        );

        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            preferencesRepositoryProvider.overrideWithValue(failingPrefs),
            repositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(container.dispose);

        var acceptedCalled = false;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: LegalConsentGateScreen(
                onAccepted: () => acceptedCalled = true,
              ),
            ),
          ),
        );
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
        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_diagnostics_checkbox')),
        );
        await tester.tap(
          find.byKey(const Key('legal_consent_diagnostics_checkbox')),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_accept_button')),
        );
        await tester.tap(find.byKey(const Key('legal_consent_accept_button')));
        await tester.pumpAndSettle();

        expect(acceptedCalled, isTrue);
        expect(
          failingPrefs.hasAcceptedRequiredLegalVersion(
            AppConfig.currentLegalVersion,
          ),
          isTrue,
        );
        expect(failingPrefs.isDiagnosticsConsentEnabled(), isFalse);
        expect(firebaseInitCount, 0);
        expect(crashlytics.isInitialized, isFalse);
        expect(umpChecks, 1);
        expect(adsInitCount, 1);
        expect(
          RevenueCatService.instance.state.initializationStatus,
          isNot(RevenueCatInitializationStatus.uninitialized),
        );
        expect(
          find.byKey(const Key('legal_consent_diagnostics_persist_error_snackbar')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('legal_consent_persist_error_snackbar')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'OnboardingScreen completes onboarding + legal consent and runs RevenueCat & Ads even when diagnostics write fails, keeping UI synced false & notifying user',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final failingPrefs = _FailingDiagnosticsWritePrefs(prefs);
        addTearDown(failingPrefs.dispose);

        final db = MeowoirsDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = DriftMeowoirsRepository(
          catDao: db.catDao,
          memoryDao: db.memoryDao,
          preferencesRepository: failingPrefs,
        );

        var firebaseInitCount = 0;
        var umpChecks = 0;
        var adsInitCount = 0;
        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: false,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (_) async {},
        );
        AdManager.instance.configureForTesting(
          isSupportedPlatform: true,
          isAdConfigReady: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.notRequired,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) {
            umpChecks++;
            onSuccess();
          },
          loadAndShowConsentFormRunner: (onDismissed) async =>
              onDismissed(null),
          mobileAdsInitializer: () async {
            adsInitCount++;
            return _FakeInitStatus();
          },
          bannerLoadExecutor: () {},
          interstitialLoadExecutor: () {},
        );

        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            preferencesRepositoryProvider.overrideWithValue(failingPrefs),
            repositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: Consumer(
              builder: (context, ref, _) {
                final router = ref.watch(routerProvider);
                return MaterialApp.router(
                  theme: MeowoirsTheme.lightTheme,
                  locale: const Locale('tr'),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  routerConfig: router,
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('ATLA'));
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

        await tester.ensureVisible(
          find.byKey(const Key('onboarding_start_button')),
        );
        await tester.tap(find.byKey(const Key('onboarding_start_button')));
        await tester.pumpAndSettle();

        expect(
          failingPrefs.hasAcceptedRequiredLegalVersion(
            AppConfig.currentLegalVersion,
          ),
          isTrue,
        );
        expect(failingPrefs.isOnboardingCompleted(), isTrue);
        expect(failingPrefs.isDiagnosticsConsentEnabled(), isFalse);
        expect(
          container.read(onboardingProvider).diagnosticsConsentEnabled,
          isFalse,
        );
        expect(
          container.read(onboardingProvider).hasDiagnosticsPersistenceError,
          isTrue,
        );
        expect(firebaseInitCount, 0);
        expect(umpChecks, 1);
        expect(adsInitCount, 1);
        expect(
          RevenueCatService.instance.state.initializationStatus,
          isNot(RevenueCatInitializationStatus.uninitialized),
        );
        expect(find.byType(OnboardingScreen), findsNothing);
        expect(find.byType(LegalConsentGateScreen), findsNothing);
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(
          find.byKey(const Key('onboarding_diagnostics_persist_error_snackbar')),
          findsOneWidget,
        );
      },
    );
  });

  group('Group B — Concurrency & toggle race conditions', () {
    test(
      'B.1: disabling while setCrashlyticsCollectionEnabled(true) is in flight settles disabled with native cleanup',
      () async {
        var firebaseInitCount = 0;
        final setterCalls = <bool>[];
        var deleteUnsentCount = 0;
        final enableSetterGate = Completer<void>();

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async {
            setterCalls.add(enabled);
            if (enabled && !enableSetterGate.isCompleted) {
              await enableSetterGate.future;
            }
          },
          deleteUnsentReports: () async => deleteUnsentCount++,
        );

        final enableFuture = crashlytics.updateDiagnosticsConsent(
          true,
          hasAcceptedRequiredLegalVersion: true,
        );
        await Future<void>.delayed(Duration.zero);
        expect(firebaseInitCount, 1);
        expect(setterCalls, equals([true]));

        final disableFuture = crashlytics.updateDiagnosticsConsent(false);
        expect(crashlytics.isCollectionEnabled, isFalse);

        enableSetterGate.complete();
        await Future.wait<void>([enableFuture, disableFuture]);

        expect(firebaseInitCount, 1);
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);
        expect(setterCalls, equals([true, false]));
        expect(setterCalls.last, isFalse);
        expect(deleteUnsentCount, 1);
      },
    );

    test(
      'B.2: enabling while deleteUnsentReports() is in flight settles enabled without duplicate Firebase init',
      () async {
        var firebaseInitCount = 0;
        final setterCalls = <bool>[];
        var deleteUnsentCount = 0;
        final deleteGate = Completer<void>();

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
          deleteUnsentReports: () async {
            deleteUnsentCount++;
            await deleteGate.future;
          },
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );
        expect(firebaseInitCount, 1);
        expect(setterCalls, equals([true]));

        final disableFuture = crashlytics.updateDiagnosticsConsent(false);
        await Future<void>.delayed(Duration.zero);
        expect(deleteUnsentCount, 1);
        expect(setterCalls, equals([true, false]));

        final reEnableFuture = crashlytics.updateDiagnosticsConsent(true);
        deleteGate.complete();
        await Future.wait<void>([disableFuture, reEnableFuture]);

        expect(firebaseInitCount, 1);
        expect(crashlytics.isCollectionEnabled, isTrue);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isTrue);
        expect(setterCalls, equals([true, false, true]));
        expect(setterCalls.last, isTrue);
      },
    );

    test(
      'B.3: unawaited rapid true -> false -> true transitions converge cleanly on enabled state',
      () async {
        var firebaseInitCount = 0;
        final setterCalls = <bool>[];
        var deleteUnsentCount = 0;
        final initGate = Completer<void>();

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async {
            firebaseInitCount++;
            await initGate.future;
          },
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
          deleteUnsentReports: () async => deleteUnsentCount++,
        );

        final f1 = crashlytics.updateDiagnosticsConsent(
          true,
          hasAcceptedRequiredLegalVersion: true,
        );
        final f2 = crashlytics.updateDiagnosticsConsent(false);
        final f3 = crashlytics.updateDiagnosticsConsent(true);

        initGate.complete();
        await Future.wait<void>([f1, f2, f3]);

        expect(firebaseInitCount, 1);
        expect(crashlytics.isCollectionEnabled, isTrue);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isTrue);
        expect(setterCalls.last, isTrue);
      },
    );

    test(
      'B.4: unawaited same-turn false -> true -> false transitions converge disabled without enabling collection',
      () async {
        var firebaseInitCount = 0;
        final setterCalls = <bool>[];
        var deleteUnsentCount = 0;
        final initGate = Completer<void>();

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async {
            firebaseInitCount++;
            await initGate.future;
          },
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
          deleteUnsentReports: () async => deleteUnsentCount++,
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: false,
        );

        final fEnable = crashlytics.updateDiagnosticsConsent(true);
        final fDisable = crashlytics.updateDiagnosticsConsent(false);

        initGate.complete();
        await Future.wait<void>([fEnable, fDisable]);

        expect(firebaseInitCount, 1);
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);
        expect(setterCalls.contains(true), isFalse);
        expect(setterCalls, equals([false]));
        expect(deleteUnsentCount, 1);
      },
    );
  });

  group('Group C — Retry after initialization and setter failures', () {
    test(
      'Firebase.initializeApp fails on first attempt, retries cleanly on second, does not duplicate on third, and preserves Drift/Preferences',
      () async {
        var firebaseInitAttempts = 0;
        final setterCalls = <bool>[];

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async {
            firebaseInitAttempts++;
            if (firebaseInitAttempts == 1) {
              throw StateError('Transient Firebase init error');
            }
          },
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
        );

        // Attempt 1 -> fails gracefully
        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );
        expect(firebaseInitAttempts, 1);
        expect(crashlytics.isFirebaseInitialized, isFalse);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(setterCalls, isEmpty);

        // Local DB and Preferences still work while Firebase init failed
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final prefsRepo = PreferencesRepository(prefs);
        addTearDown(prefsRepo.dispose);
        final db = MeowoirsDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = DriftMeowoirsRepository(
          catDao: db.catDao,
          memoryDao: db.memoryDao,
          preferencesRepository: prefsRepo,
        );
        const cat = Cat(
          id: 'cat-retry-1',
          name: 'Duman',
          type: CatType.home,
          createdAt: 1700000010000,
        );
        await repo.addCat(cat);
        await repo.addMemory(
          const Memory(
            id: 'mem-retry-1',
            catId: 'cat-retry-1',
            catName: 'Duman',
            note: 'Safe during retry',
            createdAt: 1700000010001,
          ),
        );
        expect((await repo.getCats().first).length, 1);
        expect((await repo.getMemoriesForCat('cat-retry-1').first).length, 1);

        // Attempt 2 -> succeeds
        await crashlytics.updateDiagnosticsConsent(true);
        expect(firebaseInitAttempts, 2);
        expect(crashlytics.isFirebaseInitialized, isTrue);
        expect(crashlytics.isInitialized, isTrue);
        expect(crashlytics.isCollectionEnabled, isTrue);
        expect(setterCalls, equals([true]));

        // Attempt 3 -> idempotent, no further init or setter calls
        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );
        expect(firebaseInitAttempts, 2);
        expect(setterCalls, equals([true]));
      },
    );

    test(
      'setCrashlyticsCollectionEnabled(true) fails first then succeeds on retry without repeating Firebase.initializeApp',
      () async {
        var firebaseInitCount = 0;
        var setterAttempts = 0;
        final setterCalls = <bool>[];

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async {
            setterAttempts++;
            setterCalls.add(enabled);
            if (setterAttempts == 1 && enabled) {
              throw StateError('Transient setter error');
            }
          },
        );

        // Attempt 1 -> Firebase initializes, setter fails
        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );
        expect(firebaseInitCount, 1);
        expect(crashlytics.isFirebaseInitialized, isTrue);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);

        // Retry -> Firebase.initializeApp MUST NOT be called again
        await crashlytics.updateDiagnosticsConsent(true);
        expect(firebaseInitCount, 1);
        expect(setterCalls, equals([true, true]));
        expect(crashlytics.isInitialized, isTrue);
        expect(crashlytics.isCollectionEnabled, isTrue);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isTrue);
      },
    );
  });

  group('Group D — Error handler lifecycle across repeated toggle cycles', () {
    test(
      'preserves original callbacks, prevents remote errors when off, and re-enables without multiplying handler invocations',
      () async {
        var sentinelFlutterCalls = 0;
        var sentinelPlatformCalls = 0;
        void sentinelFlutterHandler(FlutterErrorDetails details) {
          sentinelFlutterCalls++;
        }

        bool sentinelPlatformHandler(Object error, StackTrace stack) {
          sentinelPlatformCalls++;
          return false;
        }

        FlutterError.onError = sentinelFlutterHandler;
        PlatformDispatcher.instance.onError = sentinelPlatformHandler;

        final remoteFatalReports = <({Object error, String? reason})>[];
        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async {},
          collectionEnabledSetter: (_) async {},
          deleteUnsentReports: () async {},
          errorRecorder: (exception, stack, {reason, required fatal}) async {
            if (fatal) {
              remoteFatalReports.add((error: exception, reason: reason));
            }
          },
        );

        // Cycle 1: Enable
        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );
        FlutterError.onError!(
          FlutterErrorDetails(
            exception: StateError('Cycle 1 widget error'),
            stack: StackTrace.current,
          ),
        );
        PlatformDispatcher.instance.onError!(
          ArgumentError('Cycle 1 async error'),
          StackTrace.current,
        );
        await Future<void>.delayed(Duration.zero);

        expect(remoteFatalReports.length, 2);
        expect(sentinelFlutterCalls, 0);
        expect(sentinelPlatformCalls, 0);

        // Cycle 2: Disable -> sentinels restored, new Dart errors do NOT reach Crashlytics
        await crashlytics.updateDiagnosticsConsent(false);
        expect(identical(FlutterError.onError, sentinelFlutterHandler), isTrue);
        expect(
          identical(
            PlatformDispatcher.instance.onError,
            sentinelPlatformHandler,
          ),
          isTrue,
        );

        FlutterError.onError!(
          FlutterErrorDetails(
            exception: StateError('Disabled widget error'),
            stack: StackTrace.current,
          ),
        );
        PlatformDispatcher.instance.onError!(
          ArgumentError('Disabled async error'),
          StackTrace.current,
        );
        await Future<void>.delayed(Duration.zero);

        expect(sentinelFlutterCalls, 1);
        expect(sentinelPlatformCalls, 1);
        expect(remoteFatalReports.length, 2);

        // Cycle 3: Re-enable -> handlers work cleanly once per error (no duplication)
        await crashlytics.updateDiagnosticsConsent(true);
        FlutterError.onError!(
          FlutterErrorDetails(
            exception: StateError('Cycle 3 widget error'),
            stack: StackTrace.current,
          ),
        );
        PlatformDispatcher.instance.onError!(
          ArgumentError('Cycle 3 async error'),
          StackTrace.current,
        );
        await Future<void>.delayed(Duration.zero);

        expect(remoteFatalReports.length, 4);
        expect(sentinelFlutterCalls, 1);
        expect(sentinelPlatformCalls, 1);

        // Multiple repeated cycles preserve exact original callbacks
        await crashlytics.updateDiagnosticsConsent(false);
        await crashlytics.updateDiagnosticsConsent(true);
        await crashlytics.updateDiagnosticsConsent(false);
        expect(identical(FlutterError.onError, sentinelFlutterHandler), isTrue);
        expect(
          identical(
            PlatformDispatcher.instance.onError,
            sentinelPlatformHandler,
          ),
          isTrue,
        );
      },
    );
  });

  group('Group E — Cold start with diagnosticsConsentEnabled=true & invalid legal consent', () {
    test(
      'startup with diagnosticsConsentEnabled=true and missing or outdated legal version keeps Firebase & Crashlytics off until new legal version accepted',
      () async {
        var firebaseInitCount = 0;
        final setterCalls = <bool>[];
        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: false,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
        );

        // Case E.1: diagnostics_consent_enabled = true, no legal consent
        SharedPreferences.setMockInitialValues({
          'diagnostics_consent_enabled': true,
        });
        final prefsMissing = await SharedPreferences.getInstance();
        final repoMissing = PreferencesRepository(prefsMissing);
        addTearDown(repoMissing.dispose);

        await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
          repoMissing,
        );
        expect(firebaseInitCount, 0);
        expect(setterCalls, isEmpty);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.isCollectionEnabled, isFalse);

        // Even an explicit runtime toggle(true) without valid legal consent stays blocked
        await crashlytics.updateDiagnosticsConsent(true);
        expect(firebaseInitCount, 0);
        expect(setterCalls, isEmpty);

        // Case E.2: diagnostics_consent_enabled = true, outdated legal version 1.3
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': '1.3',
          'accepted_privacy_policy_version': '1.3',
          'accepted_terms_version': '1.3',
          'accepted_legal_at': '2026-11-24T00:00:00.000Z',
          'diagnostics_consent_enabled': true,
        });
        final prefsStale = await SharedPreferences.getInstance();
        final repoStale = PreferencesRepository(prefsStale);
        addTearDown(repoStale.dispose);

        await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
          repoStale,
        );
        expect(firebaseInitCount, 0);
        expect(setterCalls, isEmpty);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.isCollectionEnabled, isFalse);

        // Case E.3: After user accepts Legal Version 1.4, startup enables Crashlytics once
        await repoStale.acceptLegalConsent(
          version: AppConfig.currentLegalVersion,
        );
        await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
          repoStale,
        );
        expect(firebaseInitCount, 1);
        expect(setterCalls, equals([true]));
        expect(crashlytics.isInitialized, isTrue);
        expect(crashlytics.isCollectionEnabled, isTrue);
      },
    );
  });
}
