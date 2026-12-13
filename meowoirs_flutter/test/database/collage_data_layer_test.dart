import 'dart:io';
import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/collage_project.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/services/ads/ad_entitlement_state.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

/// Minimal Drift database matching Meowoirs schema v1 (prior to `collages`)
/// so file-backed v1 -> v2 SQLite migration can be verified deterministically.
class _LegacyV1Database extends GeneratedDatabase {
  _LegacyV1Database(super.e);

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late Directory docsDir;
  late Directory photosDir;
  late Directory collagesDir;
  late Directory galleryDir;
  late Directory pickerCacheDir;
  late MeowoirsDatabase db;
  late PreferencesRepository prefsRepo;
  late DriftMeowoirsRepository mainRepo;
  late CollageRepository collageRepo;
  late DateTime fakeNow;
  late int idCounter;

  Future<String> createFileIn(
    Directory dir,
    String name,
    List<int> bytes,
  ) async {
    final file = File(p.join(dir.path, name));
    await file.writeAsBytes(bytes);
    return file.path;
  }

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('meowoirs_collage_p312_');
    docsDir = Directory(p.join(tempRoot.path, 'docs'));
    photosDir = Directory(
      p.join(docsDir.path, LocalPhotoStorage.photosDirectoryName),
    );
    collagesDir = Directory(
      p.join(docsDir.path, CollageRepository.collagesDirectoryName),
    );
    galleryDir = Directory(p.join(tempRoot.path, 'DCIM'));
    pickerCacheDir = Directory(p.join(tempRoot.path, 'picker_cache'));

    await photosDir.create(recursive: true);
    await collagesDir.create(recursive: true);
    await galleryDir.create(recursive: true);
    await pickerCacheDir.create(recursive: true);

    LocalPhotoStorage.setCachedDocumentsDirForTesting(docsDir);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    prefsRepo = PreferencesRepository(prefs);

    db = MeowoirsDatabase(NativeDatabase.memory());
    fakeNow = DateTime.utc(2027, 1, 15, 10, 0);
    idCounter = 0;

    mainRepo = DriftMeowoirsRepository(
      catDao: db.catDao,
      memoryDao: db.memoryDao,
      collageDao: db.collageDao,
      preferencesRepository: prefsRepo,
      documentsDirProvider: () async => docsDir,
    );

    collageRepo = CollageRepository(
      collageDao: db.collageDao,
      memoryDao: db.memoryDao,
      catDao: db.catDao,
      documentsDirProvider: () async => docsDir,
      clock: () => fakeNow,
      idGenerator: () => 'col-${++idCounter}',
    );
  });

  tearDown(() async {
    LocalPhotoStorage.setCachedDocumentsDirForTesting(null);
    await db.close();
    prefsRepo.dispose();
    if (tempRoot.existsSync()) {
      await tempRoot.delete(recursive: true);
    }
  });

  group('Phase 3.1.2 — Templates & Model Defaults', () {
    test(
      'All 9 collage templates preserve expected geometry, photo bounds, and opt-in overlay defaults',
      () {
        expect(CollageTemplateDefinition.all.length, 9);
        expect(CollageTemplateDefinition.all.map((t) => t.id).toList(), [
          CollageTemplateId.classicGrid,
          CollageTemplateId.twoPhoto,
          CollageTemplateId.threePhoto,
          CollageTemplateId.fourPhotoGrid,
          CollageTemplateId.fivePhoto,
          CollageTemplateId.sixPhoto,
          CollageTemplateId.verticalStory,
          CollageTemplateId.polaroidInspired,
          CollageTemplateId.memoryBoard,
        ]);

        for (final template in CollageTemplateDefinition.all) {
          expect(template.minPhotos, greaterThanOrEqualTo(1));
          expect(template.maxPhotos, lessThanOrEqualTo(6));
          expect(template.aspectRatio, greaterThan(0));

          for (
            var count = template.minPhotos;
            count <= template.maxPhotos;
            count++
          ) {
            final slots = template.computeSlots(count);
            expect(slots.length, count);
            for (final slot in slots) {
              expect(slot.left, inInclusiveRange(0.0, 1.0));
              expect(slot.top, inInclusiveRange(0.0, 1.0));
              expect(slot.width, greaterThan(0.0));
              expect(slot.height, greaterThan(0.0));
              expect(slot.left + slot.width, lessThanOrEqualTo(1.0001));
              expect(slot.top + slot.height, lessThanOrEqualTo(1.0001));
            }
          }
        }

        final project = CollageProject(
          id: 'default-check',
          templateId: CollageTemplateId.classicGrid,
          sourcePhotoUris: const ['a.jpg', 'b.jpg'],
          createdAt: 1000,
          updatedAt: 1000,
        );
        expect(project.includeTextOverlay, isFalse);
        expect(project.includeAppBranding, isFalse);
        expect(project.presetQuote, CollagePresetQuote.none);
        expect(project.hasValidPhotoCount, isTrue);
      },
    );
  });

  group('Phase 3.1.2 — CRUD, Create/Update Separation & Drift Migration', () {
    test('legacy photo URI JSON rows decode without source metadata', () async {
      final photo = await createFileIn(photosDir, 'legacy_source.jpg', [8, 9]);
      await db.customStatement(
        'INSERT INTO collages (id, template_id, source_photo_uris_json, created_at, updated_at) VALUES (?, ?, ?, ?, ?)',
        [
          'legacy-photo-row',
          'polaroid_inspired',
          jsonEncode([photo]),
          10,
          10,
        ],
      );

      final project = await collageRepo.getCollageById('legacy-photo-row');
      expect(project?.sourcePhotoUris, [photo]);
      expect(project?.sourceMemoryIds, [null]);
    });

    test(
      'createCollage vs updateCollage preserves createdAt, advances updatedAt, and throws on missing update target',
      () async {
        final photo1 = await createFileIn(photosDir, 'p1.jpg', [1, 2, 3]);
        final photo2 = await createFileIn(photosDir, 'p2.jpg', [4, 5, 6]);
        final photo3 = await createFileIn(photosDir, 'p3.jpg', [7, 8, 9]);

        final created = await collageRepo.createCollage(
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [photo1, photo2],
          catId: 'cat-1',
          catName: 'Minnoş',
        );
        expect(created.id, 'col-1');
        expect(created.createdAt, fakeNow.millisecondsSinceEpoch);
        expect(created.updatedAt, fakeNow.millisecondsSinceEpoch);

        // Advance time and update
        fakeNow = fakeNow.add(const Duration(minutes: 15));
        final updated = await collageRepo.updateCollage(
          created.copyWith(
            templateId: CollageTemplateId.threePhoto,
            sourcePhotoUris: [photo1, photo2, photo3],
            includeTextOverlay: true,
            presetQuote: CollagePresetQuote.favoriteMoments,
            customCaption: 'Güneşli gün',
            includeAppBranding: true,
          ),
        );

        expect(updated.createdAt, created.createdAt);
        expect(updated.updatedAt, fakeNow.millisecondsSinceEpoch);
        expect(updated.updatedAt, greaterThan(updated.createdAt));
        expect(updated.templateId, CollageTemplateId.threePhoto);
        expect(updated.sourcePhotoUris.length, 3);
        expect(updated.includeTextOverlay, isTrue);
        expect(updated.includeAppBranding, isTrue);

        // Verify reactive stream and DB persistence
        final list = await collageRepo.watchSavedCollages().first;
        expect(list.length, 1);
        expect(list.first, equals(updated));

        // Updating a missing ID fails explicitly
        await expectLater(
          () =>
              collageRepo.updateCollage(updated.copyWith(id: 'does-not-exist')),
          throwsA(isA<CollageNotFoundException>()),
        );

        // Deleting non-existent ID returns false
        expect(await collageRepo.deleteCollage('does-not-exist'), isFalse);
      },
    );

    test(
      'File-backed Drift v1 -> v2 migration preserves existing cats & memories and initializes collages table',
      () async {
        final dbFile = File(p.join(tempRoot.path, 'legacy_v1.sqlite'));

        // Step 1: Create and populate genuine schema v1 SQLite database
        {
          final v1Db = _LegacyV1Database(NativeDatabase(dbFile));
          await v1Db.customStatement(
            "INSERT INTO cats (id, name, type, photo_uri, note, created_at) "
            "VALUES ('c-v1', 'Pamuk', 'HOME', '/app/meowoirs_photos/pamuk.jpg', 'Eski not', 1700000000000)",
          );
          await v1Db.customStatement(
            "INSERT INTO memories (id, cat_id, cat_name, note, photo_uri, cat_mood, user_mood, created_at) "
            "VALUES ('m-v1', 'c-v1', 'Pamuk', 'V1 Anı', '/app/meowoirs_photos/mem1.jpg', 'Mutlu', 'Huzurlu', 1700000005000)",
          );
          await v1Db.close();
        }

        // Step 2: Reopen with current MeowoirsDatabase (schemaVersion = 2)
        final upgradedDb = MeowoirsDatabase(NativeDatabase(dbFile));
        addTearDown(upgradedDb.close);

        expect(upgradedDb.schemaVersion, 2);
        final cats = await upgradedDb.catDao.watchAllCats().first;
        final memories = await upgradedDb.memoryDao.watchAllMemories().first;
        expect(cats.length, 1);
        expect(cats.first.id, 'c-v1');
        expect(cats.first.name, 'Pamuk');
        expect(memories.length, 1);
        expect(memories.first.id, 'm-v1');
        expect(memories.first.photoUri, '/app/meowoirs_photos/mem1.jpg');

        // Verify newly created collages table is writable & readable
        final migratedCollageRepo = CollageRepository(
          collageDao: upgradedDb.collageDao,
          memoryDao: upgradedDb.memoryDao,
          catDao: upgradedDb.catDao,
          documentsDirProvider: () async => docsDir,
          clock: () => fakeNow,
        );
        final photo = await createFileIn(photosDir, 'migrated.jpg', [9, 8, 7]);
        final created = await migratedCollageRepo.createCollage(
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [photo, photo],
          catId: 'c-v1',
          catName: 'Pamuk',
        );
        final saved = await migratedCollageRepo.getSavedCollages();
        expect(saved.length, 1);
        expect(saved.first.id, created.id);
      },
    );
  });

  group('Phase 3.1.2 — Persistent Photo Storage, Memory Picking & Safety', () {
    test(
      'two collage references retain a shared file until the final reference is removed',
      () async {
        final shared = await createFileIn(photosDir, 'multi-collage.jpg', [
          21,
          22,
        ]);
        final first = await collageRepo.createCollage(
          templateId: CollageTemplateId.polaroidInspired,
          sourcePhotoUris: [shared],
        );
        final second = await collageRepo.createCollage(
          templateId: CollageTemplateId.polaroidInspired,
          sourcePhotoUris: [shared],
        );

        await collageRepo.updateCollage(
          first.copyWith(sourcePhotoUris: const <String>[]),
        );
        expect(
          File(shared).existsSync(),
          isTrue,
          reason: 'the second collage still references the photo',
        );

        await collageRepo.deleteCollage(first.id);
        expect(
          File(shared).existsSync(),
          isTrue,
          reason: 'deleting one collage must leave the second reference intact',
        );

        await collageRepo.deleteCollage(second.id);
        expect(
          File(shared).existsSync(),
          isFalse,
          reason: 'the final app-managed reference was removed',
        );
      },
    );

    test(
      'persistPickedPhotos & createCollage copy temp picker files into meowoirs_photos/ and never save raw picker paths',
      () async {
        final rawPickerPath1 = await createFileIn(
          pickerCacheDir,
          'IMG_TMP_1.jpg',
          [11, 22, 33],
        );
        final rawPickerPath2 = await createFileIn(
          pickerCacheDir,
          'IMG_TMP_2.png',
          [44, 55, 66],
        );

        final persistedList = await collageRepo.persistPickedPhotos([
          XFile(rawPickerPath1),
          XFile(rawPickerPath2),
        ]);
        expect(persistedList.length, 2);
        for (final path in persistedList) {
          expect(
            LocalPhotoStorage.isManagedPhotoPath(path, documentsDir: docsDir),
            isTrue,
          );
          expect(File(path).existsSync(), isTrue);
        }
        // Raw picker files remain intact (not deleted or moved destructively)
        expect(File(rawPickerPath1).existsSync(), isTrue);
        expect(File(rawPickerPath2).existsSync(), isTrue);

        // Passing uncopied picker cache path straight to createCollage still auto-persists it
        final autoPersistedCollage = await collageRepo.createCollage(
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [rawPickerPath1, persistedList[1]],
        );
        final storedPath0 = autoPersistedCollage.sourcePhotoUris[0];
        final storedPath1 = autoPersistedCollage.sourcePhotoUris[1];
        expect(storedPath0, isNot(equals(rawPickerPath1)));
        expect(
          LocalPhotoStorage.isManagedPhotoPath(
            storedPath0,
            documentsDir: docsDir,
          ),
          isTrue,
        );
        // Deleting the temporary OS picker cache no longer breaks the saved collage!
        await File(rawPickerPath1).delete();
        expect(File(storedPath0).existsSync(), isTrue);
        expect(storedPath1, equals(persistedList[1]));
      },
    );

    test(
      'getSelectableMemoryPhotos exposes existing cat memory photos filtered safely without duplicating files',
      () async {
        final memPhoto1 = await createFileIn(photosDir, 'mem_cat1.jpg', [1, 2]);
        final memPhoto2 = await createFileIn(photosDir, 'mem_cat2.jpg', [3, 4]);
        final missingMemPhoto = p.join(photosDir.path, 'does_not_exist.jpg');

        await mainRepo.addCat(
          const Cat(id: 'c1', name: 'Mochi', type: CatType.home, createdAt: 1),
        );
        await mainRepo.addCat(
          const Cat(id: 'c2', name: 'Duman', type: CatType.home, createdAt: 2),
        );
        await mainRepo.addMemory(
          Memory(
            id: 'm1',
            catId: 'c1',
            catName: 'Mochi',
            note: 'Sunny spot',
            photoUri: memPhoto1,
            createdAt: 10,
          ),
        );
        await mainRepo.addMemory(
          Memory(
            id: 'm2',
            catId: 'c2',
            catName: 'Duman',
            note: 'Play time',
            photoUri: memPhoto2,
            createdAt: 20,
          ),
        );
        await mainRepo.addMemory(
          Memory(
            id: 'm3',
            catId: 'c1',
            catName: 'Mochi',
            note: 'Missing photo',
            photoUri: missingMemPhoto,
            createdAt: 30,
          ),
        );

        final availableAll = await collageRepo.getSelectableMemoryPhotos();
        expect(availableAll.map((s) => s.memoryId).toList(), ['m2', 'm1']);
        expect(availableAll.every((s) => s.isFileAvailable), isTrue);

        final c1IncludingMissing = await collageRepo.getSelectableMemoryPhotos(
          catId: 'c1',
          onlyAvailable: false,
        );
        expect(c1IncludingMissing.length, 2);
        expect(
          c1IncludingMissing
              .firstWhere((s) => s.memoryId == 'm3')
              .isFileAvailable,
          isFalse,
        );
        expect(
          c1IncludingMissing
              .firstWhere((s) => s.memoryId == 'm1')
              .resolvedFilePath,
          memPhoto1,
        );

        // Reusing memory photo in a collage keeps exact same path without duplicating
        final collage = await collageRepo.createCollage(
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [memPhoto1, memPhoto2],
        );
        expect(collage.sourcePhotoUris, [memPhoto1, memPhoto2]);
      },
    );

    test(
      'Safe deletion never touches original gallery photos or files shared with memories/cats/other collages',
      () async {
        final originalGalleryPhoto = await createFileIn(
          galleryDir,
          'DCIM_original_cat.jpg',
          [10, 20, 30],
        );
        final sharedMemoryPhoto = await createFileIn(
          photosDir,
          'shared_memory.jpg',
          [40, 50],
        );
        final collageOnlyManagedPhoto = await createFileIn(
          photosDir,
          'collage_only.jpg',
          [60, 70],
        );
        final exportedPng = await createFileIn(
          collagesDir,
          'meowoirs_collage_1.png',
          [137, 80, 78, 71],
        );
        final traversalAttempt = p.join(
          collagesDir.path,
          '..',
          '..',
          'DCIM',
          'DCIM_original_cat.jpg',
        );

        expect(
          CollageRepository.isManagedCollageFilePath(
            traversalAttempt,
            documentsDir: docsDir,
          ),
          isFalse,
        );

        await mainRepo.addCat(
          const Cat(
            id: 'c1',
            name: 'Tekir',
            type: CatType.street,
            createdAt: 1,
          ),
        );
        await mainRepo.addMemory(
          Memory(
            id: 'm1',
            catId: 'c1',
            catName: 'Tekir',
            note: 'Shared memory',
            photoUri: sharedMemoryPhoto,
            createdAt: 2,
          ),
        );

        // Save directly via DAO to simulate a legacy project referencing an external gallery URI
        final project = CollageProject(
          id: 'safe-del-1',
          templateId: CollageTemplateId.threePhoto,
          sourcePhotoUris: [
            originalGalleryPhoto,
            sharedMemoryPhoto,
            collageOnlyManagedPhoto,
          ],
          exportedFilePath: exportedPng,
          createdAt: 100,
          updatedAt: 100,
        );
        await db.collageDao.insertCollage(project);

        expect(await collageRepo.deleteCollage('safe-del-1'), isTrue);
        expect(await collageRepo.getCollageById('safe-del-1'), isNull);

        // Managed collage PNG and collage-only copy are deleted
        expect(File(exportedPng).existsSync(), isFalse);
        expect(File(collageOnlyManagedPhoto).existsSync(), isFalse);

        // Original gallery file and memory-shared file MUST remain untouched!
        expect(File(originalGalleryPhoto).existsSync(), isTrue);
        expect(File(sharedMemoryPhoto).existsSync(), isTrue);
      },
    );

    test(
      'Orphan exported PNG cleanup removes only unreferenced files inside collages/',
      () async {
        final src = await createFileIn(photosDir, 'src.jpg', [1, 2]);
        final activePng = await createFileIn(
          collagesDir,
          'active_collage.png',
          [1, 2, 3],
        );
        final orphanPng = await createFileIn(collagesDir, 'orphan_old.png', [
          4,
          5,
          6,
        ]);
        final externalPng = await createFileIn(galleryDir, 'keep_me.png', [
          7,
          8,
          9,
        ]);

        await collageRepo.createCollage(
          templateId: CollageTemplateId.polaroidInspired,
          sourcePhotoUris: [src],
          exportedFilePath: activePng,
        );

        final deleted = await collageRepo.cleanupOrphanedExportedFiles();
        expect(deleted, [p.normalize(orphanPng)]);
        expect(File(orphanPng).existsSync(), isFalse);
        expect(File(activePng).existsSync(), isTrue);
        expect(File(externalPng).existsSync(), isTrue);
      },
    );

    test(
      'Cat rename/delete and Memory delete maintain cross-entity integrity with collages',
      () async {
        final memPhoto = await createFileIn(photosDir, 'shared_photo.jpg', [1]);
        const cat = Cat(
          id: 'c1',
          name: 'Boncuk',
          type: CatType.home,
          createdAt: 10,
        );
        await mainRepo.addCat(cat);
        await mainRepo.addMemory(
          Memory(
            id: 'm1',
            catId: 'c1',
            catName: 'Boncuk',
            note: 'Nap',
            photoUri: memPhoto,
            createdAt: 20,
          ),
        );
        final collage = await collageRepo.createCollage(
          templateId: CollageTemplateId.polaroidInspired,
          sourcePhotoUris: [memPhoto],
          sourceMemoryIds: ['m1'],
          catId: 'c1',
          catName: 'Boncuk',
        );

        // 1. Delete the Memory while Collage still references `memPhoto` -> photo stays on disk!
        await mainRepo.deleteMemory('m1');
        expect(File(memPhoto).existsSync(), isTrue);
        final afterMemoryDelete = await collageRepo.getCollageById(collage.id);
        expect(afterMemoryDelete?.sourceMemoryIds, ['m1']);

        // 2. Rename the Cat -> Collage.catName stays synchronized
        await mainRepo.updateCat(cat.copyWith(name: 'Boncuk Hanım'));
        final afterRename = await collageRepo.getCollageById(collage.id);
        expect(afterRename?.catName, 'Boncuk Hanım');

        // 3. Delete the Cat -> Collage survives cleanly with dangling cat reference cleared
        await mainRepo.deleteCat('c1');
        final afterDelete = await collageRepo.getCollageById(collage.id);
        expect(afterDelete, isNotNull);
        expect(afterDelete?.catId, isNull);
        expect(afterDelete?.catName, isNull);
      },
    );
  });

  group('Phase 3.1.2 — Premium Archive Preservation, Data Clear & Broken Paths', () {
    test(
      'Expired Premium preserves saved collages read-only and blocks new mutations without re-implementing entitlement',
      () async {
        final photo1 = await createFileIn(photosDir, 'prem1.jpg', [1]);
        final photo2 = await createFileIn(photosDir, 'prem2.jpg', [2]);
        final feature = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2027, 1, 10),
          isActivatedInRelease: true,
        );
        const engine = EarlyAccessEngine();

        final premiumEval = engine.evaluate(
          feature: feature,
          entitlementState: PremiumEntitlementState.premium,
          atTime: DateTime.utc(2027, 1, 15),
        );
        final created = await collageRepo.createCollage(
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [photo1, photo2],
          accessEvaluation: premiumEval,
        );

        // Subscription expires during the 90-day window -> definite free
        final expiredEval = engine.evaluate(
          feature: feature,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2027, 1, 20),
        );

        await expectLater(
          () => collageRepo.createCollage(
            templateId: CollageTemplateId.twoPhoto,
            sourcePhotoUris: [photo1, photo2],
            accessEvaluation: expiredEval,
          ),
          throwsA(isA<CollageAccessDeniedException>()),
        );
        await expectLater(
          () => collageRepo.updateCollage(
            created.copyWith(customCaption: 'Should fail'),
            accessEvaluation: expiredEval,
          ),
          throwsA(isA<CollageAccessDeniedException>()),
        );

        // Saved collage stays intact and archive snapshot surfaces read-only mode
        final saved = await collageRepo.getSavedCollages();
        expect(saved.length, 1);
        final snapshot = collageRepo.buildArchiveSnapshot(
          projects: saved,
          evaluation: expiredEval,
        );
        expect(snapshot.projects.length, 1);
        expect(snapshot.canCreateNew, isFalse);
        expect(snapshot.isReadOnly, isTrue);
        expect(snapshot.accessMode, SavedArchiveAccessMode.readOnlyPreserved);
        expect(snapshot.preservesExistingSavedItems, isTrue);

        // Also fails closed for entitlementUnknown (unknown/loading/error)
        final unknownEval = engine.evaluate(
          feature: feature,
          entitlementState: PremiumEntitlementState.loading,
          atTime: DateTime.utc(2027, 1, 20),
        );
        await expectLater(
          () => collageRepo.createCollage(
            templateId: CollageTemplateId.twoPhoto,
            sourcePhotoUris: [photo1, photo2],
            accessEvaluation: unknownEval,
          ),
          throwsA(isA<CollageAccessDeniedException>()),
        );
      },
    );

    test(
      'clearAllLocalUserData removes cats, memories, collages, and app-owned files while keeping gallery & legal consent intact',
      () async {
        await prefsRepo.acceptLegalConsent(version: '1.2');
        await prefsRepo.updateFavoriteCatId('c1');

        final catPhoto = await createFileIn(photosDir, 'cat.jpg', [1]);
        final memPhoto = await createFileIn(photosDir, 'mem.jpg', [2]);
        final exportPng = await createFileIn(collagesDir, 'exp.png', [3]);
        final externalPhoto = await createFileIn(galleryDir, 'DCIM_keep.jpg', [
          4,
        ]);

        await mainRepo.addCat(
          Cat(
            id: 'c1',
            name: 'Zeytin',
            type: CatType.home,
            photoUri: catPhoto,
            createdAt: 1,
          ),
        );
        await mainRepo.addMemory(
          Memory(
            id: 'm1',
            catId: 'c1',
            catName: 'Zeytin',
            note: 'Note',
            photoUri: memPhoto,
            createdAt: 2,
          ),
        );
        await collageRepo.createCollage(
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [catPhoto, memPhoto],
          exportedFilePath: exportPng,
          catId: 'c1',
          catName: 'Zeytin',
        );

        await mainRepo.clearAllLocalUserData();

        expect(await mainRepo.getCats().first, isEmpty);
        expect(await mainRepo.getAllMemories().first, isEmpty);
        expect(await collageRepo.getSavedCollages(), isEmpty);
        expect(prefsRepo.getUserProfile().favoriteCatId, isEmpty);
        expect(File(catPhoto).existsSync(), isFalse);
        expect(File(memPhoto).existsSync(), isFalse);
        expect(File(exportPng).existsSync(), isFalse);

        // Legal consent and external user gallery files stay intact
        expect(prefsRepo.hasAcceptedRequiredLegalVersion('1.2'), isTrue);
        expect(File(externalPhoto).existsSync(), isTrue);
      },
    );

    test(
      'Missing, broken, or corrupt photo URIs degrade safely without throwing',
      () async {
        final validPhoto = await createFileIn(photosDir, 'ok.jpg', [1, 2]);
        final missingPath = p.join(photosDir.path, 'deleted_photo.jpg');

        final project = CollageProject(
          id: 'broken-health',
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [validPhoto, missingPath, '   ', 'invalid\u0000uri'],
          createdAt: 100,
          updatedAt: 100,
        );

        final health = await collageRepo.inspectProjectPhotos(project);
        expect(health.validPhotoUris, [validPhoto]);
        expect(health.missingPhotoUris, [
          missingPath,
          '   ',
          'invalid\u0000uri',
        ]);
        expect(health.hasMissingPhotos, isTrue);
        expect(health.hasAnyValidPhotos, isTrue);

        // Corrupt JSON row in SQLite degrades gracefully to empty list
        await db.customStatement('''
            INSERT INTO collages (id, template_id, source_photo_uris_json, created_at, updated_at)
            VALUES ('corrupt-1', 'two_photo', '{not-valid-json', 50, 50)
          ''');
        final loadedCorrupt = await collageRepo.getCollageById('corrupt-1');
        expect(loadedCorrupt, isNotNull);
        expect(loadedCorrupt!.sourcePhotoUris, isEmpty);
        expect(await collageRepo.deleteCollage('corrupt-1'), isTrue);
      },
    );
  });
}
