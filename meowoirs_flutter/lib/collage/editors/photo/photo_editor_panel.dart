import 'package:flutter/material.dart';

import '../../controllers/collage_controller.dart';
import '../../core/collage_l10n.dart';
import '../../core/collage_types.dart';
import '../../models/collage_layer.dart';

class PhotoEditorPanel extends StatelessWidget {
  const PhotoEditorPanel({
    super.key,
    required this.controller,
    required this.onPickPhotos,
    this.onPickFromMemories,
    this.onReplacePhoto,
  });

  final CollageController controller;
  final VoidCallback onPickPhotos;
  final VoidCallback? onPickFromMemories;
  final VoidCallback? onReplacePhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = collageL10n(context);
    final selected = controller.state.selectedLayer;
    final photo = selected is PhotoLayer ? selected : null;
    final photoLayers = controller.state.layers
        .whereType<PhotoLayer>()
        .toList();
    final otherSwappable = photo == null
        ? const <PhotoLayer>[]
        : photoLayers.where((p) => p.id != photo.id).toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: onPickPhotos,
              icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
              label: Text(l10n?.collageUiAddPhotos ?? 'Add Photos'),
            ),
            if (onPickFromMemories != null)
              OutlinedButton.icon(
                onPressed: onPickFromMemories,
                icon: const Icon(Icons.auto_stories_outlined, size: 18),
                label: Text(l10n?.collageUiMemories ?? 'Memories'),
              ),
            if (photo != null && onReplacePhoto != null)
              OutlinedButton.icon(
                onPressed: onReplacePhoto,
                icon: const Icon(Icons.photo_camera_back_outlined, size: 18),
                label: Text(l10n?.collageUiReplace ?? 'Replace'),
              ),
            if (photo != null && otherSwappable.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () {
                  final currentIdx = photoLayers.indexWhere(
                    (p) => p.id == photo.id,
                  );
                  final nextLayer =
                      photoLayers[(currentIdx + 1) % photoLayers.length];
                  controller.swapPhotos(photo.id, nextLayer.id);
                },
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: Text(l10n?.collageUiSwap ?? 'Swap'),
              ),
            if (photo != null && photo.hasPhoto)
              OutlinedButton.icon(
                onPressed: () => controller.deleteLayer(photo.id),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(l10n?.collageUiRemove ?? 'Remove'),
              ),
          ],
        ),
        if (photo != null && photo.hasPhoto) ...[
          const SizedBox(height: 12),
          SegmentedButton<ImageFitMode>(
            segments: [
              ButtonSegment(value: ImageFitMode.cover, label: Text(l10n?.collageUiCover ?? 'Cover')),
              ButtonSegment(
                value: ImageFitMode.contain,
                label: Text(l10n?.collageUiContain ?? 'Contain'),
              ),
              ButtonSegment(value: ImageFitMode.fill, label: Text(l10n?.collageUiFill ?? 'Fill')),
            ],
            selected: {photo.fitMode},
            onSelectionChanged: (sel) => controller.updatePhotoLayer(
              photo.id,
              (p) => p.copyWith(fitMode: sel.first),
            ),
          ),
          _SliderRow(
            label: l10n?.collageUiZoom ?? 'Zoom',
            value: photo.zoom,
            min: 1.0,
            max: 3.0,
            onChangeStart: (_) => controller.beginHistoryBatch(),
            onChanged: (v) => controller.updatePhotoLayer(
              photo.id,
              (p) => p.copyWith(zoom: v),
              recordHistory: false,
            ),
            onChangeEnd: (_) => controller.commitHistoryBatch(),
          ),
          _SliderRow(
            label: l10n?.collageUiRotate ?? 'Rotate',
            value: photo.imageRotation,
            min: -180,
            max: 180,
            onChangeStart: (_) => controller.beginHistoryBatch(),
            onChanged: (v) => controller.updatePhotoLayer(
              photo.id,
              (p) => p.copyWith(imageRotation: v),
              recordHistory: false,
            ),
            onChangeEnd: (_) => controller.commitHistoryBatch(),
          ),
          _SliderRow(
            label: l10n?.collageUiCropTop ?? 'Crop Top',
            value: photo.crop.top,
            min: 0.0,
            max: 0.4,
            onChangeStart: (_) => controller.beginHistoryBatch(),
            onChanged: (v) => controller.updatePhotoLayer(
              photo.id,
              (p) => p.copyWith(crop: p.crop.copyWith(top: v)),
              recordHistory: false,
            ),
            onChangeEnd: (_) => controller.commitHistoryBatch(),
          ),
          _SliderRow(
            label: l10n?.collageUiCropBottom ?? 'Crop Bottom',
            value: photo.crop.bottom,
            min: 0.0,
            max: 0.4,
            onChangeStart: (_) => controller.beginHistoryBatch(),
            onChanged: (v) => controller.updatePhotoLayer(
              photo.id,
              (p) => p.copyWith(crop: p.crop.copyWith(bottom: v)),
              recordHistory: false,
            ),
            onChangeEnd: (_) => controller.commitHistoryBatch(),
          ),
          _SliderRow(
            label: l10n?.collageUiCropLeft ?? 'Crop Left',
            value: photo.crop.left,
            min: 0.0,
            max: 0.4,
            onChangeStart: (_) => controller.beginHistoryBatch(),
            onChanged: (v) => controller.updatePhotoLayer(
              photo.id,
              (p) => p.copyWith(crop: p.crop.copyWith(left: v)),
              recordHistory: false,
            ),
            onChangeEnd: (_) => controller.commitHistoryBatch(),
          ),
          _SliderRow(
            label: l10n?.collageUiCropRight ?? 'Crop Right',
            value: photo.crop.right,
            min: 0.0,
            max: 0.4,
            onChangeStart: (_) => controller.beginHistoryBatch(),
            onChanged: (v) => controller.updatePhotoLayer(
              photo.id,
              (p) => p.copyWith(crop: p.crop.copyWith(right: v)),
              recordHistory: false,
            ),
            onChangeEnd: (_) => controller.commitHistoryBatch(),
          ),
          _SliderRow(
            label: l10n?.collageUiBrightness ?? 'Brightness',
            value: photo.adjustments.brightness,
            min: 0.5,
            max: 1.5,
            onChangeStart: (_) => controller.beginHistoryBatch(),
            onChanged: (v) => controller.updatePhotoLayer(
              photo.id,
              (p) => p.copyWith(
                adjustments: p.adjustments.copyWith(brightness: v),
              ),
              recordHistory: false,
            ),
            onChangeEnd: (_) => controller.commitHistoryBatch(),
          ),
          _SliderRow(
            label: l10n?.collageUiContrast ?? 'Contrast',
            value: photo.adjustments.contrast,
            min: 0.5,
            max: 1.5,
            onChangeStart: (_) => controller.beginHistoryBatch(),
            onChanged: (v) => controller.updatePhotoLayer(
              photo.id,
              (p) =>
                  p.copyWith(adjustments: p.adjustments.copyWith(contrast: v)),
              recordHistory: false,
            ),
            onChangeEnd: (_) => controller.commitHistoryBatch(),
          ),
          _SliderRow(
            label: l10n?.collageUiSaturation ?? 'Saturation',
            value: photo.adjustments.saturation,
            min: 0.0,
            max: 2.0,
            onChangeStart: (_) => controller.beginHistoryBatch(),
            onChanged: (v) => controller.updatePhotoLayer(
              photo.id,
              (p) => p.copyWith(
                adjustments: p.adjustments.copyWith(saturation: v),
              ),
              recordHistory: false,
            ),
            onChangeEnd: (_) => controller.commitHistoryBatch(),
          ),
          _SliderRow(
            label: l10n?.collageUiWarmth ?? 'Warmth',
            value: photo.adjustments.warmth,
            min: -1.0,
            max: 1.0,
            onChangeStart: (_) => controller.beginHistoryBatch(),
            onChanged: (v) => controller.updatePhotoLayer(
              photo.id,
              (p) => p.copyWith(adjustments: p.adjustments.copyWith(warmth: v)),
              recordHistory: false,
            ),
            onChangeEnd: (_) => controller.commitHistoryBatch(),
          ),
          _SliderRow(
            label: l10n?.collageUiVignette ?? 'Vignette',
            value: photo.adjustments.vignette,
            min: 0.0,
            max: 1.0,
            onChangeStart: (_) => controller.beginHistoryBatch(),
            onChanged: (v) => controller.updatePhotoLayer(
              photo.id,
              (p) =>
                  p.copyWith(adjustments: p.adjustments.copyWith(vignette: v)),
              recordHistory: false,
            ),
            onChangeEnd: (_) => controller.commitHistoryBatch(),
          ),
        ],
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.onChangeStart,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 82,
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChangeStart: onChangeStart,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
      ],
    );
  }
}
