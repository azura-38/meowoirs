import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show MigrationStrategy, QueryExecutor;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/collage/presets/editorial_templates.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/collage_project.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/data/providers/collage_providers.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/features/collage/collage_screen.dart';
import 'package:meowoirs/features/collage/showcase/collage_studio_showcase_screen.dart';
import 'package:meowoirs/features/settings/settings_screen.dart';
import 'package:meowoirs/services/ads/ad_entitlement_state.dart';
import 'package:meowoirs/services/collage/collage_branding_renderer.dart';
import 'package:meowoirs/services/collage/collage_export_service.dart';
import 'package:meowoirs/services/collage/collage_gallery_service.dart';
import 'package:meowoirs/services/collage/collage_share_service.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

Future<Uint8List> _renderSolidPng({
  int width = 640,
  int height = 640,
  Color color = const Color(0xFFFAF7F0),
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = color,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

Future<int> _countChangedPixelsInCorner({
  required Uint8List baselinePng,
  required Uint8List targetPng,
  required CollageBrandingCorner corner,
}) async {
  final c1 = await ui.instantiateImageCodec(baselinePng);
  final c2 = await ui.instantiateImageCodec(targetPng);
  final f1 = await c1.getNextFrame();
  final f2 = await c2.getNextFrame();
  final i1 = f1.image;
  final i2 = f2.image;
  final b1 = (await i1.toByteData(
    format: ui.ImageByteFormat.rawRgba,
  ))!.buffer.asUint8List();
  final b2 = (await i2.toByteData(
    format: ui.ImageByteFormat.rawRgba,
  ))!.buffer.asUint8List();
  final w = i1.width;
  final h = i1.height;
  i1.dispose();
  i2.dispose();
  c1.dispose();
  c2.dispose();

  final halfW = w ~/ 2;
  final halfH = h ~/ 2;
  final startX = (corner == CollageBrandingCorner.topLeft ||
          corner == CollageBrandingCorner.bottomLeft)
      ? 0
      : halfW;
  final startY = (corner == CollageBrandingCorner.topLeft ||
          corner == CollageBrandingCorner.topRight)
      ? 0
      : halfH;
  var diffs = 0;
  for (var y = startY; y < startY + halfH; y++) {
    for (var x = startX; x < startX + halfW; x++) {
      final idx = (y * w + x) * 4;
      if (b1[idx] != b2[idx] ||
          b1[idx + 1] != b2[idx + 1] ||
          b1[idx + 2] != b2[idx + 2] ||
          b1[idx + 3] != b2[idx + 3]) {
        diffs++;
      }
    }
  }
  return diffs;
}

class _SpyGalleryClient implements CollageGalleryPlatformClient {
  bool granted = true;
  bool shouldThrow = false;
  final List<String> savedPaths = <String>[];
  final List<Uint8List> savedBytes = <Uint8List>[];

  @override
  Future<bool> hasAccess() async => granted;

  @override
  Future<bool> requestAccess() async => granted;

  @override
  Future<void> saveImageFile(String path) async {
    if (shouldThrow) throw Exception('Simulated gallery error');
    savedPaths.add(path);
    savedBytes.add(File(path).readAsBytesSync());
  }
}

class _SpyShareClient implements CollageSharePlatformClient {
  CollagePlatformShareResult result = CollagePlatformShareResult.shared;
  bool shouldThrow = false;
  final List<String> sharedPaths = <String>[];
  final List<Uint8List> sharedBytes = <Uint8List>[];
  final List<String?> subjects = <String?>[];

  @override
  Future<CollagePlatformShareResult> sharePngFile({
    required String filePath,
    String? subject,
    String? text,
    Rect? sharePositionOrigin,
  }) async {
    if (shouldThrow) throw Exception('Simulated share error');
    sharedPaths.add(filePath);
    sharedBytes.add(File(filePath).readAsBytesSync());
    subjects.add(subject);
    return result;
  }
}

class _FailingUpdateRepo extends CollageRepository {
  _FailingUpdateRepo({
    required super.collageDao,
    required super.memoryDao,
    super.catDao,
    super.documentsDirProvider,
  });

  @override
  Future<CollageProject> updateCollage(
    CollageProject updated, {
    FeatureAccessEvaluation? accessEvaluation,
    CollageEditorAccess? editorAccess,
  }) async {
    throw StateError('Simulated SQLite commit failure');
  }
}

class _LegacyV3Db extends MeowoirsDatabase {
  _LegacyV3Db(QueryExecutor e) : super(e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await customStatement('''
        CREATE TABLE cats (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          avatar_uri TEXT,
          birth_date TEXT,
          notes TEXT,
          created_at INTEGER NOT NULL
        );
      ''');
      await customStatement('''
        CREATE TABLE memories (
          id TEXT NOT NULL PRIMARY KEY,
          cat_id TEXT NOT NULL,
          cat_name TEXT NOT NULL,
          note TEXT NOT NULL,
          photo_uri TEXT,
          cat_mood TEXT,
          user_mood TEXT,
          created_at INTEGER NOT NULL
        );
      ''');
      await customStatement('''
        CREATE TABLE collages (
          id TEXT NOT NULL PRIMARY KEY,
          template_id TEXT NOT NULL,
          source_photo_uris_json TEXT NOT NULL,
          include_text_overlay INTEGER NOT NULL DEFAULT 0,
          preset_quote TEXT NOT NULL DEFAULT 'none',
          custom_caption TEXT NOT NULL DEFAULT '',
          cat_id TEXT,
          cat_name TEXT,
          memory_date_iso TEXT,
          include_app_branding INTEGER NOT NULL DEFAULT 0,
          exported_file_path TEXT,
          editor_state_json TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        );
      ''');
    },
  );
}

class _Harness {
  _Harness({
    required this.root,
    required this.docs,
    required this.tempDir,
    required this.db,
    required this.prefsRepo,
    required this.mainRepo,
    required this.collageRepo,
    required this.exportService,
    required this.galleryClient,
    required this.shareClient,
  });

  final Directory root;
  final Directory docs;
  final Directory tempDir;
  final MeowoirsDatabase db;
  final PreferencesRepository prefsRepo;
  final DriftMeowoirsRepository mainRepo;
  final CollageRepository collageRepo;
  final CollageExportService exportService;
  final _SpyGalleryClient galleryClient;
  final _SpyShareClient shareClient;

  CollageGalleryService get galleryService =>
      CollageGalleryService(client: galleryClient);
  CollageShareService get shareService => CollageShareService(
    client: shareClient,
    documentsDirProvider: () async => docs,
    tempDirProvider: () async => tempDir,
    deferTempCleanupOnAndroid: false,
  );

  Future<String> writeSourcePhoto(String name) async {
    final bytes = await _renderSolidPng(width: 64, height: 64);
    final f = File(p.join(docs.path, 'meowoirs_photos', name));
    await f.writeAsBytes(bytes);
    return f.path;
  }

  Future<void> dispose() async {
    LocalPhotoStorage.setCachedDocumentsDirForTesting(null);
    await db.close();
    prefsRepo.dispose();
    if (root.existsSync()) {
      try {
        await root.delete(recursive: true);
      } catch (_) {}
    }
  }
}

Future<_Harness> _makeHarness({
  bool fileBackedDb = false,
  Uint8List? fakeCapturedPng,
  bool failCapture = false,
  Map<String, Object> initialPrefs = const {},
}) async {
  final root = await Directory.systemTemp.createTemp('meowoirs_saved_wm_');
  final docs = Directory(p.join(root.path, 'docs'));
  final tempDir = Directory(p.join(root.path, 'tmp'));
  await Directory(p.join(docs.path, 'meowoirs_photos')).create(recursive: true);
  await Directory(p.join(docs.path, 'collages')).create(recursive: true);
  await tempDir.create(recursive: true);
  LocalPhotoStorage.setCachedDocumentsDirForTesting(docs);

  SharedPreferences.setMockInitialValues(<String, Object>{
    'onboarding_completed': true,
    'accepted_legal_version': '1.2',
    'accepted_privacy_policy_version': '1.2',
    'accepted_terms_version': '1.2',
    'accepted_legal_at': '2026-12-22T09:00:00.000Z',
    ...initialPrefs,
  });
  final prefs = await SharedPreferences.getInstance();
  final prefsRepo = PreferencesRepository(prefs);
  final dbFile = File(p.join(root.path, 'meowoirs_test.sqlite'));
  final db = MeowoirsDatabase(
    fileBackedDb ? NativeDatabase(dbFile) : NativeDatabase.memory(),
  );
  await db.customSelect('SELECT 1').get();
  final mainRepo = DriftMeowoirsRepository(
    catDao: db.catDao,
    memoryDao: db.memoryDao,
    collageDao: db.collageDao,
    preferencesRepository: prefsRepo,
    documentsDirProvider: () async => docs,
  );
  var seq = 0;
  final collageRepo = CollageRepository(
    collageDao: db.collageDao,
    memoryDao: db.memoryDao,
    catDao: db.catDao,
    documentsDirProvider: () async => docs,
    idGenerator: () => 'saved-col-${seq++}',
  );
  final exportService = CollageExportService(
    collageRepository: collageRepo,
    boundaryCapturer: failCapture
        ? ({required repaintBoundaryKey, required targetMaxDimensionPx}) async =>
              null
        : (fakeCapturedPng != null
              ? ({
                  required repaintBoundaryKey,
                  required targetMaxDimensionPx,
                }) async => fakeCapturedPng
              : null),
    random: math.Random(42),
    brandingRenderer: CollageBrandingRenderer(logoLoader: () async => null),
  );
  return _Harness(
    root: root,
    docs: docs,
    tempDir: tempDir,
    db: db,
    prefsRepo: prefsRepo,
    mainRepo: mainRepo,
    collageRepo: collageRepo,
    exportService: exportService,
    galleryClient: _SpyGalleryClient(),
    shareClient: _SpyShareClient(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MEOWOIRS Saved Collages, Export & Watermark — All 16 Scenarios', () {
    testWidgets(
      '1, 7, 8 & 9. Real Save creates watermarked PNG + thumbnail + DB metadata; Free Save, Download and Share all preserve the exact same watermark corner',
      (tester) async {
        final rawPng = (await tester.runAsync(() => _renderSolidPng()))!;
        final h = (await tester.runAsync(
          () => _makeHarness(fakeCapturedPng: rawPng),
        ))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(h.dispose);
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(h.db),
              preferencesRepositoryProvider.overrideWithValue(h.prefsRepo),
              collageRepositoryProvider.overrideWithValue(h.collageRepo),
              collageExportServiceProvider.overrideWithValue(h.exportService),
              collageGalleryServiceProvider.overrideWithValue(h.galleryService),
              collageShareServiceProvider.overrideWithValue(h.shareService),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
              earlyAccessClockProvider.overrideWithValue(
                () => DateTime.utc(2027, 1, 15),
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: CollageScreen(
                initialEditorStateJson: EditorialTemplateCatalog.byId(
                  'linen-monograph',
                ).buildSampleState().serialize(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap Save (app-internal archive ONLY — must NOT write to device gallery)
        await tester.tap(find.byTooltip('Save'));
        for (var i = 0; i < 25; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          final done = (await tester.runAsync(() async {
            await Future<void>.delayed(const Duration(milliseconds: 50));
            final list = await h.collageRepo.getSavedCollages();
            return list.isNotEmpty && list.single.exportedFilePath != null;
          }))!;
          if (done) break;
        }
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          h.galleryClient.savedPaths,
          isEmpty,
          reason: 'Save stores in app archive only, not device gallery',
        );

        final savedList = (await tester.runAsync(
          () => h.collageRepo.getSavedCollages(),
        ))!;
        expect(savedList, hasLength(1));
        final saved = savedList.single;

        // 1. Real PNG file + thumbnail + DB metadata created
        expect(saved.title, 'Linen Monograph');
        expect(saved.exportedFilePath, isNotNull);
        expect(saved.thumbnailFilePath, isNotNull);
        expect(File(saved.exportedFilePath!).existsSync(), isTrue);
        expect(File(saved.thumbnailFilePath!).existsSync(), isTrue);
        expect(saved.includeAppBranding, isTrue);
        expect(saved.watermarkCorner, isNotNull);
        expect(saved.exportMetadata, isNotNull);
        expect(saved.exportMetadata!.watermarked, isTrue);
        expect(saved.exportMetadata!.width, 640);
        expect(saved.exportMetadata!.height, 640);
        expect(saved.exportMetadata!.watermarkCorner, saved.watermarkCorner);

        // 7. Verify watermark pixels actually rendered into the persisted corner
        final savedCorner = CollageExportService.parseWatermarkCorner(
          saved.watermarkCorner,
        )!;
        final savedBytes = File(saved.exportedFilePath!).readAsBytesSync();
        final changedPixels = (await tester.runAsync(
          () => _countChangedPixelsInCorner(
            baselinePng: rawPng,
            targetPng: savedBytes,
            corner: savedCorner,
          ),
        ))!;
        expect(
          changedPixels,
          greaterThan(200),
          reason: 'Free Save PNG must contain visible MEOWOIRS watermark pixels',
        );

        // 8 & 9. Download & Share of the saved collage deliver the EXACT SAME watermarked image & corner
        final downloadDelivery = (await tester.runAsync(
          () => h.exportService.prepareVerifiedDeliveryFile(
            project: saved,
            editorAccess: const CollageEditorAccess.freeLimited(),
            tempDirProvider: () async => h.tempDir,
          ),
        ))!;
        expect(downloadDelivery.isReady, isTrue);
        expect(downloadDelivery.watermarkApplied, isTrue);
        expect(downloadDelivery.watermarkCorner, savedCorner);
        expect(downloadDelivery.filePath, saved.exportedFilePath);

        final dlOutcome = (await tester.runAsync(
          () => h.galleryService.saveToGallery(
            pngFilePath: downloadDelivery.filePath!,
          ),
        ))!;
        expect(dlOutcome.isSuccess, isTrue);
        expect(h.galleryClient.savedBytes.single, equals(savedBytes));

        final shareOutcome = (await tester.runAsync(
          () => h.shareService.shareCollageFile(
            pngFilePath: downloadDelivery.filePath!,
            subject: saved.title,
            isTemporaryFile: downloadDelivery.isTemporaryFile,
          ),
        ))!;
        expect(shareOutcome.isSuccess, isTrue);
        expect(h.shareClient.sharedBytes.single, equals(savedBytes));
      },
    );

    test(
      '2. Saved collage persists across full database close and app restart (file-backed SQLite)',
      () async {
        final rawPng = await _renderSolidPng(width: 400, height: 500);
        final h = await _makeHarness(fileBackedDb: true);
        final dbFile = File(p.join(h.root.path, 'meowoirs_test.sqlite'));
        final sourcePhoto = await h.writeSourcePhoto('restart_cat.png');

        final created = await h.collageRepo.createCollage(
          templateId: CollageTemplateId.classicGrid,
          sourcePhotoUris: [sourcePhoto],
          title: 'Autumn Portrait',
          editorAccess: const CollageEditorAccess.freeLimited(),
        );
        final exported = await h.exportService.exportPngBytesForProject(
          project: created,
          pngBytes: rawPng,
          editorAccess: const CollageEditorAccess.freeLimited(),
          enforceValidPhotoCount: false,
        );
        expect(exported.isSuccess, isTrue);
        final fullPath = exported.exportedFilePath!;
        final thumbPath = exported.thumbnailFilePath!;
        final corner = exported.brandingCorner!.name;

        // Simulate app termination
        await h.db.close();

        // Simulate fresh app launch reopening the same SQLite database
        final reopenedDb = MeowoirsDatabase(NativeDatabase(dbFile));
        addTearDown(() async {
          await reopenedDb.close();
          if (h.root.existsSync()) {
            await h.root.delete(recursive: true);
          }
        });
        final reopenedRepo = CollageRepository(
          collageDao: reopenedDb.collageDao,
          memoryDao: reopenedDb.memoryDao,
          catDao: reopenedDb.catDao,
          documentsDirProvider: () async => h.docs,
        );
        final persisted = await reopenedRepo.getSavedCollages();
        expect(persisted, hasLength(1));
        expect(persisted.single.id, created.id);
        expect(persisted.single.title, 'Autumn Portrait');
        expect(persisted.single.exportedFilePath, fullPath);
        expect(persisted.single.thumbnailFilePath, thumbPath);
        expect(persisted.single.watermarkCorner, corner);
        expect(persisted.single.includeAppBranding, isTrue);
        expect(File(fullPath).existsSync(), isTrue);
        expect(File(thumbPath).existsSync(), isTrue);
      },
    );

    testWidgets(
      '3, 4, 5 & 6. Saved Collages screen shows empty state, lists items, opens fullscreen, downloads to gallery, shares real PNG, and deletes DB + files',
      (tester) async {
        final rawPng = (await tester.runAsync(() => _renderSolidPng()))!;
        final h = (await tester.runAsync(() => _makeHarness()))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(h.dispose);
        });

        // Empty state first
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(h.db),
              preferencesRepositoryProvider.overrideWithValue(h.prefsRepo),
              collageRepositoryProvider.overrideWithValue(h.collageRepo),
              collageExportServiceProvider.overrideWithValue(h.exportService),
              collageGalleryServiceProvider.overrideWithValue(h.galleryService),
              collageShareServiceProvider.overrideWithValue(h.shareService),
              savedCollagesStreamProvider.overrideWith(
                (_) => Stream.value(const <CollageProject>[]),
              ),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const CollageArchiveScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('saved_collages_empty_state')),
          findsOneWidget,
        );

        // Seed a real saved collage with full PNG + thumbnail
        final sourcePhoto = (await tester.runAsync(
          () => h.writeSourcePhoto('archive_cat.png'),
        ))!;
        final created = (await tester.runAsync(
          () => h.collageRepo.createCollage(
            templateId: CollageTemplateId.polaroidInspired,
            sourcePhotoUris: [sourcePhoto],
            title: 'Mochi Gallery',
            editorAccess: const CollageEditorAccess.freeLimited(),
          ),
        ))!;
        final exported = (await tester.runAsync(
          () => h.exportService.exportPngBytesForProject(
            project: created,
            pngBytes: rawPng,
            editorAccess: const CollageEditorAccess.freeLimited(),
            enforceValidPhotoCount: false,
          ),
        ))!;
        final saved = exported.updatedProject!;
        final fullFile = File(saved.exportedFilePath!);
        final thumbFile = File(saved.thumbnailFilePath!);
        expect(fullFile.existsSync(), isTrue);
        expect(thumbFile.existsSync(), isTrue);

        // Populated Saved Collages screen
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('populated_saved_collages'),
            overrides: [
              databaseProvider.overrideWithValue(h.db),
              preferencesRepositoryProvider.overrideWithValue(h.prefsRepo),
              collageRepositoryProvider.overrideWithValue(h.collageRepo),
              collageExportServiceProvider.overrideWithValue(h.exportService),
              collageGalleryServiceProvider.overrideWithValue(h.galleryService),
              collageShareServiceProvider.overrideWithValue(h.shareService),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const CollageArchiveScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mochi Gallery'), findsOneWidget);
        expect(
          find.byKey(Key('saved_collage_watermark_badge_${saved.id}')),
          findsOneWidget,
        );

        // 5. Download transfers real PNG to gallery
        final downloadBtn = find.byTooltip('Save to gallery');
        await tester.ensureVisible(downloadBtn);
        await tester.pumpAndSettle();
        await tester.tap(downloadBtn);
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        expect(h.galleryClient.savedPaths, [saved.exportedFilePath]);
        // Wait for Download feedback SnackBar to dismiss before tapping card row
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        // 6. Share transfers real PNG to native share sheet
        final shareBtn = find.byTooltip('Share collage');
        await tester.ensureVisible(shareBtn);
        await tester.pumpAndSettle();
        await tester.tap(shareBtn);
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        expect(h.shareClient.sharedPaths, [saved.exportedFilePath]);
        expect(h.shareClient.subjects, ['Mochi Gallery']);

        // 3. Tapping card opens Detail -> tapping image opens Fullscreen Viewer
        await tester.tap(find.byKey(Key('saved_collage_thumb_${saved.id}')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('collage_detail_title')), findsOneWidget);
        expect(
          find.byKey(const Key('collage_detail_dimensions')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const Key('collage_detail_fullscreen_trigger')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('collage_fullscreen_viewer')),
          findsOneWidget,
        );
        Navigator.of(
          tester.element(find.byKey(const Key('collage_fullscreen_viewer'))),
        ).pop();
        await tester.pumpAndSettle();

        // 4. Delete from Detail removes DB record AND full PNG AND thumbnail PNG
        final deleteBtn = find.byKey(const Key('collage_detail_delete_button'));
        await tester.ensureVisible(deleteBtn);
        await tester.pumpAndSettle();
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete collage').last);
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)),
        );
        await tester.pumpAndSettle();

        expect(
          await tester.runAsync(() => h.collageRepo.getSavedCollages()),
          isEmpty,
        );
        expect(fullFile.existsSync(), isFalse);
        expect(thumbFile.existsSync(), isFalse);
      },
    );

    testWidgets(
      '10 & 11. Free user cannot disable branding in Settings or Export even AFTER the 90d+12h countdown has completely ended',
      (tester) async {
        final rawPng = (await tester.runAsync(() => _renderSolidPng()))!;
        final h = (await tester.runAsync(
          () => _makeHarness(
            initialPrefs: {'collage_branding_enabled': false},
          ),
        ))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(h.dispose);
        });

        // Clock is set in 2028 — WELL AFTER 2027-03-22T21:00:00Z unlock!
        final afterCountdownClock = () => DateTime.utc(2028, 6, 1);
        final postCountdownEval = EarlyAccessEngine(
          clock: afterCountdownClock,
        ).evaluate(
          feature: MeowoirsFeatureRegistry.collageFeature(),
          entitlementState: PremiumEntitlementState.free,
        );
        expect(
          postCountdownEval.availabilityStatus,
          FeatureAvailabilityStatus.availableToEveryone,
          reason: 'Countdown has ended',
        );

        // Policy MUST still enforce mandatory watermark for Free!
        final freePostCountdownAccess = CollageEditorAccess.fromEvaluation(
          entitlementState: PremiumEntitlementState.free,
          accessEvaluation: postCountdownEval,
        );
        expect(freePostCountdownAccess.canModifyBranding, isFalse);
        expect(freePostCountdownAccess.mustIncludeBranding, isTrue);
        expect(
          freePostCountdownAccess.shouldIncludeBranding(
            premiumShowBrandingPreference: false,
          ),
          isTrue,
        );

        // Export after countdown STILL forces watermark into PNG bytes!
        final src = (await tester.runAsync(
          () => h.writeSourcePhoto('post_countdown.png'),
        ))!;
        final created = (await tester.runAsync(
          () => h.collageRepo.createCollage(
            templateId: CollageTemplateId.polaroidInspired,
            sourcePhotoUris: [src],
            includeAppBranding: false,
            accessEvaluation: postCountdownEval,
            editorAccess: freePostCountdownAccess,
          ),
        ))!;
        final exported = (await tester.runAsync(
          () => h.exportService.exportPngBytesForProject(
            project: created.copyWith(includeAppBranding: false),
            pngBytes: rawPng,
            accessEvaluation: postCountdownEval,
            editorAccess: freePostCountdownAccess,
            includeBranding: false,
            brandingCornerOverride: CollageBrandingCorner.topLeft,
          ),
        ))!;
        expect(exported.isSuccess, isTrue);
        expect(exported.brandingApplied, isTrue);
        expect(exported.updatedProject!.includeAppBranding, isTrue);
        final diffs = (await tester.runAsync(
          () => _countChangedPixelsInCorner(
            baselinePng: rawPng,
            targetPng: exported.exportedBytes!,
            corner: CollageBrandingCorner.topLeft,
          ),
        ))!;
        expect(diffs, greaterThan(200));

        // SettingsScreen STILL locks branding for Free after countdown ends
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(h.db),
              preferencesRepositoryProvider.overrideWithValue(h.prefsRepo),
              repositoryProvider.overrideWithValue(h.mainRepo),
              earlyAccessClockProvider.overrideWithValue(afterCountdownClock),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(onBack: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final row = find.byKey(const Key('settings_collage_branding_row'));
        await tester.ensureVisible(row);
        await tester.tap(row);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('collage_branding_option_hide')),
          findsNothing,
          reason: 'Free user must NEVER see hide-branding option after countdown',
        );
        expect(
          find.byKey(const Key('settings_collage_branding_upgrade_button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '12, 13 & 14. Premium can disable/re-enable branding (producing clean vs watermarked PNGs), and losing Premium re-applies Free watermark rules to new saves and Download/Share',
      (tester) async {
        final rawPng = (await tester.runAsync(() => _renderSolidPng()))!;
        final h = (await tester.runAsync(
          () => _makeHarness(
            initialPrefs: {'collage_branding_enabled': true},
          ),
        ))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(h.dispose);
        });

        // 12. Premium disables branding in Settings
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(h.db),
              preferencesRepositoryProvider.overrideWithValue(h.prefsRepo),
              repositoryProvider.overrideWithValue(h.mainRepo),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.premium,
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(onBack: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final row = find.byKey(const Key('settings_collage_branding_row'));
        await tester.ensureVisible(row);
        await tester.tap(row);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('collage_branding_option_hide')));
        await tester.pumpAndSettle();
        expect(h.prefsRepo.isCollageBrandingEnabled(), isFalse);

        // 13. Premium export with branding OFF has ZERO watermark
        final src = (await tester.runAsync(
          () => h.writeSourcePhoto('premium_clean.png'),
        ))!;
        const premiumAccess = CollageEditorAccess.full();
        final createdClean = (await tester.runAsync(
          () => h.collageRepo.createCollage(
            templateId: CollageTemplateId.polaroidInspired,
            sourcePhotoUris: [src],
            includeAppBranding: false,
            editorAccess: premiumAccess,
          ),
        ))!;
        final cleanExport = (await tester.runAsync(
          () => h.exportService.exportPngBytesForProject(
            project: createdClean,
            pngBytes: rawPng,
            editorAccess: premiumAccess,
            includeBranding: false,
          ),
        ))!;
        expect(cleanExport.isSuccess, isTrue);
        expect(cleanExport.brandingApplied, isFalse);
        expect(cleanExport.updatedProject!.includeAppBranding, isFalse);
        expect(cleanExport.updatedProject!.watermarkCorner, isNull);
        expect(cleanExport.exportedBytes, equals(rawPng));

        // Re-enabling branding for Premium adds watermark on subsequent new collage export
        await tester.runAsync(() => h.prefsRepo.setCollageBrandingEnabled(true));
        final createdBranded = (await tester.runAsync(
          () => h.collageRepo.createCollage(
            templateId: CollageTemplateId.polaroidInspired,
            sourcePhotoUris: [src],
            includeAppBranding: true,
            editorAccess: premiumAccess,
          ),
        ))!;
        final reBranded = (await tester.runAsync(
          () => h.exportService.exportPngBytesForProject(
            project: createdBranded,
            pngBytes: rawPng,
            editorAccess: premiumAccess,
            includeBranding: true,
            brandingCornerOverride: CollageBrandingCorner.bottomRight,
          ),
        ))!;
        expect(reBranded.isSuccess, isTrue);
        expect(reBranded.brandingApplied, isTrue);
        expect(reBranded.exportedBytes, isNot(equals(rawPng)));

        // 14. Premium entitlement expires -> Download/Share of previously unwatermarked
        // saved collage dynamically enforces MEOWOIRS watermark on delivery without
        // deleting the user's saved project!
        final savedCleanProject = cleanExport.updatedProject!;
        const lostPremiumAccess = CollageEditorAccess.freeLimited();
        final verifiedDelivery = (await tester.runAsync(
          () => h.exportService.prepareVerifiedDeliveryFile(
            project: savedCleanProject,
            editorAccess: lostPremiumAccess,
            tempDirProvider: () async => h.tempDir,
            brandingCornerOverride: CollageBrandingCorner.topRight,
          ),
        ))!;
        expect(verifiedDelivery.isReady, isTrue);
        expect(verifiedDelivery.isTemporaryFile, isTrue);
        expect(verifiedDelivery.watermarkApplied, isTrue);
        expect(
          verifiedDelivery.watermarkCorner,
          CollageBrandingCorner.topRight,
        );
        final deliveredBytes = File(verifiedDelivery.filePath!).readAsBytesSync();
        final deliveredDiffs = (await tester.runAsync(
          () => _countChangedPixelsInCorner(
            baselinePng: rawPng,
            targetPng: deliveredBytes,
            corner: CollageBrandingCorner.topRight,
          ),
        ))!;
        expect(deliveredDiffs, greaterThan(200));
        await tester.runAsync(verifiedDelivery.disposeTempIfNeeded);
      },
    );

    testWidgets(
      '15. Save capture failure, DB failure rollback (zero orphan files), Download denial, and Share failure all report real errors cleanly',
      (tester) async {
        final rawPng = (await tester.runAsync(() => _renderSolidPng()))!;
        final h = (await tester.runAsync(
          () => _makeHarness(failCapture: true),
        ))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(h.dispose);
        });

        // A. Save capture failure -> shows real error, leaves 0 DB rows and 0 orphan files
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(h.db),
              preferencesRepositoryProvider.overrideWithValue(h.prefsRepo),
              collageRepositoryProvider.overrideWithValue(h.collageRepo),
              collageExportServiceProvider.overrideWithValue(h.exportService),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: CollageScreen(
                initialEditorStateJson: EditorialTemplateCatalog.byId(
                  'linen-monograph',
                ).buildSampleState().serialize(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Save'));
        await tester.pump();
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Export failed'), findsOneWidget);
        expect(find.text('Collage saved'), findsNothing);
        expect(
          await tester.runAsync(() => h.collageRepo.getSavedCollages()),
          isEmpty,
        );

        // B. DB update failure during export rolls back BOTH full PNG and thumbnail PNG (zero orphans!)
        final failingRepo = _FailingUpdateRepo(
          collageDao: h.db.collageDao,
          memoryDao: h.db.memoryDao,
          catDao: h.db.catDao,
          documentsDirProvider: () async => h.docs,
        );
        final failingExportService = CollageExportService(
          collageRepository: failingRepo,
          random: math.Random(1),
          brandingRenderer: CollageBrandingRenderer(logoLoader: () async => null),
        );
        final src = (await tester.runAsync(
          () => h.writeSourcePhoto('rollback_cat.png'),
        ))!;
        final draft = (await tester.runAsync(
          () => h.collageRepo.createCollage(
            templateId: CollageTemplateId.polaroidInspired,
            sourcePhotoUris: [src],
            editorAccess: const CollageEditorAccess.freeLimited(),
          ),
        ))!;
        final dbFailResult = (await tester.runAsync(
          () => failingExportService.exportPngBytesForProject(
            project: draft,
            pngBytes: rawPng,
            editorAccess: const CollageEditorAccess.freeLimited(),
          ),
        ))!;
        expect(dbFailResult.isSuccess, isFalse);
        expect(
          dbFailResult.errorCode,
          CollageExportErrorCode.databaseUpdateFailed,
        );
        final collagesDir = Directory(p.join(h.docs.path, 'collages'));
        final thumbsDir = Directory(p.join(collagesDir.path, 'thumbs'));
        expect(collagesDir.listSync().whereType<File>(), isEmpty);
        if (thumbsDir.existsSync()) {
          expect(thumbsDir.listSync().whereType<File>(), isEmpty);
        }

        // C. Download permission denied & Share failure error handling
        final tempImg = File(p.join(h.docs.path, 'collages', 'err_check.png'));
        await tester.runAsync(() => tempImg.writeAsBytes(rawPng));
        h.galleryClient.granted = false;
        final deniedOutcome = (await tester.runAsync(
          () => h.galleryService.saveToGallery(pngFilePath: tempImg.path),
        ))!;
        expect(
          deniedOutcome.status,
          CollageGallerySaveStatus.permissionDenied,
        );

        h.shareClient.shouldThrow = true;
        final shareFail = (await tester.runAsync(
          () => h.shareService.shareCollageFile(pngFilePath: tempImg.path),
        ))!;
        expect(shareFail.status, CollageShareStatus.failed);
      },
    );

    test(
      '16. Legacy v3 SQLite database migrates cleanly to v4 and preserves existing saved collages without data loss',
      () async {
        final root = await Directory.systemTemp.createTemp('meowoirs_v3_v4_');
        final dbFile = File(p.join(root.path, 'legacy_v3.sqlite'));
        addTearDown(() async {
          if (root.existsSync()) {
            await root.delete(recursive: true);
          }
        });

        // Create genuine v3 DB with an existing saved collage row
        {
          final v3 = _LegacyV3Db(NativeDatabase(dbFile));
          await v3.customStatement(
            "INSERT INTO collages (id, template_id, source_photo_uris_json, include_app_branding, exported_file_path, editor_state_json, created_at, updated_at) "
            "VALUES ('legacy-v3-col', 'classic_grid', '[\"/app/p1.png\"]', 1, '/app/collages/legacy.png', NULL, 1700000000000, 1700000001000);",
          );
          await v3.customStatement('PRAGMA user_version = 3;');
          await v3.close();
        }

        // Reopen with current v4 MeowoirsDatabase
        final v4 = MeowoirsDatabase(NativeDatabase(dbFile));
        addTearDown(v4.close);
        expect(v4.schemaVersion, 4);

        final cols = (await v4
                .customSelect('PRAGMA table_info(collages)')
                .get())
            .map((r) => r.read<String>('name'))
            .toSet();
        expect(
          cols,
          containsAll([
            'title',
            'thumbnail_file_path',
            'watermark_corner',
            'export_metadata_json',
          ]),
        );

        final restored = await v4.collageDao.getCollageById('legacy-v3-col');
        expect(restored, isNotNull);
        expect(restored!.sourcePhotoUris, ['/app/p1.png']);
        expect(restored.includeAppBranding, isTrue);
        expect(restored.exportedFilePath, '/app/collages/legacy.png');
        expect(restored.title, '');
        expect(restored.thumbnailFilePath, isNull);
        expect(restored.watermarkCorner, isNull);
        expect(restored.exportMetadataJson, isNull);
      },
    );

    testWidgets(
      'Collage Studio displays Saved Collages shortcut card navigating to Saved Collages',
      (tester) async {
        final h = (await tester.runAsync(() => _makeHarness()))!;
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(h.dispose);
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(h.db),
              preferencesRepositoryProvider.overrideWithValue(h.prefsRepo),
              collageRepositoryProvider.overrideWithValue(h.collageRepo),
              savedCollagesStreamProvider.overrideWith(
                (_) => Stream.value(const <CollageProject>[]),
              ),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.free,
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const CollageStudioShowcaseScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.byKey(const Key('collage_studio_saved_collages_card')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('collage_studio_saved_collages_card')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CollageArchiveScreen), findsOneWidget);
        expect(
          find.byKey(const Key('saved_collages_empty_state')),
          findsOneWidget,
        );
      },
    );
  });
}
