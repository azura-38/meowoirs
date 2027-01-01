import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/cats/add_cat_screen.dart';
import 'package:meowoirs/features/memories/add_memory_screen.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:meowoirs/widgets/meowoirs_button.dart';

class _QueueImagePicker extends Fake implements ImagePicker {
  _QueueImagePicker(this.files);
  final List<XFile> files;
  int _index = 0;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    if (_index >= files.length) return null;
    return files[_index++];
  }
}

void main() {
  late Directory tempRoot;
  late Directory docsDir;
  late Directory photosDir;
  late Directory cacheDir;
  late MeowoirsDatabase db;
  late PreferencesRepository prefsRepo;
  late DriftMeowoirsRepository repo;
  late ProviderContainer container;

  // Minimal 1x1 valid PNG bytes
  const testPhotoBytes = <int>[
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
    0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
    0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
    0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
    0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
    0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
    0x42, 0x60, 0x82,
  ];

  File createCacheImage(String name) {
    final file = File(p.join(cacheDir.path, name));
    file.writeAsBytesSync(testPhotoBytes);
    return file;
  }

  File createManagedImage(String name) {
    final file = File(p.join(photosDir.path, name));
    file.writeAsBytesSync(testPhotoBytes);
    return file;
  }

  List<File> listManagedPhotos() {
    if (!photosDir.existsSync()) return const [];
    return photosDir.listSync().whereType<File>().toList();
  }

  void evictImageCache() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }

  Future<void> drainRealIo(WidgetTester tester) async {
    evictImageCache();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 60));
      });
    }
    await tester.pump();
  }

  Widget wrapScreen(Widget child) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: MeowoirsTheme.lightTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  setUp(() async {
    tempRoot = Directory.systemTemp.createTempSync('meowoirs_form_cleanup_');
    docsDir = Directory(p.join(tempRoot.path, 'docs'))
      ..createSync(recursive: true);
    photosDir = Directory(
      p.join(docsDir.path, LocalPhotoStorage.photosDirectoryName),
    )..createSync(recursive: true);
    cacheDir = Directory(p.join(tempRoot.path, 'cache'))
      ..createSync(recursive: true);

    LocalPhotoStorage.setCachedDocumentsDirForTesting(docsDir);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    prefsRepo = PreferencesRepository(prefs);
    db = MeowoirsDatabase(NativeDatabase.memory());
    repo = DriftMeowoirsRepository(
      catDao: db.catDao,
      memoryDao: db.memoryDao,
      preferencesRepository: prefsRepo,
      documentsDirProvider: () async => docsDir,
    );
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        preferencesRepositoryProvider.overrideWithValue(prefsRepo),
        repositoryProvider.overrideWithValue(repo),
      ],
    );
  });

  tearDown(() async {
    LocalPhotoStorage.setCachedDocumentsDirForTesting(null);
    evictImageCache();
    container.dispose();
    await db.close();
    prefsRepo.dispose();
    if (tempRoot.existsSync()) {
      for (var attempt = 0; attempt < 5; attempt++) {
        try {
          tempRoot.deleteSync(recursive: true);
          break;
        } on PathAccessException {
          await Future<void>.delayed(const Duration(milliseconds: 60));
        }
      }
    }
  });

  group('AddCatScreen cancelled form photo cleanup', () {
    testWidgets(
      '1. Save flow preserves copied photo and leaves cache original untouched',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final picked = createCacheImage('cat_pick.png');
        final picker = _QueueImagePicker([XFile(picked.path)]);
        var backCalled = false;

        await tester.pumpWidget(
          wrapScreen(
            AddCatScreen(
              onBack: () => backCalled = true,
              imagePicker: picker,
              documentsDirProvider: () async => docsDir,
            ),
          ),
        );

        await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
        await drainRealIo(tester);

        expect(listManagedPhotos().length, 1);
        final copiedPath = listManagedPhotos().single.path;

        await tester.enterText(find.byType(TextField).first, 'Mochi');
        await tester.pump();
        await tester.tap(find.byType(MeowoirsPrimaryButton));
        await drainRealIo(tester);

        expect(backCalled, isTrue);
        expect(File(copiedPath).existsSync(), isTrue);
        expect(picked.existsSync(), isTrue);

        // Disposing screen after save must NOT delete saved photo
        await tester.pumpWidget(const SizedBox.shrink());
        await drainRealIo(tester);
        expect(File(copiedPath).existsSync(), isTrue);
      },
    );

    testWidgets('2. Cancel via Back button deletes unsaved copied photo', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final picked = createCacheImage('cat_cancel.png');
      final picker = _QueueImagePicker([XFile(picked.path)]);
      var backCalled = false;

      await tester.pumpWidget(
        wrapScreen(
          AddCatScreen(
            onBack: () => backCalled = true,
            imagePicker: picker,
            documentsDirProvider: () async => docsDir,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
      await drainRealIo(tester);
      expect(listManagedPhotos().length, 1);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpWidget(const SizedBox.shrink());
      await drainRealIo(tester);

      expect(backCalled, isTrue);
      expect(listManagedPhotos(), isEmpty);
      expect(picked.existsSync(), isTrue);
    });

    testWidgets(
      '3. Route pop / disposal without saving deletes unsaved copied photo',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final picked = createCacheImage('cat_dispose.png');
        final picker = _QueueImagePicker([XFile(picked.path)]);

        await tester.pumpWidget(
          wrapScreen(
            AddCatScreen(
              onBack: () {},
              imagePicker: picker,
              documentsDirProvider: () async => docsDir,
            ),
          ),
        );

        await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
        await drainRealIo(tester);
        expect(listManagedPhotos().length, 1);

        // Unmount without calling onBack or saving
        await tester.pumpWidget(const SizedBox.shrink());
        await drainRealIo(tester);

        expect(listManagedPhotos(), isEmpty);
      },
    );

    testWidgets(
      '4. Photo replacement before save deletes abandoned pick and preserves final photo',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final pick1 = createCacheImage('cat_p1.png');
        final pick2 = createCacheImage('cat_p2.png');
        final picker = _QueueImagePicker([
          XFile(pick1.path),
          XFile(pick2.path),
        ]);

        await tester.pumpWidget(
          wrapScreen(
            AddCatScreen(
              onBack: () {},
              imagePicker: picker,
              documentsDirProvider: () async => docsDir,
            ),
          ),
        );

        await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
        await drainRealIo(tester);
        expect(listManagedPhotos().length, 1);
        final firstCopy = listManagedPhotos().single.path;

        await tester.tap(find.text('Change'));
        await drainRealIo(tester);
        expect(listManagedPhotos().length, 2);
        final secondCopy = listManagedPhotos()
            .map((f) => f.path)
            .firstWhere((path) => path != firstCopy);

        await tester.enterText(find.byType(TextField).first, 'Badem');
        await tester.pump();
        final saveBtn = find.byType(MeowoirsPrimaryButton);
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await drainRealIo(tester);

        expect(File(firstCopy).existsSync(), isFalse);
        expect(File(secondCopy).existsSync(), isTrue);
      },
    );

    testWidgets(
      '5. Edit cat + cancel after picking replacement deletes only replacement and preserves original photo',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final originalPhoto = createManagedImage('cat_existing.png');
        await repo.addCat(
          Cat(
            id: 'cat-edit-1',
            name: 'Pamuk',
            type: CatType.home,
            photoUri: originalPhoto.path,
            createdAt: 1000,
          ),
        );

        final replacementPick = createCacheImage('cat_new_pick.png');
        final picker = _QueueImagePicker([XFile(replacementPick.path)]);
        var backCalled = false;

        await tester.pumpWidget(
          wrapScreen(
            AddCatScreen(
              catId: 'cat-edit-1',
              onBack: () => backCalled = true,
              imagePicker: picker,
              documentsDirProvider: () async => docsDir,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        await tester.tap(find.text('Change'));
        await drainRealIo(tester);
        expect(listManagedPhotos().length, 2);

        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpWidget(const SizedBox.shrink());
        await drainRealIo(tester);

        expect(backCalled, isTrue);
        expect(originalPhoto.existsSync(), isTrue);
        expect(
          listManagedPhotos().map((f) => f.path),
          equals([originalPhoto.path]),
        );
      },
    );

    testWidgets(
      '6. Edit cat + replace and save keeps final photo and deletes original and abandoned picks',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final originalPhoto = createManagedImage('cat_old.png');
        await repo.addCat(
          Cat(
            id: 'cat-edit-2',
            name: 'Pamuk',
            type: CatType.home,
            photoUri: originalPhoto.path,
            createdAt: 1000,
          ),
        );

        final pick1 = createCacheImage('cat_mid.png');
        final pick2 = createCacheImage('cat_final.png');
        final picker = _QueueImagePicker([
          XFile(pick1.path),
          XFile(pick2.path),
        ]);

        await tester.pumpWidget(
          wrapScreen(
            AddCatScreen(
              catId: 'cat-edit-2',
              onBack: () {},
              imagePicker: picker,
              documentsDirProvider: () async => docsDir,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        await tester.tap(find.text('Change'));
        await drainRealIo(tester);
        await tester.tap(find.text('Change'));
        await drainRealIo(tester);
        expect(listManagedPhotos().length, 3);

        final saveBtn = find.byType(MeowoirsPrimaryButton);
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await drainRealIo(tester);

        final savedCat = await tester.runAsync(
          () => db.catDao.getCatById('cat-edit-2'),
        );
        expect(savedCat, isNotNull);
        expect(savedCat!.photoUri, isNotNull);
        expect(savedCat.photoUri, isNot(originalPhoto.path));
        expect(originalPhoto.existsSync(), isFalse);
        expect(File(savedCat.photoUri!).existsSync(), isTrue);
        expect(listManagedPhotos().length, 1);
      },
    );
  });

  group('AddMemoryScreen cancelled form photo cleanup', () {
    testWidgets(
      '7. Save flow preserves copied photo and leaves cache original untouched',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await repo.addCat(
          const Cat(
            id: 'c1',
            name: 'Mochi',
            type: CatType.home,
            createdAt: 1000,
          ),
        );
        final picked = createCacheImage('mem_pick.png');
        final picker = _QueueImagePicker([XFile(picked.path)]);
        var backCalled = false;

        await tester.pumpWidget(
          wrapScreen(
            AddMemoryScreen(
              initialCatId: 'c1',
              onBack: () => backCalled = true,
              onNavigateToAddCat: () {},
              imagePicker: picker,
              documentsDirProvider: () async => docsDir,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
        await drainRealIo(tester);
        expect(listManagedPhotos().length, 1);
        final copiedPath = listManagedPhotos().single.path;

        final saveBtn = find.byType(MeowoirsPrimaryButton);
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await drainRealIo(tester);
        await tester.pump(const Duration(milliseconds: 450));

        expect(backCalled, isTrue);
        expect(File(copiedPath).existsSync(), isTrue);
        expect(picked.existsSync(), isTrue);

        await tester.pumpWidget(const SizedBox.shrink());
        await drainRealIo(tester);
        expect(File(copiedPath).existsSync(), isTrue);
      },
    );

    testWidgets('8. Cancel via Back button deletes unsaved copied photo', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await repo.addCat(
        const Cat(id: 'c1', name: 'Mochi', type: CatType.home, createdAt: 1000),
      );
      final picked = createCacheImage('mem_cancel.png');
      final picker = _QueueImagePicker([XFile(picked.path)]);
      var backCalled = false;

      await tester.pumpWidget(
        wrapScreen(
          AddMemoryScreen(
            initialCatId: 'c1',
            onBack: () => backCalled = true,
            onNavigateToAddCat: () {},
            imagePicker: picker,
            documentsDirProvider: () async => docsDir,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
      await drainRealIo(tester);
      expect(listManagedPhotos().length, 1);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpWidget(const SizedBox.shrink());
      await drainRealIo(tester);

      expect(backCalled, isTrue);
      expect(listManagedPhotos(), isEmpty);
      expect(picked.existsSync(), isTrue);
    });

    testWidgets(
      '9. Route pop / disposal without saving deletes unsaved copied photo',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await repo.addCat(
          const Cat(
            id: 'c1',
            name: 'Mochi',
            type: CatType.home,
            createdAt: 1000,
          ),
        );
        final picked = createCacheImage('mem_dispose.png');
        final picker = _QueueImagePicker([XFile(picked.path)]);

        await tester.pumpWidget(
          wrapScreen(
            AddMemoryScreen(
              initialCatId: 'c1',
              onBack: () {},
              onNavigateToAddCat: () {},
              imagePicker: picker,
              documentsDirProvider: () async => docsDir,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
        await drainRealIo(tester);
        expect(listManagedPhotos().length, 1);

        await tester.pumpWidget(const SizedBox.shrink());
        await drainRealIo(tester);

        expect(listManagedPhotos(), isEmpty);
      },
    );

    testWidgets(
      '10. Photo replacement before save deletes abandoned pick and preserves final photo',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await repo.addCat(
          const Cat(
            id: 'c1',
            name: 'Mochi',
            type: CatType.home,
            createdAt: 1000,
          ),
        );
        final pick1 = createCacheImage('mem_p1.png');
        final pick2 = createCacheImage('mem_p2.png');
        final picker = _QueueImagePicker([
          XFile(pick1.path),
          XFile(pick2.path),
        ]);

        await tester.pumpWidget(
          wrapScreen(
            AddMemoryScreen(
              initialCatId: 'c1',
              onBack: () {},
              onNavigateToAddCat: () {},
              imagePicker: picker,
              documentsDirProvider: () async => docsDir,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
        await drainRealIo(tester);
        final firstCopy = listManagedPhotos().single.path;

        await tester.tap(find.text('Change'));
        await drainRealIo(tester);
        expect(listManagedPhotos().length, 2);
        final secondCopy = listManagedPhotos()
            .map((f) => f.path)
            .firstWhere((path) => path != firstCopy);

        final saveBtn = find.byType(MeowoirsPrimaryButton);
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await drainRealIo(tester);
        await tester.pump(const Duration(milliseconds: 450));

        expect(File(firstCopy).existsSync(), isFalse);
        expect(File(secondCopy).existsSync(), isTrue);
      },
    );

    testWidgets(
      '11. Edit memory + cancel after picking replacement deletes only replacement and preserves original photo',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await repo.addCat(
          const Cat(
            id: 'c1',
            name: 'Mochi',
            type: CatType.home,
            createdAt: 1000,
          ),
        );
        final originalPhoto = createManagedImage('mem_existing.png');
        await repo.addMemory(
          Memory(
            id: 'mem-edit-1',
            catId: 'c1',
            catName: 'Mochi',
            note: 'Sunbeam nap',
            photoUri: originalPhoto.path,
            createdAt: 2000,
          ),
        );

        final replacementPick = createCacheImage('mem_new_pick.png');
        final picker = _QueueImagePicker([XFile(replacementPick.path)]);
        var backCalled = false;

        await tester.pumpWidget(
          wrapScreen(
            AddMemoryScreen(
              memoryId: 'mem-edit-1',
              onBack: () => backCalled = true,
              onNavigateToAddCat: () {},
              imagePicker: picker,
              documentsDirProvider: () async => docsDir,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        await tester.tap(find.text('Change'));
        await drainRealIo(tester);
        expect(listManagedPhotos().length, 2);

        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpWidget(const SizedBox.shrink());
        await drainRealIo(tester);

        expect(backCalled, isTrue);
        expect(originalPhoto.existsSync(), isTrue);
        expect(
          listManagedPhotos().map((f) => f.path),
          equals([originalPhoto.path]),
        );
      },
    );

    testWidgets(
      '12. Edit memory + replace and save keeps final photo and deletes original and abandoned picks',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await repo.addCat(
          const Cat(
            id: 'c1',
            name: 'Mochi',
            type: CatType.home,
            createdAt: 1000,
          ),
        );
        final originalPhoto = createManagedImage('mem_old.png');
        await repo.addMemory(
          Memory(
            id: 'mem-edit-2',
            catId: 'c1',
            catName: 'Mochi',
            note: 'Garden walk',
            photoUri: originalPhoto.path,
            createdAt: 2000,
          ),
        );

        final pick1 = createCacheImage('mem_mid.png');
        final pick2 = createCacheImage('mem_final.png');
        final picker = _QueueImagePicker([
          XFile(pick1.path),
          XFile(pick2.path),
        ]);

        await tester.pumpWidget(
          wrapScreen(
            AddMemoryScreen(
              memoryId: 'mem-edit-2',
              onBack: () {},
              onNavigateToAddCat: () {},
              imagePicker: picker,
              documentsDirProvider: () async => docsDir,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        await tester.tap(find.text('Change'));
        await drainRealIo(tester);
        await tester.tap(find.text('Change'));
        await drainRealIo(tester);
        expect(listManagedPhotos().length, 3);

        final saveBtn = find.byType(MeowoirsPrimaryButton);
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await drainRealIo(tester);
        await tester.pump(const Duration(milliseconds: 450));

        final savedMem = await tester.runAsync(
          () => db.memoryDao.getMemoryById('mem-edit-2'),
        );
        expect(savedMem, isNotNull);
        expect(savedMem!.photoUri, isNotNull);
        expect(savedMem.photoUri, isNot(originalPhoto.path));
        expect(originalPhoto.existsSync(), isFalse);
        expect(File(savedMem.photoUri!).existsSync(), isTrue);
        expect(listManagedPhotos().length, 1);
      },
    );
  });

  group('FormPhotoSessionTracker unit tests', () {
    test(
      'cleanupOrphanedCopy deletes late async copy if unreferenced, but preserves referenced or external files',
      () async {
        final cacheSrc = createCacheImage('late_src.png');
        final lateManagedCopy = createManagedImage('late_copy.png');
        final tracker = FormPhotoSessionTracker(
          documentsDirProvider: () async => docsDir,
        );

        // Unreferenced managed copy created after dispose is deleted
        await tracker.cleanupOrphanedCopy(
          sourcePath: cacheSrc.path,
          persistedPath: lateManagedCopy.path,
          isReferencedElsewhere: (_) async => false,
        );
        expect(lateManagedCopy.existsSync(), isFalse);
        expect(cacheSrc.existsSync(), isTrue);

        // Referenced managed copy is never deleted
        final referencedCopy = createManagedImage('referenced_copy.png');
        await tracker.cleanupOrphanedCopy(
          sourcePath: cacheSrc.path,
          persistedPath: referencedCopy.path,
          isReferencedElsewhere: (_) async => true,
        );
        expect(referencedCopy.existsSync(), isTrue);

        // When persistedPath equals sourcePath (e.g. external mock or untouched), never deletes
        await tracker.cleanupOrphanedCopy(
          sourcePath: cacheSrc.path,
          persistedPath: cacheSrc.path,
          isReferencedElsewhere: (_) async => false,
        );
        expect(cacheSrc.existsSync(), isTrue);
      },
    );
  });
}
