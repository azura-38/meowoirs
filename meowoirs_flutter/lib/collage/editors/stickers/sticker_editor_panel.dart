import 'package:flutter/material.dart';

import '../../controllers/collage_controller.dart';
import '../../core/collage_l10n.dart';
import '../../core/collage_types.dart';
import '../../models/collage_layer.dart';

class StickerEditorPanel extends StatelessWidget {
  const StickerEditorPanel({super.key, required this.controller});
  final CollageController controller;

  static const _emojis = [
    '🐾',
    '🐈',
    '✨',
    '🌿',
    '☕',
    '🎞️',
    '📷',
    '🌙',
    '☀️',
    '🌸',
  ];

  static const _shapeColors = <Color>[
    Color(0xFFE5A93C),
    Color(0xFFF5F4F0),
    Color(0xFF18181B),
    Color(0xFF24332C),
    Color(0xFF8B2E2E),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = collageL10n(context);
    final selected = controller.state.selectedLayer;
    final blendTarget = (selected is StickerLayer || selected is ShapeLayer)
        ? selected
        : null;
    final shapeTarget = selected is ShapeLayer ? selected : null;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Text(
          l10n?.collageUiEmojiStickers ?? 'Emoji Stickers',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final emoji in _emojis)
              ActionChip(
                label: Text(emoji, style: const TextStyle(fontSize: 20)),
                onPressed: () =>
                    controller.addStickerLayer(isEmoji: true, value: emoji),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n?.collageUiShapes ?? 'Shapes',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kind in ShapeKind.values)
              OutlinedButton(
                onPressed: () => controller.addShapeLayer(kind),
                child: Text(kind.name),
              ),
          ],
        ),
        if (shapeTarget != null) ...[
          const SizedBox(height: 12),
          Text(
            l10n?.collageUiShapeColor ?? 'Shape Color',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final color in _shapeColors)
                GestureDetector(
                  onTap: () => controller.updateShapeLayer(
                    shapeTarget.id,
                    (s) => s.copyWith(fillColor: color),
                  ),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: shapeTarget.fillColor == color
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
        if (blendTarget != null) ...[
          const SizedBox(height: 14),
          Text(
            l10n?.collageUiOverlayBlendMode ?? 'Blend Mode',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final mode in LayerBlendMode.values)
                ChoiceChip(
                  label: Text(mode.label, style: const TextStyle(fontSize: 12)),
                  selected: blendTarget.blendMode == mode,
                  onSelected: (_) =>
                      controller.updateLayerBlendMode(blendTarget.id, mode),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n?.collageUiLayerOrder ?? 'Layer Order & Actions',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              OutlinedButton(
                onPressed: () => controller.reorderLayer(
                  blendTarget.id,
                  LayerOrderDirection.front,
                ),
                child: Text(l10n?.collageUiFront ?? 'Front'),
              ),
              OutlinedButton(
                onPressed: () => controller.reorderLayer(
                  blendTarget.id,
                  LayerOrderDirection.forward,
                ),
                child: Text(l10n?.collageUiForward ?? 'Forward'),
              ),
              OutlinedButton(
                onPressed: () => controller.reorderLayer(
                  blendTarget.id,
                  LayerOrderDirection.backward,
                ),
                child: Text(l10n?.collageUiBackward ?? 'Backward'),
              ),
              OutlinedButton(
                onPressed: () => controller.reorderLayer(
                  blendTarget.id,
                  LayerOrderDirection.back,
                ),
                child: Text(l10n?.collageUiBack ?? 'Back'),
              ),
              OutlinedButton(
                onPressed: () => controller.duplicateLayer(blendTarget.id),
                child: Text(l10n?.collageUiDuplicate ?? 'Duplicate'),
              ),
              OutlinedButton(
                onPressed: () => controller.deleteLayer(blendTarget.id),
                child: Text(l10n?.collageUiDelete ?? 'Delete'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
