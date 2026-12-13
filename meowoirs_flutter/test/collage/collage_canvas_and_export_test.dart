import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/daos/collage_dao.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/collage_project.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/features/collage/widgets/collage_canvas_preview.dart';
import 'package:meowoirs/services/ads/ad_entitlement_state.dart';
import 'package:meowoirs/services/collage/collage_export_service.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:path/path.dart' as p;

class _FailingUpdateCollageDao extends CollageDao {
  _FailingUpdateCollageDao(super.db);

  @override
  Future<bool> updateCollage(CollageProject project) {
    throw StateError('Simulated SQLite update failure during export');
  }
}

Future<Uint8List> _createValidTestPngBytes({
  int width = 80,
  int height = 60,
  Color color = const Color(0xFFE97A42),
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = color,
  );
  canvas.drawCircle(
    Offset(width / 2, height / 2),
    width * 0.25,
    Paint()..color = const Color(0xFF6B8E6E),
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
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late Directory docsDir;
  late Directory photosDir;
  late Directory collagesDir;
  late Directory galleryDir;
  late MeowoirsDatabase db;
  late DriftMeowoirsRepository mainRepo;
  late CollageRepository collageRepo;
  late CollageExportService exportService;
  late int tokenCounter;

  Future<String> writeManagedTestPhoto(String name, {Color? color}) async {
    final bytes = await _createValidTestPngBytes(
      color: color ?? const Color(0xFFE97A42),
    );
    final file = File(p.join(photosDir.path, name));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<String> writeGalleryTestPhoto(String name) async {
    final bytes = await _createValidTestPngBytes(
      color: const Color(0xFF8C7BB8),
    );
    final file = File(p.join(galleryDir.path, name));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('meowoirs_p313_export_');
    docsDir = Directory(p.join(tempRoot.path, 'docs'));
    photosDir = Directory(
      p.join(docsDir.path, LocalPhotoStorage.photosDirectoryName),
    );
    collagesDir = Directory(
      p.join(docsDir.path, CollageRepository.collagesDirectoryName),
    );
    galleryDir = Directory(p.join(tempRoot.path, 'DCIM'));

    await photosDir.create(recursive: true);
    await collagesDir.create(recursive: true);
    await galleryDir.create(recursive: true);
    LocalPhotoStorage.setCachedDocumentsDirForTesting(docsDir);

    db = MeowoirsDatabase(NativeDatabase.memory());
    mainRepo = DriftMeowoirsRepository(
      catDao: db.catDao,
      memoryDao: db.memoryDao,
      collageDao: db.collageDao,
      documentsDirProvider: () async => docsDir,
    );
    collageRepo = CollageRepository(
      collageDao: db.collageDao,
      memoryDao: db.memoryDao,
      catDao: db.catDao,
      documentsDirProvider: () async => docsDir,
      clock: () => DateTime.utc(2027, 2, 1, 12, 0),
    );
    tokenCounter = 0;
    exportService = CollageExportService(
      collageRepository: collageRepo,
      uniqueTokenGenerator: () => 'tok${++tokenCounter}',
    );
  });

  tearDown(() async {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    LocalPhotoStorage.setCachedDocumentsDirForTesting(null);
    await db.close();
    if (tempRoot.existsSync()) {
      for (var attempt = 0; attempt < 3; attempt++) {
        try {
          await tempRoot.delete(recursive: true);
          break;
        } on FileSystemException {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
      }
    }
  });

  group('Phase 3.1.3 — Canvas Rendering, Geometry & Real PNG Export', () {
    testWidgets(
      '1. Captures real decodable PNG via RepaintBoundary at controlled resolution with valid signature',
      (tester) async {
        late List<String> photoPaths;
        late CollageProject project;
        await tester.runAsync(() async {
          final p1 = await writeManagedTestPhoto('real_1.png');
          final p2 = await writeManagedTestPhoto(
            'real_2.png',
            color: const Color(0xFF6B8E6E),
          );
          photoPaths = [p1, p2];
          project = await collageRepo.createCollage(
            templateId: CollageTemplateId.twoPhoto,
            sourcePhotoUris: photoPaths,
          );
        });

        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            theme: MeowoirsTheme.lightTheme,
            home: Scaffold(
              body: Center(
                child: CollageCanvasPreview(
                  project: project,
                  repaintBoundaryKey: boundaryKey,
                  documentsDir: docsDir,
                  logicalWidth: CollageExportConfig.baseLogicalWidth,
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pump();

        expect(
          find.byKey(const Key('collage_text_overlay_container')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('collage_branding_watermark')),
          findsNothing,
        );

        late CollageExportResult exportResult;
        await tester.runAsync(() async {
          exportResult = await exportService.exportProjectFromBoundary(
            project: project,
            repaintBoundaryKey: boundaryKey,
          );
        });

        expect(exportResult.isSuccess, isTrue);
        expect(exportResult.exportedFilePath, isNotNull);
        expect(
          CollageRepository.isManagedCollageFilePath(
            exportResult.exportedFilePath!,
            documentsDir: docsDir,
          ),
          isTrue,
        );

        final exportedFile = File(exportResult.exportedFilePath!);
        expect(exportedFile.existsSync(), isTrue);
        final bytes = exportedFile.readAsBytesSync();
        expect(CollageExportService.hasValidPngSignature(bytes), isTrue);

        // Verify real image codec decodes exported file cleanly
        final decodedSize = await tester.runAsync(
          () => exportService.validatePngBytes(bytes),
        );
        expect(decodedSize, isNotNull);
        expect(decodedSize!.width.round(), exportResult.pixelWidth);
        expect(decodedSize.height.round(), exportResult.pixelHeight);
        expect(
          exportResult.pixelWidth!,
          greaterThanOrEqualTo(CollageExportConfig.minTargetMaxDimensionPx),
        );
        expect(
          exportResult.pixelWidth!,
          lessThanOrEqualTo(CollageExportConfig.maxTargetMaxDimensionPx),
        );

        // No temporary .part files left in collages directory
        final partFiles = collagesDir
            .listSync()
            .where((e) => e.path.endsWith('.part'))
            .toList();
        expect(partFiles, isEmpty);
      },
    );

    testWidgets(
      '2 & 3. All 9 templates render accurate slot placements and BoxFit.cover cropping independent of screen width',
      (tester) async {
        late List<String> sixPhotos;
        await tester.runAsync(() async {
          sixPhotos = [
            for (var i = 0; i < 6; i++)
              await writeManagedTestPhoto('slot_$i.png'),
          ];
        });

        for (final template in CollageTemplateDefinition.all) {
          final count = template.maxPhotos;
          final project = CollageProject(
            id: 'tpl_${template.id.storageKey}',
            templateId: template.id,
            sourcePhotoUris: sixPhotos.take(count).toList(),
            createdAt: 1000,
            updatedAt: 1000,
          );

          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey(template.id),
              theme: MeowoirsTheme.lightTheme,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: CollageCanvasPreview(
                    project: project,
                    documentsDir: docsDir,
                    logicalWidth: 320,
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
          expect(
            find.byKey(const Key('collage_text_overlay_container')),
            findsNothing,
          );
          expect(
            find.byKey(const Key('collage_branding_watermark')),
            findsNothing,
          );

          for (var i = 0; i < count; i++) {
            final slotFinder = find.byKey(Key('collage_slot_$i'));
            expect(slotFinder, findsOneWidget);
            final imgFinder = find.byKey(Key('collage_slot_image_$i'));
            expect(imgFinder, findsOneWidget);
            final imageWidget = tester.widget<Image>(imgFinder);
            expect(imageWidget.fit, BoxFit.cover);
          }

          // Verify computed Rect matches aspect ratio proportionality
          final surfaceBox = tester.getSize(
            find.byKey(const Key('collage_canvas_surface')),
          );
          expect(surfaceBox.width, closeTo(320.0, 0.5));
          expect(
            surfaceBox.width / surfaceBox.height,
            closeTo(template.aspectRatio, 0.02),
          );
        }
      },
    );

    testWidgets(
      '4. Missing or broken photo path renders controlled fallback tile without crashing',
      (tester) async {
        late String validPhoto;
        await tester.runAsync(() async {
          validPhoto = await writeManagedTestPhoto('present.png');
        });
        final missingPhoto = p.join(photosDir.path, 'non_existent.png');
        final project = CollageProject(
          id: 'missing_slot_proj',
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [validPhoto, missingPhoto],
          createdAt: 1000,
          updatedAt: 1000,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: MeowoirsTheme.lightTheme,
            home: Scaffold(
              body: CollageCanvasPreview(
                project: project,
                documentsDir: docsDir,
                logicalWidth: 360,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('collage_slot_image_0')), findsOneWidget);
        expect(find.byKey(const Key('collage_slot_missing_1')), findsOneWidget);
        expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      },
    );
  });

  group('Phase 3.1.3 — Atomic Export, Rollback, Cleanup & Premium Archive', () {
    test(
      '5 & 6. Export failure (capture fail, invalid PNG, DB error) leaves zero partial files and preserves existing export',
      () async {
        final photo1 = await writeManagedTestPhoto('a.png');
        final photo2 = await writeManagedTestPhoto('b.png');
        final galleryOriginal = await writeGalleryTestPhoto('DCIM_orig.png');

        await mainRepo.addCat(
          const Cat(id: 'c1', name: 'Mochi', type: CatType.home, createdAt: 1),
        );
        await mainRepo.addMemory(
          Memory(
            id: 'm1',
            catId: 'c1',
            catName: 'Mochi',
            note: 'Memory',
            photoUri: photo1,
            createdAt: 2,
          ),
        );

        var project = await collageRepo.createCollage(
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [photo1, photo2],
        );

        // Perform valid initial export
        final validPng = await _createValidTestPngBytes(
          width: 120,
          height: 120,
        );
        final firstExport = await exportService.exportPngBytesForProject(
          project: project,
          pngBytes: validPng,
        );
        expect(firstExport.isSuccess, isTrue);
        project = firstExport.updatedProject!;
        final firstExportPath = project.exportedFilePath!;
        expect(File(firstExportPath).existsSync(), isTrue);

        // 5a. Corrupt/fake 16-byte PNG signature is rejected (no fake fallback)
        final fakeShortPng = Uint8List.fromList([
          0x89,
          0x50,
          0x4E,
          0x47,
          0x0D,
          0x0A,
          0x1A,
          0x0A,
          0x00,
          0x00,
          0x00,
          0x0D,
          0x49,
          0x48,
          0x44,
          0x52,
        ]);
        final invalidResult = await exportService.exportPngBytesForProject(
          project: project,
          pngBytes: fakeShortPng,
        );
        expect(invalidResult.isSuccess, isFalse);
        expect(invalidResult.errorCode, CollageExportErrorCode.invalidPng);
        expect(File(firstExportPath).existsSync(), isTrue);

        // 5b. Boundary capture failure preserves existing export file and leaves zero temp files
        final failingBoundaryService = CollageExportService(
          collageRepository: collageRepo,
          boundaryCapturer:
              ({
                required repaintBoundaryKey,
                required targetMaxDimensionPx,
              }) async => null,
        );
        final captureFail = await failingBoundaryService
            .exportProjectFromBoundary(
              project: project,
              repaintBoundaryKey: GlobalKey(),
            );
        expect(captureFail.isSuccess, isFalse);
        expect(captureFail.errorCode, CollageExportErrorCode.renderFailed);
        expect(File(firstExportPath).existsSync(), isTrue);
        expect(
          collagesDir.listSync().where((e) => e.path.endsWith('.part')),
          isEmpty,
        );

        // 6. SQLite update failure rolls back newly written PNG and preserves previous export
        final failingRepo = CollageRepository(
          collageDao: _FailingUpdateCollageDao(db),
          memoryDao: db.memoryDao,
          catDao: db.catDao,
          documentsDirProvider: () async => docsDir,
        );
        final dbFailService = CollageExportService(
          collageRepository: failingRepo,
          uniqueTokenGenerator: () => 'rollback_tok',
        );
        final dbFailResult = await dbFailService.exportPngBytesForProject(
          project: project,
          pngBytes: validPng,
        );
        expect(dbFailResult.isSuccess, isFalse);
        expect(
          dbFailResult.errorCode,
          CollageExportErrorCode.databaseUpdateFailed,
        );

        // Newly staged rollback file is gone, existing file & DB record intact
        final filesInCollages = collagesDir
            .listSync()
            .whereType<File>()
            .map((f) => p.normalize(f.path))
            .toList();
        expect(filesInCollages, [p.normalize(firstExportPath)]);
        expect(
          (await collageRepo.getCollageById(project.id))?.exportedFilePath,
          firstExportPath,
        );
        expect(File(galleryOriginal).existsSync(), isTrue);
        expect(File(photo1).existsSync(), isTrue);
      },
    );

    test(
      '7 & 11. Successful re-export cleans old export file after commit, interrupted .part cleaned by orphan sweeper, originals preserved',
      () async {
        final photo1 = await writeManagedTestPhoto('re1.png');
        final photo2 = await writeManagedTestPhoto('re2.png');
        final galleryOrig = await writeGalleryTestPhoto('DCIM_orig2.png');

        final project = await collageRepo.createCollage(
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [photo1, photo2],
        );
        final png1 = await _createValidTestPngBytes(width: 100, height: 100);
        final res1 = await exportService.exportPngBytesForProject(
          project: project,
          pngBytes: png1,
        );
        expect(res1.isSuccess, isTrue);
        final oldPath = res1.exportedFilePath!;
        expect(File(oldPath).existsSync(), isTrue);

        // Simulate an interrupted leftover .part file from an earlier crash
        final stalePart = File(p.join(collagesDir.path, '.tmp_crash.png.part'));
        await stalePart.writeAsBytes([1, 2, 3]);
        expect(stalePart.existsSync(), isTrue);

        // Re-export new PNG -> updates DB and removes oldPath post-commit
        final png2 = await _createValidTestPngBytes(
          width: 100,
          height: 100,
          color: const Color(0xFF4A90E2),
        );
        final res2 = await exportService.exportPngBytesForProject(
          project: res1.updatedProject!,
          pngBytes: png2,
        );
        expect(res2.isSuccess, isTrue);
        final newPath = res2.exportedFilePath!;
        expect(newPath, isNot(equals(oldPath)));
        expect(File(newPath).existsSync(), isTrue);
        expect(File(oldPath).existsSync(), isFalse);

        // Orphan sweeper removes stale .part file while keeping active newPath and galleryOrig
        final swept = await collageRepo.cleanupOrphanedExportedFiles();
        expect(swept, [p.normalize(stalePart.path)]);
        expect(stalePart.existsSync(), isFalse);
        expect(File(newPath).existsSync(), isTrue);
        expect(File(galleryOrig).existsSync(), isTrue);
        expect(File(photo1).existsSync(), isTrue);
        expect(File(photo2).existsSync(), isTrue);
      },
    );

    test(
      '12. Expired Premium blocks new export while keeping saved archive PNG readable and intact',
      () async {
        final photo1 = await writeManagedTestPhoto('arch1.png');
        final photo2 = await writeManagedTestPhoto('arch2.png');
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
        final expiredEval = engine.evaluate(
          feature: feature,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2027, 1, 20),
        );

        final project = await collageRepo.createCollage(
          templateId: CollageTemplateId.twoPhoto,
          sourcePhotoUris: [photo1, photo2],
          accessEvaluation: premiumEval,
        );
        final validPng = await _createValidTestPngBytes(
          width: 120,
          height: 120,
        );
        final exported = await exportService.exportPngBytesForProject(
          project: project,
          pngBytes: validPng,
          accessEvaluation: premiumEval,
        );
        expect(exported.isSuccess, isTrue);
        final savedProject = exported.updatedProject!;
        final archivePath = savedProject.exportedFilePath!;

        // Now Premium has expired inside 90d window -> new export MUST fail closed
        final blockedExport = await exportService.exportPngBytesForProject(
          project: savedProject,
          pngBytes: validPng,
          accessEvaluation: expiredEval,
        );
        expect(blockedExport.isSuccess, isFalse);
        expect(blockedExport.errorCode, CollageExportErrorCode.accessDenied);

        // Existing exported PNG and SQLite record remain preserved & readable
        final resolvedArchive = await exportService
            .resolveExistingArchiveExport(savedProject);
        expect(resolvedArchive, isNotNull);
        expect(p.normalize(resolvedArchive!.path), p.normalize(archivePath));
        expect(resolvedArchive.existsSync(), isTrue);
      },
    );
  });
}
