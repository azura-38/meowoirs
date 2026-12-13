import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/legal/legal_consent_gate_screen.dart';
import 'package:meowoirs/features/legal/legal_document.dart';
import 'package:meowoirs/features/onboarding/onboarding_screen.dart';
import 'package:meowoirs/features/settings/settings_screen.dart';
import 'package:meowoirs/main.dart' as app_entry;
import 'package:meowoirs/services/crashlytics/crashlytics_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingDiagnosticsPreferencesRepository extends PreferencesRepository {
  _FailingDiagnosticsPreferencesRepository(super.prefs);

  @override
  Future<void> setDiagnosticsConsentEnabled(bool enabled) async {
    throw StateError('Simulated SharedPreferences write failure');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final crashlytics = CrashlyticsService.instance;
  late FlutterExceptionHandler? savedFlutterOnError;
  late bool Function(Object, StackTrace)? savedPlatformOnError;

  setUp(() {
    crashlytics.resetForTesting();
    savedFlutterOnError = FlutterError.onError;
    savedPlatformOnError = PlatformDispatcher.instance.onError;
  });

  tearDown(() {
    FlutterError.onError = savedFlutterOnError;
    PlatformDispatcher.instance.onError = savedPlatformOnError;
    crashlytics.resetForTesting();
  });

  group('Preference defaults, persistence & independence', () {
    test('fresh install defaults diagnosticsConsentEnabled to false', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final prefsRepo = PreferencesRepository(prefs);
      addTearDown(prefsRepo.dispose);

      expect(prefsRepo.isDiagnosticsConsentEnabled(), isFalse);
      expect(prefsRepo.diagnosticsConsentEnabled, isFalse);
    });

    test(
      'existing user with historical legal acceptance defaults to false until opted in',
      () async {
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': AppConfig.currentLegalVersion,
          'accepted_privacy_policy_version': AppConfig.currentLegalVersion,
          'accepted_terms_version': AppConfig.currentLegalVersion,
          'accepted_legal_at': '2026-12-07T00:00:00.000Z',
        });
        final prefs = await SharedPreferences.getInstance();
        final prefsRepo = PreferencesRepository(prefs);
        addTearDown(prefsRepo.dispose);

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

        await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
          prefsRepo,
        );

        expect(prefsRepo.isDiagnosticsConsentEnabled(), isFalse);
        expect(firebaseInitCount, 0);
        expect(setterCalls, isEmpty);
        expect(crashlytics.isFirebaseInitialized, isFalse);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.isCollectionEnabled, isFalse);
      },
    );

    test(
      'diagnosticsConsentEnabled persists across restart and stays independent of clearLegalConsent',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final repo1 = PreferencesRepository(prefs);

        await repo1.acceptLegalConsent(version: AppConfig.currentLegalVersion);
        await repo1.setDiagnosticsConsentEnabled(true);
        await repo1.clearLegalConsent();
        repo1.dispose();

        final freshPrefs = await SharedPreferences.getInstance();
        final repo2 = PreferencesRepository(freshPrefs);
        addTearDown(repo2.dispose);

        expect(
          repo2.hasAcceptedRequiredLegalVersion(AppConfig.currentLegalVersion),
          isFalse,
        );
        expect(repo2.isDiagnosticsConsentEnabled(), isTrue);

        await repo2.setDiagnosticsConsentEnabled(false);
        expect(repo2.isDiagnosticsConsentEnabled(), isFalse);
      },
    );
  });

  group('CrashlyticsService optional diagnostics gate & runtime revocation', () {
    test(
      'legal accepted + diagnostics true starts Crashlytics in Release; Debug/Profile stay disabled',
      () async {
        for (final mode in [
          (debug: true, profile: false, release: false, expectInit: false),
          (debug: false, profile: true, release: false, expectInit: false),
          (debug: false, profile: false, release: true, expectInit: true),
        ]) {
          crashlytics.resetForTesting();
          var firebaseInitCount = 0;
          final setterCalls = <bool>[];

          crashlytics.configureForTesting(
            isSupportedPlatform: true,
            isDebugMode: mode.debug,
            isProfileMode: mode.profile,
            isReleaseMode: mode.release,
            installErrorHandlers: false,
            firebaseInitializer: () async => firebaseInitCount++,
            collectionEnabledSetter: (enabled) async =>
                setterCalls.add(enabled),
          );

          await crashlytics.enableCollectionIfLegallyConsented(
            hasAcceptedRequiredLegalVersion: true,
            diagnosticsConsentEnabled: true,
          );

          if (mode.expectInit) {
            expect(firebaseInitCount, 1);
            expect(setterCalls, equals([true]));
            expect(crashlytics.isInitialized, isTrue);
            expect(crashlytics.isCollectionEnabled, isTrue);
          } else {
            expect(firebaseInitCount, 0);
            expect(setterCalls, equals([false]));
            expect(crashlytics.isInitialized, isFalse);
            expect(crashlytics.isCollectionEnabled, isFalse);
          }
        }
      },
    );

    test(
      'toggling true -> false stops outgoing reports, calls setCrashlyticsCollectionEnabled(false), calls deleteUnsentReports(), and restores original error handlers',
      () async {
        void sentinelFlutterHandler(FlutterErrorDetails details) {}
        bool sentinelPlatformHandler(Object error, StackTrace stack) => false;
        FlutterError.onError = sentinelFlutterHandler;
        PlatformDispatcher.instance.onError = sentinelPlatformHandler;

        var firebaseInitCount = 0;
        final setterCalls = <bool>[];
        var deleteUnsentCount = 0;
        final recordedRemote = <Object>[];

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
          deleteUnsentReports: () async => deleteUnsentCount++,
          errorRecorder: (exception, stack, {reason, required fatal}) async {
            recordedRemote.add(exception);
          },
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );

        expect(firebaseInitCount, 1);
        expect(setterCalls, equals([true]));
        expect(crashlytics.isCollectionEnabled, isTrue);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isTrue);
        expect(
          identical(FlutterError.onError, sentinelFlutterHandler),
          isFalse,
        );

        await crashlytics.recordNonFatal(
          Exception('Report while enabled'),
          StackTrace.current,
          reason: 'Enabled report',
        );
        expect(recordedRemote.length, 1);

        // Turn OFF diagnostics consent
        await crashlytics.updateDiagnosticsConsent(false);

        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);
        expect(identical(FlutterError.onError, sentinelFlutterHandler), isTrue);
        expect(
          identical(
            PlatformDispatcher.instance.onError,
            sentinelPlatformHandler,
          ),
          isTrue,
        );
        expect(setterCalls, equals([true, false]));
        expect(deleteUnsentCount, 1);
        expect(firebaseInitCount, 1);

        // Subsequent errors are NOT forwarded remotely
        await crashlytics.recordNonFatal(
          Exception('Report after disabled'),
          StackTrace.current,
          reason: 'Disabled report',
        );
        expect(recordedRemote.length, 1);
      },
    );

    test(
      'toggling false -> true initializes Firebase strictly once even across repeated enable transitions',
      () async {
        var firebaseInitCount = 0;
        final setterCalls = <bool>[];
        var deleteUnsentCount = 0;

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
          deleteUnsentReports: () async => deleteUnsentCount++,
        );

        // Start with legal consent true, diagnostics false
        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: false,
        );
        expect(firebaseInitCount, 0);

        // Enable false -> true
        await crashlytics.updateDiagnosticsConsent(true);
        expect(firebaseInitCount, 1);
        expect(setterCalls, equals([true]));
        expect(crashlytics.isCollectionEnabled, isTrue);

        // Disable, then re-enable: Firebase.initializeApp MUST NOT execute twice
        await crashlytics.updateDiagnosticsConsent(false);
        await crashlytics.updateDiagnosticsConsent(true);
        expect(firebaseInitCount, 1);
        expect(setterCalls, equals([true, false, true]));
        expect(deleteUnsentCount, 1);
        expect(crashlytics.isCollectionEnabled, isTrue);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isTrue);
      },
    );

    test(
      'concurrent enable and disable settles safely without enabling collection after opt-out',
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

        final enableFuture = crashlytics.updateDiagnosticsConsent(
          true,
          hasAcceptedRequiredLegalVersion: true,
        );
        await Future<void>.delayed(Duration.zero);
        expect(firebaseInitCount, 1);

        final disableFuture = crashlytics.updateDiagnosticsConsent(false);
        expect(crashlytics.isCollectionEnabled, isFalse);

        initGate.complete();
        await Future.wait<void>([enableFuture, disableFuture]);

        expect(firebaseInitCount, 1);
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);
        expect(setterCalls.contains(true), isFalse);
        expect(setterCalls, equals([false]));
        expect(deleteUnsentCount, 1);
      },
    );

    test(
      'Firebase / Crashlytics disable errors never throw and keep Drift & Preferences working',
      () async {
        var firebaseInitCount = 0;

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async {
            if (!enabled) {
              throw StateError('Simulated setter disable error');
            }
          },
          deleteUnsentReports: () async {
            throw StateError('Simulated deleteUnsentReports error');
          },
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );
        expect(firebaseInitCount, 1);
        expect(crashlytics.isCollectionEnabled, isTrue);

        // Must complete without throwing even when native disable & delete throw
        await crashlytics.updateDiagnosticsConsent(false);
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);

        // Local SQLite + Preferences continue cleanly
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

        await prefsRepo.updateThemeMode(AppThemeMode.light);
        expect(prefsRepo.getThemeMode(), AppThemeMode.light);

        const cat = Cat(
          id: 'cat-opt-resilience',
          name: 'Pamuk',
          type: CatType.home,
          createdAt: 1700000002000,
        );
        await repo.addCat(cat);
        final cats = await repo.getCats().first;
        expect(cats.map((c) => c.id), contains('cat-opt-resilience'));

        const memory = Memory(
          id: 'mem-opt-resilience',
          catId: 'cat-opt-resilience',
          catName: 'Pamuk',
          note: 'Local data intact despite Crashlytics errors',
          createdAt: 1700000003000,
        );
        await repo.addMemory(memory);
        final memories = await repo.getMemoriesForCat('cat-opt-resilience').first;
        expect(memories.map((m) => m.id), contains('mem-opt-resilience'));
      },
    );
  });

  group('UI integration: Onboarding, LegalConsentGateScreen & SettingsScreen', () {
    testWidgets(
      'LegalConsentGateScreen lets user continue with mandatory checkboxes only and leaves diagnostics false + Firebase uninitialized',
      (tester) async {
        SharedPreferences.setMockInitialValues({'onboarding_completed': true});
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

        var firebaseInitCount = 0;
        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: false,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (_) async {},
        );

        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            repositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(container.dispose);

        var acceptedCallbackCalled = false;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: LegalConsentGateScreen(
                onAccepted: () => acceptedCallbackCalled = true,
                onInitializeAdsOverride: () async {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('legal_consent_diagnostics_checkbox')),
          findsOneWidget,
        );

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

        expect(acceptedCallbackCalled, isTrue);
        expect(
          prefsRepo.hasAcceptedRequiredLegalVersion(
            AppConfig.currentLegalVersion,
          ),
          isTrue,
        );
        expect(prefsRepo.isDiagnosticsConsentEnabled(), isFalse);
        expect(firebaseInitCount, 0);
        expect(crashlytics.isInitialized, isFalse);
      },
    );

    testWidgets(
      'OnboardingScreen allows completing without optional diagnostics (persists false) and keeps opt-in independent',
      (tester) async {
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

        var firebaseInitCount = 0;
        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: false,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (_) async {},
        );

        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            repositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(container.dispose);

        var finished = false;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: OnboardingScreen(
                onOnboardingFinished: () => finished = true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('ATLA'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('onboarding_diagnostics_checkbox')),
          findsOneWidget,
        );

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

        expect(finished, isTrue);
        expect(prefsRepo.isOnboardingCompleted(), isTrue);
        expect(prefsRepo.isDiagnosticsConsentEnabled(), isFalse);
        expect(firebaseInitCount, 0);
      },
    );

    testWidgets(
      'SettingsScreen displays Diagnostics section alongside Privacy & KVKK links, persists toggle, and stays synced on write failure',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': AppConfig.currentLegalVersion,
          'accepted_privacy_policy_version': AppConfig.currentLegalVersion,
          'accepted_terms_version': AppConfig.currentLegalVersion,
          'accepted_legal_at': '2026-12-07T00:00:00.000Z',
          'language_code': 'tr',
        });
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

        var firebaseInitCount = 0;
        final setterCalls = <bool>[];
        var deleteUnsentCount = 0;
        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: false,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
          deleteUnsentReports: () async => deleteUnsentCount++,
        );

        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            repositoryProvider.overrideWithValue(repo),
            kvkkNoticeVisibleProvider.overrideWithValue(true),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(onBack: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Gizlilik Politikası'), findsOneWidget);
        expect(
          find.text(LegalDocument.kvkkNotice.title),
          findsOneWidget,
        );

        await tester.scrollUntilVisible(
          find.text('Tanılama ve Çökme Raporları'),
          200,
        );
        expect(find.text('Tanılama ve Çökme Raporları'), findsOneWidget);

        final switchFinder = find.byKey(const Key('settings_diagnostics_switch'));
        await tester.scrollUntilVisible(switchFinder, 200);
        await Scrollable.ensureVisible(
          tester.element(switchFinder),
          alignment: 0.5,
        );
        await tester.pumpAndSettle();
        expect(tester.widget<Switch>(switchFinder).value, isFalse);

        // Toggle ON -> persists true, starts Firebase/Crashlytics once
        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        expect(prefsRepo.isDiagnosticsConsentEnabled(), isTrue);
        expect(tester.widget<Switch>(switchFinder).value, isTrue);
        expect(firebaseInitCount, 1);
        expect(setterCalls, equals([true]));

        // Toggle OFF -> persists false, disables collection & deletes unsent reports
        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        expect(prefsRepo.isDiagnosticsConsentEnabled(), isFalse);
        expect(tester.widget<Switch>(switchFinder).value, isFalse);
        expect(setterCalls, equals([true, false]));
        expect(deleteUnsentCount, 1);

        // Persistence failure case -> switch remains synchronized with real false state
        final failingPrefs = _FailingDiagnosticsPreferencesRepository(prefs);
        addTearDown(failingPrefs.dispose);
        final failingContainer = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            preferencesRepositoryProvider.overrideWithValue(failingPrefs),
            repositoryProvider.overrideWithValue(repo),
            kvkkNoticeVisibleProvider.overrideWithValue(true),
          ],
        );
        addTearDown(failingContainer.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: const ValueKey('failing_settings_scope'),
            container: failingContainer,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(onBack: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(switchFinder, 200);
        await Scrollable.ensureVisible(
          tester.element(switchFinder),
          alignment: 0.5,
        );
        await tester.pumpAndSettle();
        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('settings_diagnostics_persist_error_snackbar')),
          findsOneWidget,
        );
        expect(failingPrefs.isDiagnosticsConsentEnabled(), isFalse);
        expect(tester.widget<Switch>(switchFinder).value, isFalse);
      },
    );
  });
}
