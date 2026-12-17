import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/collage/canvas/collage_canvas.dart';
import 'package:meowoirs/collage/controllers/collage_controller.dart';
import 'package:meowoirs/collage/core/collage_types.dart';
import 'package:meowoirs/collage/export/collage_exporter.dart';

void main() {
  group('COL-4 — Text Outline Rendering Without AssertionError', () {
    Future<void> pumpTextVariant(
      WidgetTester tester, {
      required double outlineWidth,
      Color outlineColor = const Color(0xFFFF3B30),
      Color textColor = const Color(0xFFFFFFFF),
      bool bold = false,
      bool italic = false,
      TextAlign alignment = TextAlign.center,
      Color? backgroundColor,
      double shadowBlur = 0,
      GlobalKey? boundaryKey,
    }) async {
      final controller = CollageController(
        initialLayoutId: '2-split-vertical',
        initialAspectRatio: CollageAspectRatio.square,
      );
      addTearDown(controller.dispose);

      final textId = controller.addTextLayer(text: 'Purrfect Outline 🐾');
      controller.updateTextLayer(
        textId,
        (t) => t.copyWith(
          color: textColor,
          outlineWidth: outlineWidth,
          outlineColor: outlineColor,
          bold: bold,
          italic: italic,
          alignment: alignment,
          backgroundColor: backgroundColor ?? Colors.transparent,
          shadowBlur: shadowBlur,
        ),
      );
      controller.selectLayer(null);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 360,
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
      expect(tester.takeException(), isNull);
    }

    testWidgets('renders outlineWidth 0.0 (disabled) without error', (
      tester,
    ) async {
      await pumpTextVariant(tester, outlineWidth: 0.0);
      expect(find.text('Purrfect Outline 🐾'), findsOneWidget);
    });

    testWidgets('renders outlineWidth 0.5 (minimum) without TextStyle crash', (
      tester,
    ) async {
      await pumpTextVariant(tester, outlineWidth: 0.5);
      // Both stroke outline and fill Text widgets render cleanly.
      expect(find.text('Purrfect Outline 🐾'), findsNWidgets(2));
    });

    testWidgets(
      'renders outlineWidth 2.5 (default) with bold, italic, shadow, and background pill',
      (tester) async {
        await pumpTextVariant(
          tester,
          outlineWidth: 2.5,
          outlineColor: const Color(0xFF111214),
          textColor: const Color(0xFFE5A93C),
          bold: true,
          italic: true,
          alignment: TextAlign.left,
          backgroundColor: const Color(0x66000000),
          shadowBlur: 4.0,
        );
        expect(find.text('Purrfect Outline 🐾'), findsNWidgets(2));
      },
    );

    testWidgets(
      'renders outlineWidth 8.0 (maximum) and right alignment cleanly',
      (tester) async {
        await pumpTextVariant(
          tester,
          outlineWidth: 8.0,
          outlineColor: const Color(0xFF00C2A8),
          alignment: TextAlign.right,
        );
        expect(find.text('Purrfect Outline 🐾'), findsNWidgets(2));
      },
    );

    testWidgets('exports valid PNG with outlined text enabled', (tester) async {
      final controller = CollageController(
        initialLayoutId: '2-split-vertical',
        initialAspectRatio: CollageAspectRatio.square,
      );
      addTearDown(controller.dispose);

      final textId = controller.addTextLayer(text: 'STROKE PNG');
      controller.updateTextLayer(
        textId,
        (t) => t.copyWith(
          outlineWidth: 4.5,
          outlineColor: const Color(0xFFFF3B30),
          color: const Color(0xFFFFFFFF),
          bold: true,
        ),
      );
      controller.selectLayer(null);

      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 360,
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
      expect(tester.takeException(), isNull);

      late Uint8List pngBytes;
      late int exportedWidth;
      late int exportedHeight;
      await tester.runAsync(() async {
        final result = await CollageExporter.exportFromBoundary(
          boundaryKey: boundaryKey,
          state: controller.state,
          resolutionScale: 1.0,
          saveToGallery: false,
          watermark: const ExportWatermarkConfig(
            mode: ExportWatermarkMode.none,
          ),
        );
        pngBytes = result.bytes;
        exportedWidth = result.width;
        exportedHeight = result.height;
      });

      expect(exportedWidth, 1080);
      expect(exportedHeight, 1080);
      expect(pngBytes.take(8).toList(), <int>[
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
      ]);

      final decoded = await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(pngBytes);
        final frame = await codec.getNextFrame();
        final size = Size(
          frame.image.width.toDouble(),
          frame.image.height.toDouble(),
        );
        frame.image.dispose();
        codec.dispose();
        return size;
      });
      expect(decoded, const Size(1080, 1080));
    });
  });
}
