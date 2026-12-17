import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/collage/canvas/collage_canvas.dart';
import 'package:meowoirs/collage/controllers/collage_controller.dart';
import 'package:meowoirs/collage/core/collage_types.dart';
import 'package:meowoirs/collage/export/collage_exporter.dart';
import 'package:meowoirs/collage/models/collage_state.dart';
import 'package:meowoirs/collage/widgets/collage_editor.dart';

Future<Uint8List> _solidPng(Color color, {int size = 64}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
    Paint()..color = color,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}

Future<bool> _pngContainsExactColor(
  Uint8List pngBytes,
  Color target, {
  int tolerance = 6,
}) async {
  final codec = await ui.instantiateImageCodec(pngBytes);
  final frame = await codec.getNextFrame();
  final image = frame.image;
  try {
    final raw = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (raw == null) return false;
    final bytes = raw.buffer.asUint8List();
    final targetR = (target.r * 255.0).round();
    final targetG = (target.g * 255.0).round();
    final targetB = (target.b * 255.0).round();

    for (var i = 0; i + 3 < bytes.length; i += 4) {
      final r = bytes[i];
      final g = bytes[i + 1];
      final b = bytes[i + 2];
      final a = bytes[i + 3];
      if (a > 240 &&
          (r - targetR).abs() <= tolerance &&
          (g - targetG).abs() <= tolerance &&
          (b - targetB).abs() <= tolerance) {
        return true;
      }
    }
    return false;
  } finally {
    image.dispose();
    codec.dispose();
  }
}

void main() {
  group('COL-1 — Clean Collage Export Without Editor Chrome', () {
    testWidgets(
      'hides selection border, corner handles, and empty-slot prompt during CollageEditor export while preserving selection afterward',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        late Uint8List tealBytes;
        await tester.runAsync(() async {
          tealBytes = await _solidPng(const Color(0xFF0D9488));
        });

        // 2-slot layout with 1 filled photo and 1 empty slot so both
        // selection chrome AND empty-slot prompt appear in edit mode.
        final controller = CollageController(
          initialLayoutId: '2-split-vertical',
          initialAspectRatio: CollageAspectRatio.square,
          initialPhotos: [
            CollagePhotoInput(uri: 'memory://teal.png', bytes: tealBytes),
          ],
        );
        addTearDown(controller.dispose);

        controller.updateBackground(
          (bg) => bg.copyWith(
            kind: BackgroundKind.solid,
            color: const Color(0xFF1E3A5F),
          ),
        );
        final textId = controller.addTextLayer(text: 'CLEAN EXPORT');
        controller.updateTextLayer(
          textId,
          (t) => t.copyWith(color: const Color(0xFFFFFFFF), outlineWidth: 0),
        );
        controller.selectLayer(textId);

        late Uint8List editModePng;
        late Uint8List exportedPng;
        var sawExportingTrueCanvas = false;
        var capturedSelectedIdAtExportStart = '';

        final boundaryKeyCheck = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 360,
                height: 360,
                child: CollageCanvas(
                  controller: controller,
                  repaintBoundaryKey: boundaryKeyCheck,
                  isPreviewMode: false,
                  isExporting: false,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Confirm edit mode visibly renders empty-slot prompt AND selection gold.
        expect(find.text('Tap to add photo'), findsOneWidget);
        await tester.runAsync(() async {
          final res = await CollageExporter.exportFromBoundary(
            boundaryKey: boundaryKeyCheck,
            state: controller.state,
            resolutionScale: 1.0,
            saveToGallery: false,
            watermark: const ExportWatermarkConfig(
              mode: ExportWatermarkMode.none,
            ),
          );
          editModePng = res.bytes;
        });
        expect(
          await tester.runAsync(
            () => _pngContainsExactColor(editModePng, const Color(0xFFE5A93C)),
          ),
          isTrue,
        );

        // Now mount the full CollageEditor and export with active selection.
        final exportEntered = Completer<void>();
        final exportResultCompleter = Completer<CollageExportResult?>();
        late CollageState capturedState;
        late GlobalKey capturedBoundaryKey;

        await tester.pumpWidget(
          MaterialApp(
            home: CollageEditor(
              controller: controller,
              onExportBoundary: (state, boundaryKey) async {
                capturedSelectedIdAtExportStart = state.selectedLayerId ?? '';
                capturedState = state;
                capturedBoundaryKey = boundaryKey;
                final canvasWidget = tester.widget<CollageCanvas>(
                  find.byType(CollageCanvas),
                );
                sawExportingTrueCanvas = canvasWidget.isExporting;
                // In edit-hidden frame, empty-slot prompt must not be built.
                expect(find.text('Tap to add photo'), findsNothing);
                if (!exportEntered.isCompleted) {
                  exportEntered.complete();
                }
                return exportResultCompleter.future;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(controller.state.selectedLayerId, textId);
        expect(find.text('Tap to add photo'), findsOneWidget);

        await tester.tap(find.text('Export'));
        await tester.pump();
        expect(exportEntered.isCompleted, isTrue);

        await tester.runAsync(() async {
          final res = await CollageExporter.exportFromBoundary(
            boundaryKey: capturedBoundaryKey,
            state: capturedState,
            resolutionScale: 1.0,
            saveToGallery: false,
            watermark: const ExportWatermarkConfig(
              mode: ExportWatermarkMode.none,
            ),
          );
          exportedPng = res.bytes;
          exportResultCompleter.complete(res);
        });
        await tester.pump();
        await tester.pumpAndSettle();

        expect(sawExportingTrueCanvas, isTrue);
        expect(capturedSelectedIdAtExportStart, textId);

        // Exported PNG must NOT contain selection gold (#E5A93C),
        // MUST contain actual canvas background (#1E3A5F) & photo (#0D9488) & text (#FFFFFF).
        final hasSelectionGold = await tester.runAsync(
          () => _pngContainsExactColor(exportedPng, const Color(0xFFE5A93C)),
        );
        final hasPhotoTeal = await tester.runAsync(
          () => _pngContainsExactColor(exportedPng, const Color(0xFF0D9488)),
        );
        final hasBackgroundNavy = await tester.runAsync(
          () => _pngContainsExactColor(exportedPng, const Color(0xFF1E3A5F)),
        );
        final hasTextWhite = await tester.runAsync(
          () => _pngContainsExactColor(exportedPng, const Color(0xFFFFFFFF)),
        );

        expect(hasSelectionGold, isFalse);
        expect(hasPhotoTeal, isTrue);
        expect(hasBackgroundNavy, isTrue);
        expect(hasTextWhite, isTrue);

        // Selection and live editor UI are restored immediately after export.
        expect(controller.state.selectedLayerId, textId);
        expect(find.text('Tap to add photo'), findsOneWidget);
        final postExportCanvas = tester.widget<CollageCanvas>(
          find.byType(CollageCanvas),
        );
        expect(postExportCanvas.isExporting, isFalse);
      },
    );
  });
}
