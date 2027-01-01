import 'package:flutter/material.dart';

enum LayoutCategory { two, three, four, six, nine, freeform }

enum LayoutStyle { symmetrical, asymmetrical, vertical, horizontal, freeform }

@immutable
class LayoutSlot {
  const LayoutSlot({
    required this.id,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.rotation = 0.0,
  });

  final String id;
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
}

@immutable
class LayoutTemplate {
  const LayoutTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.style,
    required this.slots,
  });

  final String id;
  final String name;
  final LayoutCategory category;
  final LayoutStyle style;
  final List<LayoutSlot> slots;
}

class LayoutEngine {
  static List<LayoutSlot> buildGrid(int cols, int rows, String prefix) {
    final slots = <LayoutSlot>[];
    final w = 1.0 / cols;
    final h = 1.0 / rows;
    var index = 0;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        slots.add(
          LayoutSlot(
            id: '$prefix-${index++}',
            x: c * w,
            y: r * h,
            width: w,
            height: h,
          ),
        );
      }
    }
    return slots;
  }

  static final List<LayoutTemplate> templates = [
    LayoutTemplate(
      id: '2-split-vertical',
      name: 'Diptych Vertical',
      category: LayoutCategory.two,
      style: LayoutStyle.vertical,
      slots: buildGrid(2, 1, 'v2'),
    ),
    LayoutTemplate(
      id: '2-split-horizontal',
      name: 'Diptych Stack',
      category: LayoutCategory.two,
      style: LayoutStyle.horizontal,
      slots: buildGrid(1, 2, 'h2'),
    ),
    const LayoutTemplate(
      id: '2-asym-feature',
      name: 'Editorial 65 / 35',
      category: LayoutCategory.two,
      style: LayoutStyle.asymmetrical,
      slots: [
        LayoutSlot(id: 'a2-0', x: 0, y: 0, width: 0.65, height: 1),
        LayoutSlot(id: 'a2-1', x: 0.65, y: 0, width: 0.35, height: 1),
      ],
    ),
    LayoutTemplate(
      id: '3-triptych-v',
      name: 'Triptych Columns',
      category: LayoutCategory.three,
      style: LayoutStyle.vertical,
      slots: buildGrid(3, 1, 'v3'),
    ),
    LayoutTemplate(
      id: '3-triptych-h',
      name: 'Film Strip Stack',
      category: LayoutCategory.three,
      style: LayoutStyle.horizontal,
      slots: buildGrid(1, 3, 'h3'),
    ),
    const LayoutTemplate(
      id: '3-hero-left',
      name: 'Hero Left Feature',
      category: LayoutCategory.three,
      style: LayoutStyle.asymmetrical,
      slots: [
        LayoutSlot(id: 'hl3-0', x: 0, y: 0, width: 0.58, height: 1),
        LayoutSlot(id: 'hl3-1', x: 0.58, y: 0, width: 0.42, height: 0.5),
        LayoutSlot(id: 'hl3-2', x: 0.58, y: 0.5, width: 0.42, height: 0.5),
      ],
    ),
    const LayoutTemplate(
      id: '3-hero-top',
      name: 'Monograph Header',
      category: LayoutCategory.three,
      style: LayoutStyle.asymmetrical,
      slots: [
        LayoutSlot(id: 'ht3-0', x: 0, y: 0, width: 1, height: 0.56),
        LayoutSlot(id: 'ht3-1', x: 0, y: 0.56, width: 0.5, height: 0.44),
        LayoutSlot(id: 'ht3-2', x: 0.5, y: 0.56, width: 0.5, height: 0.44),
      ],
    ),
    LayoutTemplate(
      id: '4-grid-sym',
      name: 'Classic 2 x 2 Grid',
      category: LayoutCategory.four,
      style: LayoutStyle.symmetrical,
      slots: buildGrid(2, 2, 'g4'),
    ),
    const LayoutTemplate(
      id: '4-hero-sidebar',
      name: 'Gallery Sidebar',
      category: LayoutCategory.four,
      style: LayoutStyle.asymmetrical,
      slots: [
        LayoutSlot(id: 'gs4-0', x: 0, y: 0, width: 0.66, height: 1),
        LayoutSlot(id: 'gs4-1', x: 0.66, y: 0, width: 0.34, height: 1 / 3),
        LayoutSlot(id: 'gs4-2', x: 0.66, y: 1 / 3, width: 0.34, height: 1 / 3),
        LayoutSlot(id: 'gs4-3', x: 0.66, y: 2 / 3, width: 0.34, height: 1 / 3),
      ],
    ),
    LayoutTemplate(
      id: '4-vertical-strips',
      name: 'Quad Columns',
      category: LayoutCategory.four,
      style: LayoutStyle.vertical,
      slots: buildGrid(4, 1, 'vs4'),
    ),
    LayoutTemplate(
      id: '4-filmstrip-v',
      name: 'Cinema Filmstrip',
      category: LayoutCategory.four,
      style: LayoutStyle.horizontal,
      slots: buildGrid(1, 4, 'fs4'),
    ),
    const LayoutTemplate(
      id: '4-magazine-asym',
      name: 'Meowoirs Spread',
      category: LayoutCategory.four,
      style: LayoutStyle.asymmetrical,
      slots: [
        LayoutSlot(id: 'ms4-0', x: 0, y: 0, width: 0.56, height: 0.58),
        LayoutSlot(id: 'ms4-1', x: 0.56, y: 0, width: 0.44, height: 0.42),
        LayoutSlot(id: 'ms4-2', x: 0, y: 0.58, width: 0.44, height: 0.42),
        LayoutSlot(id: 'ms4-3', x: 0.44, y: 0.42, width: 0.56, height: 0.58),
      ],
    ),
    LayoutTemplate(
      id: '6-grid-2x3',
      name: 'Contact Sheet 2 x 3',
      category: LayoutCategory.six,
      style: LayoutStyle.symmetrical,
      slots: buildGrid(2, 3, 'g6a'),
    ),
    LayoutTemplate(
      id: '6-grid-3x2',
      name: 'Contact Sheet 3 x 2',
      category: LayoutCategory.six,
      style: LayoutStyle.symmetrical,
      slots: buildGrid(3, 2, 'g6b'),
    ),
    const LayoutTemplate(
      id: '6-bento-editorial',
      name: 'Bento Archive',
      category: LayoutCategory.six,
      style: LayoutStyle.asymmetrical,
      slots: [
        LayoutSlot(id: 'be6-0', x: 0, y: 0, width: 0.5, height: 0.5),
        LayoutSlot(id: 'be6-1', x: 0.5, y: 0, width: 0.25, height: 0.25),
        LayoutSlot(id: 'be6-2', x: 0.75, y: 0, width: 0.25, height: 0.25),
        LayoutSlot(id: 'be6-3', x: 0.5, y: 0.25, width: 0.5, height: 0.25),
        LayoutSlot(id: 'be6-4', x: 0, y: 0.5, width: 0.35, height: 0.5),
        LayoutSlot(id: 'be6-5', x: 0.35, y: 0.5, width: 0.65, height: 0.5),
      ],
    ),
    LayoutTemplate(
      id: '9-grid-3x3',
      name: 'Archive 3 x 3',
      category: LayoutCategory.nine,
      style: LayoutStyle.symmetrical,
      slots: buildGrid(3, 3, 'g9'),
    ),
    const LayoutTemplate(
      id: '9-mosaic',
      name: 'Curated Mosaic',
      category: LayoutCategory.nine,
      style: LayoutStyle.asymmetrical,
      slots: [
        LayoutSlot(id: 'm9-0', x: 0, y: 0, width: 0.5, height: 0.4),
        LayoutSlot(id: 'm9-1', x: 0.5, y: 0, width: 0.25, height: 0.2),
        LayoutSlot(id: 'm9-2', x: 0.75, y: 0, width: 0.25, height: 0.2),
        LayoutSlot(id: 'm9-3', x: 0.5, y: 0.2, width: 0.5, height: 0.2),
        LayoutSlot(id: 'm9-4', x: 0, y: 0.4, width: 1 / 3, height: 0.3),
        LayoutSlot(id: 'm9-5', x: 1 / 3, y: 0.4, width: 1 / 3, height: 0.3),
        LayoutSlot(id: 'm9-6', x: 2 / 3, y: 0.4, width: 1 / 3, height: 0.3),
        LayoutSlot(id: 'm9-7', x: 0, y: 0.7, width: 0.5, height: 0.3),
        LayoutSlot(id: 'm9-8', x: 0.5, y: 0.7, width: 0.5, height: 0.3),
      ],
    ),
    const LayoutTemplate(
      id: 'freeform-scrapbook',
      name: 'Freeform Scrapbook',
      category: LayoutCategory.freeform,
      style: LayoutStyle.freeform,
      slots: [
        LayoutSlot(
          id: 'ff-0',
          x: 0.06,
          y: 0.07,
          width: 0.52,
          height: 0.44,
          rotation: -3,
        ),
        LayoutSlot(
          id: 'ff-1',
          x: 0.44,
          y: 0.14,
          width: 0.48,
          height: 0.42,
          rotation: 4,
        ),
        LayoutSlot(
          id: 'ff-2',
          x: 0.09,
          y: 0.48,
          width: 0.46,
          height: 0.43,
          rotation: 2.5,
        ),
        LayoutSlot(
          id: 'ff-3',
          x: 0.47,
          y: 0.52,
          width: 0.46,
          height: 0.41,
          rotation: -2,
        ),
      ],
    ),
    const LayoutTemplate(
      id: 'freeform-blank',
      name: 'Open Studio Canvas',
      category: LayoutCategory.freeform,
      style: LayoutStyle.freeform,
      slots: [],
    ),
  ];

  static LayoutTemplate byId(String id) {
    return templates.firstWhere(
      (t) => t.id == id,
      orElse: () => templates.first,
    );
  }

  /// Compute exact pixel bounds inside [canvasSize] with zero unexpected outer margins.
  static Rect computeSlotRect({
    required double x,
    required double y,
    required double width,
    required double height,
    required Size canvasSize,
    required double canvasBorderThickness,
    required double photoSpacing,
    required bool isFreeform,
  }) {
    final pad = canvasBorderThickness.clamp(
      0.0,
      canvasSize.shortestSide * 0.25,
    );
    final innerW = (canvasSize.width - pad * 2).clamp(10.0, canvasSize.width);
    final innerH = (canvasSize.height - pad * 2).clamp(10.0, canvasSize.height);

    if (isFreeform) {
      return Rect.fromLTWH(
        pad + x * innerW,
        pad + y * innerH,
        (width * innerW).clamp(20.0, innerW),
        (height * innerH).clamp(20.0, innerH),
      );
    }

    final halfGap = (photoSpacing / 2).clamp(0.0, 100.0);
    final rawX = pad + x * innerW;
    final rawY = pad + y * innerH;
    final rawW = width * innerW;
    final rawH = height * innerH;

    final leftInset = x > 0.001 ? halfGap : 0.0;
    final rightInset = (x + width) < 0.999 ? halfGap : 0.0;
    final topInset = y > 0.001 ? halfGap : 0.0;
    final bottomInset = (y + height) < 0.999 ? halfGap : 0.0;

    return Rect.fromLTWH(
      rawX + leftInset,
      rawY + topInset,
      (rawW - leftInset - rightInset).clamp(16.0, innerW),
      (rawH - topInset - bottomInset).clamp(16.0, innerH),
    );
  }
}
