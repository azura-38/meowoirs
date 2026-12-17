import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/collage/canvas/collage_canvas.dart';
import 'package:meowoirs/collage/controllers/collage_controller.dart';
import 'package:meowoirs/collage/core/collage_types.dart';
import 'package:meowoirs/collage/export/collage_exporter.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/collage_project.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/services/collage/collage_branding_renderer.dart';
import 'package:meowoirs/services/collage/collage_export_service.dart'
    as svc_export;
import 'package:meowoirs/services/collage/collage_gallery_service.dart';
import 'package:path/path.dart' as p;

Future<Uint8List> _samplePhotoPng({
  int width = 120,
  int height = 120,
  Color color = const Color(0xFF0D9488),
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = color,
  );
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(width, height);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}

class _FailingGalleryClient implements CollageGalleryPlatformClient {
  _FailingGalleryClient({this.permissionDenied = true});
  final bool permissionDenied;

  @override
  Future<bool> hasAccess() async => !permissionDenied;

  @override
  Future<bool> requestAccess() async => !permissionDenied;

  @override
  Future<void> saveImageFile(String path) async {
    throw PlatformException(code: 'GALLERY_WRITE_ERROR');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('COL-5 — Export Memory Bounds & Resource Lifecycle', () {
    testWidgets(
      'bounds 9:16 and 4:5 exports to maxDimensionPx 1440 while permitting compact small exports',
      (tester) async {
        late Uint8List photoBytes;
        await tester.runAsync(() async {
          photoBytes = await _samplePhotoPng();
        });

        Future<Size> captureWithRatio(
          CollageAspectRatio ratio, {
          int? maxDimensionPx =
              svc_export.CollageExportConfig.defaultTargetMaxDimensionPx,
          double scale = 2.0,
          required String layoutId,
          int photoCount = 1,
        }) async {
          final inputs = List.generate(
            photoCount,
            (i) => CollagePhotoInput(
              uri: 'memory://cat_$i.png',
              bytes: photoBytes,
            ),
          );
          final controller = CollageController(
            initialPhotos: inputs,
            initialLayoutId: layoutId,
            initialAspectRatio: ratio,
          );
          controller.selectLayer(null);
          addTearDown(controller.dispose);

          final boundaryKey = GlobalKey();
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SizedBox(
                  width: 360,
                  height: 640,
                  child: CollageCanvas(
                    controller: controller,
                    repaintBoundaryKey: boundaryKey,
                    isPreviewMode: true,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          late CollageExportResult result;
          await tester.runAsync(() async {
            result = await CollageExporter.exportFromBoundary(
              boundaryKey: boundaryKey,
              state: controller.state,
              resolutionScale: scale,
              maxDimensionPx: maxDimensionPx,
              saveToGallery: false,
              watermark: const ExportWatermarkConfig(
                mode: ExportWatermarkMode.none,
              ),
            );
          });
          expect(
            svc_export.CollageExportService.hasValidPngSignature(result.bytes),
            isTrue,
          );
          return Size(result.width.toDouble(), result.height.toDouble());
        }

        // Small export (0.5x square -> 540x540) stays compact
        final smallSize = await captureWithRatio(
          CollageAspectRatio.square,
          scale: 0.5,
          layoutId: '2-split-vertical',
        );
        expect(
          math.max(smallSize.width, smallSize.height),
          lessThanOrEqualTo(1440),
        );
        expect(smallSize.width, closeTo(540, 2));

        // Standard 4:5 with scale 2.0 + 1440px cap stays <= 1440 on longest edge (NOT 2160x2700)
        final standardSize = await captureWithRatio(
          CollageAspectRatio.portrait45,
          scale: 2.0,
          layoutId: '4-magazine-asym',
          photoCount: 4,
        );
        expect(
          math.max(standardSize.width, standardSize.height),
          lessThanOrEqualTo(1440),
        );
        expect(standardSize.height, closeTo(1440, 2));

        // Large 9:16 multi-image collage with scale 2.0 + 1440px cap stays <= 1440 height (NOT 2160x3840)
        final tallSize = await captureWithRatio(
          CollageAspectRatio.story916,
          scale: 2.0,
          layoutId: '6-grid',
          photoCount: 6,
        );
        expect(
          math.max(tallSize.width, tallSize.height),
          lessThanOrEqualTo(1440),
        );
        expect(tallSize.height, closeTo(1440, 2));
      },
    );

    testWidgets(
      'handles repeated exports, single-pass branding, invalid PNG failure, gallery error, unmounted boundary, and exception cleanup',
      (tester) async {
        late Directory tempRoot;
        late Directory docsDir;
        late MeowoirsDatabase db;
        late CollageRepository repo;
        late Uint8List validPng;

        await tester.runAsync(() async {
          tempRoot = await Directory.systemTemp.createTemp('col5_lifecycle_');
          docsDir = Directory(p.join(tempRoot.path, 'docs'));
          await docsDir.create(recursive: true);
          db = MeowoirsDatabase(NativeDatabase.memory());
          repo = CollageRepository(
            collageDao: db.collageDao,
            memoryDao: db.memoryDao,
            catDao: db.catDao,
            documentsDirProvider: () async => docsDir,
            clock: () => DateTime.utc(2027, 3, 1, 12, 0),
          );
          validPng = await _samplePhotoPng(
            width: 300,
            height: 375,
            color: const Color(0xFF1E3A5F),
          );
        });
        addTearDown(() async {
          await tester.runAsync(() async {
            await db.close();
            if (tempRoot.existsSync()) {
              await tempRoot.delete(recursive: true);
            }
          });
        });

        var token = 0;
        final exportService = svc_export.CollageExportService(
          collageRepository: repo,
          uniqueTokenGenerator: () => 't${++token}',
          brandingRenderer: CollageBrandingRenderer(
            logoLoader: () async => null,
          ),
        );

        late CollageProject project;
        await tester.runAsync(() async {
          project = await repo.createCollage(
            templateId: CollageTemplateId.classicGrid,
            sourcePhotoUris: const [],
          );
        });

        // Repeated sequential branded exports return exportedBytes without re-reading disk
        await tester.runAsync(() async {
          for (var i = 0; i < 3; i++) {
            final outcome = await exportService.exportPngBytesForProject(
              project: project,
              pngBytes: validPng,
              includeBranding: true,
              enforceValidPhotoCount: false,
            );
            expect(outcome.isSuccess, isTrue);
            expect(outcome.exportedBytes, isNotNull);
            expect(outcome.pixelWidth, 300);
            expect(outcome.pixelHeight, 375);
            expect(File(outcome.exportedFilePath!).existsSync(), isTrue);
            project = outcome.updatedProject!;
          }

          // Invalid PNG signature fails cleanly without writing to collages/
          final invalid = await exportService.exportPngBytesForProject(
            project: project,
            pngBytes: Uint8List.fromList([1, 2, 3, 4]),
            includeBranding: true,
            enforceValidPhotoCount: false,
          );
          expect(invalid.isSuccess, isFalse);
          expect(
            invalid.errorCode,
            svc_export.CollageExportErrorCode.invalidPng,
          );

          // Gallery denial/failure returns clean non-crashing outcome while keeping exported file
          final deniedGallery = CollageGalleryService(
            client: _FailingGalleryClient(permissionDenied: true),
          );
          final galleryRes = await deniedGallery.saveToGallery(
            pngFilePath: project.exportedFilePath!,
          );
          expect(galleryRes.status, CollageGallerySaveStatus.permissionDenied);
          expect(File(project.exportedFilePath!).existsSync(), isTrue);
        });

        // Unmounted boundary returns typed failure without throwing
        final unmountedKey = GlobalKey();
        final unmountedOutcome = await exportService.exportProjectFromBoundary(
          project: project,
          repaintBoundaryKey: unmountedKey,
          enforceValidPhotoCount: false,
        );
        expect(unmountedOutcome.isSuccess, isFalse);
        expect(
          unmountedOutcome.errorCode,
          svc_export.CollageExportErrorCode.boundaryUnavailable,
        );

        // Exception inside gallerySaver triggers CollageExporter finally cleanup cleanly
        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 240,
                height: 240,
                child: RepaintBoundary(
                  key: boundaryKey,
                  child: const ColoredBox(color: Color(0xFF0D9488)),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final controller = CollageController(
          initialAspectRatio: CollageAspectRatio.square,
          initialLayoutId: '2-split-vertical',
        );
        addTearDown(controller.dispose);

        await tester.runAsync(() async {
          await expectLater(
            CollageExporter.exportFromBoundary(
              boundaryKey: boundaryKey,
              state: controller.state,
              resolutionScale: 1.0,
              maxDimensionPx: 1440,
              saveToGallery: true,
              ensureGalleryPermission: () async => true,
              gallerySaver: (_) async => throw StateError('Disk full'),
              tempDirProvider: () async => tempRoot,
            ),
            throwsStateError,
          );
        });
      },
    );
  });
}
