import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/routing/app_router.dart';
import 'package:meowoirs/core/routing/route_ui_policy.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/home/home_screen.dart';
import 'package:meowoirs/features/legal/legal_consent_gate_screen.dart';
import 'package:meowoirs/features/legal/legal_document_viewer.dart';
import 'package:meowoirs/features/onboarding/onboarding_screen.dart';

Widget _createConsentTestApp({
  required ProviderContainer container,
  Locale locale = const Locale('en'),
}) {
  return UncontrolledProviderScope(
    container: container,
    child: Consumer(
      builder: (context, ref, _) {
        final router = ref.watch(routerProvider);
        return MaterialApp.router(
          title: 'Meowoirs Legal Consent Test',
          debugShowCheckedModeBanner: false,
          theme: MeowoirsTheme.lightTheme,
          darkTheme: MeowoirsTheme.darkTheme,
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
    String? requiredVersionOverride,
    bool showKvkkNotice = false,
  }) {
    return ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        preferencesRepositoryProvider.overrideWithValue(prefs),
        repositoryProvider.overrideWithValue(repo),
        kvkkNoticeVisibleProvider.overrideWithValue(showKvkkNotice),
        if (requiredVersionOverride != null)
          requiredLegalVersionProvider.overrideWithValue(
            requiredVersionOverride,
          ),
      ],
    );
  }

  setUp(() async {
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
    container.dispose();
    await db.close();
    prefsRepo.dispose();
  });

  group('Mandatory Legal Consent Gate (v1.2) — Core Scenarios', () {
    testWidgets(
      'Scenario A: Existing user with prior legal acceptance (1.0 / 1.1 / 1.3 / 1.4 / 1.5 or incomplete 1.2) sees consent gate, cannot reach Home, and enters after accepting 1.2 while preserving history',
      (tester) async {
        // Test prior versions and incomplete legacy 1.2
        for (final legacyVersion in [
          '1',
          '1.0',
          '1.1',
          '1.3',
          '1.4',
          '1.5',
          '1.2',
        ]) {
          SharedPreferences.setMockInitialValues({
            'onboarding_completed': true,
            'accepted_legal_version': legacyVersion,
            if (legacyVersion != '1.2')
              'accepted_legal_at': '2026-12-08T10:00:00.000Z',
          });
          final sp = await SharedPreferences.getInstance();
          final legacyPrefs = PreferencesRepository(sp);
          addTearDown(legacyPrefs.dispose);

          final legacyContainer = buildContainer(
            legacyPrefs,
            showKvkkNotice: true,
          );
          addTearDown(legacyContainer.dispose);

          await tester.pumpWidget(
            _createConsentTestApp(container: legacyContainer),
          );
          await tester.pumpAndSettle();

          // Gate is shown immediately, Home screen is inaccessible
          expect(find.byType(LegalConsentGateScreen), findsOneWidget);
          expect(find.byType(HomeScreen), findsNothing);
          expect(find.byType(NavigationBar), findsNothing);
          expect(find.text('Updated Privacy Policy & Terms'), findsOneWidget);
          expect(find.textContaining('Legal Version 1.2'), findsOneWidget);
          expect(
            find.textContaining('Effective 9 December 2026'),
            findsOneWidget,
          );
          expect(
            find.textContaining('To be determined before publication'),
            findsNothing,
          );
          expect(find.textContaining('24 November 2026'), findsNothing);

          // Open Privacy Policy link -> viewer dialog opens
          await tester.ensureVisible(
            find.byKey(const Key('legal_consent_open_privacy')),
          );
          await tester.tap(find.byKey(const Key('legal_consent_open_privacy')));
          await tester.pumpAndSettle();
          expect(find.byType(LegalDocumentViewerDialog), findsOneWidget);
          await tester.tap(find.byIcon(Icons.close));
          await tester.pumpAndSettle();

          // Open Terms of Service link -> viewer dialog opens
          await tester.ensureVisible(
            find.byKey(const Key('legal_consent_open_terms')),
          );
          await tester.tap(find.byKey(const Key('legal_consent_open_terms')));
          await tester.pumpAndSettle();
          expect(find.byType(LegalDocumentViewerDialog), findsOneWidget);
          await tester.tap(find.byIcon(Icons.close));
          await tester.pumpAndSettle();

          // Open Turkish KVKK Privacy Notice link -> accessible before accepting
          await tester.ensureVisible(
            find.byKey(const Key('legal_consent_open_kvkk')),
          );
          await tester.tap(find.byKey(const Key('legal_consent_open_kvkk')));
          await tester.pumpAndSettle();
          expect(find.byType(LegalDocumentViewerDialog), findsOneWidget);
          await tester.tap(find.byIcon(Icons.close));
          await tester.pumpAndSettle();

          // Check both mandatory checkboxes
          await tester.ensureVisible(
            find.byKey(const Key('legal_consent_privacy_checkbox')),
          );
          await tester.tap(
            find.byKey(const Key('legal_consent_privacy_checkbox')),
          );
          await tester.pumpAndSettle();

          await tester.ensureVisible(
            find.byKey(const Key('legal_consent_terms_checkbox')),
          );
          await tester.tap(
            find.byKey(const Key('legal_consent_terms_checkbox')),
          );
          await tester.pumpAndSettle();

          // Tap Accept & Continue
          await tester.ensureVisible(
            find.byKey(const Key('legal_consent_accept_button')),
          );
          await tester.tap(
            find.byKey(const Key('legal_consent_accept_button')),
          );
          await tester.pumpAndSettle();

          // Verify versioned persistence and historical consent preservation
          final record = legacyPrefs.getLegalConsentRecord();
          expect(record.legalConsentVersion, '1.2');
          expect(record.acceptedPrivacyPolicyVersion, '1.2');
          expect(record.acceptedTermsVersion, '1.2');
          expect(DateTime.tryParse(record.acceptedAt), isNotNull);
          expect(legacyPrefs.hasAcceptedRequiredLegalVersion('1.2'), isTrue);
          if (legacyVersion != '1.2') {
            expect(
              legacyPrefs.getLegalConsentHistory(),
              contains('$legacyVersion|2026-12-08T10:00:00.000Z'),
            );
          }

          // Verify user enters the application (Home screen + NavigationBar)
          expect(find.byType(LegalConsentGateScreen), findsNothing);
          expect(find.byType(NavigationBar), findsOneWidget);
        }
      },
    );

    testWidgets(
      'Scenario B: New user on fresh install starts on Onboarding and must accept both Legal documents on Page 4 before entering Home',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(_createConsentTestApp(container: container));
        await tester.pumpAndSettle();

        // Fresh install lands directly on Onboarding (never duplicate LegalConsentGateScreen)
        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.byType(LegalConsentGateScreen), findsNothing);
        expect(find.byType(HomeScreen), findsNothing);

        // Skip to Page 4 (Legal step)
        await tester.tap(find.text('SKIP'));
        await tester.pumpAndSettle();

        // Start button is disabled initially without accepting both checkboxes
        final startBtnFinder = find.byKey(const Key('onboarding_start_button'));
        expect(tester.widget<ElevatedButton>(startBtnFinder).onPressed, isNull);
        expect(prefsRepo.hasAcceptedRequiredLegalVersion('1.2'), isFalse);

        // Select both checkboxes and complete onboarding
        await tester.ensureVisible(
          find.byKey(const Key('onboarding_privacy_checkbox')),
        );
        await tester.tap(find.byKey(const Key('onboarding_privacy_checkbox')));
        await tester.ensureVisible(
          find.byKey(const Key('onboarding_terms_checkbox')),
        );
        await tester.tap(find.byKey(const Key('onboarding_terms_checkbox')));
        await tester.pumpAndSettle();

        expect(
          tester.widget<ElevatedButton>(startBtnFinder).onPressed,
          isNotNull,
        );
        await tester.ensureVisible(startBtnFinder);
        await tester.tap(startBtnFinder);
        await tester.pumpAndSettle();

        expect(prefsRepo.hasAcceptedRequiredLegalVersion('1.2'), isTrue);
        expect(prefsRepo.isOnboardingCompleted(), isTrue);
        // Enters Home directly without duplicate LegalConsentGateScreen
        expect(find.byType(LegalConsentGateScreen), findsNothing);
        expect(find.byType(OnboardingScreen), findsNothing);
        expect(find.byType(NavigationBar), findsOneWidget);
      },
    );

    testWidgets(
      'Scenario C: Partial acceptance keeps Accept & Continue button disabled',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: MeowoirsTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: UncontrolledProviderScope(
              container: container,
              child: const LegalConsentGateScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final acceptButtonFinder = find.descendant(
          of: find.byKey(const Key('legal_consent_accept_button')),
          matching: find.byType(ElevatedButton),
        );

        // Initially disabled
        expect(
          tester.widget<ElevatedButton>(acceptButtonFinder).onPressed,
          isNull,
        );

        // Select Privacy Policy only -> still disabled
        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_privacy_checkbox')),
        );
        await tester.tap(
          find.byKey(const Key('legal_consent_privacy_checkbox')),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<ElevatedButton>(acceptButtonFinder).onPressed,
          isNull,
        );
        expect(prefsRepo.hasAcceptedRequiredLegalVersion('1.2'), isFalse);

        // Select Terms of Service as well -> enabled
        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_terms_checkbox')),
        );
        await tester.tap(find.byKey(const Key('legal_consent_terms_checkbox')));
        await tester.pumpAndSettle();
        expect(
          tester.widget<ElevatedButton>(acceptButtonFinder).onPressed,
          isNotNull,
        );

        // Uncheck Privacy Policy -> disabled again
        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_privacy_checkbox')),
        );
        await tester.tap(
          find.byKey(const Key('legal_consent_privacy_checkbox')),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<ElevatedButton>(acceptButtonFinder).onPressed,
          isNull,
        );
      },
    );

    testWidgets(
      'Scenario D: Declined acceptance / Exit App never stores consent and never enters app even after restart',
      (tester) async {
        bool exitInvoked = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: MeowoirsTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: UncontrolledProviderScope(
              container: container,
              child: LegalConsentGateScreen(
                onExitAppOverride: () => exitInvoked = true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('legal_consent_exit_button')),
        );
        await tester.tap(find.byKey(const Key('legal_consent_exit_button')));
        await tester.pumpAndSettle();

        expect(exitInvoked, isTrue);
        expect(prefsRepo.hasAcceptedRequiredLegalVersion('1.2'), isFalse);

        // Simulated restart with same persisted preferences (even if onboarding was true)
        final sp = await SharedPreferences.getInstance();
        await sp.setBool('onboarding_completed', true);
        final restartedPrefs = PreferencesRepository(sp);
        addTearDown(restartedPrefs.dispose);
        final restartedContainer = buildContainer(restartedPrefs);
        addTearDown(restartedContainer.dispose);

        await tester.pumpWidget(
          _createConsentTestApp(container: restartedContainer),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LegalConsentGateScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
      },
    );

    testWidgets(
      'Scenario E: Application restart after accepting Legal Version 1.2 skips consent gate and lands directly on Home',
      (tester) async {
        await prefsRepo.completeOnboarding('1.2');
        expect(prefsRepo.hasAcceptedRequiredLegalVersion('1.2'), isTrue);

        // Simulate full cold restart backed by the same SharedPreferences
        final sp = await SharedPreferences.getInstance();
        final restartedPrefs = PreferencesRepository(sp);
        addTearDown(restartedPrefs.dispose);
        final restartedContainer = buildContainer(restartedPrefs);
        addTearDown(restartedContainer.dispose);

        await tester.pumpWidget(
          _createConsentTestApp(container: restartedContainer),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LegalConsentGateScreen), findsNothing);
        expect(find.byType(NavigationBar), findsOneWidget);
      },
    );

    testWidgets(
      'Scenario F: Future Legal Version 1.3 triggers re-consent gate even when 1.2 was accepted',
      (tester) async {
        await prefsRepo.completeOnboarding('1.2');
        expect(prefsRepo.hasAcceptedRequiredLegalVersion('1.2'), isTrue);
        expect(prefsRepo.hasAcceptedRequiredLegalVersion('1.3'), isFalse);

        final futureContainer = buildContainer(
          prefsRepo,
          requiredVersionOverride: '1.3',
        );
        addTearDown(futureContainer.dispose);

        await tester.pumpWidget(
          _createConsentTestApp(container: futureContainer),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LegalConsentGateScreen), findsOneWidget);
        expect(find.textContaining('Legal Version 1.3'), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
        expect(find.byType(NavigationBar), findsNothing);
      },
    );

    testWidgets(
      'Scenario G: Back navigation, direct routes, deep links, and restarts cannot bypass mandatory consent gate',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': '1.1',
        });
        final sp = await SharedPreferences.getInstance();
        final unconsentedPrefs = PreferencesRepository(sp);
        addTearDown(unconsentedPrefs.dispose);

        final unconsentedContainer = buildContainer(unconsentedPrefs);
        addTearDown(unconsentedContainer.dispose);

        await tester.pumpWidget(
          _createConsentTestApp(container: unconsentedContainer),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LegalConsentGateScreen), findsOneWidget);
        final router = unconsentedContainer.read(routerProvider);

        // 1. Direct route & deep-link navigation attempts across all app sections
        const blockedRoutes = [
          '/',
          '/home',
          '/cats',
          '/memories',
          '/profile',
          '/settings',
          '/story',
          '/my_story',
          '/other_apps',
          '/coming_soon',
          '/cats/add',
          '/memories/add',
          '/cats/cat-123',
          '/memories/mem-456',
          '/onboarding',
        ];

        for (final route in blockedRoutes) {
          router.go(route);
          await tester.pumpAndSettle();
          expect(
            find.byType(LegalConsentGateScreen),
            findsOneWidget,
            reason:
                'Route "$route" must stay blocked on LegalConsentGateScreen',
          );
          expect(
            find.byType(NavigationBar),
            findsNothing,
            reason: 'Route "$route" must not expose app shell',
          );
        }

        // 2. PopScope / system back button cannot pop or bypass gate
        final popScopeFinder = find.byWidgetPredicate((w) => w is PopScope);
        expect(popScopeFinder, findsWidgets);
        final popScope = tester.widget<PopScope<dynamic>>(popScopeFinder.first);
        expect(popScope.canPop, isFalse);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(LegalConsentGateScreen), findsOneWidget);

        // 3. Banner ads and bottom nav are disabled on /legal_consent
        expect(RouteUiPolicy.shouldShowBannerAd('/legal_consent'), isFalse);
        expect(RouteUiPolicy.shouldShowBottomNav('/legal_consent'), isFalse);
        expect(RouteUiPolicy.shouldShowFab('/legal_consent'), isFalse);
      },
    );
  });

  group('UI/UX, Accessibility, 10-Locale & Legal P0 Consistency Checks', () {
    testWidgets(
      'Renders cleanly on compact 320x533 screen with 1.3x text scale without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 533);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': '1.1',
        });
        final sp = await SharedPreferences.getInstance();
        final legacyPrefs = PreferencesRepository(sp);
        addTearDown(legacyPrefs.dispose);
        final legacyContainer = buildContainer(legacyPrefs);
        addTearDown(legacyContainer.dispose);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 533),
              textScaler: TextScaler.linear(1.3),
            ),
            child: _createConsentTestApp(
              container: legacyContainer,
              locale: const Locale('de'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(LegalConsentGateScreen), findsOneWidget);
      },
    );

    testWidgets(
      'All 10 supported locales resolve all Legal Consent Gate strings',
      (tester) async {
        for (final locale in AppLocalizations.supportedLocales) {
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  final strings = [
                    l10n.legalConsentGateTitle,
                    l10n.legalConsentGateDescription,
                    l10n.legalConsentVersionBadge('1.3', '15 January 2027'),
                    l10n.legalConsentVersionBadgePending(
                      '1.3',
                      'To be determined before publication',
                    ),
                    l10n.legalConsentReviewSectionTitle,
                    l10n.legalConsentReadDocumentHint,
                    l10n.legalConsentPrivacyCheckbox,
                    l10n.legalConsentTermsCheckbox,
                    l10n.legalTitleKvkkNotice,
                    l10n.legalConsentAcceptContinue,
                    l10n.legalConsentExitApp,
                    l10n.legalConsentDeclinedNotice,
                  ];
                  for (final s in strings) {
                    expect(
                      s.trim(),
                      isNotEmpty,
                      reason:
                          'Missing localized string for ${locale.languageCode}',
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          );
          await tester.pump();
        }
      },
    );

    test(
      'All 10 legal documents are synchronized to Legal Version 1.2 with finalized effective date 9 December 2026, reflect Hakkı Burak Özkan, and contain zero stale effective dates or USD 100 caps',
      () {
        final legalFiles = [
          'assets/legal/PRIVACY_POLICY.txt',
          'assets/legal/TERMS_OF_SERVICE.txt',
          'assets/legal/GDPR_PRIVACY_NOTICE.txt',
          'assets/legal/LEGAL_DISCLAIMER.txt',
          'assets/legal/DATA_DELETION_POLICY.txt',
          'assets/legal/THIRD_PARTY_SERVICES.txt',
          'assets/legal/ADVERTISING_AND_CONSENT.txt',
          '../PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md',
          '../privacy.html',
          '../terms.html',
        ];

        final forbiddenTerms = [
          'USD 100',
          '\$100',
          'one hundred United States Dollars',
          'AndroidX Room',
          'Jetpack DataStore',
          'DataStore',
          'ActivityResultContracts.PickVisualMedia',
          'September 7, 2026',
          'September 20, 2026',
          '24 November 2026',
          '7 December 2026',
          '8 December 2026',
          'December 1, 2026',
          'To be determined before publication',
          'Version: 1.0',
          'Version: 1.1',
          'Version: 1.3',
          'Version: 1.4',
          'Version: 1.5',
          'Legal Version: 1.0',
          'Legal Version: 1.1',
          'Legal Version: 1.3',
          'Legal Version: 1.4',
          'Legal Version: 1.5',
        ];

        for (final relativePath in legalFiles) {
          final file = File(relativePath);
          expect(
            file.existsSync(),
            isTrue,
            reason: 'Expected legal file $relativePath to exist',
          );
          final content = file.readAsStringSync();

          expect(
            content,
            contains('Hakkı Burak Özkan'),
            reason: '$relativePath must identify individual publisher',
          );
          expect(
            content,
            contains('1.2'),
            reason: '$relativePath must declare Legal Version 1.2',
          );
          expect(
            content,
            contains('9 December 2026'),
            reason: '$relativePath must declare finalized effective date',
          );

          for (final forbidden in forbiddenTerms) {
            expect(
              content,
              isNot(contains(forbidden)),
              reason:
                  '$relativePath must not contain outdated/forbidden "$forbidden"',
            );
          }
        }
      },
    );
  });
}
