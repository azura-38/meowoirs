import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' hide Table;
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meowoirs/collage/canvas/collage_canvas.dart';
import 'package:meowoirs/collage/controllers/collage_controller.dart';
import 'package:meowoirs/collage/core/collage_types.dart';
import 'package:meowoirs/collage/models/collage_layer.dart';
import 'package:meowoirs/collage/models/collage_state.dart';
import 'package:meowoirs/data/database/daos/cat_dao.dart';
import 'package:meowoirs/data/database/daos/collage_dao.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/collage_project.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:meowoirs/services/storage/local_media_orphan_service.dart';
import 'package:path/path.dart' as p;

/// Minimal Drift database matching Meowoirs schema v1 (prior to `collages`).
class _LegacyV1TestDb extends GeneratedDatabase {
  _LegacyV1TestDb(super.e);

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await customStatement('''
        CREATE TABLE cats (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          photo_uri TEXT NULL,
          note TEXT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      await customStatement('''
        CREATE TABLE memories (
          id TEXT NOT NULL PRIMARY KEY,
          cat_id TEXT NOT NULL,
          cat_name TEXT NOT NULL,
          note TEXT NOT NULL,
          photo_uri TEXT NULL,
          cat_mood TEXT NULL,
          user_mood TEXT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
    },
  );
}

/// Minimal Drift database matching Meowoirs schema v2 (`collages` without
/// `editor_state_json`).
class _LegacyV2TestDb extends GeneratedDatabase {
  _LegacyV2TestDb(super.e);

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await customStatement('''
        CREATE TABLE cats (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          photo_uri TEXT NULL,
          note TEXT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      await customStatement('''
        CREATE TABLE memories (
          id TEXT NOT NULL PRIMARY KEY,
          cat_id TEXT NOT NULL,
          cat_name TEXT NOT NULL,
          note TEXT NOT NULL,
          photo_uri TEXT NULL,
          cat_mood TEXT NULL,
          user_mood TEXT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      await customStatement('''
        CREATE TABLE collages (
          id TEXT NOT NULL PRIMARY KEY,
          template_id TEXT NOT NULL,
          source_photo_uris_json TEXT NOT NULL,
          source_memory_ids_json TEXT NOT NULL,
          include_text_overlay INTEGER NOT NULL DEFAULT 0,
          preset_quote TEXT NOT NULL DEFAULT 'none',
          custom_caption TEXT NOT NULL DEFAULT '',
          cat_id TEXT NULL,
          cat_name TEXT NULL,
          memory_date_iso TEXT NULL,
          include_app_branding INTEGER NOT NULL DEFAULT 0,
          exported_file_path TEXT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        )
      ''');
    },
  );
}

class _FailingUpdateCollageDao extends CollageDao {
  _FailingUpdateCollageDao(super.db);

  @override
  Future<bool> updateCollage(CollageProject project) {
    throw StateError('Simulated SQLite failure during updateCollage');
  }
}

class _FailingCatDao extends CatDao {
  _FailingCatDao(super.db);

  @override
  Future<List<String>> getAllPhotoUris() {
    throw StateError('Simulated CatDao failure during orphan scan');
  }
}

Future<Uint8List> _createValidPngBytes({
  int width = 32,
  int height = 24,
  Color color = const Color(0xFFE97A42),
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = color,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  try {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late Directory docsDir;
  late Directory photosDir;
  late Directory collagesDir;
  late Directory galleryDir;

  Future<String> writeBytesIn(
    Directory dir,
    String fileName,
    List<int> bytes, {
    DateTime? modifiedAt,
  }) async {
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    if (modifiedAt != null) {
      await file.setLastModified(modifiedAt);
    }
    return p.normalize(file.path);
  }

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('meowoirs_phase2_');
    docsDir = Directory(p.join(tempRoot.path, 'documents'));
    photosDir = Directory(p.join(docsDir.path, 'meowoirs_photos'));
    collagesDir = Directory(p.join(docsDir.path, 'collages'));
    galleryDir = Directory(p.join(tempRoot.path, 'external_gallery'));
    await docsDir.create(recursive: true);
    await photosDir.create(recursive: true);
    await collagesDir.create(recursive: true);
    await galleryDir.create(recursive: true);
    LocalPhotoStorage.setCachedDocumentsDirForTesting(docsDir);
  });

  tearDown(() async {
    LocalPhotoStorage.setCachedDocumentsDirForTesting(null);
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  group('Phase 2.1 — Schema v3 Pragmas, Indexes & Idempotent Migrations', () {
    test('fresh disk DB enables WAL mode, 5000ms busy_timeout, and creates all 6 indexes', () async {
      final dbFile = File(p.join(tempRoot.path, 'fresh_v3.sqlite'));
      final db = MeowoirsDatabase(NativeDatabase(dbFile));
      addTearDown(db.close);

      // Trigger database open & migrations
      await db.catDao.getAllPhotoUris();

      final busyRows = await db.customSelect('PRAGMA busy_timeout').get();
      expect(busyRows.single.data.values.first, 5000);

      final journalRows = await db.customSelect('PRAGMA journal_mode').get();
      expect(
        journalRows.single.data.values.first.toString().toLowerCase(),
        'wal',
      );

      final indexRows = await db.customSelect('''
          SELECT name FROM sqlite_master
          WHERE type = 'index' AND name LIKE 'idx_%'
        ''').get();
      final indexNames = indexRows.map((r) => r.read<String>('name')).toSet();
      expect(
        indexNames,
        containsAll(<String>[
          'idx_memories_cat_id',
          'idx_memories_created_at',
          'idx_memories_cat_created_at',
          'idx_cats_created_at',
          'idx_collages_updated_at',
          'idx_collages_cat_id',
        ]),
      );
    });

    test('v1 -> v3 migration preserves multiple Cats & Memories and initializes v3 collages', () async {
      final dbFile = File(p.join(tempRoot.path, 'v1_to_v3.sqlite'));
      {
        final v1 = _LegacyV1TestDb(NativeDatabase(dbFile));
        await v1.customStatement('''
            INSERT INTO cats (id, name, type, photo_uri, note, created_at)
            VALUES
              ('cat-1', 'Pamuk', 'home', '/p/1.jpg', 'White cat', 100),
              ('cat-2', 'Zeytin', 'street', NULL, NULL, 200)
          ''');
        await v1.customStatement('''
            INSERT INTO memories (id, cat_id, cat_name, note, photo_uri, cat_mood, user_mood, created_at)
            VALUES
              ('mem-1', 'cat-1', 'Pamuk', 'Garden walk', '/p/m1.jpg', 'happy', 'joyful', 150),
              ('mem-2', 'cat-2', 'Zeytin', 'Rainy porch', NULL, NULL, NULL, 250)
          ''');
        await v1.close();
      }

      final db3 = MeowoirsDatabase(NativeDatabase(dbFile));
      addTearDown(db3.close);
      expect(db3.schemaVersion, MeowoirsDatabase.currentSchemaVersion);

      final cats = await db3.catDao.watchAllCats().first;
      final memories = await db3.memoryDao.watchAllMemories().first;
      expect(cats.map((c) => c.id), containsAll(['cat-1', 'cat-2']));
      expect(memories.map((m) => m.id), containsAll(['mem-1', 'mem-2']));

      final colRows = await db3
          .customSelect('PRAGMA table_info(collages)')
          .get();
      final cols = colRows.map((r) => r.read<String>('name')).toSet();
      expect(
        cols,
        containsAll([
          'editor_state_json',
          'title',
          'thumbnail_file_path',
          'watermark_corner',
          'export_metadata_json',
        ]),
      );
    });

    test('v2 -> v3 migration preserves existing Collages with null editorStateJson and supports empty DB', () async {
      // Case A: empty v2 database
      final emptyV2File = File(p.join(tempRoot.path, 'empty_v2.sqlite'));
      {
        final emptyV2 = _LegacyV2TestDb(NativeDatabase(emptyV2File));
        await emptyV2.customSelect('SELECT COUNT(*) AS c FROM collages').get();
        await emptyV2.close();
      }
      final upgradedEmpty = MeowoirsDatabase(NativeDatabase(emptyV2File));
      addTearDown(upgradedEmpty.close);
      expect(await upgradedEmpty.collageDao.watchAllCollages().first, isEmpty);

      // Case B: populated v2 database (collages without editor_state_json)
      final popV2File = File(p.join(tempRoot.path, 'pop_v2.sqlite'));
      {
        final popV2 = _LegacyV2TestDb(NativeDatabase(popV2File));
        await popV2.customStatement('''
            INSERT INTO collages (
              id, template_id, source_photo_uris_json, source_memory_ids_json,
              include_text_overlay, preset_quote, custom_caption,
              include_app_branding, created_at, updated_at
            ) VALUES (
              'legacy-col-1', 'two_photo', '["/photos/a.jpg"]', '["m-1"]',
              1, 'none', 'Old caption', 0, 1000, 1500
            )
          ''');
        await popV2.close();
      }

      final upgraded = MeowoirsDatabase(NativeDatabase(popV2File));
      addTearDown(upgraded.close);

      final existing = await upgraded.collageDao.getCollageById('legacy-col-1');
      expect(existing, isNotNull);
      expect(existing!.customCaption, 'Old caption');
      expect(existing.editorStateJson, isNull);
      expect(existing.sourcePhotoUris, ['/photos/a.jpg']);

      // Idempotent re-run of onUpgrade(from: 1, to: 3) does not throw
      await upgraded.migration.onUpgrade(Migrator(upgraded), 1, 3);
      final afterIdempotentUpgrade = await upgraded.collageDao.getCollageById(
        'legacy-col-1',
      );
      expect(afterIdempotentUpgrade?.customCaption, 'Old caption');
    });
  });

  group('Phase 2.2 — Collage State Recovery, Schema Versioning & Corrupt Safety', () {
    test('full CollageState with all layer types, warmth/vignette, outlines & shapes round-trips cleanly across DB restart', () async {
      final dbFile = File(p.join(tempRoot.path, 'collage_restart.sqlite'));
      final photo1 = await writeBytesIn(
        photosDir,
        'slot1.png',
        await _createValidPngBytes(),
      );
      final bgImg = await writeBytesIn(
        photosDir,
        'bg_tex.png',
        await _createValidPngBytes(color: const Color(0xFF4488AA)),
      );

      final state = CollageState(
        id: 'ed-restart-1',
        title: 'Full Fidelity',
        aspectRatio: CollageAspectRatio.portrait34,
        layoutId: '2-split-v',
        border: const BorderConfig(
          canvasBorderThickness: 18,
          photoSpacing: 12,
          cornerRadii: CornerRadii(
            topLeft: 20,
            topRight: 20,
            bottomRight: 20,
            bottomLeft: 20,
          ),
          canvasBorderColor: Color(0xFFFAF6EE),
        ),
        layers: <CollageLayer>[
          BackgroundLayer(
            id: 'bg-1',
            kind: BackgroundKind.image,
            imagePath: bgImg,
            color: const Color(0xFFF5F2EB),
          ),
          PhotoLayer(
            id: 'ph-1',
            name: 'Slot 1',
            x: 0.1,
            y: 0.12,
            width: 0.8,
            height: 0.76,
            rotation: 6.5,
            slotId: 's1',
            imageUri: photo1,
            zoom: 1.75,
            panOffset: const Offset(0.2, -0.15),
            imageRotation: 12.0,
            crop: const CropInsets(
              left: 0.05,
              top: 0.04,
              right: 0.03,
              bottom: 0.02,
            ),
            adjustments: const PhotoAdjustments(
              brightness: 1.12,
              contrast: 1.18,
              saturation: 0.9,
              warmth: 0.42,
              vignette: 0.55,
            ),
            borderColor: const Color(0xFF222222),
            borderThickness: 6.0,
            cornerRadii: const CornerRadii(
              topLeft: 16,
              topRight: 8,
              bottomRight: 16,
              bottomLeft: 8,
            ),
          ),
          const TextLayer(
            id: 'txt-1',
            text: "Pamuk's ☀️ Afternoon",
            fontSize: 42,
            bold: true,
            outlineWidth: 3.5,
            outlineColor: Color(0xFF101010),
            shadowBlur: 8.0,
          ),
          const StickerLayer(id: 'stk-1', isEmoji: true, value: '🐾'),
          const ShapeLayer(
            id: 'shp-1',
            shapeKind: ShapeKind.arch,
            fillColor: Color(0xFFE5A93C),
            strokeColor: Color(0xFF18181B),
            strokeWidth: 4.0,
            cornerRadius: 14.0,
          ),
        ],
      );

      String savedId;
      {
        final db1 = MeowoirsDatabase(NativeDatabase(dbFile));
        final repo1 = CollageRepository(
          collageDao: db1.collageDao,
          memoryDao: db1.memoryDao,
          catDao: db1.catDao,
          documentsDirProvider: () async => docsDir,
          clock: () => DateTime.fromMillisecondsSinceEpoch(1700000000000),
        );
        final created = await repo1.createCollage(
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [photo1, bgImg],
          editorStateJson: state.serialize(),
        );
        savedId = created.id;
        await db1.close();
      }

      // Reopen completely fresh DB handle (cold restart simulation)
      final db2 = MeowoirsDatabase(NativeDatabase(dbFile));
      addTearDown(db2.close);
      final repo2 = CollageRepository(
        collageDao: db2.collageDao,
        memoryDao: db2.memoryDao,
        catDao: db2.catDao,
        documentsDirProvider: () async => docsDir,
      );

      final reloaded = await repo2.getCollageById(savedId);
      expect(reloaded, isNotNull);
      final result = CollageState.tryDeserialize(reloaded!.editorStateJson);
      expect(result.isCorrupt, isFalse);
      expect(result.wasRecovered, isFalse);
      expect(result.state, isNotNull);
      final restored = result.state!;
      expect(restored.schemaVersion, CollageState.currentSchemaVersion);
      expect(restored.aspectRatio, CollageAspectRatio.portrait34);
      expect(restored.layers.length, 5);

      final bg = restored.layers[0] as BackgroundLayer;
      expect(bg.kind, BackgroundKind.image);
      expect(bg.imagePath, bgImg);

      final ph = restored.layers[1] as PhotoLayer;
      expect(ph.imageUri, photo1);
      expect(ph.adjustments.warmth, closeTo(0.42, 0.0001));
      expect(ph.adjustments.vignette, closeTo(0.55, 0.0001));
      expect(ph.cornerRadii.topLeft, 16);

      final txt = restored.layers[2] as TextLayer;
      expect(txt.text, "Pamuk's ☀️ Afternoon");
      expect(txt.outlineWidth, 3.5);

      final stk = restored.layers[3] as StickerLayer;
      expect(stk.value, '🐾');

      final shp = restored.layers[4] as ShapeLayer;
      expect(shp.shapeKind, ShapeKind.arch);
      expect(shp.strokeWidth, 4.0);
    });

    test('tryDeserialize skips corrupt layer entries non-destructively and handles total JSON corruption & numeric bounds', () {
      final partialJson = jsonEncode(<String, dynamic>{
        'id': 'state-partial',
        'title': 'Recovered',
        'schemaVersion': 1,
        'aspectRatio': 'square',
        'layoutId': '2-split-v',
        'border': <String, dynamic>{
          'canvasBorderThickness': 9999, // clamps to max 160
          'photoSpacing': -50, // clamps to min 0
        },
        'layers': <dynamic>[
          <String, dynamic>{
            'id': 'p-ok',
            'type': 'photo',
            'name': 'Valid Photo',
            'imageUri': '/tmp/valid.jpg',
            'zoom': 99.0, // clamps to 4.0
            'opacity': -2.0, // clamps to 0.0
            'adjustments': <String, dynamic>{
              'brightness': 50,
              'warmth': -10,
              'vignette': 'invalid-type',
            },
          },
          'not-a-layer-map',
          12345,
        ],
      });

      final partialResult = CollageState.tryDeserialize(partialJson);
      expect(partialResult.isCorrupt, isFalse);
      expect(partialResult.wasRecovered, isTrue);
      expect(partialResult.skippedCorruptLayers, 2);
      expect(partialResult.state, isNotNull);
      expect(partialResult.state!.border.canvasBorderThickness, 160.0);
      expect(partialResult.state!.border.photoSpacing, 0.0);

      final photo = partialResult.state!.layers.whereType<PhotoLayer>().single;
      expect(photo.zoom, 4.0);
      expect(photo.opacity, 0.0);
      expect(photo.adjustments.brightness, 1.5);
      expect(photo.adjustments.warmth, -1.0);
      expect(photo.adjustments.vignette, 0.0);

      // NaN / Infinity safety on direct model parsers
      final clampedCorners = CornerRadii.fromJson(<String, dynamic>{
        'topLeft': double.nan,
        'topRight': double.infinity,
        'bottomRight': -12,
        'bottomLeft': 350,
      });
      expect(clampedCorners.topLeft, 10.0);
      expect(clampedCorners.topRight, 10.0);
      expect(clampedCorners.bottomRight, 0.0);
      expect(clampedCorners.bottomLeft, 120.0);

      final totallyBroken = CollageState.tryDeserialize('{broken-json');
      expect(totallyBroken.isCorrupt, isTrue);
      expect(totallyBroken.state, isNull);
      expect(totallyBroken.wasRecovered, isFalse);
    });

    testWidgets(
      'CollageCanvas renders relocated iOS container photo and background paths cleanly',
      (tester) async {
        await tester.runAsync(() async {
          final pngBytes = await _createValidPngBytes();
          await writeBytesIn(photosDir, 'relocated_cat.png', pngBytes);
        });

        // Legacy container UUID path pointing to the same file inside meowoirs_photos/
        final relocatedPhotoPath =
            '/var/mobile/Containers/Data/Application/OLD-UUID-1234/Documents/meowoirs_photos/relocated_cat.png';

        final controller = CollageController(
          initialState: CollageState(
            id: 'ios-reloc',
            title: 'iOS Relocation',
            aspectRatio: CollageAspectRatio.square,
            layoutId: '1-single',
            border: const BorderConfig(),
            layers: <CollageLayer>[
              BackgroundLayer(
                id: 'bg-reloc',
                kind: BackgroundKind.image,
                imagePath: relocatedPhotoPath,
              ),
              PhotoLayer(
                id: 'ph-reloc',
                name: 'Relocated Photo',
                x: 0.1,
                y: 0.1,
                width: 0.8,
                height: 0.8,
                imageUri: relocatedPhotoPath,
              ),
            ],
          ),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 300,
                height: 300,
                child: CollageCanvas(
                  controller: controller,
                  isPreviewMode: true,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(Image), findsNWidgets(2));
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Phase 2.3 — LocalPhotoStorage Atomic Copy Guarantees', () {
    test('persists JPEG/PNG/HEIC atomically, leaves no .tmp_*.part behind, and preserves original gallery source', () async {
      for (final ext in <String>['.jpg', '.png', '.heic']) {
        final src = await writeBytesIn(galleryDir, 'gallery_photo$ext', <int>[
          1,
          2,
          3,
          4,
          5,
        ]);
        final copied = await LocalPhotoStorage.persistPickedPhoto(
          XFile(src),
          documentsDirProvider: () async => docsDir,
        );
        expect(copied, isNot(equals(src)));
        expect(p.extension(copied).toLowerCase(), ext);
        expect(File(copied).existsSync(), isTrue);
        expect(await File(copied).readAsBytes(), <int>[1, 2, 3, 4, 5]);
        expect(
          File(src).existsSync(),
          isTrue,
          reason: 'Original gallery source must remain untouched',
        );
      }

      final remainingTmp = photosDir
          .listSync()
          .whereType<File>()
          .where((f) => p.basename(f.path).startsWith('.tmp_'))
          .toList();
      expect(remainingTmp, isEmpty);
    });

    test('rejects 0-byte and missing files without leaving empty artifacts inside meowoirs_photos/', () async {
      final zeroByte = await writeBytesIn(
        galleryDir,
        'empty.jpg',
        const <int>[],
      );
      final zeroResult = await LocalPhotoStorage.persistPickedPhoto(
        XFile(zeroByte),
        documentsDirProvider: () async => docsDir,
      );
      expect(zeroResult, zeroByte);
      expect(photosDir.listSync(), isEmpty);

      final missingPath = p.join(galleryDir.path, 'does_not_exist.jpg');
      final missingResult = await LocalPhotoStorage.persistPickedPhoto(
        XFile(missingPath),
        documentsDirProvider: () async => docsDir,
      );
      expect(missingResult, missingPath);
      expect(photosDir.listSync(), isEmpty);
    });
  });

  group('Phase 2.4 — Cross-Reference Protection & Rollback Safety', () {
    test('protects shared photos referenced across Memory, editorStateJson layers, solid-mode BackgroundLayer.imagePath, and archived Collages', () async {
      final db = MeowoirsDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final mainRepo = DriftMeowoirsRepository(
        catDao: db.catDao,
        memoryDao: db.memoryDao,
        collageDao: db.collageDao,
        documentsDirProvider: () async => docsDir,
      );
      final collageRepo = CollageRepository(
        collageDao: db.collageDao,
        memoryDao: db.memoryDao,
        catDao: db.catDao,
        documentsDirProvider: () async => docsDir,
      );

      final editorOnlyPhoto = await writeBytesIn(photosDir, 'editor_only.jpg', [
        1,
        2,
        3,
      ]);
      final hiddenBgPhoto = await writeBytesIn(photosDir, 'bg_hidden.png', [
        4,
        5,
        6,
      ]);
      final archivedPhoto = await writeBytesIn(
        photosDir,
        'archived_shared.jpg',
        [7, 8, 9],
      );

      await mainRepo.addCat(
        const Cat(id: 'c1', name: 'Mochi', type: CatType.home, createdAt: 1),
      );
      await mainRepo.addMemory(
        Memory(
          id: 'm1',
          catId: 'c1',
          catName: 'Mochi',
          note: 'Ref',
          photoUri: archivedPhoto,
          createdAt: 10,
        ),
      );

      final hiddenBgState = CollageState(
        id: 'st-bg',
        title: 'Hidden BG',
        aspectRatio: CollageAspectRatio.square,
        layoutId: '1-single',
        border: const BorderConfig(),
        layers: <CollageLayer>[
          BackgroundLayer(
            id: 'bg-0',
            // Even when toggled to solid mode, retained imagePath remains referenced!
            kind: BackgroundKind.solid,
            imagePath: hiddenBgPhoto,
          ),
          PhotoLayer(
            id: 'ph-0',
            name: 'Slot',
            x: 0,
            y: 0,
            width: 1,
            height: 1,
            imageUri: editorOnlyPhoto,
          ),
        ],
      );

      final col = await collageRepo.createCollage(
        templateId: CollageTemplateId.twoPhoto,
        sourcePhotoUris: [archivedPhoto],
        editorStateJson: hiddenBgState.serialize(),
      );

      // Relocated iOS container UUID path still resolves as referenced
      final relocatedEditorUri =
          '/var/mobile/Containers/Data/Application/OLD-UUID/Documents/meowoirs_photos/${p.basename(editorOnlyPhoto)}';
      expect(await mainRepo.isPhotoUriReferenced(relocatedEditorUri), isTrue);
      expect(await mainRepo.isPhotoUriReferenced(hiddenBgPhoto), isTrue);
      expect(
        await collageRepo.isPhotoUriReferencedAcrossApp(hiddenBgPhoto),
        isTrue,
      );

      // Deleting Memory leaves archivedPhoto still referenced by Collage;
      // deleting Collage drops archivedPhoto only after memory is also gone.
      await collageRepo.deleteCollage(col.id);
      expect(
        File(archivedPhoto).existsSync(),
        isTrue,
        reason: 'Memory still references archivedPhoto',
      );
      expect(
        File(editorOnlyPhoto).existsSync(),
        isFalse,
        reason: 'editorOnlyPhoto had no remaining reference',
      );
      expect(
        File(hiddenBgPhoto).existsSync(),
        isFalse,
        reason: 'hiddenBgPhoto had no remaining reference',
      );

      await mainRepo.deleteMemory('m1');
      expect(
        File(archivedPhoto).existsSync(),
        isFalse,
        reason: 'Final reference removed after both Memory and Collage deleted',
      );
    });

    test('failed updateCollage transaction leaves SQLite row and old disk photo completely intact', () async {
      final db = MeowoirsDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final goodRepo = CollageRepository(
        collageDao: db.collageDao,
        memoryDao: db.memoryDao,
        catDao: db.catDao,
        documentsDirProvider: () async => docsDir,
      );
      final failingRepo = CollageRepository(
        collageDao: _FailingUpdateCollageDao(db),
        memoryDao: db.memoryDao,
        catDao: db.catDao,
        documentsDirProvider: () async => docsDir,
      );

      final originalPhoto = await writeBytesIn(photosDir, 'original_safe.jpg', [
        1,
        1,
        1,
      ]);
      final replacementPhoto = await writeBytesIn(
        photosDir,
        'replacement.jpg',
        [2, 2, 2],
      );

      final created = await goodRepo.createCollage(
        templateId: CollageTemplateId.twoPhoto,
        sourcePhotoUris: [originalPhoto],
        customCaption: 'Original',
      );

      await expectLater(
        failingRepo.updateCollage(
          created.copyWith(
            sourcePhotoUris: [replacementPhoto],
            customCaption: 'Should Rollback',
          ),
        ),
        throwsA(isA<LocalDatabaseException>()),
      );

      final persisted = await goodRepo.getCollageById(created.id);
      expect(persisted?.customCaption, 'Original');
      expect(persisted?.sourcePhotoUris, [originalPhoto]);
      expect(
        File(originalPhoto).existsSync(),
        isTrue,
        reason: 'Failed transaction must NEVER delete the previous photo',
      );
    });
  });

  group('Phase 2.5 — LocalMediaOrphanService Safety & Guarantees', () {
    test('respects dryRun, 10-minute grace window, staging .tmp_*.part files, complete DB inventory, and external gallery safety', () async {
      final db = MeowoirsDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final mainRepo = DriftMeowoirsRepository(
        catDao: db.catDao,
        memoryDao: db.memoryDao,
        collageDao: db.collageDao,
        documentsDirProvider: () async => docsDir,
      );
      final collageRepo = CollageRepository(
        collageDao: db.collageDao,
        memoryDao: db.memoryDao,
        catDao: db.catDao,
        documentsDirProvider: () async => docsDir,
      );

      final now = DateTime.utc(2026, 12, 15, 12, 0, 0);
      final oldTime = now.subtract(const Duration(minutes: 30));
      final freshTime = now.subtract(const Duration(minutes: 2));

      // Referenced files (must NEVER be marked or deleted)
      final catAvatar = await writeBytesIn(photosDir, 'cat_ref.jpg', [
        1,
      ], modifiedAt: oldTime);
      final memPhoto = await writeBytesIn(photosDir, 'mem_ref.jpg', [
        2,
      ], modifiedAt: oldTime);
      final colExport = await writeBytesIn(collagesDir, 'export_ref.png', [
        3,
      ], modifiedAt: oldTime);

      await mainRepo.addCat(
        Cat(
          id: 'c1',
          name: 'Duman',
          type: CatType.home,
          photoUri: catAvatar,
          createdAt: 1,
        ),
      );
      await mainRepo.addMemory(
        Memory(
          id: 'm1',
          catId: 'c1',
          catName: 'Duman',
          note: 'n',
          photoUri: memPhoto,
          createdAt: 2,
        ),
      );
      await collageRepo.createCollage(
        templateId: CollageTemplateId.twoPhoto,
        sourcePhotoUris: [memPhoto],
        exportedFilePath: colExport,
      );

      // Fresh unreferenced file (too young -> protected by 10m grace period)
      final youngOrphan = await writeBytesIn(photosDir, 'young_orphan.jpg', [
        4,
      ], modifiedAt: freshTime);
      // Active in-flight staging file (must NEVER be deleted while within grace period)
      final stagingPart = await writeBytesIn(photosDir, '.tmp_inflight.part', [
        5,
      ], modifiedAt: freshTime);
      // Genuine old orphans
      final oldPhotoOrphan = await writeBytesIn(photosDir, 'old_orphan.jpg', [
        6,
      ], modifiedAt: oldTime);
      final oldExportOrphan = await writeBytesIn(
        collagesDir,
        'old_export.png',
        [7],
        modifiedAt: oldTime,
      );
      // External gallery file outside managed dirs (must never be touched)
      final galleryFile = await writeBytesIn(galleryDir, 'user_camera.jpg', [
        8,
      ], modifiedAt: oldTime);

      final service = LocalMediaOrphanService(
        catDao: db.catDao,
        memoryDao: db.memoryDao,
        collageDao: db.collageDao,
        documentsDirProvider: () async => docsDir,
        nowProvider: () => now,
      );

      // Dry run identifies genuine old orphans without deleting anything
      final dryReport = await service.scanAndClean(dryRun: true);
      expect(dryReport.abortedOnError, isFalse);
      expect(dryReport.deletedCount, 0);
      expect(dryReport.skippedTooYoungCount, 1);
      expect(dryReport.skippedStagingCount, 1);
      expect(dryReport.photoOrphanCandidates, [oldPhotoOrphan]);
      expect(dryReport.exportOrphanCandidates, [oldExportOrphan]);
      expect(File(oldPhotoOrphan).existsSync(), isTrue);
      expect(File(oldExportOrphan).existsSync(), isTrue);

      // Real cleanup deletes ONLY oldPhotoOrphan and oldExportOrphan
      final cleanReport = await service.scanAndClean(dryRun: false);
      expect(cleanReport.abortedOnError, isFalse);
      expect(cleanReport.deletedCount, 2);
      expect(cleanReport.failedDeleteCount, 0);
      expect(File(oldPhotoOrphan).existsSync(), isFalse);
      expect(File(oldExportOrphan).existsSync(), isFalse);

      // Everything referenced, young, staging, or outside managed dirs survives
      expect(File(catAvatar).existsSync(), isTrue);
      expect(File(memPhoto).existsSync(), isTrue);
      expect(File(colExport).existsSync(), isTrue);
      expect(File(youngOrphan).existsSync(), isTrue);
      expect(File(stagingPart).existsSync(), isTrue);
      expect(File(galleryFile).existsSync(), isTrue);
    });

    test(
      'aborts fail-closed with 0 deletions when any DAO reference query fails',
      () async {
        final db = MeowoirsDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        final oldTime = DateTime.utc(2026, 12, 15, 11, 0, 0);
        final candidate = await writeBytesIn(photosDir, 'would_be_orphan.jpg', [
          1,
          2,
          3,
        ], modifiedAt: oldTime);

        final service = LocalMediaOrphanService(
          catDao: _FailingCatDao(db),
          memoryDao: db.memoryDao,
          collageDao: db.collageDao,
          documentsDirProvider: () async => docsDir,
          nowProvider: () => DateTime.utc(2026, 12, 15, 12, 0, 0),
        );

        final report = await service.scanAndClean(dryRun: false);
        expect(report.abortedOnError, isTrue);
        expect(report.deletedCount, 0);
        expect(File(candidate).existsSync(), isTrue);
      },
    );
  });

  group('Phase 2.6 — Concurrency & Save/Delete Race Safety', () {
    test('serializes rapid concurrent updateCollage and deleteCollage operations on file-backed DB without corruption', () async {
      final dbFile = File(p.join(tempRoot.path, 'concurrent_wal.sqlite'));
      final db = MeowoirsDatabase(NativeDatabase(dbFile));
      addTearDown(db.close);

      var tick = 1000;
      final repo = CollageRepository(
        collageDao: db.collageDao,
        memoryDao: db.memoryDao,
        catDao: db.catDao,
        documentsDirProvider: () async => docsDir,
        clock: () => DateTime.fromMillisecondsSinceEpoch(++tick),
      );

      final p1 = await writeBytesIn(photosDir, 'race1.jpg', [1, 2]);
      final p2 = await writeBytesIn(photosDir, 'race2.jpg', [3, 4]);
      final p3 = await writeBytesIn(photosDir, 'race3.jpg', [5, 6]);

      final created = await repo.createCollage(
        templateId: CollageTemplateId.twoPhoto,
        sourcePhotoUris: [p1],
        customCaption: 'v0',
      );

      // Concurrent updates finish cleanly and final state uses the latest queued write
      final updates = await Future.wait(<Future<CollageProject>>[
        repo.updateCollage(
          created.copyWith(sourcePhotoUris: [p1, p2], customCaption: 'v1'),
        ),
        repo.updateCollage(
          created.copyWith(sourcePhotoUris: [p3], customCaption: 'v2'),
        ),
      ]);
      expect(updates.length, 2);

      final afterUpdates = await repo.getCollageById(created.id);
      expect(afterUpdates, isNotNull);
      expect(afterUpdates!.createdAt, created.createdAt);
      expect(File(p3).existsSync(), isTrue);
      expect(File(p1).existsSync(), isFalse);
      expect(File(p2).existsSync(), isFalse);

      // Concurrent update followed by delete removes the record cleanly without throwing
      final fUpdate = repo.updateCollage(
        afterUpdates.copyWith(customCaption: 'v3'),
      );
      final fDelete = repo.deleteCollage(created.id);
      await Future.wait(<Future<Object?>>[fUpdate, fDelete]);

      expect(await repo.getCollageById(created.id), isNull);
      expect(File(p3).existsSync(), isFalse);
    });
  });
}
