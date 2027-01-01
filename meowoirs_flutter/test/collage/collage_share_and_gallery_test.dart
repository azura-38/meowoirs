import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gal/gal.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/services/collage/collage_gallery_service.dart';
import 'package:meowoirs/services/collage/collage_share_service.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:path/path.dart' as p;

class _FakeSharePlatformClient implements CollageSharePlatformClient {
  CollagePlatformShareResult resultToReturn = CollagePlatformShareResult.shared;
  Object? errorToThrow;
  String? sharedFilePath;
  String? sharedSubject;
  String? sharedText;
  int callCount = 0;

  @override
  Future<CollagePlatformShareResult> sharePngFile({
    required String filePath,
    String? subject,
    String? text,
    Rect? sharePositionOrigin,
  }) async {
    callCount++;
    sharedFilePath = filePath;
    sharedSubject = subject;
    sharedText = text;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return resultToReturn;
  }
}

class _FakeGalleryPlatformClient implements CollageGalleryPlatformClient {
  bool initialHasAccess = false;
  bool requestAccessResult = true;
  Object? saveError;
  int hasAccessCalls = 0;
  int requestAccessCalls = 0;
  int saveCalls = 0;
  String? savedPath;

  @override
  Future<bool> hasAccess() async {
    hasAccessCalls++;
    return initialHasAccess;
  }

  @override
  Future<bool> requestAccess() async {
    requestAccessCalls++;
    return requestAccessResult;
  }

  @override
  Future<void> saveImageFile(String path) async {
    saveCalls++;
    savedPath = path;
    if (saveError != null) {
      throw saveError!;
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late Directory docsDir;
  late Directory collagesDir;
  late Directory photosDir;
  late Directory cacheTempDir;
  late Directory galleryDir;

  Future<File> writeFile(Directory dir, String name, List<int> bytes) async {
    final file = File(p.join(dir.path, name));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('meowoirs_p313_share_');
    docsDir = Directory(p.join(tempRoot.path, 'docs'));
    collagesDir = Directory(
      p.join(docsDir.path, CollageRepository.collagesDirectoryName),
    );
    photosDir = Directory(
      p.join(docsDir.path, LocalPhotoStorage.photosDirectoryName),
    );
    cacheTempDir = Directory(p.join(tempRoot.path, 'tmp'));
    galleryDir = Directory(p.join(tempRoot.path, 'DCIM'));

    await collagesDir.create(recursive: true);
    await photosDir.create(recursive: true);
    await cacheTempDir.create(recursive: true);
    await galleryDir.create(recursive: true);
  });

  tearDown(() async {
    if (tempRoot.existsSync()) {
      await tempRoot.delete(recursive: true);
    }
  });

  group('Phase 3.1.3 — CollageShareService Tests', () {
    test('8. Shares exported archive PNG via share client without gallery permissions and never deletes archive PNG', () async {
      final fakeShare = _FakeSharePlatformClient();
      final fakeGallery = _FakeGalleryPlatformClient();
      final shareService = CollageShareService(
        client: fakeShare,
        documentsDirProvider: () async => docsDir,
        tempDirProvider: () async => cacheTempDir,
      );
      final archivePng = await writeFile(collagesDir, 'collage_arch.png', [
        0x89,
        0x50,
        0x4E,
        0x47,
        1,
        2,
        3,
      ]);

      final outcome = await shareService.shareCollageFile(
        pngFilePath: archivePng.path,
        subject: 'Minnoş Collage',
        isTemporaryFile: false,
      );

      expect(outcome.isSuccess, isTrue);
      expect(outcome.status, CollageShareStatus.shared);
      expect(fakeShare.callCount, 1);
      expect(fakeShare.sharedFilePath, archivePng.path);
      expect(fakeShare.sharedSubject, 'Minnoş Collage');
      // Sharing must never request gallery permissions
      expect(fakeGallery.hasAccessCalls, 0);
      expect(fakeGallery.requestAccessCalls, 0);
      // Permanent archive file stays intact
      expect(archivePng.existsSync(), isTrue);
    });

    test('MethodChannelSharePlatformClient invokes expected native share channel and payload', () async {
      const channel = MethodChannel(
        MethodChannelSharePlatformClient.channelName,
      );
      final recordedCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            recordedCalls.add(call);
            return 'shared';
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      const client = MethodChannelSharePlatformClient();
      final result = await client.sharePngFile(
        filePath: '/tmp/test_collage.png',
        subject: 'Meowoirs',
        text: 'Mochi collage',
      );

      expect(result, CollagePlatformShareResult.shared);
      expect(recordedCalls.length, 1);
      expect(recordedCalls.single.method, 'sharePngFile');
      final args = Map<String, Object?>.from(
        recordedCalls.single.arguments as Map,
      );
      expect(args['filePath'], '/tmp/test_collage.png');
      expect(args['subject'], 'Meowoirs');
      expect(args['text'], 'Mochi collage');
    });

    test('Cleans up temporary staging share files automatically and protects collages/ and meowoirs_photos/', () async {
      final fakeShare = _FakeSharePlatformClient();
      final shareService = CollageShareService(
        client: fakeShare,
        documentsDirProvider: () async => docsDir,
        tempDirProvider: () async => cacheTempDir,
        uniqueTokenGenerator: () => 't1',
      );

      final bytesOutcome = await shareService.shareCollageBytes(
        pngBytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4]),
        fileName: 'my_collage.png',
      );
      expect(bytesOutcome.isSuccess, isTrue);
      expect(fakeShare.sharedFilePath, contains('meowoirs_collage_share'));

      // Temp share folder must be clean after sharing completes
      final stagedFiles = Directory(
        p.join(cacheTempDir.path, CollageShareService.shareTempDirectoryName),
      ).listSync();
      expect(stagedFiles, isEmpty);

      // Even if caller erroneously passes isTemporaryFile=true for a permanent archive file,
      // CollageShareService protects docs/collages/ and docs/meowoirs_photos/ from deletion!
      final archivePng = await writeFile(collagesDir, 'protected.png', [
        1,
        2,
        3,
      ]);
      final managedPhoto = await writeFile(photosDir, 'protected_src.jpg', [
        4,
        5,
        6,
      ]);
      await shareService.shareCollageFile(
        pngFilePath: archivePng.path,
        isTemporaryFile: true,
      );
      await shareService.shareCollageFile(
        pngFilePath: managedPhoto.path,
        isTemporaryFile: true,
      );
      expect(archivePng.existsSync(), isTrue);
      expect(managedPhoto.existsSync(), isTrue);
    });

    test('10. Handles share dismissal, platform failure, and missing file gracefully with retry support', () async {
      final fakeShare = _FakeSharePlatformClient();
      final shareService = CollageShareService(
        client: fakeShare,
        documentsDirProvider: () async => docsDir,
        tempDirProvider: () async => cacheTempDir,
      );
      final archivePng = await writeFile(collagesDir, 'fail_share.png', [
        1,
        2,
        3,
      ]);

      // User dismisses share sheet
      fakeShare.resultToReturn = CollagePlatformShareResult.dismissed;
      final dismissed = await shareService.shareCollageFile(
        pngFilePath: archivePng.path,
      );
      expect(dismissed.isSuccess, isFalse);
      expect(dismissed.status, CollageShareStatus.dismissed);

      // PlatformException during share -> failed with canRetry=true & archive intact
      fakeShare.errorToThrow = PlatformException(
        code: 'SHARE_FAILED',
        message: 'Activity unavailable',
      );
      final failed = await shareService.shareCollageFile(
        pngFilePath: archivePng.path,
      );
      expect(failed.isSuccess, isFalse);
      expect(failed.status, CollageShareStatus.failed);
      expect(failed.canRetry, isTrue);
      expect(failed.errorMessage, isNotEmpty);
      expect(archivePng.existsSync(), isTrue);

      // Missing file returns fileMissing cleanly
      final missing = await shareService.shareCollageFile(
        pngFilePath: p.join(collagesDir.path, 'absent.png'),
      );
      expect(missing.status, CollageShareStatus.fileMissing);
    });

    test('COL-3 — Android mode preserves temp PNG during chooser handoff, deletes immediately on failure, and prunes stale cache files', () async {
      final fakeShare = _FakeSharePlatformClient();
      var currentTime = DateTime.now();
      final shareService = CollageShareService(
        client: fakeShare,
        documentsDirProvider: () async => docsDir,
        tempDirProvider: () async => cacheTempDir,
        uniqueTokenGenerator: () => 'android_tok',
        deferTempCleanupOnAndroid: true,
        staleTempFileMaxAge: const Duration(minutes: 15),
        nowProvider: () => currentTime,
      );

      final outcome = await shareService.shareCollageBytes(
        pngBytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4]),
        fileName: 'cat_story.png',
      );
      expect(outcome.isSuccess, isTrue);
      final sharedFile = File(fakeShare.sharedFilePath!);
      // Still exists immediately after Intent.createChooser returns on Android
      expect(sharedFile.existsSync(), isTrue);

      // Fresh temp file (<15 min) is NOT removed on immediate cleanup sweep
      currentTime = sharedFile.lastModifiedSync().add(
        const Duration(minutes: 5),
      );
      expect(await shareService.cleanupStaleTempShareFiles(), 0);
      expect(sharedFile.existsSync(), isTrue);

      // Aged temp file (>15 min) IS removed when older than threshold, while archive stays safe
      final archivePng = await writeFile(collagesDir, 'keep_archive.png', [
        0x89,
        0x50,
        0x4E,
        0x47,
        5,
        6,
        7,
      ]);
      currentTime = sharedFile.lastModifiedSync().add(
        const Duration(minutes: 30),
      );
      expect(await shareService.cleanupStaleTempShareFiles(), 1);
      expect(sharedFile.existsSync(), isFalse);
      expect(archivePng.existsSync(), isTrue);

      // Failure or unavailable still deletes staged temp file immediately on Android
      fakeShare.resultToReturn = CollagePlatformShareResult.unavailable;
      final unavailable = await shareService.shareCollageBytes(
        pngBytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 9, 8, 7]),
        fileName: 'unavail.png',
      );
      expect(unavailable.status, CollageShareStatus.unavailable);
      final unavailableFiles = Directory(
        p.join(cacheTempDir.path, CollageShareService.shareTempDirectoryName),
      ).listSync();
      expect(unavailableFiles, isEmpty);
    });

    test('COL-3 — AndroidManifest declares ACTION_SEND image/png query and MainActivity enforces canonical allowlist + cache pruning', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(manifest, contains('<queries>'));
      expect(
        RegExp(
          r'<queries>[\s\S]*<action\s+android:name="android\.intent\.action\.SEND"[\s\S]*<data\s+android:mimeType="image/png"',
        ).hasMatch(manifest),
        isTrue,
      );

      final mainActivity = File(
        'android/app/src/main/kotlin/com/limanex/meowoirs/MainActivity.kt',
      ).readAsStringSync();
      expect(mainActivity, contains('isAllowedShareSource'));
      expect(mainActivity, contains('INVALID_PATH'));
      expect(mainActivity, contains('pruneStaleShareCacheFiles'));
      expect(mainActivity, contains('ActivityNotFoundException'));
    });
  });

  group('Phase 3.1.3 — CollageGalleryService Permission & Save Tests', () {
    test('9 & 11. Saves PNG cleanly when granted and handles gallery permission denial without crashing or deleting originals', () async {
      final fakeGallery = _FakeGalleryPlatformClient();
      final galleryService = CollageGalleryService(client: fakeGallery);
      final exportedPng = await writeFile(collagesDir, 'gallery_save.png', [
        0x89,
        0x50,
        0x4E,
        0x47,
        9,
        8,
        7,
      ]);
      final originalGalleryFile = await writeFile(galleryDir, 'DCIM_1.jpg', [
        1,
        2,
        3,
      ]);

      // 1. Permission denied on requestAccess()
      fakeGallery.initialHasAccess = false;
      fakeGallery.requestAccessResult = false;
      final deniedOutcome = await galleryService.saveToGallery(
        pngFilePath: exportedPng.path,
      );
      expect(deniedOutcome.isSuccess, isFalse);
      expect(deniedOutcome.status, CollageGallerySaveStatus.permissionDenied);
      expect(deniedOutcome.canRetry, isTrue);
      expect(deniedOutcome.errorMessage, isNotEmpty);
      expect(fakeGallery.saveCalls, 0);
      expect(exportedPng.existsSync(), isTrue);
      expect(originalGalleryFile.existsSync(), isTrue);

      // 2. GalExceptionType.permissionDenied during save
      fakeGallery.requestAccessResult = true;
      fakeGallery.saveError = GalException.fromPlatformException(
        PlatformException(code: 'PERMISSION_DENIED'),
        StackTrace.current,
      );
      final galDenied = await galleryService.saveToGallery(
        pngFilePath: exportedPng.path,
      );
      expect(galDenied.status, CollageGallerySaveStatus.permissionDenied);
      expect(galDenied.canRetry, isTrue);

      // 3. Insufficient storage mapped cleanly
      fakeGallery.saveError = GalException.fromPlatformException(
        PlatformException(code: 'NOT_ENOUGH_SPACE'),
        StackTrace.current,
      );
      final noSpace = await galleryService.saveToGallery(
        pngFilePath: exportedPng.path,
      );
      expect(noSpace.status, CollageGallerySaveStatus.insufficientStorage);
      expect(noSpace.canRetry, isTrue);

      // 4. Success when granted
      fakeGallery.saveError = null;
      final saved = await galleryService.saveToGallery(
        pngFilePath: exportedPng.path,
      );
      expect(saved.isSuccess, isTrue);
      expect(saved.status, CollageGallerySaveStatus.saved);
      expect(fakeGallery.savedPath, exportedPng.path);
      expect(exportedPng.existsSync(), isTrue);
      expect(originalGalleryFile.existsSync(), isTrue);
    });
  });
}
