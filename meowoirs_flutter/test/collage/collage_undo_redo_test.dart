import 'dart:ui' show Offset;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/collage/controllers/collage_controller.dart';
import 'package:meowoirs/collage/core/collage_types.dart';
import 'package:meowoirs/collage/editors/background/background_editor_panel.dart';
import 'package:meowoirs/collage/editors/border/border_editor_panel.dart';
import 'package:meowoirs/collage/editors/photo/photo_editor_panel.dart';
import 'package:meowoirs/collage/editors/text/text_editor_panel.dart';
import 'package:meowoirs/collage/models/collage_layer.dart';
import 'package:meowoirs/collage/models/collage_state.dart';

void main() {
  group('COL-2 — CollageController Batch History & Undo/Redo Matrix', () {
    final sampleInputs = [
      const CollagePhotoInput(uri: 'assets/p1.png', label: 'Cat 1'),
      const CollagePhotoInput(uri: 'assets/p2.png', label: 'Cat 2'),
    ];

    test('supports single undo, sequential multiple undos, redo, and undo + new edit', () {
      final controller = CollageController(
        initialPhotos: sampleInputs,
        initialLayoutId: '2-split-vertical',
      );
      addTearDown(controller.dispose);

      expect(controller.canUndo, isFalse);
      expect(controller.canRedo, isFalse);

      final textId = controller.addTextLayer(text: 'First');
      controller.updateTextLayer(textId, (t) => t.copyWith(text: 'Second'));
      controller.updateBackground(
        (bg) => bg.copyWith(color: const Color(0xFF1E3A5F)),
      );
      expect(controller.historyDepth, 3);

      // Sequential undos restore step-by-step.
      controller.undo();
      expect(controller.state.backgroundLayer.color, const Color(0xFFF5F2EB));
      expect(
        controller.state.layers.whereType<TextLayer>().single.text,
        'Second',
      );

      controller.undo();
      expect(
        controller.state.layers.whereType<TextLayer>().single.text,
        'First',
      );
      expect(controller.canRedo, isTrue);

      // Redo brings back 'Second'.
      controller.redo();
      expect(
        controller.state.layers.whereType<TextLayer>().single.text,
        'Second',
      );

      // New edit after undo clears redo branch.
      controller.undo();
      expect(controller.canRedo, isTrue);
      controller.updateTextLayer(
        textId,
        (t) => t.copyWith(text: 'Branched Edit'),
      );
      expect(controller.canRedo, isFalse);
      expect(
        controller.state.layers.whereType<TextLayer>().single.text,
        'Branched Edit',
      );

      // Undo remaining edits back to clean initial state.
      controller.undo();
      expect(
        controller.state.layers.whereType<TextLayer>().single.text,
        'First',
      );
      controller.undo();
      expect(controller.state.layers.whereType<TextLayer>(), isEmpty);
      expect(controller.canUndo, isFalse);
    });

    test('batches multi-step gesture updates into one undo entry and ignores no-op batches', () {
      final controller = CollageController(
        initialPhotos: sampleInputs,
        initialLayoutId: '2-split-vertical',
      );
      addTearDown(controller.dispose);

      final textId = controller.addTextLayer(text: 'Movable');
      final initialText = controller.state.layers.whereType<TextLayer>().single;
      final baseHistoryDepth = controller.historyDepth;

      // Simulate canvas drag/scale frames inside one batch.
      controller.beginHistoryBatch();
      controller.transformLayer(textId, x: 0.25, y: 0.40, rotation: 5);
      controller.transformLayer(textId, x: 0.35, y: 0.50, rotation: 12);
      controller.transformLayer(textId, x: 0.45, y: 0.60, rotation: 18);
      controller.commitHistoryBatch();

      expect(controller.historyDepth, baseHistoryDepth + 1);
      final moved = controller.state.layers.whereType<TextLayer>().single;
      expect(moved.x, closeTo(0.45, 0.0001));
      expect(moved.y, closeTo(0.60, 0.0001));
      expect(moved.rotation, closeTo(18, 0.0001));

      // Single undo restores pre-drag coordinates.
      controller.undo();
      final restored = controller.state.layers.whereType<TextLayer>().single;
      expect(restored.x, closeTo(initialText.x, 0.0001));
      expect(restored.y, closeTo(initialText.y, 0.0001));
      expect(restored.rotation, closeTo(initialText.rotation, 0.0001));

      // Redo restores final post-drag coordinates.
      controller.redo();
      final redone = controller.state.layers.whereType<TextLayer>().single;
      expect(redone.x, closeTo(0.45, 0.0001));

      // A batch that ends where it started must NOT add an empty history entry.
      final depthBeforeNoop = controller.historyDepth;
      controller.beginHistoryBatch();
      controller.transformLayer(textId, x: 0.55);
      controller.transformLayer(textId, x: 0.45);
      controller.commitHistoryBatch();
      expect(controller.historyDepth, depthBeforeNoop);
    });

    test('restores reorder, transform, background changes and preserves JSON round-trip after undo/redo', () {
      final controller = CollageController(
        initialPhotos: sampleInputs,
        initialLayoutId: '2-split-vertical',
      );
      addTearDown(controller.dispose);

      final stickerId = controller.addStickerLayer(isEmoji: true, value: '🐾');
      final textId = controller.addTextLayer(text: 'Archive Ready');

      controller.reorderLayer(textId, LayerOrderDirection.backward);
      controller.updateBackground(
        (bg) => bg.copyWith(
          kind: BackgroundKind.gradient,
          gradientStart: const Color(0xFF1F3A5F),
          gradientEnd: const Color(0xFFE5A93C),
          gradientAngle: 90,
        ),
      );
      controller.beginHistoryBatch();
      controller.transformLayer(stickerId, x: 0.52, y: 0.22, rotation: 25);
      controller.commitHistoryBatch();

      // Undo transform -> still gradient, reordered
      controller.undo();
      expect(controller.state.backgroundLayer.kind, BackgroundKind.gradient);
      // Undo background -> restored solid background
      controller.undo();
      expect(controller.state.backgroundLayer.kind, BackgroundKind.solid);
      // Redo background + transform and verify JSON round-trip integrity
      controller.redo();
      controller.redo();
      final roundTrip = CollageState.deserialize(controller.state.serialize());
      expect(roundTrip.backgroundLayer.kind, BackgroundKind.gradient);
      expect(roundTrip.backgroundLayer.gradientAngle, 90);
      final roundTripSticker = roundTrip.layers
          .whereType<StickerLayer>()
          .singleWhere((l) => l.id == stickerId);
      expect(roundTripSticker.x, closeTo(0.52, 0.0001));
      expect(roundTripSticker.rotation, closeTo(25, 0.0001));
    });
  });

  group('COL-2 — Panel Slider Batching & TextField Undo/Redo Sync', () {
    testWidgets(
      'Photo, Border, and Background sliders each record one undo entry per drag',
      (tester) async {
        final controller = CollageController(
          initialPhotos: [
            const CollagePhotoInput(uri: 'assets/p1.png', label: 'Cat 1'),
          ],
          initialLayoutId: '2-split-vertical',
        );
        addTearDown(controller.dispose);
        final photoId = controller.state.layers
            .whereType<PhotoLayer>()
            .first
            .id;
        controller.selectLayer(photoId);

        // 1. PhotoEditorPanel Zoom slider drag
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PhotoEditorPanel(
                controller: controller,
                onPickPhotos: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final zoomBefore = controller.state.layers
            .whereType<PhotoLayer>()
            .first
            .zoom;
        await tester.drag(find.byType(Slider).first, const Offset(180, 0));
        await tester.pumpAndSettle();
        expect(controller.historyDepth, 1);
        expect(
          controller.state.layers.whereType<PhotoLayer>().first.zoom,
          greaterThan(zoomBefore),
        );
        controller.undo();
        expect(
          controller.state.layers.whereType<PhotoLayer>().first.zoom,
          closeTo(zoomBefore, 0.0001),
        );

        // 2. BorderEditorPanel Canvas Margin slider drag
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: BorderEditorPanel(controller: controller)),
          ),
        );
        await tester.pumpAndSettle();
        final depthBeforeBorder = controller.historyDepth;
        final marginBefore = controller.state.border.canvasBorderThickness;
        await tester.drag(find.byType(Slider).first, const Offset(180, 0));
        await tester.pumpAndSettle();
        expect(controller.historyDepth, depthBeforeBorder + 1);
        expect(
          controller.state.border.canvasBorderThickness,
          greaterThan(marginBefore),
        );
        controller.undo();
        expect(
          controller.state.border.canvasBorderThickness,
          closeTo(marginBefore, 0.0001),
        );

        // 3. BackgroundEditorPanel gradient Angle slider drag
        controller.updateBackground(
          (b) => b.copyWith(kind: BackgroundKind.gradient, gradientAngle: 45),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: BackgroundEditorPanel(controller: controller)),
          ),
        );
        await tester.pumpAndSettle();
        final depthBeforeBg = controller.historyDepth;
        await tester.drag(find.byType(Slider).first, const Offset(160, 0));
        await tester.pumpAndSettle();
        expect(controller.historyDepth, depthBeforeBg + 1);
        final movedAngle = controller.state.backgroundLayer.gradientAngle;
        expect(movedAngle, isNot(closeTo(45, 1.0)));
        controller.undo();
        expect(
          controller.state.backgroundLayer.gradientAngle,
          closeTo(45, 0.0001),
        );
      },
    );

    testWidgets(
      'TextEditorPanel synchronizes TextField value on Undo/Redo and batches text sliders',
      (tester) async {
        final controller = CollageController(
          initialLayoutId: '2-split-vertical',
        );
        addTearDown(controller.dispose);
        final textId = controller.addTextLayer(text: 'Original Caption');

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: TextEditorPanel(controller: controller)),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.widgetWithText(TextField, 'Original Caption'),
          findsOneWidget,
        );

        // User edits text via UI input
        await tester.enterText(find.byType(TextField), 'Updated Caption');
        await tester.pump();
        expect(
          controller.state.layers.whereType<TextLayer>().single.text,
          'Updated Caption',
        );

        // Undo reverts both model and visible TextField text
        controller.undo();
        await tester.pump();
        expect(
          controller.state.layers.whereType<TextLayer>().single.text,
          'Original Caption',
        );
        expect(
          find.widgetWithText(TextField, 'Original Caption'),
          findsOneWidget,
        );

        // Redo restores both model and visible TextField text
        controller.redo();
        await tester.pump();
        expect(
          find.widgetWithText(TextField, 'Updated Caption'),
          findsOneWidget,
        );

        // Dragging text Size slider pushes exactly one history entry
        final depthBeforeSlider = controller.historyDepth;
        final sizeBefore = controller.state.layers
            .whereType<TextLayer>()
            .firstWhere((l) => l.id == textId)
            .fontSize;
        await tester.drag(find.byType(Slider).first, const Offset(160, 0));
        await tester.pumpAndSettle();
        expect(controller.historyDepth, depthBeforeSlider + 1);
        final sizeAfter = controller.state.layers
            .whereType<TextLayer>()
            .firstWhere((l) => l.id == textId)
            .fontSize;
        expect(sizeAfter, isNot(closeTo(sizeBefore, 1.0)));

        controller.undo();
        await tester.pump();
        expect(
          controller.state.layers
              .whereType<TextLayer>()
              .firstWhere((l) => l.id == textId)
              .fontSize,
          closeTo(sizeBefore, 0.0001),
        );
      },
    );
  });
}
