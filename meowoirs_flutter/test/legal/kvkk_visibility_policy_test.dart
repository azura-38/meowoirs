import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/legal/kvkk_visibility_policy.dart';
import 'package:meowoirs/features/legal/legal_consent_gate_screen.dart';
import 'package:meowoirs/features/onboarding/onboarding_state.dart';
import 'package:meowoirs/features/onboarding/pages/onboarding_page_4.dart';
import 'package:meowoirs/features/settings/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('KVKK Region Visibility Policy', () {
    test('Shows KVKK for TR device locale and forced Turkey distribution', () {
      expect(
        KvkkVisibilityPolicy.shouldShowKvkkNotice(
          deviceLocales: const [Locale('tr', 'TR')],
          appLanguageCode: 'tr',
        ),
        isTrue,
      );
      expect(
        KvkkVisibilityPolicy.shouldShowKvkkNotice(
          deviceLocales: const [Locale('en', 'TR')],
          appLanguageCode: 'en',
        ),
        isTrue,
      );
      expect(
        KvkkVisibilityPolicy.shouldShowKvkkNotice(
          deviceLocales: const [Locale('en', 'US')],
          appLanguageCode: 'en',
          forceTurkeyDistribution: true,
        ),
        isTrue,
      );
    });

    test(
      'Turkish UI language abroad (e.g. tr_DE) does NOT trigger Türkiye-only UI card',
      () {
        expect(
          KvkkVisibilityPolicy.shouldShowKvkkNotice(
            deviceLocales: const [Locale('tr', 'DE')],
            appLanguageCode: 'tr',
            timeZoneName: 'Europe/Berlin',
          ),
          isFalse,
        );
        expect(
          KvkkVisibilityPolicy.shouldShowKvkkNotice(
            deviceLocales: const [Locale('en', 'US')],
            appLanguageCode: 'tr',
            timeZoneName: 'EST',
          ),
          isFalse,
        );
      },
    );

    test(
      'Countryless locale relies only on unambiguous Türkiye timezone, never language or UTC offset alone',
      () {
        expect(
          KvkkVisibilityPolicy.shouldShowKvkkNotice(
            deviceLocales: const [Locale('tr')],
            appLanguageCode: 'tr',
            timeZoneName: 'UTC',
          ),
          isFalse,
        );
        expect(
          KvkkVisibilityPolicy.shouldShowKvkkNotice(
            deviceLocales: const [Locale('en')],
            appLanguageCode: 'en',
            timeZoneName: 'Europe/Istanbul',
          ),
          isTrue,
        );
        expect(
          KvkkVisibilityPolicy.shouldShowKvkkNotice(
            deviceLocales: const [Locale('tr')],
            appLanguageCode: 'tr',
            timeZoneName: 'TRT',
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'OnboardingPage4 hides or shows KVKK link cleanly while preserving Privacy & Terms',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: MeowoirsTheme.lightTheme,
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: OnboardingPage4(
                uiState: const OnboardingUiState(),
                showKvkkNotice: false,
                onOpenDocument: (_) {},
                onStart: () {},
              ),
            ),
          ),
        );
        expect(
          find.byKey(const Key('onboarding_open_privacy')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('onboarding_open_terms')), findsOneWidget);
        expect(find.byKey(const Key('onboarding_open_kvkk')), findsNothing);

        await tester.pumpWidget(
          MaterialApp(
            theme: MeowoirsTheme.lightTheme,
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: OnboardingPage4(
                uiState: const OnboardingUiState(),
                showKvkkNotice: true,
                onOpenDocument: (_) {},
                onStart: () {},
              ),
            ),
          ),
        );
        expect(find.byKey(const Key('onboarding_open_kvkk')), findsOneWidget);
      },
    );

    testWidgets(
      'LegalConsentGateScreen and SettingsScreen respect kvkkNoticeVisibleProvider',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': '1.2',
          'accepted_privacy_policy_version': '1.2',
          'accepted_terms_version': '1.2',
          'accepted_legal_at': '2026-12-09T00:00:00.000Z',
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

        Future<void> pumpGate(bool showKvkk) async {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                databaseProvider.overrideWithValue(db),
                preferencesRepositoryProvider.overrideWithValue(prefsRepo),
                repositoryProvider.overrideWithValue(repo),
                kvkkNoticeVisibleProvider.overrideWithValue(showKvkk),
              ],
              child: MaterialApp(
                theme: MeowoirsTheme.lightTheme,
                locale: const Locale('en'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const LegalConsentGateScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        await pumpGate(false);
        expect(
          find.byKey(const Key('legal_consent_open_privacy')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('legal_consent_open_terms')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('legal_consent_open_kvkk')), findsNothing);

        await pumpGate(true);
        expect(
          find.byKey(const Key('legal_consent_open_kvkk')),
          findsOneWidget,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              preferencesRepositoryProvider.overrideWithValue(prefsRepo),
              repositoryProvider.overrideWithValue(repo),
              kvkkNoticeVisibleProvider.overrideWithValue(false),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(onBack: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('settings_open_kvkk')), findsNothing);
        expect(find.text('Privacy Policy'), findsOneWidget);
      },
    );
  });
}
