import 'package:flutter/material.dart';

import '../../controllers/collage_controller.dart';
import '../../core/collage_l10n.dart';
import '../../core/collage_types.dart';

class BackgroundEditorPanel extends StatelessWidget {
  const BackgroundEditorPanel({
    super.key,
    required this.controller,
    this.onPickBackgroundImage,
  });

  final CollageController controller;
  final Future<String?> Function()? onPickBackgroundImage;

  static const _swatches = <Color>[
    Color(0xFFF5F2EB),
    Color(0xFFEAE4D8),
    Color(0xFF141518),
    Color(0xFF24332C),
    Color(0xFF232E3D),
    Color(0xFF4A2525),
    Color(0xFFE5A93C),
  ];

  static const _gradientPresets = <({Color start, Color end})>[
    (start: Color(0xFFFAF7F0), end: Color(0xFFE8DFCF)),
    (start: Color(0xFF24332C), end: Color(0xFF111214)),
    (start: Color(0xFF232E3D), end: Color(0xFF4A2525)),
    (start: Color(0xFFF4D9B0), end: Color(0xFFE5A93C)),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = collageL10n(context);
    final bg = controller.state.backgroundLayer;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        SegmentedButton<BackgroundKind>(
          segments: [
            ButtonSegment(value: BackgroundKind.solid, label: Text(l10n?.collageUiSolid ?? 'Solid')),
            ButtonSegment(
              value: BackgroundKind.gradient,
              label: Text(l10n?.collageUiGradient ?? 'Gradient'),
            ),
            ButtonSegment(
              value: BackgroundKind.pattern,
              label: Text(l10n?.collageUiPattern ?? 'Pattern'),
            ),
            ButtonSegment(value: BackgroundKind.image, label: Text(l10n?.collageUiImage ?? 'Image')),
          ],
          selected: {bg.kind},
          onSelectionChanged: (sel) =>
              controller.updateBackground((b) => b.copyWith(kind: sel.first)),
        ),
        const SizedBox(height: 12),
        if (bg.kind == BackgroundKind.solid)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final color in _swatches)
                GestureDetector(
                  onTap: () => controller.updateBackground(
                    (b) => b.copyWith(kind: BackgroundKind.solid, color: color),
                  ),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: bg.color == color
                            ? const Color(0xFFE5A93C)
                            : Colors.white24,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        if (bg.kind == BackgroundKind.gradient) ...[
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final preset in _gradientPresets)
                GestureDetector(
                  onTap: () => controller.updateBackground(
                    (b) => b.copyWith(
                      kind: BackgroundKind.gradient,
                      gradientStart: preset.start,
                      gradientEnd: preset.end,
                    ),
                  ),
                  child: Container(
                    width: 40,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [preset.start, preset.end],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color:
                            bg.gradientStart == preset.start &&
                                bg.gradientEnd == preset.end
                            ? const Color(0xFFE5A93C)
                            : Colors.white24,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 82,
                child: Text(
                  l10n?.collageUiAngle ?? 'Angle',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              Expanded(
                child: Slider(
                  value: bg.gradientAngle.clamp(0, 360),
                  min: 0,
                  max: 360,
                  onChangeStart: (_) => controller.beginHistoryBatch(),
                  onChanged: (v) => controller.updateBackground(
                    (b) => b.copyWith(gradientAngle: v),
                    recordHistory: false,
                  ),
                  onChangeEnd: (_) => controller.commitHistoryBatch(),
                ),
              ),
            ],
          ),
        ],
        if (bg.kind == BackgroundKind.pattern) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kind in PatternKind.values)
                ChoiceChip(
                  label: Text(kind.name, style: const TextStyle(fontSize: 12)),
                  selected: bg.patternKind == kind,
                  onSelected: (_) => controller.updateBackground(
                    (b) => b.copyWith(
                      kind: BackgroundKind.pattern,
                      patternKind: kind,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final color in _swatches)
                GestureDetector(
                  onTap: () => controller.updateBackground(
                    (b) => b.copyWith(
                      kind: BackgroundKind.pattern,
                      patternBgColor: color,
                    ),
                  ),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: bg.patternBgColor == color
                            ? const Color(0xFFE5A93C)
                            : Colors.white24,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (bg.kind == BackgroundKind.image)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: onPickBackgroundImage == null
                    ? null
                    : () async {
                        final path = await onPickBackgroundImage!();
                        if (path != null && path.trim().isNotEmpty) {
                          controller.updateBackground(
                            (b) => b.copyWith(
                              kind: BackgroundKind.image,
                              imagePath: path,
                            ),
                          );
                        }
                      },
                icon: const Icon(Icons.image_outlined, size: 18),
                label: Text(l10n?.collageUiChooseBackgroundPhoto ?? 'Choose Background Photo'),
              ),
              if (bg.imagePath != null || bg.imageBytes != null)
                OutlinedButton(
                  onPressed: () => controller.updateBackground(
                    (b) => b.copyWith(
                      kind: BackgroundKind.solid,
                      clearImage: true,
                    ),
                  ),
                  child: Text(l10n?.collageUiClearImage ?? 'Clear Image'),
                ),
            ],
          ),
      ],
    );
  }
}
