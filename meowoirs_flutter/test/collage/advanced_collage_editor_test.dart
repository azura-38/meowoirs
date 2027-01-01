import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meowoirs/collage/controllers/collage_controller.dart';
import 'package:meowoirs/collage/core/collage_types.dart';
import 'package:meowoirs/collage/export/collage_exporter.dart';
import 'package:meowoirs/collage/layouts/layout_model.dart';
import 'package:meowoirs/collage/models/collage_layer.dart';
import 'package:meowoirs/collage/models/collage_state.dart';
import 'package:meowoirs/collage/widgets/collage_editor.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/providers/collage_providers.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/features/collage/collage_screen.dart';
import 'package:meowoirs/services/ads/ad_entitlement_state.dart';
import 'package:meowoirs/services/collage/collage_branding_renderer.dart';
import 'package:meowoirs/services/collage/collage_export_service.dart'
    as meo_export;
import 'package:meowoirs/services/collage/collage_gallery_service.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

class _FakePicker extends ImagePicker {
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

class _FakeGalleryClient implements CollageGalleryPlatformClient {
  bool granted = true;
  final List<String> savedPaths = [];

  @override
  Future<bool> hasAccess() async => granted;

  @override
  Future<bool> requestAccess() async => granted;

  @override
  Future<void> saveImageFile(String path) async => savedPaths.add(path);
}

Future<Uint8List> _createSamplePngBytes({
  int width = 200,
  int height = 200,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = const Color(0xFFE5A93C),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

void main() {
  group('Advanced Collage Editor — Layout Engine & Models', () {
    test(
      'supports 2, 3, 4, 6, 9, symmetrical, asymmetrical, and freeform layouts',
      () {
        final styles = LayoutEngine.templates.map((t) => t.style).toSet();
        expect(
          styles,
          containsAll([
            LayoutStyle.symmetrical,
            LayoutStyle.asymmetrical,
            LayoutStyle.vertical,
            LayoutStyle.horizontal,
            LayoutStyle.freeform,
          ]),
        );

        final twoCount = LayoutEngine.templates
            .where((t) => t.category == LayoutCategory.two)
            .length;
        final threeCount = LayoutEngine.templates
            .where((t) => t.category == LayoutCategory.three)
            .length;
        final fourCount = LayoutEngine.templates
            .where((t) => t.category == LayoutCategory.four)
            .length;
        final sixCount = LayoutEngine.templates
            .where((t) => t.category == LayoutCategory.six)
            .length;
        final nineCount = LayoutEngine.templates
            .where((t) => t.category == LayoutCategory.nine)
            .length;
        final freeCount = LayoutEngine.templates
            .where((t) => t.category == LayoutCategory.freeform)
            .length;

        expect(twoCount, greaterThanOrEqualTo(3));
        expect(threeCount, greaterThanOrEqualTo(3));
        expect(fourCount, greaterThanOrEqualTo(2));
        expect(sixCount, greaterThanOrEqualTo(2));
        expect(nineCount, greaterThanOrEqualTo(1));
        expect(freeCount, greaterThanOrEqualTo(2));
      },
    );

    test(
      'computes scaled export dimensions accurately for every aspect ratio',
      () {
        const ratios = {
          CollageAspectRatio.square: Size(2160, 2160),
          CollageAspectRatio.portrait45: Size(2160, 2700),
          CollageAspectRatio.story916: Size(2160, 3840),
          CollageAspectRatio.landscape169: Size(3840, 2160),
          CollageAspectRatio.portrait34: Size(2160, 2880),
          CollageAspectRatio.custom: Size(2400, 3000),
        };
        for (final entry in ratios.entries) {
          final state = CollageState(
            id: 's-${entry.key.name}',
            title: 'Test',
            aspectRatio: entry.key,
            layoutId: '4-grid-sym',
            border: const BorderConfig(),
            layers: const [BackgroundLayer(id: 'layer-bg')],
          );
          expect(state.exportDimensions(scale: 2.0), entry.value);
        }
      },
    );

    test('photo transformations (pan, zoom, rotate, crop, replace, swap), styling & undo/redo work reliably', () {
      final controller = CollageController(
        initialPhotos: const [
          CollagePhotoInput(uri: 'p1.png', label: 'Cat 1'),
          CollagePhotoInput(uri: 'p2.png', label: 'Cat 2'),
        ],
        initialLayoutId: '2-asym-feature',
      );

      final p0 = controller.state.layers.whereType<PhotoLayer>().first;
      final p1 = controller.state.layers.whereType<PhotoLayer>().last;

      controller.updatePhotoLayer(
        p0.id,
        (l) => l.copyWith(
          panOffset: const Offset(0.25, -0.15),
          zoom: 2.2,
          imageRotation: 15.0,
          crop: const CropInsets(top: 0.1, left: 0.05),
          adjustments: const PhotoAdjustments(
            brightness: 1.15,
            contrast: 1.2,
            saturation: 1.1,
            warmth: 0.3,
            vignette: 0.4,
          ),
        ),
      );

      final edited0 = controller.state.layers
          .whereType<PhotoLayer>()
          .firstWhere((l) => l.id == p0.id);
      expect(edited0.panOffset, const Offset(0.25, -0.15));
      expect(edited0.zoom, 2.2);
      expect(edited0.imageRotation, 15.0);
      expect(edited0.crop.top, 0.1);
      expect(edited0.crop.left, 0.05);
      expect(edited0.adjustments.warmth, 0.3);
      expect(edited0.adjustments.vignette, 0.4);

      // Swap slots preserves edits & swaps URIs cleanly
      controller.swapPhotos(p0.id, p1.id);
      final afterSwap1 = controller.state.layers
          .whereType<PhotoLayer>()
          .firstWhere((l) => l.id == p1.id);
      expect(afterSwap1.imageUri, 'p1.png');
      expect(afterSwap1.zoom, 2.2);

      // Replace single slot
      controller.replacePhoto(
        p0.id,
        const CollagePhotoInput(uri: 'p3.png', label: 'Cat 3'),
      );
      expect(
        controller.state.layers
            .whereType<PhotoLayer>()
            .firstWhere((l) => l.id == p0.id)
            .imageUri,
        'p3.png',
      );

      // Undo & Redo replace
      controller.undo();
      expect(
        controller.state.layers
            .whereType<PhotoLayer>()
            .firstWhere((l) => l.id == p0.id)
            .imageUri,
        'p2.png',
      );
      controller.redo();
      expect(
        controller.state.layers
            .whereType<PhotoLayer>()
            .firstWhere((l) => l.id == p0.id)
            .imageUri,
        'p3.png',
      );

      // Background, border, text styling & shape/sticker layer ordering
      controller.updateBackground(
        (bg) => bg.copyWith(
          kind: BackgroundKind.pattern,
          patternKind: PatternKind.terrazzo,
        ),
      );
      expect(controller.state.backgroundLayer.kind, BackgroundKind.pattern);
      expect(
        controller.state.backgroundLayer.patternKind,
        PatternKind.terrazzo,
      );

      controller.updateBorderConfig(
        const BorderConfig(
          canvasBorderThickness: 24,
          photoSpacing: 12,
          photoBorderThickness: 3,
          photoBorderColor: Color(0xFFE5A93C),
          cornerRadii: CornerRadii(
            topLeft: 18,
            topRight: 18,
            bottomRight: 18,
            bottomLeft: 18,
          ),
        ),
      );
      expect(controller.state.border.photoSpacing, 12);

      final textId = controller.addTextLayer(text: 'Misket 🐾');
      controller.updateTextLayer(
        textId,
        (t) => t.copyWith(
          fontFamily: 'Plus Jakarta Sans',
          outlineWidth: 2.5,
          shadowBlur: 6.0,
          bold: true,
        ),
      );
      final shapeId = controller.addShapeLayer(ShapeKind.star);
      controller.reorderLayer(shapeId, LayerOrderDirection.backward);
      final shapeIdx = controller.state.layers.indexWhere(
        (l) => l.id == shapeId,
      );
      final textIdx = controller.state.layers.indexWhere((l) => l.id == textId);
      expect(shapeIdx, lessThan(textIdx));

      // JSON round-trip restores full multi-layer state
      final restored = CollageState.deserialize(controller.state.serialize());
      expect(restored.layoutId, '2-asym-feature');
      expect(restored.backgroundLayer.kind, BackgroundKind.pattern);
      expect(restored.backgroundLayer.patternKind, PatternKind.terrazzo);
      expect(restored.border.photoBorderThickness, 3);
      expect(restored.layers.whereType<TextLayer>().single.outlineWidth, 2.5);
      expect(
        restored.layers.whereType<ShapeLayer>().single.shapeKind,
        ShapeKind.star,
      );
    });
  });

  group('Advanced Collage Editor — High-Res PNG Export & Gallery', () {
    testWidgets(
      'captures real PNG from RepaintBoundary with exact dimensions, handles gallery permission & does not mutate source photo',
      (tester) async {
        late Directory root;
        late Uint8List sampleBytes;
        late File sourcePhoto;
        await tester.runAsync(() async {
          root = await Directory.systemTemp.createTemp('adv_export_');
          sampleBytes = await _createSamplePngBytes(width: 120, height: 120);
          sourcePhoto = File(p.join(root.path, 'original_gallery.png'));
          await sourcePhoto.writeAsBytes(sampleBytes, flush: true);
        });
        addTearDown(() async {
          await tester.runAsync(() async {
            if (root.existsSync()) await root.delete(recursive: true);
          });
        });

        final controller = CollageController(
          initialPhotos: [
            CollagePhotoInput(
              uri: sourcePhoto.path,
              label: 'Original',
              bytes: sampleBytes,
            ),
          ],
          initialLayoutId: '2-split-vertical',
          initialAspectRatio: CollageAspectRatio.square,
        );
        controller.addTextLayer(text: 'Studio Export');
        addTearDown(controller.dispose);

        final boundaryKey = GlobalKey();
        late CollageExportResult exportedResult;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 360,
                height: 360,
                child: RepaintBoundary(
                  key: boundaryKey,
                  child: const ColoredBox(color: Color(0xFFE5A93C)),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final savedGalleryPaths = <String>[];
        await tester.runAsync(() async {
          exportedResult = await CollageExporter.exportFromBoundary(
            boundaryKey: boundaryKey,
            state: controller.state,
            resolutionScale: 1.0,
            saveToGallery: true,
            ensureGalleryPermission: () async => true,
            gallerySaver: (path) async => savedGalleryPaths.add(path),
            tempDirProvider: () async => root,
          );
        });

        // Exact square target (1080x1080) & valid PNG header
        expect(exportedResult.width, 1080);
        expect(exportedResult.height, 1080);
        expect(
          exportedResult.bytes.take(8).toList(),
          equals(<int>[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
        );
        expect(savedGalleryPaths, hasLength(1));

        // Original photo file untouched
        expect(sourcePhoto.readAsBytesSync(), equals(sampleBytes));

        // Gallery permission denial throws cleanly without crashing
        Object? deniedError;
        await tester.runAsync(() async {
          try {
            await CollageExporter.exportFromBoundary(
              boundaryKey: boundaryKey,
              state: controller.state,
              resolutionScale: 1.0,
              saveToGallery: true,
              ensureGalleryPermission: () async => false,
              tempDirProvider: () async => root,
            );
          } catch (e) {
            deniedError = e;
          }
        });
        expect(deniedError, isA<StateError>());
      },
    );
  });

  group(
    'Advanced Collage Editor — MEOWOIRS Drift v3, Reopen & Access Rules',
    () {
      test('Drift v2 -> v3 migration adds editor_state_json column and preserves v2 collages', () async {
        final root = await Directory.systemTemp.createTemp('adv_mig_v2_');
        final dbFile = File(p.join(root.path, 'legacy_v2.sqlite'));
        addTearDown(() async {
          if (root.existsSync()) await root.delete(recursive: true);
        });

        // Create an authentic v2 database without editor_state_json
        {
          final v2Exec = NativeDatabase(dbFile);
          final v2Db = MeowoirsDatabase(v2Exec);
          await v2Db.customStatement(
            'DROP TABLE IF EXISTS collages; '
            'CREATE TABLE collages ('
            'id TEXT NOT NULL PRIMARY KEY, '
            'template_id TEXT NOT NULL, '
            'source_photo_uris_json TEXT NOT NULL, '
            'include_text_overlay INTEGER NOT NULL DEFAULT 0, '
            'preset_quote TEXT NOT NULL DEFAULT \'none\', '
            'custom_caption TEXT NOT NULL DEFAULT \'\', '
            'cat_id TEXT NULL, '
            'cat_name TEXT NULL, '
            'memory_date_iso TEXT NULL, '
            'include_app_branding INTEGER NOT NULL DEFAULT 0, '
            'exported_file_path TEXT NULL, '
            'created_at INTEGER NOT NULL, '
            'updated_at INTEGER NOT NULL);',
          );
          await v2Db.customStatement(
            "INSERT INTO collages (id, template_id, source_photo_uris_json, created_at, updated_at) "
            "VALUES ('v2-col-1', 'classic_grid', '[\"/tmp/p1.png\"]', 1000, 1000);",
          );
          await v2Db.customStatement('PRAGMA user_version = 2;');
          await v2Db.close();
        }

        // Reopen with current schemaVersion == 4
        final v3Db = MeowoirsDatabase(NativeDatabase(dbFile));
        addTearDown(v3Db.close);
        expect(v3Db.schemaVersion, MeowoirsDatabase.currentSchemaVersion);

        final cols = await v3Db
            .customSelect('PRAGMA table_info(collages)')
            .get();
        final colNames = cols.map((r) => r.read<String>('name')).toSet();
        expect(colNames, contains('editor_state_json'));

        final restoredV2 = await v3Db.collageDao.getCollageById('v2-col-1');
        expect(restoredV2, isNotNull);
        expect(restoredV2!.editorStateJson, isNull);
        expect(restoredV2.sourcePhotoUris, ['/tmp/p1.png']);
      });

      testWidgets(
        'saves full editable state in Drift, reopens via /collage?collageId=..., enforces Free branding vs Premium toggle, and keeps Free locked countdown',
        (tester) async {
          late Directory root;
          late Directory docs;
          late PreferencesRepository prefsRepo;
          late MeowoirsDatabase db;
          late CollageRepository repo;
          late Uint8List sampleBytes;
          late File pickerFile;

          await tester.runAsync(() async {
            root = await Directory.systemTemp.createTemp('adv_meowoirs_');
            docs = Directory(p.join(root.path, 'docs'));
            Directory(p.join(docs.path, 'meowoirs_photos'))
                .createSync(recursive: true);
            Directory(p.join(docs.path, 'collages'))
                .createSync(recursive: true);
            LocalPhotoStorage.setCachedDocumentsDirForTesting(docs);

            SharedPreferences.setMockInitialValues(<String, Object>{
              'onboarding_completed': true,
              'accepted_legal_version': '1.2',
            });
            final prefs = await SharedPreferences.getInstance();
            prefsRepo = PreferencesRepository(prefs);
            db = MeowoirsDatabase(NativeDatabase.memory());
            await db.customSelect('SELECT 1').get();
            var idSeq = 0;
            repo = CollageRepository(
              collageDao: db.collageDao,
              memoryDao: db.memoryDao,
              catDao: db.catDao,
              documentsDirProvider: () async => docs,
              idGenerator: () => 'adv-id-${idSeq++}',
            );
            sampleBytes = await _createSamplePngBytes();
            pickerFile = File(p.join(root.path, 'picked_cat.png'));
            await pickerFile.writeAsBytes(sampleBytes, flush: true);
          });

          final galleryClient = _FakeGalleryClient();
          final picker = _FakePicker()..files = [XFile(pickerFile.path)];

          addTearDown(() async {
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();
            await tester.runAsync(() async {
              await db.close();
              if (root.existsSync()) {
                try {
                  await root.delete(recursive: true);
                } catch (_) {}
              }
            });
          });

          final activeFeature = MeowoirsFeatureRegistry.collageFeature(
            launchDateUtc: DateTime.utc(2026, 1, 1),
            isActivatedInRelease: true,
          );
          FeatureAccessEvaluation evalFor(
            PremiumEntitlementState state,
            DateTime at,
          ) {
            return EarlyAccessEngine(clock: () => at).evaluate(
              feature: activeFeature,
              entitlementState: state,
              atTime: at,
            );
          }

          // 1. Free during 90d+12h window opens CollageEditor in Free Limited Mode
          // (locked tools show lock badges; branding control is locked)
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                databaseProvider.overrideWithValue(db),
                preferencesRepositoryProvider.overrideWithValue(prefsRepo),
                collageRepositoryProvider.overrideWithValue(repo),
                collageAccessEvaluationProvider.overrideWithValue(
                  evalFor(
                    PremiumEntitlementState.free,
                    DateTime.utc(2026, 1, 15),
                  ),
                ),
              ],
              child: MaterialApp(
                theme: MeowoirsTheme.lightTheme,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const CollageScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(CollageEditor), findsOneWidget);
          expect(find.byKey(const Key('collage_tab_lock_layout')), findsOneWidget);
          expect(
            find.byKey(const Key('collage_editor_branding_locked_button')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('collage_free_replace_photo_button')),
            findsOneWidget,
          );

          // 2. Free AFTER 90d+12h unlock renders CollageEditor with Free unlocked banner
          await tester.pumpWidget(
            ProviderScope(
              key: const ValueKey('free_unlocked_scope'),
              overrides: [
                databaseProvider.overrideWithValue(db),
                preferencesRepositoryProvider.overrideWithValue(prefsRepo),
                collageRepositoryProvider.overrideWithValue(repo),
                collageAccessEvaluationProvider.overrideWithValue(
                  evalFor(
                    PremiumEntitlementState.free,
                    DateTime.utc(2026, 4, 1, 12),
                  ),
                ),
                premiumEntitlementStateProvider.overrideWithValue(
                  PremiumEntitlementState.free,
                ),
              ],
              child: MaterialApp(
                theme: MeowoirsTheme.lightTheme,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const CollageScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(CollageEditor), findsOneWidget);
          expect(
            find.byKey(const Key('collage_free_unlocked_banner')),
            findsOneWidget,
          );

          // 3. Create & save an advanced collage as Premium, including text overlay
          final container = ProviderContainer(
            overrides: [
              databaseProvider.overrideWithValue(db),
              preferencesRepositoryProvider.overrideWithValue(prefsRepo),
              collageRepositoryProvider.overrideWithValue(repo),
              collageGalleryServiceProvider.overrideWithValue(
                CollageGalleryService(client: galleryClient),
              ),
              collageExportServiceProvider.overrideWithValue(
                meo_export.CollageExportService(
                  collageRepository: repo,
                  boundaryCapturer:
                      ({
                        required repaintBoundaryKey,
                        required targetMaxDimensionPx,
                      }) async => sampleBytes,
                  random: math.Random(1),
                  brandingRenderer: CollageBrandingRenderer(
                    logoLoader: () async => null,
                  ),
                ),
              ),
              collageAccessEvaluationProvider.overrideWithValue(
                evalFor(
                  PremiumEntitlementState.premium,
                  DateTime.utc(2026, 1, 15),
                ),
              ),
              premiumEntitlementStateProvider.overrideWithValue(
                PremiumEntitlementState.premium,
              ),
            ],
          );
          addTearDown(container.dispose);

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp.router(
                routerConfig: GoRouter(
                  initialLocation: '/collage',
                  routes: [
                    GoRoute(
                      path: '/collage',
                      builder: (_, state) => CollageScreen(
                        imagePicker: picker,
                        collageId: state.uri.queryParameters['collageId'],
                      ),
                    ),
                  ],
                ),
                theme: MeowoirsTheme.lightTheme,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(CollageEditor), findsOneWidget);
          expect(
            find.byKey(const Key('collage_free_unlocked_banner')),
            findsNothing,
          );
          expect(
            find.byKey(const Key('collage_editor_branding_toggle')),
            findsOneWidget,
          );

          // Switch to Text tab, add Unicode text, then tap Save in AppBar
          await tester.tap(find.text('Text'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Add Text'));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Save'));
          await tester.pump();
          await tester.pump();
          await tester.runAsync(() async {
            for (var i = 0; i < 40; i++) {
              final list = await repo.getSavedCollages();
              if (list.isNotEmpty && list.single.exportedFilePath != null) {
                break;
              }
              await Future<void>.delayed(const Duration(milliseconds: 50));
            }
          });
          await tester.pump(const Duration(milliseconds: 300));

          final savedProjects = await tester.runAsync(repo.getSavedCollages);
          expect(savedProjects, hasLength(1));
          final saved = savedProjects!.single;
          expect(saved.editorStateJson, isNotNull);
          final decoded = CollageState.deserialize(saved.editorStateJson!);
          expect(decoded.layers.whereType<TextLayer>(), hasLength(1));

          // 4. Reopen the saved collage via /collage?collageId=... and verify state is restored
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp.router(
                routerConfig: GoRouter(
                  initialLocation: '/collage?collageId=${saved.id}',
                  routes: [
                    GoRoute(
                      path: '/collage',
                      builder: (_, state) => CollageScreen(
                        imagePicker: picker,
                        collageId: state.uri.queryParameters['collageId'],
                      ),
                    ),
                  ],
                ),
                theme: MeowoirsTheme.lightTheme,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Meowoirs · Vol. 04'), findsOneWidget);

          // Original picker file remains untouched
          expect(pickerFile.readAsBytesSync(), equals(sampleBytes));
          expect(
            jsonDecode(saved.editorStateJson!),
            isA<Map<String, dynamic>>(),
          );
        },
      );
    },
  );
}
