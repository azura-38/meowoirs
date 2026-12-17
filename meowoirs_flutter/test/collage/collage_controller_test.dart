import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/collage/controllers/collage_controller.dart';
import 'package:meowoirs/collage/core/collage_types.dart';
import 'package:meowoirs/collage/layouts/layout_model.dart';
import 'package:meowoirs/collage/models/collage_layer.dart';
import 'package:meowoirs/collage/models/collage_state.dart';

void main() {
  group('LayoutEngine', () {
    test('provides templates for 2, 3, 4, 6, 9, and freeform categories', () {
      final categories = LayoutEngine.templates.map((t) => t.category).toSet();
      expect(categories, containsAll(LayoutCategory.values));
    });

    test('computes zero-margin full-bleed slot rect when border is 0', () {
      final rect = LayoutEngine.computeSlotRect(
        x: 0,
        y: 0,
        width: 1,
        height: 1,
        canvasSize: const Size(1080, 1350),
        canvasBorderThickness: 0,
        photoSpacing: 16,
        isFreeform: false,
      );
      expect(rect.left, 0);
      expect(rect.top, 0);
      expect(rect.width, 1080);
      expect(rect.height, 1350);
    });
  });

  group('CollageController', () {
    final sampleInputs = [
      const CollagePhotoInput(uri: 'assets/p1.jpg', label: 'P1'),
      const CollagePhotoInput(uri: 'assets/p2.jpg', label: 'P2'),
      const CollagePhotoInput(uri: 'assets/p3.jpg', label: 'P3'),
      const CollagePhotoInput(uri: 'assets/p4.jpg', label: 'P4'),
    ];

    test(
      'preserves photos and non-destructive adjustments when switching layouts',
      () {
        final controller = CollageController(
          initialPhotos: sampleInputs,
          initialLayoutId: '4-grid-sym',
        );
        final firstPhoto = controller.state.layers
            .whereType<PhotoLayer>()
            .first;
        controller.updatePhotoLayer(
          firstPhoto.id,
          (p) => p.copyWith(
            zoom: 1.8,
            adjustments: p.adjustments.copyWith(contrast: 1.3),
          ),
        );

        controller.switchLayout('3-hero-left');
        final photos = controller.state.layers.whereType<PhotoLayer>().toList();
        expect(photos.length, 3);
        expect(photos[0].imageUri, 'assets/p1.jpg');
        expect(photos[0].zoom, 1.8);
        expect(photos[0].adjustments.contrast, 1.3);
        expect(photos[1].imageUri, 'assets/p2.jpg');
        expect(photos[2].imageUri, 'assets/p3.jpg');
      },
    );

    test('swaps photo positions cleanly while keeping slot geometry', () {
      final controller = CollageController(initialPhotos: sampleInputs);
      final photos = controller.state.layers.whereType<PhotoLayer>().toList();
      final originalX0 = photos[0].x;
      controller.swapPhotos(photos[0].id, photos[1].id);
      final after = controller.state.layers.whereType<PhotoLayer>().toList();
      expect(after[0].imageUri, 'assets/p2.jpg');
      expect(after[1].imageUri, 'assets/p1.jpg');
      expect(after[0].x, originalX0);
    });

    test('supports Unicode text layers, stickers, layer ordering, undo/redo, and serialization', () {
      final controller = CollageController(initialPhotos: sampleInputs);
      final textId = controller.addTextLayer(text: "L'été à 東京 🐾");
      final stickerId = controller.addStickerLayer(isEmoji: true, value: '🐾');

      controller.reorderLayer(stickerId, LayerOrderDirection.back);
      expect(controller.state.layers[0], isA<BackgroundLayer>());
      expect(controller.state.layers[1].id, stickerId);

      controller.undo();
      expect(controller.state.layers.last.id, stickerId);
      controller.redo();
      expect(controller.state.layers[1].id, stickerId);

      final raw = controller.state.serialize();
      final restored = CollageState.deserialize(raw);
      expect(restored.layers.any((l) => l.id == textId), isTrue);
      expect(restored.exportDimensions(scale: 2.0), const Size(2160, 2700));
    });
  });
}
