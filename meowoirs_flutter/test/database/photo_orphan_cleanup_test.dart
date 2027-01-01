import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/data/database/daos/cat_dao.dart';
import 'package:meowoirs/data/database/daos/memory_dao.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:path/path.dart' as p;

class _FailingMemoryDao extends MemoryDao {
  _FailingMemoryDao(super.db);

  @override
  Future<int> deleteMemoryById(String memoryId) {
    throw StateError('Simulated DB delete failure');
  }
}

class _FailingCatDao extends CatDao {
  _FailingCatDao(super.db);

  @override
  Future<int> deleteCatById(String catId) {
    throw StateError('Simulated DB cat delete failure');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late Directory docsDir;
  late Directory photosDir;
  late Directory galleryDir;
  late MeowoirsDatabase db;
  late DriftMeowoirsRepository repo;

  Future<String> createManagedPhoto(String filename) async {
    final file = File(p.join(photosDir.path, filename));
    await file.writeAsBytes([1, 2, 3, 4]);
    return file.path;
  }

  Future<String> createExternalPhoto(String filename) async {
    final file = File(p.join(galleryDir.path, filename));
    await file.writeAsBytes([5, 6, 7, 8]);
    return file.path;
  }

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('meowoirs_orphan_test_');
    docsDir = Directory(p.join(tempRoot.path, 'docs'));
    photosDir = Directory(
      p.join(docsDir.path, LocalPhotoStorage.photosDirectoryName),
    );
    galleryDir = Directory(p.join(tempRoot.path, 'DCIM'));
    await photosDir.create(recursive: true);
    await galleryDir.create(recursive: true);

    db = MeowoirsDatabase(NativeDatabase.memory());
    repo = DriftMeowoirsRepository(
      catDao: db.catDao,
      memoryDao: db.memoryDao,
      documentsDirProvider: () async => docsDir,
    );
  });

  tearDown(() async {
    await db.close();
    if (tempRoot.existsSync()) {
      await tempRoot.delete(recursive: true);
    }
  });

  group('Managed Photo Orphan Cleanup in DriftMeowoirsRepository', () {
    test('Deleting a memory deletes its unused managed photo copy', () async {
      final photoPath = await createManagedPhoto('mem_only.jpg');
      await repo.addCat(
        const Cat(id: 'c1', name: 'Mochi', type: CatType.home, createdAt: 1000),
      );
      await repo.addMemory(
        Memory(
          id: 'm1',
          catId: 'c1',
          catName: 'Mochi',
          note: 'Nap time',
          photoUri: photoPath,
          createdAt: 2000,
        ),
      );

      expect(File(photoPath).existsSync(), isTrue);
      await repo.deleteMemory('m1');
      expect(File(photoPath).existsSync(), isFalse);
    });

    test(
      'Deleting a cat deletes its unused managed profile photo copy',
      () async {
        final photoPath = await createManagedPhoto('cat_only.jpg');
        await repo.addCat(
          Cat(
            id: 'c1',
            name: 'Mochi',
            type: CatType.home,
            photoUri: photoPath,
            createdAt: 1000,
          ),
        );

        expect(File(photoPath).existsSync(), isTrue);
        await repo.deleteCat('c1');
        expect(File(photoPath).existsSync(), isFalse);
      },
    );

    test(
      'Replacing or removing a photo on cat/memory deletes only old unreferenced photo',
      () async {
        final oldCatPhoto = await createManagedPhoto('cat_old.jpg');
        final newCatPhoto = await createManagedPhoto('cat_new.jpg');
        final oldMemPhoto = await createManagedPhoto('mem_old.jpg');

        final cat = Cat(
          id: 'c1',
          name: 'Pamuk',
          type: CatType.home,
          photoUri: oldCatPhoto,
          createdAt: 1000,
        );
        await repo.addCat(cat);
        final memory = Memory(
          id: 'm1',
          catId: 'c1',
          catName: 'Pamuk',
          note: 'Sunbeam',
          photoUri: oldMemPhoto,
          createdAt: 2000,
        );
        await repo.addMemory(memory);

        // Replace cat photo
        await repo.updateCat(cat.copyWith(photoUri: newCatPhoto));
        expect(File(oldCatPhoto).existsSync(), isFalse);
        expect(File(newCatPhoto).existsSync(), isTrue);

        // Remove memory photo explicitly
        await repo.updateMemory(
          Memory(
            id: 'm1',
            catId: 'c1',
            catName: 'Pamuk',
            note: 'Sunbeam',
            photoUri: null,
            createdAt: 2000,
          ),
        );
        expect(File(oldMemPhoto).existsSync(), isFalse);
      },
    );

    test(
      'Shared managed photo used by multiple records is preserved until the last reference is deleted',
      () async {
        final sharedPhoto = await createManagedPhoto('shared.jpg');
        await repo.addCat(
          Cat(
            id: 'c1',
            name: 'Mochi',
            type: CatType.home,
            photoUri: sharedPhoto,
            createdAt: 1000,
          ),
        );
        await repo.addMemory(
          Memory(
            id: 'm1',
            catId: 'c1',
            catName: 'Mochi',
            note: 'Memory sharing same file',
            photoUri: sharedPhoto,
            createdAt: 2000,
          ),
        );

        // Deleting cat preserves file because m1 still references it.
        await repo.deleteCat('c1');
        expect(File(sharedPhoto).existsSync(), isTrue);

        // Deleting m1 drops the final reference -> now deleted.
        await repo.deleteMemory('m1');
        expect(File(sharedPhoto).existsSync(), isFalse);
      },
    );

    test(
      'Never deletes gallery originals outside meowoirs_photos and ignores missing paths',
      () async {
        final externalGallery = await createExternalPhoto('DCIM_1234.jpg');
        await repo.addCat(
          const Cat(
            id: 'c1',
            name: 'Tarçın',
            type: CatType.street,
            createdAt: 1000,
          ),
        );
        await repo.addMemory(
          Memory(
            id: 'm1',
            catId: 'c1',
            catName: 'Tarçın',
            note: 'Gallery ref',
            photoUri: externalGallery,
            createdAt: 2000,
          ),
        );
        await repo.addMemory(
          const Memory(
            id: 'm2',
            catId: 'c1',
            catName: 'Tarçın',
            note: 'Missing file ref',
            photoUri: '/missing/invalid/path.jpg',
            createdAt: 3000,
          ),
        );

        await repo.deleteMemory('m1');
        expect(File(externalGallery).existsSync(), isTrue);

        await repo.deleteMemory('m2');
      },
    );

    test('When DB delete fails, managed photo file is NOT deleted', () async {
      final memPhoto = await createManagedPhoto('keep_on_error.jpg');
      final catPhoto = await createManagedPhoto('keep_cat_on_error.jpg');

      await repo.addCat(
        Cat(
          id: 'c1',
          name: 'Badem',
          type: CatType.home,
          photoUri: catPhoto,
          createdAt: 1000,
        ),
      );
      await repo.addMemory(
        Memory(
          id: 'm1',
          catId: 'c1',
          catName: 'Badem',
          note: 'Protected on failure',
          photoUri: memPhoto,
          createdAt: 2000,
        ),
      );

      final failingMemRepo = DriftMeowoirsRepository(
        catDao: db.catDao,
        memoryDao: _FailingMemoryDao(db),
        documentsDirProvider: () async => docsDir,
      );
      await expectLater(
        failingMemRepo.deleteMemory('m1'),
        throwsA(isA<LocalDatabaseException>()),
      );
      expect(File(memPhoto).existsSync(), isTrue);

      final failingCatRepo = DriftMeowoirsRepository(
        catDao: _FailingCatDao(db),
        memoryDao: db.memoryDao,
        documentsDirProvider: () async => docsDir,
      );
      await expectLater(
        failingCatRepo.deleteCat('c1'),
        throwsA(isA<LocalDatabaseException>()),
      );
      expect(File(catPhoto).existsSync(), isTrue);
    });

    test(
      'SQLite schema initializes query performance indexes on cats and memories',
      () async {
        final rows = await db
            .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
            .get();
        final indexNames = rows.map((r) => r.read<String>('name')).toSet();

        expect(indexNames, contains('idx_memories_cat_id'));
        expect(indexNames, contains('idx_memories_created_at'));
        expect(indexNames, contains('idx_cats_created_at'));
      },
    );
  });
}
