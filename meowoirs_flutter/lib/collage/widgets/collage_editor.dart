import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/early_access/collage_access_policy.dart';
import '../canvas/collage_canvas.dart';
import '../controllers/collage_controller.dart';
import '../core/collage_l10n.dart';
import '../core/collage_types.dart';
import '../editors/background/background_editor_panel.dart';
import '../editors/border/border_editor_panel.dart';
import '../editors/photo/photo_editor_panel.dart';
import '../editors/stickers/sticker_editor_panel.dart';
import '../editors/text/text_editor_panel.dart';
import '../export/collage_exporter.dart';
import '../layouts/layout_model.dart';
import '../models/collage_layer.dart';
import '../models/collage_state.dart';
import '../theme/collage_theme.dart';

enum _EditorTab { layout, photos, text, background, border, stickers, canvas }

/// Public reusable entry point for embedding the MEOWOIRS Collage Editor.
/// Preserves its Material 3 darkroom toolbar, 7-tab panels, and gesture canvas
/// while supporting optional host-app callbacks for persistence, photo picking,
/// and branded/entitlement-aware PNG export.
class CollageEditor extends StatefulWidget {
  const CollageEditor({
    super.key,
    this.initialPhotos = const [],
    this.initialLayoutId = '4-magazine-asym',
    this.initialAspectRatio = CollageAspectRatio.portrait45,
    this.initialStateJson,
    this.controller,
    this.title = 'Meowoirs Studio',
    this.onExport,
    this.onClose,
    this.onPickPhotos,
    this.onPickFromMemories,
    this.onPickBackgroundImage,
    this.onSaveProject,
    this.onExportBoundary,
    this.onDirtyChanged,
    this.extraAppBarActions = const [],
    this.headerBanner,
  });

  final List<CollagePhotoInput> initialPhotos;
  final String initialLayoutId;
  final CollageAspectRatio initialAspectRatio;
  final String? initialStateJson;
  final CollageController? controller;
  final String title;
  final ValueChanged<CollageExportResult>? onExport;
  final VoidCallback? onClose;
  final Future<List<CollagePhotoInput>> Function({bool replaceSingle})?
  onPickPhotos;
  final Future<List<CollagePhotoInput>> Function({bool replaceSingle})?
  onPickFromMemories;
  final Future<String?> Function()? onPickBackgroundImage;
  final Future<void> Function(CollageState state, GlobalKey boundaryKey)?
  onSaveProject;
  final Future<CollageExportResult?> Function(
    CollageState state,
    GlobalKey boundaryKey,
  )?
  onExportBoundary;
  final ValueChanged<bool>? onDirtyChanged;
  final List<Widget> extraAppBarActions;
  final Widget? headerBanner;

  @override
  State<CollageEditor> createState() => _CollageEditorState();
}

class _CollageEditorState extends State<CollageEditor> {
  late final CollageController _controller;
  late final bool _ownsController;
  final GlobalKey _boundaryKey = GlobalKey();
  final ImagePicker _picker = ImagePicker();
  _EditorTab _activeTab = _EditorTab.layout;
  bool _isPreview = false;
  bool _isExporting = false;
  bool _isSaving = false;
  late String _savedStateSnapshot;
  bool _lastDirty = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      CollageState? restored;
      final rawJson = widget.initialStateJson?.trim();
      if (rawJson != null && rawJson.isNotEmpty) {
        try {
          restored = CollageState.deserialize(rawJson);
        } catch (_) {
          restored = null;
        }
      }
      _controller = CollageController(
        initialPhotos: widget.initialPhotos,
        initialLayoutId: widget.initialLayoutId,
        initialAspectRatio: widget.initialAspectRatio,
        title: widget.title,
        initialState: restored,
      );
    }
    if (_controller.isFreeLimitedMode) {
      _activeTab = _EditorTab.photos;
    }
    _savedStateSnapshot = _controller.state.serialize();
    _controller.addListener(_syncControllerState);
  }

  @override
  void dispose() {
    _controller.removeListener(_syncControllerState);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _syncControllerState() {
    _syncDirtyFlag();
    final tabFeature = _lockedFeatureForTab(_activeTab);
    if (tabFeature != null && !_controller.canUseFeature(tabFeature)) {
      if (mounted) {
        setState(() => _activeTab = _EditorTab.photos);
      } else {
        _activeTab = _EditorTab.photos;
      }
    }
  }

  CollageEditorFeature? _lockedFeatureForTab(_EditorTab tab) {
    return switch (tab) {
      _EditorTab.layout => CollageEditorFeature.switchLayout,
      _EditorTab.photos => null,
      _EditorTab.text => null,
      _EditorTab.background => CollageEditorFeature.backgroundControls,
      _EditorTab.border => CollageEditorFeature.framesAndBorders,
      _EditorTab.stickers => CollageEditorFeature.stickersAndDecorations,
      _EditorTab.canvas => CollageEditorFeature.canvasAspectRatio,
    };
  }

  bool _isTabLocked(_EditorTab tab) {
    final feature = _lockedFeatureForTab(tab);
    if (feature == null) return false;
    return !_controller.canUseFeature(feature);
  }

  String? _resolveTargetPhotoLayerId(String? explicitId) {
    if (explicitId != null &&
        _controller.state.layers.any(
          (l) => l.id == explicitId && l is PhotoLayer,
        )) {
      return explicitId;
    }
    final selected = _controller.state.selectedLayer;
    if (selected is PhotoLayer) return selected.id;
    return _controller.state.layers
        .whereType<PhotoLayer>()
        .firstOrNull
        ?.id;
  }

  void _syncDirtyFlag() {
    final dirty = _controller.state.serialize() != _savedStateSnapshot;
    if (dirty != _lastDirty) {
      _lastDirty = dirty;
      widget.onDirtyChanged?.call(dirty);
    }
  }

  Future<void> _pickPhotos({
    bool replaceSingle = false,
    String? targetLayerId,
  }) async {
    final List<CollagePhotoInput> inputs;
    if (widget.onPickPhotos != null) {
      inputs = await widget.onPickPhotos!(replaceSingle: replaceSingle);
    } else {
      final files = await _picker.pickMultiImage();
      inputs = files
          .map((f) => CollagePhotoInput(uri: f.path, label: f.name))
          .toList();
    }
    if (inputs.isEmpty || !mounted) return;

    if (replaceSingle) {
      final resolvedId = _resolveTargetPhotoLayerId(targetLayerId);
      if (resolvedId != null) {
        _controller.replacePhoto(resolvedId, inputs.first);
        return;
      }
    }
    _controller.addPhotos(inputs);
  }

  Future<void> _pickFromMemories({
    bool replaceSingle = false,
    String? targetLayerId,
  }) async {
    if (widget.onPickFromMemories == null) return;
    final inputs = await widget.onPickFromMemories!(
      replaceSingle: replaceSingle,
    );
    if (inputs.isEmpty || !mounted) return;
    if (replaceSingle) {
      final resolvedId = _resolveTargetPhotoLayerId(targetLayerId);
      if (resolvedId != null) {
        _controller.replacePhoto(resolvedId, inputs.first);
        return;
      }
    }
    _controller.addPhotos(inputs);
  }

  Future<void> _saveProject() async {
    if (widget.onSaveProject == null || _isSaving || _isExporting) return;
    setState(() => _isSaving = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      await widget.onSaveProject!(_controller.state, _boundaryKey);
      _savedStateSnapshot = _controller.state.serialize();
      _syncDirtyFlag();
    } catch (_) {
      // Save callback already surfaced user feedback; keep dirty state intact.
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _exportCollage() async {
    if (_isExporting || _isSaving) return;
    setState(() => _isExporting = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final CollageExportResult? result;
      if (widget.onExportBoundary != null) {
        result = await widget.onExportBoundary!(
          _controller.state,
          _boundaryKey,
        );
      } else {
        result = await CollageExporter.exportFromBoundary(
          boundaryKey: _boundaryKey,
          state: _controller.state,
          resolutionScale: 2.0,
        );
      }
      if (result == null) return;
      _savedStateSnapshot = _controller.state.serialize();
      _syncDirtyFlag();
      widget.onExport?.call(result);
      if (mounted && widget.onExportBoundary == null) {
        final l10n = collageL10n(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${l10n?.collageExportSuccess ?? 'PNG exported'} '
              '(${result.width} x ${result.height})',
            ),
          ),
        );
      }
    } catch (err) {
      if (mounted) {
        final l10n = collageL10n(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n?.collageExportFailed ?? 'Export failed'}: $err'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = collageL10n(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxActionsWidth = (screenWidth - 132).clamp(160.0, 640.0);
    final actionWidgets = <Widget>[
      IconButton(
        tooltip: l10n?.collageUiUndo ?? 'Undo',
        icon: const Icon(Icons.undo),
        onPressed: _controller.canUndo ? _controller.undo : null,
      ),
      IconButton(
        tooltip: l10n?.collageUiRedo ?? 'Redo',
        icon: const Icon(Icons.redo),
        onPressed: _controller.canRedo ? _controller.redo : null,
      ),
      IconButton(
        tooltip: l10n?.collageUiPreview ?? 'Preview',
        icon: Icon(_isPreview ? Icons.edit : Icons.visibility_outlined),
        onPressed: () => setState(() => _isPreview = !_isPreview),
      ),
      if (widget.onSaveProject != null)
        IconButton(
          tooltip: l10n?.collageUiSave ?? 'Save',
          icon: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          onPressed: _isSaving || _isExporting ? null : _saveProject,
        ),
      ...widget.extraAppBarActions,
      Padding(
        padding: const EdgeInsets.only(right: 12),
        child: FilledButton(
          onPressed: _isExporting || _isSaving ? null : _exportCollage,
          child: _isExporting
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n?.collageUiExport ?? 'Export'),
        ),
      ),
    ];

    return Theme(
      data: CollageTheme.darkTheme(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Scaffold(
            appBar: AppBar(
              titleSpacing: 0,
              leading: IconButton(
                tooltip: l10n?.collageUiBack ?? 'Back',
                icon: const Icon(Icons.arrow_back),
                onPressed:
                    widget.onClose ?? () => Navigator.of(context).maybePop(),
              ),
              title: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16),
              ),
              actions: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxActionsWidth),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: actionWidgets,
                    ),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                if (widget.headerBanner != null) widget.headerBanner!,
                Expanded(
                  child: CollageCanvas(
                    controller: _controller,
                    repaintBoundaryKey: _boundaryKey,
                    isPreviewMode: _isPreview,
                    isExporting: _isExporting || _isSaving,
                    onRequestPhotoPick: (layerId) => _pickPhotos(
                      replaceSingle: true,
                      targetLayerId: layerId,
                    ),
                    onLayerTapped: (layer) {
                      if (_controller.isFreeLimitedMode) {
                        if (layer is PhotoLayer &&
                            _activeTab != _EditorTab.photos) {
                          setState(() => _activeTab = _EditorTab.photos);
                        } else if (layer is TextLayer &&
                            _activeTab != _EditorTab.text) {
                          setState(() => _activeTab = _EditorTab.text);
                        }
                      }
                    },
                  ),
                ),
                if (!_isPreview) ...[
                  SizedBox(
                    height: 210,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: CollageTheme.surface,
                        border: Border(top: BorderSide(color: Colors.white12)),
                      ),
                      child: _buildActivePanel(),
                    ),
                  ),
                  NavigationBarTheme(
                    data: NavigationBarThemeData(
                      labelTextStyle: WidgetStateProperty.all(
                        const TextStyle(
                          fontSize: 10,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    child: NavigationBar(
                      height: 62,
                      backgroundColor: CollageTheme.canvasBg,
                      selectedIndex: _activeTab.index,
                      onDestinationSelected: (idx) {
                        final targetTab = _EditorTab.values[idx];
                        final lockedFeature = _lockedFeatureForTab(targetTab);
                        if (lockedFeature != null &&
                            !_controller.canUseFeature(lockedFeature)) {
                          _controller.requestFeature(lockedFeature);
                          return;
                        }
                        setState(() => _activeTab = targetTab);
                      },
                      destinations: [
                        NavigationDestination(
                          icon: _TabDestinationIcon(
                            tab: _EditorTab.layout,
                            icon: Icons.grid_view,
                            isLocked: _isTabLocked(_EditorTab.layout),
                          ),
                          label: l10n?.collageUiLayout ?? 'Layout',
                        ),
                        NavigationDestination(
                          icon: _TabDestinationIcon(
                            tab: _EditorTab.photos,
                            icon: Icons.photo_library_outlined,
                            isLocked: _isTabLocked(_EditorTab.photos),
                          ),
                          label: l10n?.collageUiPhotos ?? 'Photos',
                        ),
                        NavigationDestination(
                          icon: _TabDestinationIcon(
                            tab: _EditorTab.text,
                            icon: Icons.title,
                            isLocked: _isTabLocked(_EditorTab.text),
                          ),
                          label: l10n?.collageUiText ?? 'Text',
                        ),
                        NavigationDestination(
                          icon: _TabDestinationIcon(
                            tab: _EditorTab.background,
                            icon: Icons.palette_outlined,
                            isLocked: _isTabLocked(_EditorTab.background),
                          ),
                          label: l10n?.collageUiBackground ?? 'Bg',
                        ),
                        NavigationDestination(
                          icon: _TabDestinationIcon(
                            tab: _EditorTab.border,
                            icon: Icons.border_style,
                            isLocked: _isTabLocked(_EditorTab.border),
                          ),
                          label: l10n?.collageUiBorder ?? 'Border',
                        ),
                        NavigationDestination(
                          icon: _TabDestinationIcon(
                            tab: _EditorTab.stickers,
                            icon: Icons.emoji_emotions_outlined,
                            isLocked: _isTabLocked(_EditorTab.stickers),
                          ),
                          label: l10n?.collageUiStickers ?? 'Stickers',
                        ),
                        NavigationDestination(
                          icon: _TabDestinationIcon(
                            tab: _EditorTab.canvas,
                            icon: Icons.aspect_ratio,
                            isLocked: _isTabLocked(_EditorTab.canvas),
                          ),
                          label: l10n?.collageUiCanvas ?? 'Canvas',
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActivePanel() {
    return switch (_activeTab) {
      _EditorTab.layout => ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tpl in LayoutEngine.templates)
                ChoiceChip(
                  label: Text(tpl.name),
                  selected: _controller.state.layoutId == tpl.id,
                  onSelected: (_) => _controller.switchLayout(tpl.id),
                ),
            ],
          ),
        ],
      ),
      _EditorTab.photos => PhotoEditorPanel(
        controller: _controller,
        onPickPhotos: () => _pickPhotos(),
        onPickFromMemories: widget.onPickFromMemories == null
            ? null
            : () => _pickFromMemories(),
        onReplacePhoto: () => _pickPhotos(replaceSingle: true),
        onReplaceFromMemories: widget.onPickFromMemories == null
            ? null
            : () => _pickFromMemories(replaceSingle: true),
      ),
      _EditorTab.text => TextEditorPanel(controller: _controller),
      _EditorTab.background => BackgroundEditorPanel(
        controller: _controller,
        onPickBackgroundImage: widget.onPickBackgroundImage,
      ),
      _EditorTab.border => BorderEditorPanel(controller: _controller),
      _EditorTab.stickers => StickerEditorPanel(controller: _controller),
      _EditorTab.canvas => ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final ratio in CollageAspectRatio.values)
                ChoiceChip(
                  label: Text(ratio.label),
                  selected: _controller.state.aspectRatio == ratio,
                  onSelected: (_) => _controller.setAspectRatio(ratio),
                ),
            ],
          ),
        ],
      ),
    };
  }
}

class _TabDestinationIcon extends StatelessWidget {
  const _TabDestinationIcon({
    required this.tab,
    required this.icon,
    required this.isLocked,
  });

  final _EditorTab tab;
  final IconData icon;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    if (!isLocked) {
      return Icon(icon);
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Opacity(opacity: 0.6, child: Icon(icon)),
        Positioned(
          right: -6,
          top: -4,
          child: Container(
            key: Key('collage_tab_lock_${tab.name}'),
            padding: const EdgeInsets.all(1.5),
            decoration: const BoxDecoration(
              color: CollageTheme.canvasBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_rounded,
              size: 11,
              color: CollageTheme.accent,
            ),
          ),
        ),
      ],
    );
  }
}
