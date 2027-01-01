import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/features/memories/widgets/memory_thumbnail.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:meowoirs/widgets/cat_card.dart';
import 'package:path/path.dart' as p;

void main() {
  group('LocalPhotoStorage', () {
    late Directory tempRoot;
    late Directory simulatedCacheDir;
    late Directory simulatedDocsDir;

    setUp(() async {
      tempRoot = await Directory.systemTemp.createTemp('meowoirs_photo_test_');
      simulatedCacheDir = Directory(p.join(tempRoot.path, 'cache'));
      simulatedDocsDir = Directory(p.join(tempRoot.path, 'documents'));
      await simulatedCacheDir.create(recursive: true);
      await simulatedDocsDir.create(recursive: true);
    });

    tearDown(() async {
      LocalPhotoStorage.setCachedDocumentsDirForTesting(null);
      if (tempRoot.existsSync()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test(
      'Copies picked photo into app documents/meowoirs_photos and survives picker cache cleanup',
      () async {
        final cachedFile = File(
          p.join(simulatedCacheDir.path, 'image_picker_123.jpg'),
        );
        await cachedFile.writeAsBytes([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]);

        final persistedPath = await LocalPhotoStorage.persistPickedPhoto(
          XFile(cachedFile.path),
          documentsDirProvider: () async => simulatedDocsDir,
          idGenerator: () => 'cat-photo-001',
        );

        expect(
          persistedPath,
          p.join(
            simulatedDocsDir.path,
            LocalPhotoStorage.photosDirectoryName,
            'cat-photo-001.jpg',
          ),
        );
        expect(File(persistedPath).existsSync(), isTrue);
        // Original file must never be deleted (non-destructive).
        expect(cachedFile.existsSync(), isTrue);

        // Even if the OS evicts the picker cache file later, Meowoirs' copy persists.
        await cachedFile.delete();
        expect(cachedFile.existsSync(), isFalse);
        expect(File(persistedPath).existsSync(), isTrue);
        expect(
          File(persistedPath).readAsBytesSync(),
          equals([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]),
        );
      },
    );

    test(
      'Returns mock or nonexistent paths unchanged without throwing',
      () async {
        const mockPath = '/non/existent/mock/photo.png';
        final result = await LocalPhotoStorage.persistPickedPhoto(
          XFile(mockPath),
          documentsDirProvider: () async => simulatedDocsDir,
        );
        expect(result, mockPath);
      },
    );

    test(
      'resolveExistingFileSync recovers moved iOS container paths inside meowoirs_photos',
      () async {
        final targetDir = Directory(
          p.join(simulatedDocsDir.path, LocalPhotoStorage.photosDirectoryName),
        );
        await targetDir.create(recursive: true);
        final actualFile = File(p.join(targetDir.path, 'mem-42.png'));
        await actualFile.writeAsBytes([10, 20, 30]);

        final staleContainerPath =
            '/var/mobile/Containers/Data/Application/OLD-UUID/Documents/meowoirs_photos/mem-42.png';
        final resolved = LocalPhotoStorage.resolveExistingFileSync(
          staleContainerPath,
          documentsDir: simulatedDocsDir,
        );

        expect(resolved, isNotNull);
        expect(resolved!.path, actualFile.path);
        expect(resolved.existsSync(), isTrue);
      },
    );

    test(
      'isManagedPhotoPath rejects external paths and .. traversal attempts',
      () async {
        final managedDir = Directory(
          p.join(simulatedDocsDir.path, LocalPhotoStorage.photosDirectoryName),
        );
        await managedDir.create(recursive: true);

        final validManaged = p.join(managedDir.path, 'cat-1.jpg');
        final traversalAttempt = p.join(
          managedDir.path,
          '..',
          'cache',
          'secret.jpg',
        );
        final externalGallery = p.join(
          simulatedCacheDir.path,
          'DCIM',
          'Camera',
          'IMG_1.jpg',
        );

        expect(
          LocalPhotoStorage.isManagedPhotoPath(
            validManaged,
            documentsDir: simulatedDocsDir,
          ),
          isTrue,
        );
        expect(
          LocalPhotoStorage.isManagedPhotoPath(
            traversalAttempt,
            documentsDir: simulatedDocsDir,
          ),
          isFalse,
        );
        expect(
          LocalPhotoStorage.isManagedPhotoPath(
            externalGallery,
            documentsDir: simulatedDocsDir,
          ),
          isFalse,
        );
        expect(
          LocalPhotoStorage.isManagedPhotoPath(
            '   ',
            documentsDir: simulatedDocsDir,
          ),
          isFalse,
        );
      },
    );

    test(
      'deleteManagedPhotoIfUnused deletes only unreferenced files inside meowoirs_photos',
      () async {
        final managedDir = Directory(
          p.join(simulatedDocsDir.path, LocalPhotoStorage.photosDirectoryName),
        );
        await managedDir.create(recursive: true);

        final managedFile = File(p.join(managedDir.path, 'owned.jpg'))
          ..writeAsBytesSync([1, 2, 3]);
        final galleryOriginal = File(
          p.join(simulatedCacheDir.path, 'IMG_ORIG.jpg'),
        )..writeAsBytesSync([4, 5, 6]);

        // Referenced elsewhere -> kept
        final keptReferenced =
            await LocalPhotoStorage.deleteManagedPhotoIfUnused(
              managedFile.path,
              documentsDirProvider: () async => simulatedDocsDir,
              isReferencedElsewhere: (_) async => true,
            );
        expect(keptReferenced, isFalse);
        expect(managedFile.existsSync(), isTrue);

        // External gallery file -> NEVER deleted even if unreferenced
        final deletedExternal =
            await LocalPhotoStorage.deleteManagedPhotoIfUnused(
              galleryOriginal.path,
              documentsDirProvider: () async => simulatedDocsDir,
              isReferencedElsewhere: (_) async => false,
            );
        expect(deletedExternal, isFalse);
        expect(galleryOriginal.existsSync(), isTrue);

        // Missing path -> safe false without throwing
        final deletedMissing =
            await LocalPhotoStorage.deleteManagedPhotoIfUnused(
              p.join(managedDir.path, 'missing.jpg'),
              documentsDirProvider: () async => simulatedDocsDir,
              isReferencedElsewhere: (_) async => false,
            );
        expect(deletedMissing, isFalse);

        // Unreferenced managed file -> deleted
        final deletedManaged =
            await LocalPhotoStorage.deleteManagedPhotoIfUnused(
              managedFile.path,
              documentsDirProvider: () async => simulatedDocsDir,
              isReferencedElsewhere: (_) async => false,
            );
        expect(deletedManaged, isTrue);
        expect(managedFile.existsSync(), isFalse);
      },
    );

    test(
      'resolveExistingFileSync handles existing, missing, recovered container, invalid, and null/empty paths',
      () async {
        final targetDir = Directory(
          p.join(simulatedDocsDir.path, LocalPhotoStorage.photosDirectoryName),
        );
        await targetDir.create(recursive: true);
        final actualFile = File(p.join(targetDir.path, 'existing-01.png'));
        await actualFile.writeAsBytes([10, 20, 30]);

        // 1. Existing direct file resolves without documentsDir
        final direct = LocalPhotoStorage.resolveExistingFileSync(
          actualFile.path,
        );
        expect(direct, isNotNull);
        expect(direct!.path, actualFile.path);

        // 2. Missing file returns null
        final missing = LocalPhotoStorage.resolveExistingFileSync(
          p.join(targetDir.path, 'does-not-exist.png'),
          documentsDir: simulatedDocsDir,
        );
        expect(missing, isNull);

        // 3. Recovered iOS container path resolves using cachedDocumentsDir
        await LocalPhotoStorage.warmUpDocumentsDirectory(
          documentsDirProvider: () async => simulatedDocsDir,
        );
        final staleContainerPath =
            '/var/mobile/Containers/Data/Application/OLD-UUID/Documents/meowoirs_photos/existing-01.png';
        final recoveredFromCache = LocalPhotoStorage.resolveExistingFileSync(
          staleContainerPath,
        );
        expect(recoveredFromCache, isNotNull);
        expect(recoveredFromCache!.path, actualFile.path);

        // 4. Invalid paths (NUL bytes, traversal, trailing separator) return null safely
        expect(
          LocalPhotoStorage.resolveExistingFileSync(
            'invalid\u0000path.jpg',
            documentsDir: simulatedDocsDir,
          ),
          isNull,
        );
        expect(
          LocalPhotoStorage.resolveExistingFileSync(
            '/var/mobile/Documents/meowoirs_photos/../existing-01.png',
            documentsDir: simulatedDocsDir,
          ),
          isNull,
        );
        expect(
          LocalPhotoStorage.resolveExistingFileSync(
            '/var/mobile/Documents/meowoirs_photos/',
            documentsDir: simulatedDocsDir,
          ),
          isNull,
        );

        // 5. Null or empty/whitespace paths return null
        expect(LocalPhotoStorage.resolveExistingFileSync(null), isNull);
        expect(LocalPhotoStorage.resolveExistingFileSync(''), isNull);
        expect(LocalPhotoStorage.resolveExistingFileSync('   '), isNull);
      },
    );

    testWidgets(
      'Display widgets recover stale container paths via cached documents directory and fall back cleanly when missing',
      (tester) async {
        final targetDir = Directory(
          p.join(simulatedDocsDir.path, LocalPhotoStorage.photosDirectoryName),
        );
        targetDir.createSync(recursive: true);
        final recoveredFile = File(p.join(targetDir.path, 'widget-photo.png'));
        // Minimal valid 1x1 PNG bytes
        recoveredFile.writeAsBytesSync([
          0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
          0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
          0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
          0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
          0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
          0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
          0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
          0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
          0x42, 0x60, 0x82,
        ]);

        LocalPhotoStorage.setCachedDocumentsDirForTesting(simulatedDocsDir);
        const stalePath =
            '/var/mobile/Containers/Data/Application/OLD-UUID/Documents/meowoirs_photos/widget-photo.png';

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: MeowoirsTheme.lightTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(
                      width: 80,
                      height: 80,
                      child: MemoryThumbnail(photoUri: stalePath),
                    ),
                    SizedBox(
                      width: 220,
                      child: CatCard(
                        cat: const Cat(
                          id: 'c1',
                          name: 'Mochi',
                          type: CatType.home,
                          photoUri: stalePath,
                          createdAt: 1000,
                        ),
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final imageWidgets = tester.widgetList<Image>(find.byType(Image)).toList();
        expect(imageWidgets.length, 2);
        for (final img in imageWidgets) {
          final provider = img.image;
          final fileProvider = provider is ResizeImage
              ? provider.imageProvider as FileImage
              : provider as FileImage;
          expect(fileProvider.file.path, recoveredFile.path);
        }

        // Missing file renders graceful fallback placeholder without crashing
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: MeowoirsTheme.lightTheme,
            home: const Scaffold(
              body: MemoryThumbnail(
                photoUri: '/non/existent/meowoirs_photos/missing.png',
              ),
            ),
          ),
        );
        expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
      },
    );

    test(
      'Every Image.file usage in lib/ specifies cacheWidth for decode memory safety',
      () {
        final libFiles = Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'));

        var checkedCount = 0;

        for (final file in libFiles) {
          final src = file.readAsStringSync();
          var searchStart = 0;
          while (true) {
            final idx = src.indexOf('Image.file(', searchStart);
            if (idx == -1) break;
            var depth = 0;
            var endIdx = -1;
            for (var i = idx + 'Image.file'.length; i < src.length; i++) {
              final ch = src[i];
              if (ch == '(') {
                depth++;
              } else if (ch == ')') {
                depth--;
                if (depth == 0) {
                  endIdx = i;
                  break;
                }
              }
            }
            expect(
              endIdx,
              greaterThan(idx),
              reason: '${file.path} has unclosed Image.file(',
            );
            final callSlice = src.substring(idx, endIdx + 1);
            checkedCount++;
            expect(
              callSlice,
              contains('cacheWidth:'),
              reason: '${file.path} has Image.file(...) without cacheWidth',
            );
            searchStart = endIdx + 1;
          }
        }

        expect(checkedCount, greaterThanOrEqualTo(9));
      },
    );
  });
}
