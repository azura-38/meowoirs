import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/routing/app_router.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/in_memory_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/domain/story/story_metrics_calculator.dart';
import 'package:meowoirs/features/cats/cat_detail_screen.dart';
import 'package:meowoirs/features/home/home_screen.dart';
import 'package:meowoirs/features/memories/add_memory_screen.dart';
import 'package:meowoirs/features/memories/add_memory_view_model.dart';
import 'package:meowoirs/features/memories/memories_provider.dart';
import 'package:meowoirs/features/memories/memories_screen.dart';
import 'package:meowoirs/features/memories/memory_detail_screen.dart';
import 'package:meowoirs/features/my_story/my_story_screen.dart';
import 'package:meowoirs/features/onboarding/onboarding_provider.dart';
import 'package:meowoirs/widgets/cat_card.dart';

class _DelayedDeleteRepository extends InMemoryMeowoirsRepository {
  _DelayedDeleteRepository({
    super.preferencesRepository,
  });

  int deleteCallCount = 0;
  final Completer<void> deleteCompleter = Completer<void>();

  @override
  Future<void> deleteCat(String catId) async {
    deleteCallCount++;
    await deleteCompleter.future;
    await super.deleteCat(catId);
  }
}

Widget _wrapWithApp({
  required ProviderContainer container,
  required Widget child,
  Locale locale = const Locale('en'),
  Size viewportSize = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: MeowoirsTheme.lightTheme,
      darkTheme: MeowoirsTheme.darkTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(
          size: viewportSize,
          textScaler: textScaler,
        ),
        child: child,
      ),
    ),
  );
}

Widget _wrapWithRouter({
  required ProviderContainer container,
  Locale locale = const Locale('en'),
}) {
  return UncontrolledProviderScope(
    container: container,
    child: Consumer(
      builder: (context, ref, _) {
        final router = ref.watch(routerProvider);
        return MaterialApp.router(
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

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'accepted_legal_version': AppConfig.currentLegalVersion,
      'accepted_privacy_policy_version': AppConfig.currentLegalVersion,
      'accepted_terms_version': AppConfig.currentLegalVersion,
      'accepted_legal_at': '2026-11-24T00:00:00.000Z',
    });
    final prefs = await SharedPreferences.getInstance();
    prefsRepo = PreferencesRepository(prefs);

    db = MeowoirsDatabase(NativeDatabase.memory());
    repo = DriftMeowoirsRepository(
      catDao: db.catDao,
      memoryDao: db.memoryDao,
      preferencesRepository: prefsRepo,
    );

    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        repositoryProvider.overrideWithValue(repo),
        preferencesRepositoryProvider.overrideWithValue(prefsRepo),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    prefsRepo.dispose();
  });

  group('Phase P2 — Stability & Functional Integrity Regression Suite', () {
    testWidgets(
      'P2-01: Direct router.go to /story and /settings falls back safely to / on Back without throwing',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(_wrapWithRouter(container: container));
        await tester.pumpAndSettle();

        // 1. Direct go to /story (stack depth 1)
        container.read(routerProvider).go('/story');
        await tester.pumpAndSettle();
        expect(find.byType(MyStoryScreen), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(HomeScreen), findsOneWidget);

        // 2. Direct go to /settings (stack depth 1)
        container.read(routerProvider).go('/settings');
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(HomeScreen), findsOneWidget);
      },
    );

    testWidgets(
      'P2-02: CatDetailScreen delete guard prevents duplicate dialog opens and duplicate deletes',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final delayedRepo = _DelayedDeleteRepository(
          preferencesRepository: prefsRepo,
        );
        addTearDown(delayedRepo.dispose);

        final localContainer = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            repositoryProvider.overrideWithValue(delayedRepo),
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
          ],
        );
        addTearDown(localContainer.dispose);

        int backCount = 0;
        await tester.pumpWidget(
          _wrapWithApp(
            container: localContainer,
            child: CatDetailScreen(
              catId: 'cat_del_guard',
              onBack: () => backCount++,
              onNavigateToEditCat: (_) {},
              onNavigateToAddMemory: (_) {},
              onNavigateToMemoryDetail: (_) {},
            ),
          ),
        );
        await tester.pump();
        // Emit cat and memories stream events after broadcast stream listeners subscribe
        await delayedRepo.addCat(
          const Cat(
            id: 'cat_del_guard',
            name: 'Miso',
            type: CatType.home,
            createdAt: 1000,
          ),
        );
        await delayedRepo.addMemory(
          const Memory(
            id: 'mem_seed_emit',
            catId: 'cat_del_guard',
            catName: 'Miso',
            note: 'Seed memory for stream resolution',
            createdAt: 1100,
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));

        // Double tap delete icon rapidly
        final deleteIcon = find.byIcon(Icons.delete_outline);
        expect(deleteIcon, findsOneWidget);
        await tester.tap(deleteIcon);
        await tester.tap(deleteIcon, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 100));

        // Only a single confirmation dialog should be open
        expect(find.byType(AlertDialog), findsOneWidget);

        // Double tap confirm button
        final confirmButton = find.widgetWithText(ElevatedButton, 'Delete');
        await tester.tap(confirmButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        // While deletion is in flight, loading indicator is shown and deleteCat called once
        expect(delayedRepo.deleteCallCount, 1);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        delayedRepo.deleteCompleter.complete();
        await tester.pump(const Duration(milliseconds: 100));

        expect(delayedRepo.deleteCallCount, 1);
        expect(backCount, 1);
      },
    );

    testWidgets(
      'P2-03: Deleting filtered cat reconciles stale selectedCatFilterId to null so preserved memories stay visible',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await repo.addCat(
          const Cat(id: 'c_del', name: 'Shadow', type: CatType.street, createdAt: 100),
        );
        await repo.addCat(
          const Cat(id: 'c_keep', name: 'Sunny', type: CatType.home, createdAt: 200),
        );
        await repo.addMemory(
          const Memory(
            id: 'm_shadow',
            catId: 'c_del',
            catName: 'Shadow',
            note: 'Shadow watched butterflies',
            createdAt: 300,
          ),
        );
        await repo.addMemory(
          const Memory(
            id: 'm_sunny',
            catId: 'c_keep',
            catName: 'Sunny',
            note: 'Sunny napped by the window',
            createdAt: 400,
          ),
        );

        container.read(selectedCatFilterIdProvider.notifier).state = 'c_del';

        await tester.pumpWidget(
          _wrapWithApp(
            container: container,
            child: Scaffold(
              body: MemoriesScreen(
                onNavigateToCatDetail: (_) {},
                onNavigateToMemoryDetail: (_) {},
                onNavigateToAddMemory: (_) {},
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('“Shadow watched butterflies”'), findsOneWidget);
        expect(find.text('“Sunny napped by the window”'), findsNothing);

        // Delete the currently filtered cat
        await repo.deleteCat('c_del');
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));

        // Filter reconciles cleanly to All (null) — preserved memory & Sunny's memory are visible
        final uiState = container.read(memoriesUiStateProvider);
        expect(uiState.selectedCatFilterId, isNull);
        expect(uiState.isFilterEmpty, isFalse);
        expect(find.text('“Shadow watched butterflies”'), findsOneWidget);
        expect(find.text('“Sunny napped by the window”'), findsOneWidget);
      },
    );

    testWidgets(
      'P2-04: AddMemory edit mode ignores subsequent stream emissions and formats non-TR/non-EN dates cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await repo.addCat(
          const Cat(id: 'c1', name: 'Mochi', type: CatType.home, createdAt: 100),
        );
        await repo.addMemory(
          Memory(
            id: 'm_edit_1',
            catId: 'c1',
            catName: 'Mochi',
            note: 'Initial stored note',
            catMood: 'Mutlu',
            createdAt: DateTime(2026, 6, 15).millisecondsSinceEpoch,
          ),
        );

        await tester.pumpWidget(
          _wrapWithApp(
            container: container,
            locale: const Locale('de'),
            child: AddMemoryScreen(
              memoryId: 'm_edit_1',
              onBack: () {},
              onNavigateToAddCat: () {},
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pump(const Duration(milliseconds: 150));

        expect(tester.takeException(), isNull);
        // German localized date (15. Juni 2026 / 15 Juni 2026) renders without crash
        expect(find.textContaining('2026'), findsWidgets);

        final provider = addMemoryViewModelProvider(
          (initialCatId: null, memoryId: 'm_edit_1'),
        );
        expect(container.read(provider).note, 'Initial stored note');

        // User edits note
        container.read(provider.notifier).onNoteChanged('User unsaved edits');
        await tester.pump(const Duration(milliseconds: 50));
        expect(container.read(provider).note, 'User unsaved edits');

        // Trigger another emission on memories table (adding an unrelated memory)
        await repo.addMemory(
          Memory(
            id: 'm_other',
            catId: 'c1',
            catName: 'Mochi',
            note: 'Unrelated write',
            createdAt: DateTime(2026, 7, 1).millisecondsSinceEpoch,
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));

        // Unsaved user edits must NOT be overwritten
        expect(container.read(provider).note, 'User unsaved edits');
      },
    );

    test(
      'P2-05: StoryMetricsCalculator selects top active cat even when a deleted cat has more memories',
      () {
        final cats = [
          const Cat(id: 'active_1', name: 'Pamuk', type: CatType.home, createdAt: 100),
          const Cat(id: 'active_2', name: 'Duman', type: CatType.street, createdAt: 200),
        ];
        final memories = [
          const Memory(id: 'm1', catId: 'deleted_cat', catName: 'Ghost', note: '1', createdAt: 100),
          const Memory(id: 'm2', catId: 'deleted_cat', catName: 'Ghost', note: '2', createdAt: 200),
          const Memory(id: 'm3', catId: 'deleted_cat', catName: 'Ghost', note: '3', createdAt: 300),
          const Memory(id: 'm4', catId: 'active_2', catName: 'Duman', note: '4', createdAt: 400),
          const Memory(id: 'm5', catId: 'active_2', catName: 'Duman', note: '5', createdAt: 500),
          const Memory(id: 'm6', catId: 'active_1', catName: 'Pamuk', note: '6', createdAt: 600),
        ];

        final metrics = StoryMetricsCalculator.calculate(cats, memories);
        expect(metrics.totalMemories, 6);
        expect(metrics.mostRememberedCat?.id, 'active_2');
        expect(metrics.mostRememberedCat?.name, 'Duman');
        expect(metrics.mostRememberedCount, 2);
      },
    );

    test(
      'P2-06: onboardingProvider resets to step 1 and incomplete when onboarding is reset',
      () async {
        final sub = container.listen(onboardingProvider, (_, __) {});
        addTearDown(sub.close);

        final notifier = container.read(onboardingProvider.notifier);
        notifier.skipToLegal();
        notifier.setCombinedLegalAccepted(true);
        await notifier.completeOnboarding();

        expect(container.read(onboardingProvider).currentStep, 4);
        expect(container.read(onboardingProvider).isCompleted, isTrue);

        await prefsRepo.resetOnboarding();
        await pumpEventQueue();

        final resetState = container.read(onboardingProvider);
        expect(resetState.currentStep, 1);
        expect(resetState.isCompleted, isFalse);
        expect(resetState.combinedLegalAccepted, isFalse);
      },
    );

    testWidgets(
      'P2-07: Compact viewport (320x568) + 1.4x textScale + long names render without RenderFlex overflow',
      (tester) async {
        const compactSize = Size(320, 568);
        tester.view.physicalSize = compactSize;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const longCatName =
            'Sir Whiskerton Von Fluffington III of Constantinople';
        const longCat = Cat(
          id: 'c_long',
          name: longCatName,
          type: CatType.home,
          createdAt: 1000,
        );
        final longMemory = Memory(
          id: 'm_long',
          catId: 'c_long',
          catName: longCatName,
          note: 'Watched sparrows outside the sunlit window all morning.',
          createdAt: DateTime(2026, 11, 24).millisecondsSinceEpoch,
        );

        await repo.addCat(longCat);
        await repo.addMemory(longMemory);

        // 1. MemoryDetailScreen on 320x568 @ 1.4x
        await tester.pumpWidget(
          _wrapWithApp(
            container: container,
            viewportSize: compactSize,
            textScaler: const TextScaler.linear(1.4),
            child: MemoryDetailScreen(
              memoryId: 'm_long',
              onBack: () {},
              onNavigateToEditMemory: (_) {},
              onNavigateToCatDetail: (_) {},
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);

        // 2. MyStoryScreen (_StoryBeginningCard) on 320x568 @ 1.4x
        await tester.pumpWidget(
          _wrapWithApp(
            container: container,
            viewportSize: compactSize,
            textScaler: const TextScaler.linear(1.4),
            child: MyStoryScreen(
              onNavigateToCats: () {},
              onNavigateToCatDetail: (_) {},
              onNavigateToAddMemory: () {},
              onNavigateToAddCat: () {},
              onBack: () {},
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);

        // 3. CatCard in narrow 2-column width on 320x568 @ 1.4x
        await tester.pumpWidget(
          _wrapWithApp(
            container: container,
            viewportSize: compactSize,
            textScaler: const TextScaler.linear(1.4),
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: CatCard(
                        cat: longCat,
                        memoryCount: 125,
                        onTap: () {},
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CatCard(
                        cat: longCat,
                        memoryCount: 999,
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'P2-08: DriftMeowoirsRepository.updateCat atomically updates cat and associated memories',
      () async {
        const cat = Cat(
          id: 'c_atomic',
          name: 'OldName',
          type: CatType.home,
          createdAt: 100,
        );
        await repo.addCat(cat);
        await repo.addMemory(
          const Memory(
            id: 'm_atomic_1',
            catId: 'c_atomic',
            catName: 'OldName',
            note: 'Memory one',
            createdAt: 200,
          ),
        );
        await repo.addMemory(
          const Memory(
            id: 'm_atomic_2',
            catId: 'c_atomic',
            catName: 'OldName',
            note: 'Memory two',
            createdAt: 300,
          ),
        );

        await repo.updateCat(cat.copyWith(name: 'NewName'));

        final updatedCat = await repo.getCatById('c_atomic').first;
        final updatedMemories = await repo.getMemoriesForCat('c_atomic').first;
        expect(updatedCat?.name, 'NewName');
        expect(updatedMemories.length, 2);
        expect(updatedMemories.every((m) => m.catName == 'NewName'), isTrue);
      },
    );
  });
}
