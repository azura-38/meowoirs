import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/routing/app_router.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/data/providers/collage_providers.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/features/collage/collage_screen.dart';
import 'package:meowoirs/features/collage/showcase/collage_studio_showcase_screen.dart';
import 'package:meowoirs/features/collage/widgets/profile_collage_card.dart';
import 'package:meowoirs/features/profile/profile_screen.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

final _samplePngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a1h8AAAAASUVORK5CYII=',
);

Future<
  ({
    MeowoirsDatabase db,
    PreferencesRepository prefsRepo,
    DriftMeowoirsRepository repo,
  })
>
_createDependencies() async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'onboarding_completed': true,
    'accepted_legal_version': '1.2',
    'accepted_privacy_policy_version': '1.2',
    'accepted_terms_version': '1.2',
    'accepted_legal_at': '2026-12-09T00:00:00.000Z',
    'nickname': '',
    'avatar_id': 'avatar_warm_cat',
    'favorite_cat_id': '',
  });
  final prefs = await SharedPreferences.getInstance();
  final prefsRepo = PreferencesRepository(prefs);
  final db = MeowoirsDatabase(NativeDatabase.memory());
  await db.customSelect('SELECT 1').get();
  final repo = DriftMeowoirsRepository(
    catDao: db.catDao,
    memoryDao: db.memoryDao,
    preferencesRepository: prefsRepo,
  );
  return (db: db, prefsRepo: prefsRepo, repo: repo);
}

void _configureTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

ProviderContainer _createProfileContainer({
  required MeowoirsDatabase db,
  required PreferencesRepository prefsRepo,
  required DriftMeowoirsRepository repo,
  required PremiumEntitlementState entitlementState,
  EarlyAccessFeatureMetadata? featureOverride,
  DateTime? nowUtcOverride,
}) {
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo),
      preferencesRepositoryProvider.overrideWithValue(prefsRepo),
      premiumEntitlementStateProvider.overrideWithValue(entitlementState),
      isPremiumProvider.overrideWithValue(
        entitlementState == PremiumEntitlementState.premium,
      ),
      if (featureOverride != null)
        collageFeatureMetadataProvider.overrideWithValue(featureOverride),
      if (nowUtcOverride != null)
        earlyAccessClockProvider.overrideWithValue(() => nowUtcOverride),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Widget _buildProfileApp({
  required ProviderContainer container,
  VoidCallback? onNavigateToCollage,
  Locale locale = const Locale('tr'),
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: MeowoirsTheme.lightTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ProfileScreen(
        onNavigateToSettings: () {},
        onNavigateToMyStory: () {},
        onNavigateToAddCat: () {},
        onNavigateToCatDetail: (_) {},
        onNavigateToCollage: onNavigateToCollage,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 6 Part A — Collage Profile Integration & Countdown', () {
    testWidgets(
      '1. Free user sees Memory Collage card with Turkish and English copy',
      (tester) async {
        _configureTallViewport(tester);
        final deps = await _createDependencies();
        addTearDown(() async {
          await deps.db.close();
          deps.prefsRepo.dispose();
        });

        final trContainer = _createProfileContainer(
          db: deps.db,
          prefsRepo: deps.prefsRepo,
          repo: deps.repo,
          entitlementState: PremiumEntitlementState.free,
        );

        await tester.pumpWidget(
          _buildProfileApp(container: trContainer, locale: const Locale('tr')),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.byKey(const Key('profile_collage_entry_card')),
          findsOneWidget,
        );
        expect(find.text('Memory Collage'), findsOneWidget);
        expect(
          find.text('Fotoğraflarından özel kolajlar oluştur.'),
          findsOneWidget,
        );

        final enContainer = _createProfileContainer(
          db: deps.db,
          prefsRepo: deps.prefsRepo,
          repo: deps.repo,
          entitlementState: PremiumEntitlementState.free,
        );
        await tester.pumpWidget(
          _buildProfileApp(container: enContainer, locale: const Locale('en')),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Memory Collage'), findsOneWidget);
        expect(
          find.text('Create custom collages from your photos.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '2. Premium user still sees Profile Collage card without countdown',
      (tester) async {
        _configureTallViewport(tester);
        final deps = await _createDependencies();
        addTearDown(() async {
          await deps.db.close();
          deps.prefsRepo.dispose();
        });

        final activeFeature = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2026, 1, 1),
          isActivatedInRelease: true,
        );
        final container = _createProfileContainer(
          db: deps.db,
          prefsRepo: deps.prefsRepo,
          repo: deps.repo,
          entitlementState: PremiumEntitlementState.premium,
          featureOverride: activeFeature,
          nowUtcOverride: DateTime.utc(2026, 1, 15, 10, 30),
        );

        await tester.pumpWidget(_buildProfileApp(container: container));
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.byKey(const Key('profile_collage_entry_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('profile_collage_countdown_banner')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('profile_collage_launch_pending_banner')),
          findsNothing,
        );
      },
    );

    testWidgets(
      '3. Loading entitlement keeps Profile Collage card visible without countdown',
      (tester) async {
        _configureTallViewport(tester);
        final deps = await _createDependencies();
        addTearDown(() async {
          await deps.db.close();
          deps.prefsRepo.dispose();
        });

        final container = _createProfileContainer(
          db: deps.db,
          prefsRepo: deps.prefsRepo,
          repo: deps.repo,
          entitlementState: PremiumEntitlementState.loading,
        );

        await tester.pumpWidget(_buildProfileApp(container: container));
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.byKey(const Key('profile_collage_entry_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('profile_collage_countdown_banner')),
          findsNothing,
        );
      },
    );

    testWidgets(
      '4. Error and unknown entitlements keep navigation intact without countdown and deny Premium early access',
      (tester) async {
        _configureTallViewport(tester);
        final deps = await _createDependencies();
        addTearDown(() async {
          await deps.db.close();
          deps.prefsRepo.dispose();
        });

        final activeFeature = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2026, 1, 1),
          isActivatedInRelease: true,
        );

        for (final state in [
          PremiumEntitlementState.error,
          PremiumEntitlementState.unknown,
        ]) {
          final container = _createProfileContainer(
            db: deps.db,
            prefsRepo: deps.prefsRepo,
            repo: deps.repo,
            entitlementState: state,
            featureOverride: activeFeature,
            nowUtcOverride: DateTime.utc(2026, 1, 15),
          );

          await tester.pumpWidget(_buildProfileApp(container: container));
          await tester.pump(const Duration(milliseconds: 100));

          expect(
            find.byKey(const Key('profile_collage_entry_card')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('profile_collage_countdown_banner')),
            findsNothing,
          );

          final eval = EarlyAccessEngine(
            clock: () => DateTime.utc(2026, 1, 15),
          ).evaluate(feature: activeFeature, entitlementState: state);
          expect(
            eval.availabilityStatus,
            FeatureAvailabilityStatus.entitlementUnknown,
          );
          expect(eval.canCreateNew, isFalse);
        }
      },
    );

    testWidgets(
      '5. Inactive release countdown displays scheduled release notice without fake timer',
      (tester) async {
        _configureTallViewport(tester);
        final deps = await _createDependencies();
        addTearDown(() async {
          await deps.db.close();
          deps.prefsRepo.dispose();
        });

        // The production config now carries an activated official launch
        // timestamp, so this test pins the not-yet-activated variant
        // deterministically (launch-pending notice, no ticking countdown).
        final inactiveFeature = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2026, 1, 1),
          isActivatedInRelease: false,
        );

        final container = _createProfileContainer(
          db: deps.db,
          prefsRepo: deps.prefsRepo,
          repo: deps.repo,
          entitlementState: PremiumEntitlementState.free,
          featureOverride: inactiveFeature,
        );

        await tester.pumpWidget(
          _buildProfileApp(container: container, locale: const Locale('tr')),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.byKey(const Key('profile_collage_launch_pending_banner')),
          findsOneWidget,
        );
        expect(
          find.text(
            '90 günlük erken erişim süresi yayın tarihinde başlayacak.',
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('profile_collage_countdown_banner')),
          findsNothing,
        );
      },
    );

    testWidgets(
      '6. Defined UTC launch date displays exact days/hours/minutes countdown',
      (tester) async {
        _configureTallViewport(tester);
        final deps = await _createDependencies();
        addTearDown(() async {
          await deps.db.close();
          deps.prefsRepo.dispose();
        });

        // 2026-01-01T00:00Z + 90d 12h = 2026-04-01T12:00:00Z.
        // At 2026-01-15T10:30:00Z -> remaining = 76d 1h 30m.
        final feature = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2026, 1, 1),
          isActivatedInRelease: true,
        );
        final container = _createProfileContainer(
          db: deps.db,
          prefsRepo: deps.prefsRepo,
          repo: deps.repo,
          entitlementState: PremiumEntitlementState.free,
          featureOverride: feature,
          nowUtcOverride: DateTime.utc(2026, 1, 15, 10, 30),
        );

        await tester.pumpWidget(
          _buildProfileApp(container: container, locale: const Locale('tr')),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.byKey(const Key('profile_collage_countdown_banner')),
          findsOneWidget,
        );
        expect(
          find.text('Herkes için ücretsiz olmasına 76g 1s 30dk'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '7. After 90d + 12h UTC complete, countdown banner is removed and Free access unlocks',
      (tester) async {
        _configureTallViewport(tester);
        final deps = await _createDependencies();
        addTearDown(() async {
          await deps.db.close();
          deps.prefsRepo.dispose();
        });

        final feature = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2026, 1, 1),
          isActivatedInRelease: true,
        );
        final afterUnlock = DateTime.utc(2026, 4, 1, 12, 0);
        final container = _createProfileContainer(
          db: deps.db,
          prefsRepo: deps.prefsRepo,
          repo: deps.repo,
          entitlementState: PremiumEntitlementState.free,
          featureOverride: feature,
          nowUtcOverride: afterUnlock,
        );

        await tester.pumpWidget(
          _buildProfileApp(container: container, locale: const Locale('tr')),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.byKey(const Key('profile_collage_entry_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('profile_collage_countdown_banner')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('profile_collage_launch_pending_banner')),
          findsNothing,
        );

        final eval = EarlyAccessEngine(clock: () => afterUnlock).evaluate(
          feature: feature,
          entitlementState: PremiumEntitlementState.free,
        );
        expect(
          eval.availabilityStatus,
          FeatureAvailabilityStatus.availableToEveryone,
        );
        expect(eval.canCreateNew, isTrue);
      },
    );

    test(
      '8. Countdown calculation is identical across different device timezones',
      () {
        final feature = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2026, 1, 1),
          isActivatedInRelease: true,
        );

        // All three timestamps represent the exact same instant in UTC:
        // 2026-01-15T12:00:00Z -> unlock 2026-04-01T12:00Z -> 76d 0h 0m
        final instantUtc = DateTime.utc(2026, 1, 15, 12, 0, 0);
        final instantIstanbul = DateTime.parse('2026-01-15T15:00:00+03:00');
        final instantPacific = DateTime.parse('2026-01-15T04:00:00-08:00');

        final snapUtc = CollageCountdownSnapshot.compute(
          feature: feature,
          nowUtc: instantUtc,
        );
        final snapIstanbul = CollageCountdownSnapshot.compute(
          feature: feature,
          nowUtc: instantIstanbul,
        );
        final snapPacific = CollageCountdownSnapshot.compute(
          feature: feature,
          nowUtc: instantPacific,
        );

        expect(snapUtc.phase, CollageCountdownPhase.activeCountdown);
        expect(snapUtc.days, 76);
        expect(snapUtc.hours, 0);
        expect(snapUtc.minutes, 0);
        expect(snapIstanbul, snapUtc);
        expect(snapPacific, snapUtc);
      },
    );

    testWidgets(
      '9. Tapping Profile Collage card navigates cleanly to /collage via GoRouter',
      (tester) async {
        _configureTallViewport(tester);
        final deps = await _createDependencies();
        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(deps.db),
            repositoryProvider.overrideWithValue(deps.repo),
            preferencesRepositoryProvider.overrideWithValue(deps.prefsRepo),
            premiumEntitlementStateProvider.overrideWithValue(
              PremiumEntitlementState.free,
            ),
            isPremiumProvider.overrideWithValue(false),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await deps.db.close();
          deps.prefsRepo.dispose();
        });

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
        await tester.pump(const Duration(milliseconds: 100));

        container.read(routerProvider).go('/profile');
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 200));

        final card = find.byKey(const Key('profile_collage_entry_card'));
        expect(card, findsOneWidget);
        await tester.ensureVisible(card);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(card);
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.byType(CollageStudioShowcaseScreen), findsOneWidget);
      },
    );

    testWidgets(
      '10. Expiring Premium preserves saved collages in read-only archive while Profile card reappears',
      (tester) async {
        _configureTallViewport(tester);
        final tempRoot = Directory.systemTemp.createTempSync(
          'meowoirs_archive_keep_',
        );
        final docs = Directory(p.join(tempRoot.path, 'docs'));
        Directory(
          p.join(docs.path, 'meowoirs_photos'),
        ).createSync(recursive: true);
        Directory(p.join(docs.path, 'collages')).createSync(recursive: true);

        final deps = await _createDependencies();
        final collageRepo = CollageRepository(
          collageDao: deps.db.collageDao,
          memoryDao: deps.db.memoryDao,
          catDao: deps.db.catDao,
          documentsDirProvider: () async => docs,
          idGenerator: () => 'saved-while-premium',
        );

        final photoFile = File(p.join(docs.path, 'meowoirs_photos', 'cat.png'));
        photoFile.writeAsBytesSync(_samplePngBytes);

        final feature = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2026, 1, 1),
          isActivatedInRelease: true,
        );
        final duringEarlyAccess = DateTime.utc(2026, 1, 15);
        final engine = EarlyAccessEngine(clock: () => duringEarlyAccess);

        final premiumEval = engine.evaluate(
          feature: feature,
          entitlementState: PremiumEntitlementState.premium,
        );
        final created = (await tester.runAsync(
          () => collageRepo.createCollage(
            templateId: CollageTemplateId.polaroidInspired,
            sourcePhotoUris: [photoFile.path],
            accessEvaluation: premiumEval,
          ),
        ))!;
        expect(created.id, 'saved-while-premium');

        final freeEval = engine.evaluate(
          feature: feature,
          entitlementState: PremiumEntitlementState.free,
        );

        final savedProjects = (await tester.runAsync(
          () => collageRepo.getSavedCollages(),
        ))!;
        expect(savedProjects, hasLength(1));

        final archiveContainer = ProviderContainer(
          overrides: [
            collageRepositoryProvider.overrideWithValue(collageRepo),
            collageAccessEvaluationProvider.overrideWithValue(freeEval),
            savedCollagesStreamProvider.overrideWith(
              (_) => Stream.value(savedProjects),
            ),
          ],
        );

        addTearDown(() async {
          archiveContainer.dispose();
          await deps.db.close();
          deps.prefsRepo.dispose();
          try {
            if (tempRoot.existsSync()) {
              tempRoot.deleteSync(recursive: true);
            }
          } catch (_) {}
        });

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: archiveContainer,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const CollageArchiveScreen(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.byKey(const Key('collage_archive_readonly_notice')),
          findsOneWidget,
        );
        expect(find.byTooltip('Aç'), findsOneWidget);
        expect(find.byTooltip('Kolajı sil'), findsOneWidget);
        expect(find.byTooltip('Galeriye kaydet'), findsOneWidget);
        expect(find.byTooltip('Kolajı paylaş'), findsOneWidget);
      },
    );

    test(
      '11. All 10 ARB files contain new Profile Collage & countdown keys and placeholders',
      () {
        final arbDir = Directory('lib/core/localization');
        final arbFiles = arbDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.arb'))
            .toList();
        expect(arbFiles, hasLength(10));

        const keys = [
          'profileCollageTitle',
          'profileCollageSubtitle',
          'profileCollageLaunchPending',
          'profileCollageCountdown',
        ];

        for (final file in arbFiles) {
          final decoded =
              jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
          for (final key in keys) {
            final value = decoded[key];
            expect(value, isA<String>(), reason: '${file.path}: $key');
            expect(
              (value as String).trim(),
              isNotEmpty,
              reason: '${file.path}: $key',
            );
          }
          final countdown = decoded['profileCollageCountdown'] as String;
          expect(countdown, contains('{days}'));
          expect(countdown, contains('{hours}'));
          expect(countdown, contains('{minutes}'));
        }
      },
    );
  });
}
