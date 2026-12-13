import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/debug/debug_center_screen.dart';
import 'package:meowoirs/features/memories/memory_detail_screen.dart';
import 'package:meowoirs/widgets/meowoirs_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase P3 — Code Quality & Maintainability Regression Suite', () {
    testWidgets(
      'P3-01: MeowoirsCard handles BorderRadiusDirectional, BorderRadius, and null borderRadius with onTap in LTR & RTL without crashing',
      (tester) async {
        int tapCount = 0;

        for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              home: Directionality(
                textDirection: direction,
                child: Scaffold(
                  body: Column(
                    children: [
                      MeowoirsCard(
                        borderRadius: const BorderRadiusDirectional.only(
                          topStart: Radius.circular(16),
                          bottomEnd: Radius.circular(8),
                        ),
                        onTap: () => tapCount++,
                        child: const Text('Directional Card'),
                      ),
                      MeowoirsCard(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => tapCount++,
                        child: const Text('Standard Card'),
                      ),
                      MeowoirsCard(
                        borderRadius: null,
                        onTap: () => tapCount++,
                        child: const Text('Null Radius Card'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          await tester.tap(find.text('Directional Card'));
          await tester.tap(find.text('Standard Card'));
          await tester.tap(find.text('Null Radius Card'));
          await tester.pump();
          expect(tester.takeException(), isNull);
        }

        expect(tapCount, 6);
      },
    );

    testWidgets(
      'P3-02: DebugCenterScreen handles immediate unmount during diagnostics load and Reset Onboarding without setState-after-dispose',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': AppConfig.currentLegalVersion,
          'accepted_privacy_policy_version': AppConfig.currentLegalVersion,
          'accepted_terms_version': AppConfig.currentLegalVersion,
          'accepted_legal_at': '2026-11-24T00:00:00.000Z',
        });
        final prefs = await SharedPreferences.getInstance();
        final prefsRepo = PreferencesRepository(prefs);
        final db = MeowoirsDatabase(NativeDatabase.memory());
        final repo = DriftMeowoirsRepository(
          catDao: db.catDao,
          memoryDao: db.memoryDao,
          preferencesRepository: prefsRepo,
        );
        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            repositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
          prefsRepo.dispose();
        });

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              home: const DebugCenterScreen(),
            ),
          ),
        );

        // Tap Reset Onboarding while async diagnostics may still be settling, then unmount immediately
        await tester.pump(const Duration(milliseconds: 50));
        final resetBtn = find.text('Reset Onboarding');
        if (resetBtn.evaluate().isNotEmpty) {
          await tester.ensureVisible(resetBtn);
          await tester.tap(resetBtn);
        }

        // Unmount DebugCenterScreen immediately while async reset/diagnostics callbacks finish
        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
        await tester.pump(const Duration(milliseconds: 500));

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'P3-03: MemoryDetailScreen formats dates cleanly across non-Turkish locales without forcing Turkish fallback',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final prefsRepo = PreferencesRepository(prefs);
        final db = MeowoirsDatabase(NativeDatabase.memory());
        final repo = DriftMeowoirsRepository(
          catDao: db.catDao,
          memoryDao: db.memoryDao,
          preferencesRepository: prefsRepo,
        );
        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            repositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
          prefsRepo.dispose();
        });

        await repo.addCat(
          const Cat(
            id: 'c_date',
            name: 'Kuro',
            type: CatType.home,
            createdAt: 100,
          ),
        );
        await repo.addMemory(
          Memory(
            id: 'm_date',
            catId: 'c_date',
            catName: 'Kuro',
            note: 'Observed cherry blossoms.',
            createdAt: DateTime(2026, 4, 10).millisecondsSinceEpoch,
          ),
        );

        for (final locale in const [Locale('de'), Locale('ja'), Locale('fr')]) {
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: MeowoirsTheme.lightTheme,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: locale,
                home: MemoryDetailScreen(
                  memoryId: 'm_date',
                  onBack: () {},
                  onNavigateToEditMemory: (_) {},
                  onNavigateToCatDetail: (_) {},
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pump(const Duration(milliseconds: 100));

          expect(tester.takeException(), isNull);
          expect(find.textContaining('2026'), findsOneWidget);
          // Ensure hardcoded Turkish fallback month 'Nisan' never appears in non-TR locales
          expect(find.textContaining('Nisan'), findsNothing);
        }
      },
    );

    test(
      'P3-04 & P3-05: Unused dependencies and dead files are removed while required packages and active AdConfig remain',
      () {
        final pubspec = File('pubspec.yaml').readAsStringSync();
        expect(pubspec, isNot(contains('cached_network_image')));
        expect(pubspec, isNot(contains('cupertino_icons')));
        expect(pubspec, isNot(contains('riverpod_annotation')));
        expect(pubspec, isNot(contains('riverpod_generator')));

        expect(pubspec, contains('sqlite3_flutter_libs'));
        expect(pubspec, isNot(contains('google_fonts')));

        expect(
          File(
            'lib/features/memories/widgets/cat_selection_row.dart',
          ).existsSync(),
          isFalse,
        );
        expect(File('lib/core/constants/ad_config.dart').existsSync(), isFalse);
        expect(File('lib/services/ads/ad_config.dart').existsSync(), isTrue);
      },
    );
  });
}
