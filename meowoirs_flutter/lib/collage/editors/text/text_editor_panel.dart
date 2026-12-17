import 'package:flutter/material.dart';

import '../../controllers/collage_controller.dart';
import '../../core/collage_l10n.dart';
import '../../core/collage_types.dart';
import '../../models/collage_layer.dart';

class TextEditorPanel extends StatefulWidget {
  const TextEditorPanel({super.key, required this.controller});
  final CollageController controller;

  @override
  State<TextEditorPanel> createState() => _TextEditorPanelState();
}

class _TextEditorPanelState extends State<TextEditorPanel> {
  static const _fonts = <String>[
    'Fraunces',
    'Plus Jakarta Sans',
    'serif',
    'sans-serif',
    'monospace',
  ];

  static const _textColors = <Color>[
    Color(0xFF18181B),
    Color(0xFFF5F4F0),
    Color(0xFFE5A93C),
    Color(0xFF24332C),
    Color(0xFF8B2E2E),
    Color(0xFF1F3A5F),
  ];

  static const _bgColors = <Color>[
    Color(0xE0F5F2EB),
    Color(0xCC111214),
    Color(0xDDE5A93C),
    Color(0x00000000),
  ];

  late final TextEditingController _textController;
  String? _activeLayerId;
  bool _syncingFromModel = false;

  TextLayer? get _selectedTextLayer {
    final selected = widget.controller.state.selectedLayer;
    return selected is TextLayer ? selected : null;
  }

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    widget.controller.addListener(_syncControllerFromModel);
    _syncControllerFromModel();
  }

  @override
  void didUpdateWidget(covariant TextEditorPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncControllerFromModel);
      widget.controller.addListener(_syncControllerFromModel);
    }
    _syncControllerFromModel();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncControllerFromModel);
    _textController.dispose();
    super.dispose();
  }

  void _syncControllerFromModel() {
    final layer = _selectedTextLayer;
    final nextId = layer?.id;
    final nextText = layer?.text ?? '';
    final sameLayer = nextId == _activeLayerId;
    if (sameLayer && nextText == _textController.text) {
      return;
    }

    _activeLayerId = nextId;
    _syncingFromModel = true;
    try {
      final prevSelection = _textController.selection;
      final clampedOffset = sameLayer && prevSelection.isValid
          ? prevSelection.baseOffset.clamp(0, nextText.length)
          : nextText.length;
      _textController.value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: clampedOffset),
      );
    } finally {
      _syncingFromModel = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final l10n = collageL10n(context);
        final selected = controller.state.selectedLayer;
        final textLayer = selected is TextLayer ? selected : null;

        return ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Row(
              children: [
                FilledButton.icon(
                  onPressed: () => controller.addTextLayer(),
                  icon: const Icon(Icons.title, size: 18),
                  label: Text(l10n?.collageUiAddText ?? 'Add Text'),
                ),
                const SizedBox(width: 8),
                if (textLayer != null) ...[
                  OutlinedButton(
                    onPressed: () => controller.duplicateLayer(textLayer.id),
                    child: Text(l10n?.collageUiDuplicate ?? 'Duplicate'),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => controller.deleteLayer(textLayer.id),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ],
            ),
            if (textLayer != null) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _textController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n?.collageUiTextContentLabel ?? 'Multilingual Text (Unicode supported)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  if (_syncingFromModel) return;
                  controller.updateTextLayer(
                    textLayer.id,
                    (t) => t.copyWith(text: val),
                  );
                },
              ),
              const SizedBox(height: 10),
              Text(
                l10n?.collageUiFont ?? 'Font',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final font in _fonts)
                    ChoiceChip(
                      label: Text(font, style: const TextStyle(fontSize: 12)),
                      selected: textLayer.fontFamily == font,
                      onSelected: (_) => controller.updateTextLayer(
                        textLayer.id,
                        (t) => t.copyWith(fontFamily: font),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: Text(l10n?.collageUiBold ?? 'Bold'),
                    selected: textLayer.bold,
                    onSelected: (v) => controller.updateTextLayer(
                      textLayer.id,
                      (t) => t.copyWith(bold: v),
                    ),
                  ),
                  FilterChip(
                    label: Text(l10n?.collageUiItalic ?? 'Italic'),
                    selected: textLayer.italic,
                    onSelected: (v) => controller.updateTextLayer(
                      textLayer.id,
                      (t) => t.copyWith(italic: v),
                    ),
                  ),
                  ChoiceChip(
                    label: Text(l10n?.collageUiAlignLeft ?? 'Left'),
                    selected: textLayer.alignment == TextAlign.left,
                    onSelected: (_) => controller.updateTextLayer(
                      textLayer.id,
                      (t) => t.copyWith(alignment: TextAlign.left),
                    ),
                  ),
                  ChoiceChip(
                    label: Text(l10n?.collageUiAlignCenter ?? 'Center'),
                    selected: textLayer.alignment == TextAlign.center,
                    onSelected: (_) => controller.updateTextLayer(
                      textLayer.id,
                      (t) => t.copyWith(alignment: TextAlign.center),
                    ),
                  ),
                  ChoiceChip(
                    label: Text(l10n?.collageUiAlignRight ?? 'Right'),
                    selected: textLayer.alignment == TextAlign.right,
                    onSelected: (_) => controller.updateTextLayer(
                      textLayer.id,
                      (t) => t.copyWith(alignment: TextAlign.right),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                l10n?.collageUiTextCardColors ?? 'Text & Card Colors',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in _textColors)
                    _ColorSwatchDot(
                      color: c,
                      selected: textLayer.color == c,
                      onTap: () => controller.updateTextLayer(
                        textLayer.id,
                        (t) => t.copyWith(color: c),
                      ),
                    ),
                  const SizedBox(width: 8),
                  for (final bg in _bgColors)
                    _ColorSwatchDot(
                      color: bg,
                      selected: textLayer.backgroundColor == bg,
                      label: bg.a == 0 ? 'Ø' : null,
                      onTap: () => controller.updateTextLayer(
                        textLayer.id,
                        (t) => t.copyWith(backgroundColor: bg),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                l10n?.collageUiBlendMode ?? 'Blend Mode',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final mode in LayerBlendMode.values)
                    ChoiceChip(
                      label: Text(
                        mode.label,
                        style: const TextStyle(fontSize: 12),
                      ),
                      selected: textLayer.blendMode == mode,
                      onSelected: (_) =>
                          controller.updateLayerBlendMode(textLayer.id, mode),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  SizedBox(
                    width: 82,
                    child: Text(l10n?.collageUiSize ?? 'Size', style: const TextStyle(fontSize: 12)),
                  ),
                  Expanded(
                    child: Slider(
                      value: textLayer.fontSize.clamp(16, 140),
                      min: 16,
                      max: 140,
                      onChangeStart: (_) => controller.beginHistoryBatch(),
                      onChanged: (v) => controller.updateTextLayer(
                        textLayer.id,
                        (t) => t.copyWith(fontSize: v),
                        recordHistory: false,
                      ),
                      onChangeEnd: (_) => controller.commitHistoryBatch(),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  SizedBox(
                    width: 82,
                    child: Text(l10n?.collageUiShadow ?? 'Shadow', style: const TextStyle(fontSize: 12)),
                  ),
                  Expanded(
                    child: Slider(
                      value: textLayer.shadowBlur.clamp(0, 24),
                      min: 0,
                      max: 24,
                      onChangeStart: (_) => controller.beginHistoryBatch(),
                      onChanged: (v) => controller.updateTextLayer(
                        textLayer.id,
                        (t) => t.copyWith(shadowBlur: v),
                        recordHistory: false,
                      ),
                      onChangeEnd: (_) => controller.commitHistoryBatch(),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  SizedBox(
                    width: 82,
                    child: Text(l10n?.collageUiOutline ?? 'Outline', style: const TextStyle(fontSize: 12)),
                  ),
                  Expanded(
                    child: Slider(
                      value: textLayer.outlineWidth.clamp(0, 12),
                      min: 0,
                      max: 12,
                      onChangeStart: (_) => controller.beginHistoryBatch(),
                      onChanged: (v) => controller.updateTextLayer(
                        textLayer.id,
                        (t) => t.copyWith(outlineWidth: v),
                        recordHistory: false,
                      ),
                      onChangeEnd: (_) => controller.commitHistoryBatch(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n?.collageUiOutlineColor ?? 'Outline Color',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final c in _textColors)
                    _ColorSwatchDot(
                      color: c,
                      selected: textLayer.outlineColor == c,
                      onTap: () => controller.updateTextLayer(
                        textLayer.id,
                        (t) => t.copyWith(outlineColor: c),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => controller.reorderLayer(
                      textLayer.id,
                      LayerOrderDirection.front,
                    ),
                    icon: const Icon(Icons.flip_to_front, size: 16),
                    label: Text(l10n?.collageUiFront ?? 'Front'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => controller.reorderLayer(
                      textLayer.id,
                      LayerOrderDirection.back,
                    ),
                    icon: const Icon(Icons.flip_to_back, size: 16),
                    label: Text(l10n?.collageUiBack ?? 'Back'),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ColorSwatchDot extends StatelessWidget {
  const _ColorSwatchDot({
    required this.color,
    required this.selected,
    required this.onTap,
    this.label,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? const Color(0xFFE5A93C) : Colors.white24,
            width: 2,
          ),
        ),
        child: label != null
            ? Text(
                label!,
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              )
            : null,
      ),
    );
  }
}
