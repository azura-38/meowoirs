import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/legal/legal_consent_gate_screen.dart';
import 'package:meowoirs/main.dart' as app_entry;
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:meowoirs/services/ads/launch_counter_manager.dart';
import 'package:meowoirs/services/crashlytics/crashlytics_service.dart';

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
    throw StateError('Simulated legal persistence failure');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    CrashlyticsService.instance.resetForTesting();
    AdManager.instance.resetForTesting();
  });

  group('Phase P4.1 — Privacy, Legal & Store Compliance Remediations', () {
    test(
      'P4-01: Typography uses bundled offline font assets without google_fonts dependency',
      () {
        final pubspec = File('pubspec.yaml').readAsStringSync();
        final mainSource = File('lib/main.dart').readAsStringSync();
        final typographySource = File(
          'lib/core/theme/meowoirs_typography.dart',
        ).readAsStringSync();

        expect(pubspec, isNot(contains('google_fonts')));
        expect(mainSource, isNot(contains('google_fonts')));
        expect(
          typographySource.contains('GoogleFonts.plusJakartaSans'),
          isFalse,
        );

        // Offline-first bundled variable fonts (no runtime font fetching):
        // EB Garamond for display/headline roles, Plus Jakarta Sans for
        // title/body/label roles — matching the AI Studio design reference.
        final textTheme = MeowoirsTypography.createTextTheme();
        expect(textTheme.bodyMedium?.fontFamily, 'Plus Jakarta Sans');
        expect(textTheme.displayLarge?.fontFamily, 'EB Garamond');
        expect(textTheme.headlineSmall?.fontFamily, 'EB Garamond');
        expect(textTheme.titleLarge?.fontFamily, 'Plus Jakarta Sans');

        // Font assets are declared in pubspec and present on disk.
        expect(pubspec, contains('assets/fonts/EBGaramond.ttf'));
        expect(pubspec, contains('assets/fonts/PlusJakartaSans.ttf'));
        expect(pubspec, contains('assets/fonts/Fraunces.ttf'));
        for (final asset in [
          'assets/fonts/EBGaramond.ttf',
          'assets/fonts/EBGaramond-Italic.ttf',
          'assets/fonts/PlusJakartaSans.ttf',
          'assets/fonts/PlusJakartaSans-Italic.ttf',
          'assets/fonts/Fraunces.ttf',
          'assets/fonts/Fraunces-Italic.ttf',
        ]) {
          expect(File(asset).existsSync(), isTrue, reason: '$asset missing');
        }
      },
    );

    group('P4-02: Crashlytics collection gated behind Legal Version 1.3', () {
      test(
        'AndroidManifest declares firebase_crashlytics_collection_enabled = false',
        () {
          final manifest = File(
            'android/app/src/main/AndroidManifest.xml',
          ).readAsStringSync();
          expect(
            manifest.contains(
              'android:name="firebase_crashlytics_collection_enabled"',
            ),
            isTrue,
          );
          expect(manifest.contains('android:value="false"'), isTrue);
        },
      );

      test(
        'Unconsented startup leaves Crashlytics uninitialized and collection disabled',
        () async {
          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();
          final prefsRepo = PreferencesRepository(prefs);
          addTearDown(prefsRepo.dispose);

          var firebaseInitCount = 0;
          bool? collectionEnabledArg;

          CrashlyticsService.instance.configureForTesting(
            isSupportedPlatform: true,
            isDebugMode: false,
            installErrorHandlers: false,
            firebaseInitializer: () async {
              firebaseInitCount++;
            },
            collectionEnabledSetter: (enabled) async {
              collectionEnabledArg = enabled;
            },
          );

          await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
            prefsRepo,
          );

          expect(firebaseInitCount, 0);
          expect(collectionEnabledArg, isNull);
          expect(CrashlyticsService.instance.isInitialized, isFalse);
          expect(CrashlyticsService.instance.isCollectionEnabled, isFalse);
        },
      );

      test(
        'Consented release startup initializes Firebase once and enables Crashlytics collection idempotently',
        () async {
          SharedPreferences.setMockInitialValues({
            'accepted_legal_version': '1.2',
            'accepted_privacy_policy_version': '1.2',
            'accepted_terms_version': '1.2',
            'accepted_legal_at': '2026-12-09T00:00:00.000Z',
            'diagnostics_consent_enabled': true,
          });
          final prefs = await SharedPreferences.getInstance();
          final prefsRepo = PreferencesRepository(prefs);
          addTearDown(prefsRepo.dispose);

          var firebaseInitCount = 0;
          final collectionCalls = <bool>[];

          CrashlyticsService.instance.configureForTesting(
            isSupportedPlatform: true,
            isDebugMode: false,
            installErrorHandlers: false,
            firebaseInitializer: () async {
              firebaseInitCount++;
            },
            collectionEnabledSetter: (enabled) async {
              collectionCalls.add(enabled);
            },
          );

          await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
            prefsRepo,
          );
          await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
            prefsRepo,
          );

          expect(firebaseInitCount, 1);
          expect(collectionCalls, equals([true]));
          expect(CrashlyticsService.instance.isInitialized, isTrue);
          expect(CrashlyticsService.instance.isCollectionEnabled, isTrue);
        },
      );

      testWidgets(
        'LegalConsentGateScreen enables Crashlytics only after consent persistence succeeds',
        (tester) async {
          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();
          final failingRepo = _FailingConsentPreferencesRepository(prefs);
          final db = MeowoirsDatabase(NativeDatabase.memory());
          final repo = DriftMeowoirsRepository(
            catDao: db.catDao,
            memoryDao: db.memoryDao,
            preferencesRepository: failingRepo,
          );
          addTearDown(() async {
            failingRepo.dispose();
            await db.close();
          });

          var firebaseInitCount = 0;
          final collectionCalls = <bool>[];
          CrashlyticsService.instance.configureForTesting(
            isSupportedPlatform: true,
            isDebugMode: false,
            installErrorHandlers: false,
            firebaseInitializer: () async {
              firebaseInitCount++;
            },
            collectionEnabledSetter: (enabled) async {
              collectionCalls.add(enabled);
            },
          );

          final container1 = ProviderContainer(
            overrides: [
              databaseProvider.overrideWithValue(db),
              preferencesRepositoryProvider.overrideWithValue(failingRepo),
              repositoryProvider.overrideWithValue(repo),
            ],
          );
          addTearDown(container1.dispose);

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container1,
              child: MaterialApp(
                theme: MeowoirsTheme.lightTheme,
                locale: const Locale('en'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: LegalConsentGateScreen(
                  onInitializeAdsOverride: () async {},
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
          await tester.tap(
            find.byKey(const Key('legal_consent_terms_checkbox')),
          );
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
          await tester.tap(
            find.byKey(const Key('legal_consent_accept_button')),
          );
          await tester.pumpAndSettle();

          // Persistence failed -> Crashlytics MUST stay disabled
          expect(firebaseInitCount, 0);
          expect(collectionCalls, isEmpty);
          expect(CrashlyticsService.instance.isInitialized, isFalse);

          // Now verify successful consent persistence enables Crashlytics
          final okRepo = PreferencesRepository(prefs);
          addTearDown(okRepo.dispose);
          final container2 = ProviderContainer(
            overrides: [
              databaseProvider.overrideWithValue(db),
              preferencesRepositoryProvider.overrideWithValue(okRepo),
              repositoryProvider.overrideWithValue(repo),
            ],
          );
          addTearDown(container2.dispose);

          await tester.pumpWidget(
            UncontrolledProviderScope(
              key: const ValueKey('ok_scope'),
              container: container2,
              child: MaterialApp(
                theme: MeowoirsTheme.lightTheme,
                locale: const Locale('en'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: LegalConsentGateScreen(
                  key: const ValueKey('ok_gate'),
                  onInitializeAdsOverride: () async {},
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
          await tester.tap(
            find.byKey(const Key('legal_consent_terms_checkbox')),
          );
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
          await tester.tap(
            find.byKey(const Key('legal_consent_accept_button')),
          );
          await tester.pumpAndSettle();

          expect(firebaseInitCount, 1);
          expect(collectionCalls, equals([true]));
          expect(CrashlyticsService.instance.isInitialized, isTrue);
          expect(CrashlyticsService.instance.isCollectionEnabled, isTrue);
        },
      );
    });

    test(
      'P4-03: Legal texts accurately reference Privacy Policy viewer via Settings -> Privacy Policy',
      () {
        final privacyPolicy = File(
          'assets/legal/PRIVACY_POLICY.txt',
        ).readAsStringSync();
        final advertisingConsent = File(
          'assets/legal/ADVERTISING_AND_CONSENT.txt',
        ).readAsStringSync();
        final canonicalDoc = File(
          '../PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md',
        ).readAsStringSync();

        const expectedReference =
            'from the Privacy Policy viewer (accessible via Settings -> Privacy Policy)';

        expect(privacyPolicy.contains(expectedReference), isTrue);
        expect(
          privacyPolicy.contains(
            'in Settings or from the Privacy Policy viewer',
          ),
          isFalse,
        );
        expect(privacyPolicy.contains('Version: 1.2'), isTrue);
        expect(
          privacyPolicy.contains('Effective Date: 9 December 2026'),
          isTrue,
        );
        expect(privacyPolicy.contains('24 November 2026'), isFalse);

        expect(advertisingConsent.contains(expectedReference), isTrue);
        expect(
          advertisingConsent.contains(
            'in Settings or the Privacy Policy dialog',
          ),
          isFalse,
        );
        expect(advertisingConsent.contains('Version: 1.2'), isTrue);
        expect(
          advertisingConsent.contains('Effective Date: 9 December 2026'),
          isTrue,
        );
        expect(advertisingConsent.contains('24 November 2026'), isFalse);

        expect(canonicalDoc.contains(expectedReference), isTrue);
        expect(
          canonicalDoc.contains('in Settings or the Privacy Policy viewer'),
          isFalse,
        );
      },
    );

    test(
      'P4-04: Explicit Android backup disablement and dataExtractionRules declared',
      () {
        final manifest = File(
          'android/app/src/main/AndroidManifest.xml',
        ).readAsStringSync();
        final rules = File(
          'android/app/src/main/res/xml/data_extraction_rules.xml',
        );

        expect(manifest.contains('android:allowBackup="false"'), isTrue);
        expect(manifest.contains('android:fullBackupContent="false"'), isTrue);
        expect(
          manifest.contains(
            'android:dataExtractionRules="@xml/data_extraction_rules"',
          ),
          isTrue,
        );
        expect(rules.existsSync(), isTrue);

        final rulesContent = rules.readAsStringSync();
        expect(rulesContent.contains('<cloud-backup>'), isTrue);
        expect(rulesContent.contains('<device-transfer>'), isTrue);
        expect(rulesContent.contains('<exclude domain="database"'), isTrue);
        expect(rulesContent.contains('<exclude domain="sharedpref"'), isTrue);
      },
    );

    group(
      'P4-05: Interstitial safe-route exclusion and delayed live-route re-check',
      () {
        Future<AdManager> prepareEligibleInterstitial({
          required VoidCallback onShown,
        }) async {
          SharedPreferences.setMockInitialValues({
            LaunchCounterManager.keyLaunchCount: 5,
            LaunchCounterManager.keyCurrentThreshold: 5,
            LaunchCounterManager.keyTotalLaunches: 5,
          });
          final prefs = await SharedPreferences.getInstance();
          final counter = LaunchCounterManager(prefs);

          final adManager = AdManager.instance;
          adManager.configureForTesting(
            isSupportedPlatform: true,
            canRequestAdsFetcher: () async => true,
            consentStatusFetcher: () async => ConsentStatus.obtained,
            privacyOptionsStatusFetcher: () async =>
                PrivacyOptionsRequirementStatus.notRequired,
            requestConsentInfoUpdateRunner: (_, onSuccess, __) => onSuccess(),
            loadAndShowConsentFormRunner: (onDismissed) async =>
                onDismissed(null),
            mobileAdsInitializer: () async => _FakeInitStatus(),
            interstitialLoadExecutor: () {
              adManager.completeInterstitialLoadForTesting(success: true);
            },
            interstitialShowExecutor: onShown,
            interstitialShowDelay: const Duration(milliseconds: 60),
          );
          adManager.setLaunchCounterManager(counter);
          await adManager.initializeAdsIfLegallyConsented(
            hasAcceptedRequiredLegalVersion: true,
          );
          adManager.completeInterstitialLoadForTesting(success: true);
          return adManager;
        }

        test('Never schedules or shows interstitial on /profile', () async {
          var showCount = 0;
          final adManager = await prepareEligibleInterstitial(
            onShown: () => showCount++,
          );

          adManager.checkAndShowLaunchInterstitial(currentRoute: '/profile');
          await Future<void>.delayed(const Duration(milliseconds: 120));

          expect(showCount, 0);
          expect(adManager.isInterstitialShowPending, isFalse);
        });

        test(
          'Cancels pending interstitial if user navigates to an unsafe route before delay fires',
          () async {
            var showCount = 0;
            var currentRoute = '/';
            final adManager = await prepareEligibleInterstitial(
              onShown: () => showCount++,
            );

            adManager.checkAndShowLaunchInterstitial(
              currentRoute: currentRoute,
              currentRouteProvider: () => currentRoute,
            );
            expect(adManager.isInterstitialShowPending, isTrue);

            // Simulate user opening /memories/add before delay expires
            currentRoute = '/memories/add';
            adManager.updateActiveRoute(currentRoute);

            await Future<void>.delayed(const Duration(milliseconds: 120));
            expect(showCount, 0);
            expect(adManager.isInterstitialShowPending, isFalse);
          },
        );

        test(
          'Shows interstitial when user remains on safe route / for full delay',
          () async {
            var showCount = 0;
            final adManager = await prepareEligibleInterstitial(
              onShown: () => showCount++,
            );

            adManager.checkAndShowLaunchInterstitial(
              currentRoute: '/',
              currentRouteProvider: () => '/',
            );
            expect(adManager.isInterstitialShowPending, isTrue);

            await Future<void>.delayed(const Duration(milliseconds: 120));
            expect(showCount, 1);
            expect(adManager.isInterstitialShowPending, isFalse);
          },
        );
      },
    );
  });
}
