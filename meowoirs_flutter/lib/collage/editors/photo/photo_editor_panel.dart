import 'package:flutter/material.dart';

import '../../../domain/early_access/collage_access_policy.dart';
import '../../controllers/collage_controller.dart';
import '../../core/collage_l10n.dart';
import '../../core/collage_types.dart';
import '../../models/collage_layer.dart';
import '../../theme/collage_theme.dart';

class PhotoEditorPanel extends StatelessWidget {
  const PhotoEditorPanel({
    super.key,
    required this.controller,
    required this.onPickPhotos,
    this.onPickFromMemories,
    this.onReplacePhoto,
    this.onReplaceFromMemories,
  });

  final CollageController controller;
  final VoidCallback onPickPhotos;
  final VoidCallback? onPickFromMemories;
  final VoidCallback? onReplacePhoto;
  final VoidCallback? onReplaceFromMemories;

  @override
  Widget build(BuildContext context) {
    final l10n = collageL10n(context);
    final selected = controller.state.selectedLayer;
    final photo = selected is PhotoLayer ? selected : null;
    final photoLayers = controller.state.layers
        .whereType<PhotoLayer>()
        .toList();

    if (controller.isFreeLimitedMode) {
      final activePhoto = photo ?? photoLayers.firstOrNull;
      return ListView(
        padding: const EdgeInsets.all(14),
        children: [
          if (photoLayers.length > 1) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < photoLayers.length; i++)
                  ChoiceChip(
                    key: Key('collage_free_slot_chip_$i'),
                    label: Text('${l10n?.collageUiPhotos ?? 'Photo'} ${i + 1}'),
                    selected: activePhoto?.id == photoLayers[i].id,
                    onSelected: (_) =>
                        controller.selectLayer(photoLayers[i].id),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (activePhoto != null && onReplacePhoto != null)
                FilledButton.icon(
                  key: const Key('collage_free_replace_photo_button'),
                  onPressed: () {
                    controller.selectLayer(activePhoto.id);
                    onReplacePhoto!();
                  },
                  icon: const Icon(Icons.photo_camera_back_outlined, size: 18),
                  label: Text(l10n?.collageUiReplace ?? 'Replace'),
                ),
              if (activePhoto != null && onReplaceFromMemories != null)
                OutlinedButton.icon(
                  key: const Key('collage_free_replace_memory_button'),
                  onPressed: () {
                    controller.selectLayer(activePhoto.id);
                    onReplaceFromMemories!();
                  },
                  icon: const Icon(Icons.auto_stories_outlined, size: 18),
                  label: Text(l10n?.collageUiMemories ?? 'Memories'),
                ),
              _LockedToolChip(
                key: const Key('collage_locked_add_photos_button'),
                label: l10n?.collageUiAddPhotos ?? 'Add Photos',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.addFreeformPhoto,
                ),
              ),
              _LockedToolChip(
                key: const Key('collage_locked_swap_button'),
                label: l10n?.collageUiSwap ?? 'Swap',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.photoTransform,
                ),
              ),
              _LockedToolChip(
                key: const Key('collage_locked_remove_photo_button'),
                label: l10n?.collageUiRemove ?? 'Remove',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.photoDelete,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _LockedToolChip(
                key: const Key('collage_locked_fit_mode'),
                label: l10n?.collageUiCover ?? 'Cover',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.photoTransform,
                ),
              ),
              _LockedToolChip(
                key: const Key('collage_locked_zoom_control'),
                label: l10n?.collageUiZoom ?? 'Zoom',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.photoTransform,
                ),
              ),
              _LockedToolChip(
                key: const Key('collage_locked_rotate_control'),
                label: l10n?.collageUiRotate ?? 'Rotate',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.photoTransform,
                ),
              ),
              _LockedToolChip(
                key: const Key('collage_locked_crop_control'),
                label: l10n?.collageUiCropTop ?? 'Crop',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.photoCrop,
                ),
              ),
              _LockedToolChip(
                key: const Key('collage_locked_filters_control'),
                label: l10n?.collageUiBrightness ?? 'Brightness',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.photoFilters,
                ),
              ),
              _LockedToolChip(
                key: const Key('collage_locked_contrast_control'),
                label: l10n?.collageUiContrast ?? 'Contrast',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.photoFilters,
                ),
              ),
              _LockedToolChip(
                key: const Key('collage_locked_saturation_control'),
                label: l10n?.collageUiSaturation ?? 'Saturation',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.photoFilters,
                ),
              ),
              _LockedToolChip(
                key: const Key('collage_locked_warmth_control'),
                label: l10n?.collageUiWarmth ?? 'Warmth',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.photoFilters,
                ),
              ),
              _LockedToolChip(
                key: const Key('collage_locked_vignette_control'),
                label: l10n?.collageUiVignette ?? 'Vignette',
                onTap: () => controller.requestFeature(
                  CollageEditorFeature.photoFilters,
                ),
              ),
            ],
          ),
        ],
      );
    }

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

class _LockedToolChip extends StatelessWidget {
  const _LockedToolChip({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white70,
        side: BorderSide(color: CollageTheme.accent.withValues(alpha: 0.45)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        visualDensity: VisualDensity.compact,
      ),
      icon: const Icon(
        Icons.lock_rounded,
        size: 14,
        color: CollageTheme.accent,
      ),
      label: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}
