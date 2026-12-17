import 'package:flutter/material.dart';

import '../../controllers/collage_controller.dart';
import '../../core/collage_l10n.dart';

class BorderEditorPanel extends StatelessWidget {
  const BorderEditorPanel({super.key, required this.controller});
  final CollageController controller;

  static const _borderColors = <Color>[
    Color(0xFFF5F2EB),
    Color(0xFFFFFFFF),
    Color(0xFF141518),
    Color(0xFF24332C),
    Color(0xFFE5A93C),
    Color(0xFF8B2E2E),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = collageL10n(context);
    final border = controller.state.border;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _BorderSlider(
          label: l10n?.collageUiCanvasMargin ?? 'Canvas Margin',
          value: border.canvasBorderThickness,
          max: 100,
          onChangeStart: (_) => controller.beginHistoryBatch(),
          onChanged: (v) => controller.updateBorderConfig(
            border.copyWith(canvasBorderThickness: v),
            recordHistory: false,
          ),
          onChangeEnd: (_) => controller.commitHistoryBatch(),
        ),
        _BorderSlider(
          label: l10n?.collageUiPhotoSpacing ?? 'Photo Spacing',
          value: border.photoSpacing,
          max: 64,
          onChangeStart: (_) => controller.beginHistoryBatch(),
          onChanged: (v) => controller.updateBorderConfig(
            border.copyWith(photoSpacing: v),
            recordHistory: false,
          ),
          onChangeEnd: (_) => controller.commitHistoryBatch(),
        ),
        _BorderSlider(
          label: l10n?.collageUiPhotoBorder ?? 'Photo Border',
          value: border.photoBorderThickness,
          max: 24,
          onChangeStart: (_) => controller.beginHistoryBatch(),
          onChanged: (v) => controller.updateBorderConfig(
            border.copyWith(photoBorderThickness: v),
            recordHistory: false,
          ),
          onChangeEnd: (_) => controller.commitHistoryBatch(),
        ),
        _BorderSlider(
          label: l10n?.collageUiCornerRadius ?? 'Corner Radius',
          value: border.cornerRadii.topLeft,
          max: 60,
          onChangeStart: (_) => controller.beginHistoryBatch(),
          onChanged: (v) => controller.updateBorderConfig(
            border.copyWith(
              cornerRadii: border.cornerRadii.copyWith(
                topLeft: v,
                topRight: v,
                bottomRight: v,
                bottomLeft: v,
              ),
            ),
            recordHistory: false,
          ),
          onChangeEnd: (_) => controller.commitHistoryBatch(),
        ),
        const SizedBox(height: 8),
        const Text(
          'Photo Border Color',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            for (final color in _borderColors)
              GestureDetector(
                onTap: () => controller.updateBorderConfig(
                  border.copyWith(photoBorderColor: color),
                ),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: border.photoBorderColor == color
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
    );
  }
}

class _BorderSlider extends StatelessWidget {
  const _BorderSlider({
    required this.label,
    required this.value,
    required this.max,
    this.onChangeStart,
    required this.onChanged,
    this.onChangeEnd,
  });

  final String label;
  final double value;
  final double max;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 104,
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(0, max),
            min: 0,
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
