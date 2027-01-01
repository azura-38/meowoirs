import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/collage_project.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/data/providers/collage_providers.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/features/collage/collage_screen.dart';
import 'package:meowoirs/services/collage/collage_gallery_service.dart';
import 'package:meowoirs/services/collage/collage_share_service.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:path/path.dart' as p;

final _pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a1h8AAAAASUVORK5CYII=',
);

class _FakePicker extends ImagePicker {
  List<XFile> files = const <XFile>[];

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async => files;
}

class _ConfigurableShareClient implements CollageSharePlatformClient {
  CollagePlatformShareResult result = CollagePlatformShareResult.shared;
  bool shouldThrow = false;

  @override
  Future<CollagePlatformShareResult> sharePngFile({
    required String filePath,
    String? subject,
    String? text,
    Rect? sharePositionOrigin,
  }) async {
    if (shouldThrow) throw Exception('share failure');
    return result;
  }
}

class _ConfigurableGalleryClient implements CollageGalleryPlatformClient {
  bool access = true;
  String? savedPath;

  @override
  Future<bool> hasAccess() async => access;

  @override
  Future<bool> requestAccess() async => access;

  @override
  Future<void> saveImageFile(String path) async => savedPath = path;
}

class _HardeningHarness {
  _HardeningHarness(this.root, this.db, this.repo);

  final Directory root;
  final MeowoirsDatabase db;
  final CollageRepository repo;

  Directory get docs => Directory(p.join(root.path, 'docs'));
  Directory get photos => Directory(p.join(docs.path, 'meowoirs_photos'));
  Directory get exports => Directory(p.join(docs.path, 'collages'));

  Future<String> writePng(String name, {bool inExports = false}) async {
    final file = File(p.join((inExports ? exports : photos).path, name));
    await file.writeAsBytes(_pngBytes);
    return file.path;
  }

  Future<CollageProject> seedProject({String? exportedPath}) async {
    final photo = await writePng('seed.png');
    return repo.createCollage(
      templateId: CollageTemplateId.polaroidInspired,
      sourcePhotoUris: [photo],
      exportedFilePath: exportedPath,
    );
  }

  Widget app({
    required Widget home,
    required FeatureAccessEvaluation evaluation,
    ImagePicker? picker,
    CollageShareService? shareService,
    CollageGalleryService? galleryService,
    Stream<List<CollageProject>>? savedCollages,
  }) {
    return ProviderScope(
      overrides: [
        collageAccessEvaluationProvider.overrideWith((ref) => evaluation),
        collageRepositoryProvider.overrideWithValue(repo),
        if (shareService != null)
          collageShareServiceProvider.overrideWithValue(shareService),
        if (galleryService != null)
          collageGalleryServiceProvider.overrideWithValue(galleryService),
        if (savedCollages != null)
          savedCollagesStreamProvider.overrideWith((ref) => savedCollages),
      ],
      child: MaterialApp(
        theme: MeowoirsTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home is CollageScreen && picker != null
            ? CollageScreen(
                imagePicker: picker,
                useLegacyEditor: home.useLegacyEditor,
              )
            : home,
      ),
    );
  }

  Widget routerApp({
    required FeatureAccessEvaluation evaluation,
    String initialLocation = '/collage',
  }) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/premium',
          builder: (_, _) => const Scaffold(body: Text('Premium screen')),
        ),
        GoRoute(
          path: '/collage',
          builder: (_, _) => const CollageScreen(useLegacyEditor: true),
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        collageAccessEvaluationProvider.overrideWith((ref) => evaluation),
        collageRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: MeowoirsTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  Future<void> dispose() async {
    await db.close();
    if (root.existsSync()) {
      await root.delete(recursive: true);
    }
  }
}

Future<_HardeningHarness> _createHarness() async {
  final root = await Directory.systemTemp.createTemp('meowoirs_hardening_');
  final docs = Directory(p.join(root.path, 'docs'));
  await Directory(p.join(docs.path, 'meowoirs_photos')).create(recursive: true);
  await Directory(p.join(docs.path, 'collages')).create(recursive: true);
  final db = MeowoirsDatabase(NativeDatabase.memory());
  await db.customSelect('SELECT 1').get();
  var seq = 0;
  final repo = CollageRepository(
    collageDao: db.collageDao,
    memoryDao: db.memoryDao,
    catDao: db.catDao,
    documentsDirProvider: () async => docs,
    idGenerator: () => 'hardening-${seq++}',
  );
  return _HardeningHarness(root, db, repo);
}

void _registerTearDown(WidgetTester tester, _HardeningHarness h) {
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(h.dispose);
  });
}

FeatureAccessEvaluation _eval(
  PremiumEntitlementState state, {
  required DateTime at,
}) {
  return EarlyAccessEngine(clock: () => at).evaluate(
    feature: MeowoirsFeatureRegistry.collageFeature(
      launchDateUtc: DateTime.utc(2026, 1, 1),
      isActivatedInRelease: true,
    ),
    entitlementState: state,
    atTime: at,
  );
}

void main() {
  group('Collage UI audit hardening', () {
    testWidgets(
      'free early access lock card renders days/hours countdown and routes to /premium',
      (tester) async {
        final h = (await tester.runAsync(_createHarness))!;
        _registerTearDown(tester, h);

        await tester.pumpWidget(
          h.routerApp(
            evaluation: _eval(
              PremiumEntitlementState.free,
              at: DateTime.utc(2026, 1, 15),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('collage_early_access_lock_card')),
          findsOneWidget,
        );
        expect(find.text('COLLAGE UNLOCKS IN'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('collage_large_countdown_display')),
            matching: find.text('76'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('collage_large_countdown_display')),
            matching: find.text('0'),
          ),
          findsNWidgets(2),
        );

        await tester.tap(
          find.byKey(const Key('collage_unlock_premium_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Premium screen'), findsOneWidget);

        // Also check <24 hours remaining countdown formatting (12h left before 2026-04-01T00:00Z)
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(
          h.app(
            home: const CollageScreen(useLegacyEditor: true),
            evaluation: _eval(
              PremiumEntitlementState.free,
              at: DateTime.utc(2026, 3, 31, 12),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byKey(const Key('collage_large_countdown_display')),
            matching: find.text('0'),
          ),
          findsNWidgets(2),
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('collage_large_countdown_display')),
            matching: find.text('12'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'entitlement error renders retry button without throwing when tapped',
      (tester) async {
        final h = (await tester.runAsync(_createHarness))!;
        _registerTearDown(tester, h);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              collageAccessEvaluationProvider.overrideWith(
                (_) => _eval(
                  PremiumEntitlementState.error,
                  at: DateTime.utc(2026, 1, 15),
                ),
              ),
              collageRepositoryProvider.overrideWithValue(h.repo),
              revenueCatServiceProvider.overrideWithValue(
                RevenueCatService.instance,
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const CollageScreen(useLegacyEditor: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final retry = find.byKey(const Key('collage_entitlement_retry_button'));
        expect(retry, findsOneWidget);
        await tester.tap(retry);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'missing photo file in selection renders broken-image fallback without crash',
      (tester) async {
        final h = (await tester.runAsync(_createHarness))!;
        _registerTearDown(tester, h);

        final source = (await tester.runAsync(() => h.writePng('temp.png')))!;
        final picker = _FakePicker()..files = [XFile(source)];

        await tester.pumpWidget(
          h.app(
            home: CollageScreen(imagePicker: picker, useLegacyEditor: true),
            evaluation: _eval(
              PremiumEntitlementState.premium,
              at: DateTime.utc(2026, 1, 15),
            ),
            picker: picker,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Choose photos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Device gallery'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('collage_photo_0')), findsOneWidget);

        // Delete photo on disk and switch template to force rebuild
        await tester.runAsync(() async {
          for (final file in h.photos.listSync().whereType<File>()) {
            await file.delete();
          }
        });
        await tester.tap(find.byKey(const Key('collage_template_two_photo')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('collage_photo_missing_0')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'archive shows share/gallery feedback accurately and ignores share dismissal',
      (tester) async {
        final h = (await tester.runAsync(_createHarness))!;
        _registerTearDown(tester, h);

        final png = (await tester.runAsync(
          () => h.writePng('archive_feedback.png', inExports: true),
        ))!;
        final project = (await tester.runAsync(
          () => h.seedProject(exportedPath: png),
        ))!;

        final shareClient = _ConfigurableShareClient()
          ..result = CollagePlatformShareResult.dismissed;
        final galleryClient = _ConfigurableGalleryClient()..access = false;

        await tester.pumpWidget(
          h.app(
            home: const CollageArchiveScreen(),
            evaluation: _eval(
              PremiumEntitlementState.premium,
              at: DateTime.utc(2026, 1, 15),
            ),
            shareService: CollageShareService(client: shareClient),
            galleryService: CollageGalleryService(client: galleryClient),
            savedCollages: Stream.value([project]),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Share collage'));
        await tester.pumpAndSettle();
        expect(find.text('Sharing failed'), findsNothing);

        shareClient.shouldThrow = true;
        await tester.tap(find.byTooltip('Share collage'));
        await tester.pumpAndSettle();
        expect(find.text('Sharing failed'), findsOneWidget);

        tester
            .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
            .hideCurrentSnackBar();
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Save to gallery'));
        await tester.pumpAndSettle();
        expect(find.text('Permission denied'), findsOneWidget);
      },
    );

    testWidgets(
      'detail screen surfaces permissionDenied and saved gallery feedback',
      (tester) async {
        final h = (await tester.runAsync(_createHarness))!;
        _registerTearDown(tester, h);

        final png = (await tester.runAsync(
          () => h.writePng('detail_feedback.png', inExports: true),
        ))!;
        final project = (await tester.runAsync(
          () => h.seedProject(exportedPath: png),
        ))!;

        final shareClient = _ConfigurableShareClient()
          ..result = CollagePlatformShareResult.dismissed;
        final galleryClient = _ConfigurableGalleryClient()..access = false;

        await tester.pumpWidget(
          h.app(
            home: CollageDetailScreen(collageId: project.id),
            evaluation: _eval(
              PremiumEntitlementState.premium,
              at: DateTime.utc(2026, 1, 15),
            ),
            shareService: CollageShareService(client: shareClient),
            galleryService: CollageGalleryService(client: galleryClient),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Share collage'));
        await tester.pumpAndSettle();
        expect(find.text('Sharing failed'), findsNothing);

        await tester.tap(find.text('Save to gallery'));
        await tester.pumpAndSettle();
        expect(find.text('Permission denied'), findsOneWidget);

        tester
            .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
            .hideCurrentSnackBar();
        await tester.pumpAndSettle();

        galleryClient.access = true;
        await tester.tap(find.text('Save to gallery'));
        await tester.pumpAndSettle();
        expect(find.text('Saved to gallery'), findsOneWidget);
      },
    );

    testWidgets(
      'archive renders read-only notice banner only when isSavedArchiveReadOnly is true',
      (tester) async {
        final h = (await tester.runAsync(_createHarness))!;
        _registerTearDown(tester, h);
        final project = (await tester.runAsync(() => h.seedProject()))!;

        await tester.pumpWidget(
          h.app(
            home: const CollageArchiveScreen(),
            evaluation: _eval(
              PremiumEntitlementState.free,
              at: DateTime.utc(2026, 1, 15),
            ),
            savedCollages: Stream.value([project]),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('collage_archive_readonly_notice')),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(
          h.app(
            home: const CollageArchiveScreen(),
            evaluation: _eval(
              PremiumEntitlementState.premium,
              at: DateTime.utc(2026, 1, 15),
            ),
            savedCollages: Stream.value([project]),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('collage_archive_readonly_notice')),
          findsNothing,
        );
      },
    );
  });
}
