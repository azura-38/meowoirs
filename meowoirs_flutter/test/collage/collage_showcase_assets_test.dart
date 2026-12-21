import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/collage/canvas/collage_canvas.dart';
import 'package:meowoirs/collage/controllers/collage_controller.dart';
import 'package:meowoirs/collage/core/collage_types.dart';
import 'package:meowoirs/collage/layouts/layout_model.dart';
import 'package:meowoirs/collage/models/collage_layer.dart';
import 'package:meowoirs/collage/models/collage_state.dart';
import 'package:meowoirs/collage/presets/editorial_templates.dart';

/// Verifies the bundled sample-photo assets used by the Collage Preview
/// Gallery: real files on disk, correct pubspec registration, and graceful
/// degradation when an asset is missing.
void main() {
  group('Sample photo assets exist', () {
    test('exactly 10 sample cat photos are bundled', () {
      final dir = Directory('assets/images/showcase_cats');
      expect(dir.existsSync(), isTrue, reason: 'showcase_cats dir missing');
      final files = dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.jpg'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
      expect(files.length, 10,
          reason: 'expected exactly 10 sample photos');
      for (var i = 1; i <= 10; i++) {
        final expected =
            'assets/images/showcase_cats/sample_cat_${i.toString().padLeft(2, '0')}.jpg';
        expect(
          files.any((f) => f.path.replaceAll('\\', '/') == expected),
          isTrue,
          reason: '$expected missing',
        );
      }
    });

    test('every sample photo is a decodable non-empty JPEG', () {
      final dir = Directory('assets/images/showcase_cats');
      for (final file in dir.listSync().whereType<File>()) {
        final bytes = file.lengthSync();
        expect(bytes, greaterThan(1024), reason: '${file.path} too small');
        final data = File(file.path).readAsBytesSync();
        // JPEG SOI marker.
        expect(data[0], 0xFF, reason: file.path);
        expect(data[1], 0xD8, reason: file.path);
      }
    });

    test('pubspec.yaml registers the showcase_cats asset directory', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- assets/images/showcase_cats/'));
    });

    test('every gallery template references only bundled sample photos', () {
      for (final template in EditorialTemplateCatalog.templates) {
        final layout = LayoutEngine.byId(template.layoutId);
        final photos = template.samplePhotosFor(layout.slots.length);
        expect(photos.length, layout.slots.length);
        for (final assetPath in photos) {
          final file = File(assetPath);
          expect(
            file.existsSync(),
            isTrue,
            reason:
                '${template.id} references missing asset $assetPath',
          );
        }
      }
    });

    test('sample photos are never repeated within a single design', () {
      // With exactly 10 bundled photos and at most 9 layout slots, every
      // design must show distinct photos (no constant repetition).
      for (final template in EditorialTemplateCatalog.templates) {
        final layout = LayoutEngine.byId(template.layoutId);
        final photos = template.samplePhotosFor(layout.slots.length);
        expect(
          photos.toSet().length,
          photos.length,
          reason: '${template.id} repeats a sample photo',
        );
      }
    });
  });

  group('Missing assets never crash the gallery', () {
    testWidgets('canvas renders a broken-image fallback for a missing asset',
      (tester) async {
        final layout = LayoutEngine.byId('4-grid-sym');
        final state = CollageState(
          id: 'missing-asset-probe',
          title: 'Missing Asset Probe',
          aspectRatio: CollageAspectRatio.square,
          layoutId: layout.id,
          border: const BorderConfig(),
          layers: [
            BackgroundLayer(id: 'bg', kind: BackgroundKind.solid),
            for (var i = 0; i < layout.slots.length; i++)
              PhotoLayer(
                id: 'photo-$i',
                name: 'Missing $i',
                slotId: layout.slots[i].id,
                x: layout.slots[i].x,
                y: layout.slots[i].y,
                width: layout.slots[i].width,
                height: layout.slots[i].height,
                imageUri: 'assets/images/showcase_cats/does_not_exist_$i.jpg',
                fitMode: ImageFitMode.cover,
              ),
          ],
          selectedLayerId: null,
        );
        final controller = CollageController(initialState: state);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 400,
                child: CollageCanvas(
                  controller: controller,
                  isPreviewMode: true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // The broken-image fallback renders instead of crashing.
        expect(find.byIcon(Icons.broken_image_outlined), findsWidgets);
        expect(tester.takeException(), isNull);

        controller.dispose();
      },
    );
  });
}
