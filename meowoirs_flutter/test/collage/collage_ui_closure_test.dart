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
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/collage_project.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/providers/collage_providers.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/features/collage/collage_screen.dart';
import 'package:meowoirs/services/ads/ad_entitlement_state.dart';
import 'package:meowoirs/services/collage/collage_branding_renderer.dart';
import 'package:meowoirs/services/collage/collage_export_service.dart';
import 'package:meowoirs/services/collage/collage_gallery_service.dart';
import 'package:meowoirs/services/collage/collage_share_service.dart';
import 'package:path/path.dart' as p;

const _png = <int>[
  0x89,
  0x50,
  0x4e,
  0x47,
  0x0d,
  0x0a,
  0x1a,
  0x0a,
  0x00,
  0x00,
  0x00,
  0x0d,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1f,
  0x15,
  0xc4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0a,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9c,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0d,
  0x0a,
  0x2d,
  0xb4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4e,
  0x44,
  0xae,
  0x42,
  0x60,
  0x82,
];

class _Picker extends ImagePicker {
  List<XFile> files = const [];
  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async => files;
}

class _ShareClient implements CollageSharePlatformClient {
  String? receivedPath;
  @override
  Future<CollagePlatformShareResult> sharePngFile({
    required String filePath,
    String? subject,
    String? text,
    Rect? sharePositionOrigin,
  }) async {
    receivedPath = filePath;
    return CollagePlatformShareResult.shared;
  }
}

class _GalleryClient implements CollageGalleryPlatformClient {
  bool access = true;
  String? receivedPath;
  @override
  Future<bool> hasAccess() async => access;
  @override
  Future<bool> requestAccess() async => access;
  @override
  Future<void> saveImageFile(String path) async => receivedPath = path;
}

class _ExportService extends CollageExportService {
  _ExportService(CollageRepository repo, this.run)
    : super(collageRepository: repo);

  final Future<CollageExportResult> Function(CollageProject project) run;

  @override
  Future<CollageExportResult> exportProjectFromBoundary({
    required CollageProject project,
    required GlobalKey repaintBoundaryKey,
    FeatureAccessEvaluation? accessEvaluation,
    CollageEditorAccess? editorAccess,
    int targetMaxDimensionPx = CollageExportConfig.defaultTargetMaxDimensionPx,
    bool enforceValidPhotoCount = true,
    bool? includeBranding,
    CollageBrandingCorner? brandingCornerOverride,
  }) => run(project);
}

class _Harness {
  _Harness(this.root, this.db, this.repo);
  final Directory root;
  final MeowoirsDatabase db;
  final CollageRepository repo;
  Directory get docs => Directory(p.join(root.path, 'docs'));
  Directory get photos => Directory(p.join(docs.path, 'meowoirs_photos'));
  Directory get exports => Directory(p.join(docs.path, 'collages'));

  Widget app({
    required Widget home,
    required FeatureAccessEvaluation evaluation,
    ImagePicker? picker,
    CollageExportService? exportService,
    CollageShareService? shareService,
    CollageGalleryService? galleryService,
    Stream<List<CollageProject>>? savedCollages,
  }) => ProviderScope(
    overrides: [
      collageAccessEvaluationProvider.overrideWith((ref) => evaluation),
      collageRepositoryProvider.overrideWithValue(repo),
      if (exportService != null)
        collageExportServiceProvider.overrideWithValue(exportService),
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
          ? CollageScreen(imagePicker: picker, useLegacyEditor: true)
          : home,
    ),
  );

  Widget routerApp({
    required FeatureAccessEvaluation evaluation,
    Stream<List<CollageProject>>? savedCollages,
    String initialLocation = '/collage',
  }) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/premium',
          builder: (_, _) => const Scaffold(body: Text('Premium destination')),
        ),
        GoRoute(
          path: '/collage',
          builder: (_, _) => const CollageScreen(useLegacyEditor: true),
          routes: [
            GoRoute(
              path: 'archive',
              builder: (_, _) => const CollageArchiveScreen(),
              routes: [
                GoRoute(
                  path: ':collageId',
                  builder: (_, state) => CollageDetailScreen(
                    collageId: state.pathParameters['collageId']!,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        collageAccessEvaluationProvider.overrideWith((ref) => evaluation),
        collageRepositoryProvider.overrideWithValue(repo),
        if (savedCollages != null)
          savedCollagesStreamProvider.overrideWith((ref) => savedCollages),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: MeowoirsTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  Future<String> writePhoto(String name, {bool inExports = false}) async {
    final file = File(p.join((inExports ? exports : photos).path, name));
    await file.writeAsBytes(_png);
    return file.path;
  }

  Future<CollageProject> seedCollage({String? exportedPath}) async {
    final photo = await writePhoto('seed.png');
    return repo.createCollage(
      templateId: CollageTemplateId.polaroidInspired,
      sourcePhotoUris: [photo],
      exportedFilePath: exportedPath,
    );
  }

  Future<void> dispose() async {
    await db.close();
    if (!root.existsSync()) return;
    for (var attempt = 0; attempt < 5; attempt++) {
      try {
        await root.delete(recursive: true);
        return;
      } on FileSystemException {
        if (attempt == 4) return;
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }
  }
}

Future<_Harness> _makeHarness() async {
  final root = await Directory.systemTemp.createTemp('meowoirs_closure_');
  final docs = Directory(p.join(root.path, 'docs'));
  await Directory(p.join(docs.path, 'meowoirs_photos')).create(recursive: true);
  await Directory(p.join(docs.path, 'collages')).create(recursive: true);
  final db = MeowoirsDatabase(NativeDatabase.memory());
  await db.customSelect('SELECT 1').get();
  var id = 0;
  final repo = CollageRepository(
    collageDao: db.collageDao,
    memoryDao: db.memoryDao,
    catDao: db.catDao,
    documentsDirProvider: () async => docs,
    idGenerator: () => 'closure-${id++}',
  );
  return _Harness(root, db, repo);
}

void _cleanup(WidgetTester tester, _Harness h) {
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.runAsync(h.dispose);
  });
}

FeatureAccessEvaluation _evaluation(
  PremiumEntitlementState state, {
  Object? launch = const _LaunchDate(),
  DateTime? at,
}) {
  final DateTime? launchDate = switch (launch) {
    _LaunchDate() => DateTime.utc(2026, 1, 1),
    DateTime date => date,
    _ => null,
  };
  return EarlyAccessEngine(clock: () => at ?? DateTime.utc(2026, 1, 15))
      .evaluate(
        feature: MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: launchDate,
          isActivatedInRelease: true,
        ),
        entitlementState: state,
        atTime: at ?? DateTime.utc(2026, 1, 15),
      );
}

class _LaunchDate {
  const _LaunchDate();
}

Future<void> _choosePolaroidAndGallery(
  WidgetTester tester,
  _Picker picker,
) async {
  await _selectPolaroid(tester);
  await tester.tap(find.text('Choose photos'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Device gallery'));
  await tester.pumpAndSettle();
}

Future<void> _selectPolaroid(WidgetTester tester) async {
  final template = find.byKey(const Key('collage_template_polaroid_inspired'));
  await tester.drag(
    find.byType(SingleChildScrollView).first,
    const Offset(-900, 0),
  );
  await tester.pumpAndSettle();
  await tester.tap(template);
  await tester.pumpAndSettle();
}

Future<void> _tapSave(WidgetTester tester) async {
  await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
  await tester.pumpAndSettle();
  final save = find.text('Save collage');
  await tester.tap(save);
}

Future<void> _tapExport(WidgetTester tester) async {
  await tester.drag(find.byType(ListView).first, const Offset(0, -320));
  await tester.pumpAndSettle();
  final button = find.ancestor(
    of: find.text('Export PNG'),
    matching: find.byType(OutlinedButton),
  );
  await tester.ensureVisible(button);
  await tester.tap(button);
}

void main() {
  group('Phase 3.1.4 final collage UI closure', () {
    testWidgets('memory photo selection preserves identity, preview and file', (
      tester,
    ) async {
      final h = (await tester.runAsync(_makeHarness))!;
      _cleanup(tester, h);
      final path = (await tester.runAsync(() => h.writePhoto('memory.png')))!;
      await tester.runAsync(() async {
        await h.db.catDao.insertCat(
          const Cat(
            id: 'cat-memory',
            name: 'Mochi',
            type: CatType.home,
            createdAt: 10,
          ),
        );
        await h.db.memoryDao.insertMemory(
          Memory(
            id: 'memory-42',
            catId: 'cat-memory',
            catName: 'Mochi',
            note: 'Nap time',
            photoUri: path,
            createdAt: 20,
          ),
        );
      });
      await tester.pumpWidget(
        h.app(
          home: const CollageScreen(useLegacyEditor: true),
          evaluation: _evaluation(PremiumEntitlementState.premium),
        ),
      );
      await tester.pumpAndSettle();
      await _selectPolaroid(tester);
      await tester.tap(find.text('Choose photos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select from memories'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nap time'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('collage_slot_image_0')), findsOneWidget);
      expect(find.byKey(const Key('collage_photo_0')), findsOneWidget);
      await _tapSave(tester);
      await tester.pumpAndSettle();
      final saved = await tester.runAsync(() => h.repo.getSavedCollages());
      expect(saved, hasLength(1));
      expect(saved!.single.sourceMemoryIds, ['memory-42']);
      expect(saved.single.sourcePhotoUris, [path]);
      expect(Directory(h.photos.path).listSync(), hasLength(1));
    });

    testWidgets('save persists collage and export writes a valid PNG file', (
      tester,
    ) async {
      final h = (await tester.runAsync(_makeHarness))!;
      _cleanup(tester, h);
      final source = (await tester.runAsync(() => h.writePhoto('picked.png')))!;
      final output = (await tester.runAsync(
        () => h.writePhoto('exported.png', inExports: true),
      ))!;
      final picker = _Picker()..files = [XFile(source)];
      var exportCalls = 0;
      final exportService = _ExportService(h.repo, (project) async {
        exportCalls++;
        final updated = await h.repo.updateCollage(
          project.copyWith(exportedFilePath: output),
        );
        return CollageExportResult.success(
          exportedFilePath: output,
          updatedProject: updated,
          pixelWidth: 1,
          pixelHeight: 1,
          byteLength: _png.length,
        );
      });
      await tester.pumpWidget(
        h.app(
          home: const CollageScreen(),
          evaluation: _evaluation(PremiumEntitlementState.premium),
          picker: picker,
          exportService: exportService,
        ),
      );
      await tester.pumpAndSettle();
      await _choosePolaroidAndGallery(tester, picker);
      await _tapSave(tester);
      await tester.pumpAndSettle();
      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();
      var saved = await tester.runAsync(() => h.repo.getSavedCollages());
      expect(saved, hasLength(1));
      final id = saved!.single.id;
      expect(await tester.runAsync(() => h.repo.getCollageById(id)), isNotNull);
      await _tapExport(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(exportCalls, 1);
      expect(find.text('PNG exported'), findsOneWidget);
      saved = await tester.runAsync(() => h.repo.getSavedCollages());
      final exportedPath = saved!.single.exportedFilePath!;
      expect(File(exportedPath).existsSync(), isTrue);
      expect(File(exportedPath).readAsBytesSync().take(8), _png.take(8));
    });

    testWidgets(
      'export failure reports error and preserves saved record and PNG',
      (tester) async {
        final h = (await tester.runAsync(_makeHarness))!;
        _cleanup(tester, h);
        final source = (await tester.runAsync(
          () => h.writePhoto('picked.png'),
        ))!;
        final oldPng = (await tester.runAsync(
          () => h.writePhoto('old.png', inExports: true),
        ))!;
        final picker = _Picker()..files = [XFile(source)];
        final failing = _ExportService(
          h.repo,
          (_) => Future.value(
            const CollageExportResult.failure(
              errorCode: CollageExportErrorCode.renderFailed,
              errorMessage: 'test capture failed',
            ),
          ),
        );
        await tester.pumpWidget(
          h.app(
            home: const CollageScreen(),
            evaluation: _evaluation(PremiumEntitlementState.premium),
            picker: picker,
            exportService: failing,
          ),
        );
        await tester.pumpAndSettle();
        await _choosePolaroidAndGallery(tester, picker);
        await _tapSave(tester);
        await tester.pumpAndSettle();
        tester
            .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
            .hideCurrentSnackBar();
        await tester.pumpAndSettle();
        final before = (await tester.runAsync(() => h.repo.getSavedCollages()))!
            .single;
        await h.repo.updateCollage(before.copyWith(exportedFilePath: oldPng));
        await _tapExport(tester);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Export failed'), findsOneWidget);
        final after = await tester.runAsync(
          () => h.repo.getCollageById(before.id),
        );
        expect(after!.sourcePhotoUris, before.sourcePhotoUris);
        expect(after.exportedFilePath, oldPng);
        expect(File(oldPng).existsSync(), isTrue);
      },
    );

    testWidgets('archive invokes sharing and gallery services with saved PNG', (
      tester,
    ) async {
      final h = (await tester.runAsync(_makeHarness))!;
      _cleanup(tester, h);
      final png = (await tester.runAsync(
        () => h.writePhoto('archive.png', inExports: true),
      ))!;
      final project = await tester.runAsync(
        () => h.seedCollage(exportedPath: png),
      );
      final shareClient = _ShareClient();
      final galleryClient = _GalleryClient();
      await tester.pumpWidget(
        h.app(
          home: const CollageArchiveScreen(),
          evaluation: _evaluation(PremiumEntitlementState.premium),
          shareService: CollageShareService(client: shareClient),
          galleryService: CollageGalleryService(client: galleryClient),
          savedCollages: Stream.value([project!]),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Share collage'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Save to gallery'));
      await tester.pumpAndSettle();
      expect(shareClient.receivedPath, png);
      expect(galleryClient.receivedPath, png);
    });

    testWidgets('archive gallery permission denial stays safe', (tester) async {
      final h = (await tester.runAsync(_makeHarness))!;
      _cleanup(tester, h);
      final png = (await tester.runAsync(
        () => h.writePhoto('denied.png', inExports: true),
      ))!;
      final project = await tester.runAsync(
        () => h.seedCollage(exportedPath: png),
      );
      final client = _GalleryClient()..access = false;
      await tester.pumpWidget(
        h.app(
          home: const CollageArchiveScreen(),
          evaluation: _evaluation(PremiumEntitlementState.premium),
          galleryService: CollageGalleryService(client: client),
          savedCollages: Stream.value([project!]),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Save to gallery'));
      await tester.pumpAndSettle();
      expect(client.receivedPath, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty archive state is shown when there are no collages', (
      tester,
    ) async {
      final h = (await tester.runAsync(_makeHarness))!;
      _cleanup(tester, h);
      await tester.pumpWidget(
        h.app(
          home: const CollageArchiveScreen(),
          evaluation: _evaluation(PremiumEntitlementState.premium),
          savedCollages: Stream.value(const <CollageProject>[]),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Empty archive'), findsOneWidget);
    });

    testWidgets(
      'saved listing tolerates a missing preview and confirms deletion',
      (tester) async {
        final h = (await tester.runAsync(_makeHarness))!;
        _cleanup(tester, h);
        final project = await tester.runAsync(
          () => h.seedCollage(
            exportedPath: p.join(h.exports.path, 'missing.png'),
          ),
        );
        await tester.pumpWidget(
          h.app(
            home: const CollageArchiveScreen(),
            evaluation: _evaluation(PremiumEntitlementState.premium),
            savedCollages: Stream.value([project!]),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byTooltip('Open'), findsOneWidget);
        expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
        await tester.tap(find.byTooltip('Delete collage'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(
          await tester.runAsync(() => h.repo.getSavedCollages()),
          hasLength(1),
        );
        await tester.tap(find.byTooltip('Delete collage'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete collage').last);
        await tester.pumpAndSettle();
        expect(await tester.runAsync(() => h.repo.getSavedCollages()), isEmpty);
      },
    );

    testWidgets('detail opens from archive and back returns to archive', (
      tester,
    ) async {
      final h = (await tester.runAsync(_makeHarness))!;
      _cleanup(tester, h);
      final project = await tester.runAsync(() => h.seedCollage());
      await tester.pumpWidget(
        h.routerApp(
          evaluation: _evaluation(PremiumEntitlementState.premium),
          savedCollages: Stream.value([project!]),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('My collages'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Preview'), findsOneWidget);
      expect(find.byKey(const Key('collage_slot_image_0')), findsOneWidget);
      expect(project, isNotNull);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Empty archive'), findsNothing);
      expect(find.byTooltip('Open'), findsOneWidget);
    });

    testWidgets(
      'inactive release countdown keeps free users in preview mode and unlocks immediately for premium',
      (tester) async {
        final h = (await tester.runAsync(_makeHarness))!;
        _cleanup(tester, h);
        // Explicitly-inactive feature: the production config now carries an
        // activated official timestamp, so this test constructs the
        // not-yet-activated variant deterministically.
        final inactiveFeature = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2026, 1, 1),
          isActivatedInRelease: false,
        );
        await tester.pumpWidget(
          h.app(
            home: const CollageScreen(useLegacyEditor: true),
            evaluation: EarlyAccessEngine(clock: () => DateTime.utc(2026))
                .evaluate(
                  feature: inactiveFeature,
                  entitlementState: PremiumEntitlementState.free,
                ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('collage_coming_soon_card')),
          findsOneWidget,
        );
        expect(find.text('Coming soon'), findsOneWidget);
        expect(find.text('Save collage'), findsNothing);
        expect(await tester.runAsync(() => h.repo.getSavedCollages()), isEmpty);

        // Premium unlocks editor immediately even when release countdown is inactive
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(
          h.app(
            home: const CollageScreen(useLegacyEditor: true),
            evaluation: EarlyAccessEngine(clock: () => DateTime.utc(2026))
                .evaluate(
                  feature: inactiveFeature,
                  entitlementState: PremiumEntitlementState.premium,
                ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
        await tester.pumpAndSettle();
        expect(find.text('Save collage'), findsOneWidget);
      },
    );

    testWidgets('unknown, loading and error entitlement states fail closed', (
      tester,
    ) async {
      for (final state in [
        PremiumEntitlementState.unknown,
        PremiumEntitlementState.loading,
        PremiumEntitlementState.error,
      ]) {
        final h = (await tester.runAsync(_makeHarness))!;
        await tester.pumpWidget(
          h.app(
            home: const CollageScreen(useLegacyEditor: true),
            evaluation: _evaluation(state),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Save collage'), findsNothing);
        expect(
          find.byKey(const Key('collage_preview_examples_section')),
          findsOneWidget,
        );
        expect(await tester.runAsync(() => h.repo.getSavedCollages()), isEmpty);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(h.dispose);
      }
    });

    testWidgets('free early-access unlock CTA navigates to premium route', (
      tester,
    ) async {
      final h = (await tester.runAsync(_makeHarness))!;
      _cleanup(tester, h);
      await tester.pumpWidget(
        h.routerApp(evaluation: _evaluation(PremiumEntitlementState.free)),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('collage_early_access_lock_card')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('collage_unlock_premium_button')));
      await tester.pumpAndSettle();
      expect(find.text('Premium destination'), findsOneWidget);
    });

    testWidgets('premium early access and free after 90d 12h allow creation', (
      tester,
    ) async {
      for (final evaluation in [
        _evaluation(PremiumEntitlementState.premium),
        _evaluation(
          PremiumEntitlementState.free,
          at: DateTime.utc(2026, 4, 1, 12),
        ),
      ]) {
        final h = (await tester.runAsync(_makeHarness))!;
        final path = (await tester.runAsync(
          () => h.writePhoto('allowed-${evaluation.entitlementState.name}.png'),
        ))!;
        final picker = _Picker()..files = [XFile(path)];
        await tester.pumpWidget(
          h.app(
            home: const CollageScreen(),
            evaluation: evaluation,
            picker: picker,
          ),
        );
        await tester.pumpAndSettle();
        await _choosePolaroidAndGallery(tester, picker);
        await _tapSave(tester);
        await tester.pumpAndSettle();
        expect(
          await tester.runAsync(() => h.repo.getSavedCollages()),
          hasLength(1),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(seconds: 1)),
        );
        await tester.runAsync(h.dispose);
      }
    });

    testWidgets(
      'free entitlement allows viewing, downloading, sharing, and deleting saved collages',
      (tester) async {
        final h = (await tester.runAsync(_makeHarness))!;
        _cleanup(tester, h);
        final project = await tester.runAsync(() => h.seedCollage());
        await tester.pumpWidget(
          h.app(
            home: const CollageArchiveScreen(),
            evaluation: _evaluation(PremiumEntitlementState.free),
            savedCollages: Stream.value([project!]),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byTooltip('Open'), findsOneWidget);
        expect(find.byTooltip('Delete collage'), findsOneWidget);
        expect(find.byTooltip('Save to gallery'), findsOneWidget);
        expect(find.byTooltip('Share collage'), findsOneWidget);
      },
    );

    testWidgets('collage routes render at narrow, medium and large widths', (
      tester,
    ) async {
      final h = (await tester.runAsync(_makeHarness))!;
      _cleanup(tester, h);
      final project = await tester.runAsync(() => h.seedCollage());
      for (final size in [
        const Size(320, 640),
        const Size(700, 900),
        const Size(1200, 1000),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        for (final route in [
          '/collage',
          '/collage/archive',
          '/collage/archive/${project!.id}',
        ]) {
          await tester.pumpWidget(
            h.routerApp(
              evaluation: _evaluation(PremiumEntitlementState.premium),
              initialLocation: route,
              savedCollages: Stream.value([project]),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$route at $size');
        }
      }
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}
