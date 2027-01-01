import 'package:flutter/material.dart';

import '../../domain/early_access/collage_access_policy.dart';
import '../core/collage_types.dart';
import '../layouts/layout_model.dart';
import '../models/collage_layer.dart';
import '../models/collage_state.dart';

/// Independent, UI-decoupled state controller for the MEOWOIRS Collage Editor.
/// Manages layers, non-destructive photo transforms, dynamic layout switching,
/// borders, backgrounds, centralized Free/Premium permission enforcement,
/// and a full Undo/Redo history stack.
class CollageController extends ChangeNotifier {
  CollageController({
    List<CollagePhotoInput> initialPhotos = const [],
    String initialLayoutId = '4-magazine-asym',
    CollageAspectRatio initialAspectRatio = CollageAspectRatio.portrait45,
    String title = 'Meowoirs Collage',
    CollageState? initialState,
    CollageEditorAccess access = const CollageEditorAccess.full(),
    void Function(CollageEditorFeature feature)? onLockedFeatureAttempt,
  }) : _access = access,
       _onLockedFeatureAttempt = onLockedFeatureAttempt {
    _state =
        initialState ??
        _buildInitialState(
          initialPhotos: initialPhotos,
          layoutId: initialLayoutId,
          aspectRatio: initialAspectRatio,
          title: title,
        );
  }

  static const int maxHistoryDepth = 40;
  int _idSeed = 1;

  late CollageState _state;
  CollageEditorAccess _access;
  void Function(CollageEditorFeature feature)? _onLockedFeatureAttempt;
  final List<CollageState> _past = [];
  final List<CollageState> _future = [];
  final Set<String> _removedTextIdsInFreeMode = <String>{};
  CollageState? _batchStartState;
  bool _batchMutated = false;

  CollageState get state => _state;
  CollageEditorAccess get access => _access;
  bool get isPremiumMode => _access.isPremium;
  bool get isFreeLimitedMode => _access.isFreeLimited;
  bool canUseFeature(CollageEditorFeature feature) =>
      _access.canUseFeature(feature);

  /// Updates the active Free/Premium access policy (e.g. when RevenueCat
  /// entitlement changes mid-session). Preserves all existing canvas data.
  void updateAccess(CollageEditorAccess nextAccess) {
    if (_access == nextAccess) return;
    _access = nextAccess;
    if (nextAccess.isPremium) {
      _removedTextIdsInFreeMode.clear();
    }
    notifyListeners();
  }

  /// Registers or updates the callback invoked whenever a locked feature is
  /// attempted in Free mode.
  void setOnLockedFeatureAttempt(
    void Function(CollageEditorFeature feature)? callback,
  ) {
    _onLockedFeatureAttempt = callback;
  }

  /// Explicitly signals an attempt to access a locked feature from UI panels
  /// (returns `true` if allowed, `false` if blocked and paywall callback fired).
  bool requestFeature(CollageEditorFeature feature) => _requireFeature(feature);

  bool _requireFeature(CollageEditorFeature feature) {
    if (_access.canUseFeature(feature)) return true;
    _onLockedFeatureAttempt?.call(feature);
    return false;
  }

  CollageState _stripFreeRemovedTextLayers(CollageState source) {
    if (_access.isPremium || _removedTextIdsInFreeMode.isEmpty) return source;
    final filtered = source.layers
        .where(
          (l) => !(l is TextLayer && _removedTextIdsInFreeMode.contains(l.id)),
        )
        .toList();
    if (filtered.length == source.layers.length) return source;
    final selectionStillExists =
        source.selectedLayerId != null &&
        filtered.any((l) => l.id == source.selectedLayerId);
    return source.copyWith(
      layers: filtered,
      clearSelection: !selectionStillExists,
    );
  }
  bool get canUndo =>
      _past.isNotEmpty || (_batchStartState != null && _batchMutated);
  bool get canRedo => _future.isNotEmpty;
  int get historyDepth => _past.length;
  bool get isBatchingHistory => _batchStartState != null;

  String _nextId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_idSeed++}';

  CollageState _buildInitialState({
    required List<CollagePhotoInput> initialPhotos,
    required String layoutId,
    required CollageAspectRatio aspectRatio,
    required String title,
  }) {
    final layout = LayoutEngine.byId(layoutId);
    const border = BorderConfig();
    final layers = <CollageLayer>[const BackgroundLayer(id: 'layer-bg')];

    for (var i = 0; i < layout.slots.length; i++) {
      final slot = layout.slots[i];
      final photo = i < initialPhotos.length ? initialPhotos[i] : null;
      layers.add(
        PhotoLayer(
          id: _nextId('photo'),
          name: photo?.label ?? 'Slot ${i + 1}',
          slotId: slot.id,
          x: slot.x,
          y: slot.y,
          width: slot.width,
          height: slot.height,
          rotation: slot.rotation,
          imageUri: photo?.uri,
          imageBytes: photo?.bytes,
          borderColor: border.photoBorderColor,
          borderThickness: border.photoBorderThickness,
          cornerRadii: border.cornerRadii,
        ),
      );
    }

    return CollageState(
      id: _nextId('project'),
      title: title,
      aspectRatio: aspectRatio,
      layoutId: layout.id,
      border: border,
      layers: layers,
      selectedLayerId: layers.length > 1 ? layers[1].id : null,
    );
  }

  void beginHistoryBatch() {
    if (_batchStartState != null) return;
    _batchStartState = _state;
    _batchMutated = false;
  }

  void commitHistoryBatch() {
    final start = _batchStartState;
    final mutated = _batchMutated;
    _batchStartState = null;
    _batchMutated = false;
    if (start != null && mutated && start.serialize() != _state.serialize()) {
      _past.add(start);
      if (_past.length > maxHistoryDepth) {
        _past.removeAt(0);
      }
      _future.clear();
      notifyListeners();
    }
  }

  void cancelHistoryBatch() {
    _batchStartState = null;
    _batchMutated = false;
  }

  void _commit(CollageState next, {bool recordHistory = true}) {
    if (!recordHistory) {
      if (_batchStartState != null) {
        _batchMutated = true;
      }
      _state = next;
      notifyListeners();
      return;
    }

    if (_batchStartState != null) {
      commitHistoryBatch();
    }
    _past.add(_state);
    if (_past.length > maxHistoryDepth) {
      _past.removeAt(0);
    }
    _future.clear();
    _state = next;
    notifyListeners();
  }

  void undo() {
    if (_batchStartState != null && _batchMutated) {
      final start = _stripFreeRemovedTextLayers(_batchStartState!);
      _batchStartState = null;
      _batchMutated = false;
      _future.insert(0, _state);
      _state = start;
      notifyListeners();
      return;
    }
    _batchStartState = null;
    _batchMutated = false;
    if (_past.isEmpty) return;
    _future.insert(0, _state);
    _state = _stripFreeRemovedTextLayers(_past.removeLast());
    notifyListeners();
  }

  void redo() {
    _batchStartState = null;
    _batchMutated = false;
    if (_future.isEmpty) return;
    _past.add(_state);
    _state = _stripFreeRemovedTextLayers(_future.removeAt(0));
    notifyListeners();
  }

  void selectLayer(String? layerId) {
    if (_state.selectedLayerId == layerId) return;
    _state = layerId == null
        ? _state.copyWith(clearSelection: true)
        : _state.copyWith(selectedLayerId: layerId);
    notifyListeners();
  }

  void setAspectRatio(
    CollageAspectRatio ratio, {
    int? customWidth,
    int? customHeight,
  }) {
    if (!_requireFeature(CollageEditorFeature.canvasAspectRatio)) return;
    _commit(
      _state.copyWith(
        aspectRatio: ratio,
        customWidth: customWidth ?? _state.customWidth,
        customHeight: customHeight ?? _state.customHeight,
      ),
    );
  }

  /// Dynamically switch layout templates without losing selected photos or edits.
  void switchLayout(String newLayoutId) {
    if (!_requireFeature(CollageEditorFeature.switchLayout)) return;
    final layout = LayoutEngine.byId(newLayoutId);
    final bg = _state.backgroundLayer;
    final existingPhotos = _state.layers.whereType<PhotoLayer>().toList();
    final overlays = _state.layers
        .where((l) => l is! BackgroundLayer && l is! PhotoLayer)
        .toList();

    final populated = existingPhotos.where((p) => p.hasPhoto).toList();
    final empty = existingPhotos.where((p) => !p.hasPhoto).toList();
    final ordered = [...populated, ...empty];

    final nextPhotos = <PhotoLayer>[];
    for (var i = 0; i < layout.slots.length; i++) {
      final slot = layout.slots[i];
      if (i < ordered.length) {
        final prev = ordered[i];
        nextPhotos.add(
          prev.copyWith(
            slotId: slot.id,
            x: slot.x,
            y: slot.y,
            width: slot.width,
            height: slot.height,
            rotation: layout.style == LayoutStyle.freeform
                ? slot.rotation
                : 0.0,
          ),
        );
      } else {
        nextPhotos.add(
          PhotoLayer(
            id: _nextId('photo'),
            name: 'Slot ${i + 1}',
            slotId: slot.id,
            x: slot.x,
            y: slot.y,
            width: slot.width,
            height: slot.height,
            rotation: slot.rotation,
            borderColor: _state.border.photoBorderColor,
            borderThickness: _state.border.photoBorderThickness,
            cornerRadii: _state.border.cornerRadii,
          ),
        );
      }
    }

    if (layout.slots.isEmpty && populated.isNotEmpty) {
      for (var i = 0; i < populated.length; i++) {
        nextPhotos.add(
          populated[i].copyWith(
            clearSlotId: true,
            x: 0.08 + (i % 3) * 0.14,
            y: 0.08 + (i ~/ 3) * 0.22,
            width: 0.42,
            height: 0.36,
          ),
        );
      }
    }

    final nextLayers = <CollageLayer>[bg, ...nextPhotos, ...overlays];
    final selectionValid = nextLayers.any(
      (l) => l.id == _state.selectedLayerId,
    );

    _commit(
      _state.copyWith(
        layoutId: layout.id,
        layers: nextLayers,
        selectedLayerId: selectionValid
            ? _state.selectedLayerId
            : (nextPhotos.isNotEmpty ? nextPhotos.first.id : null),
      ),
    );
  }

  /// Add multiple photos non-destructively into empty slots first, then as freeform frames.
  ///
  /// In Free mode, only existing empty photo slots may be populated; attempting
  /// to create new freeform photo layers is blocked and triggers the paywall.
  void addPhotos(List<CollagePhotoInput> inputs) {
    if (inputs.isEmpty) return;
    if (!_requireFeature(CollageEditorFeature.replacePhoto)) return;
    final layers = List<CollageLayer>.from(_state.layers);
    String? lastId;
    var mutated = false;

    for (final input in inputs) {
      final emptyIdx = layers.indexWhere((l) => l is PhotoLayer && !l.hasPhoto);
      if (emptyIdx != -1) {
        final target = layers[emptyIdx] as PhotoLayer;
        layers[emptyIdx] = target.copyWith(
          name: input.label,
          imageUri: input.uri,
          imageBytes: input.bytes,
          panOffset: Offset.zero,
          zoom: 1.0,
          imageRotation: 0.0,
        );
        lastId = target.id;
        mutated = true;
      } else {
        if (!_requireFeature(CollageEditorFeature.addFreeformPhoto)) {
          break;
        }
        final added = PhotoLayer(
          id: _nextId('photo'),
          name: input.label,
          x: 0.15,
          y: 0.15,
          width: 0.46,
          height: 0.42,
          imageUri: input.uri,
          imageBytes: input.bytes,
          borderColor: _state.border.photoBorderColor,
          borderThickness: _state.border.photoBorderThickness,
          cornerRadii: _state.border.cornerRadii,
        );
        layers.add(added);
        lastId = added.id;
        mutated = true;
      }
    }

    if (mutated) {
      _commit(_state.copyWith(layers: layers, selectedLayerId: lastId));
    }
  }

  /// Replaces the photo inside [layerId] while keeping the slot bounds and layer identity.
  /// Allowed in both Free Limited Mode and Premium Mode.
  void replacePhoto(String layerId, CollagePhotoInput input) {
    if (!_requireFeature(CollageEditorFeature.replacePhoto)) return;
    var replaced = false;
    final layers = _state.layers.map((layer) {
      if (layer.id == layerId && layer is PhotoLayer) {
        replaced = true;
        return layer.copyWith(
          name: input.label,
          imageUri: input.uri,
          imageBytes: input.bytes,
          panOffset: Offset.zero,
          zoom: 1.0,
          imageRotation: 0.0,
          crop: const CropInsets(),
        );
      }
      return layer;
    }).toList();
    if (!replaced) return;
    _commit(_state.copyWith(layers: layers, selectedLayerId: layerId));
  }

  /// Removes an existing [TextLayer] from the canvas.
  ///
  /// Allowed in both Free Limited Mode and Premium Mode. In Free mode, removed
  /// text layers cannot be re-added (neither via [addTextLayer] nor [undo]).
  bool removeTextLayer(String layerId) {
    if (!_requireFeature(CollageEditorFeature.removeText)) return false;
    final target = _state.layers.where((l) => l.id == layerId).firstOrNull;
    if (target is! TextLayer) return false;

    final remaining = _state.layers.where((l) => l.id != layerId).toList();
    if (_access.isFreeLimited) {
      _removedTextIdsInFreeMode.add(layerId);
      for (var i = 0; i < _past.length; i++) {
        _past[i] = _stripFreeRemovedTextLayers(_past[i]);
      }
      for (var i = 0; i < _future.length; i++) {
        _future[i] = _stripFreeRemovedTextLayers(_future[i]);
      }
      _commit(
        _state.copyWith(
          layers: remaining,
          clearSelection: _state.selectedLayerId == layerId,
        ),
        recordHistory: false,
      );
      return true;
    }

    _commit(
      _state.copyWith(
        layers: remaining,
        clearSelection: _state.selectedLayerId == layerId,
      ),
    );
    return true;
  }

  void swapPhotos(String layerIdA, String layerIdB) {
    if (!_requireFeature(CollageEditorFeature.photoTransform)) return;
    if (layerIdA == layerIdB) return;
    final idxA = _state.layers.indexWhere(
      (l) => l.id == layerIdA && l is PhotoLayer,
    );
    final idxB = _state.layers.indexWhere(
      (l) => l.id == layerIdB && l is PhotoLayer,
    );
    if (idxA == -1 || idxB == -1) return;

    final a = _state.layers[idxA] as PhotoLayer;
    final b = _state.layers[idxB] as PhotoLayer;
    final layers = List<CollageLayer>.from(_state.layers);

    layers[idxA] = a.copyWith(
      name: b.name,
      imageUri: b.imageUri,
      imageBytes: b.imageBytes,
      clearImage: !b.hasPhoto,
      fitMode: b.fitMode,
      panOffset: b.panOffset,
      zoom: b.zoom,
      imageRotation: b.imageRotation,
      crop: b.crop,
      adjustments: b.adjustments,
    );
    layers[idxB] = b.copyWith(
      name: a.name,
      imageUri: a.imageUri,
      imageBytes: a.imageBytes,
      clearImage: !a.hasPhoto,
      fitMode: a.fitMode,
      panOffset: a.panOffset,
      zoom: a.zoom,
      imageRotation: a.imageRotation,
      crop: a.crop,
      adjustments: a.adjustments,
    );

    _commit(_state.copyWith(layers: layers));
  }

  void updatePhotoLayer(
    String layerId,
    PhotoLayer Function(PhotoLayer current) updater, {
    bool recordHistory = true,
  }) {
    if (_access.isFreeLimited) {
      final existing = _state.layers
          .where((l) => l.id == layerId && l is PhotoLayer)
          .cast<PhotoLayer>()
          .firstOrNull;
      var feature = CollageEditorFeature.photoTransform;
      if (existing != null) {
        final candidate = updater(existing);
        if (candidate.adjustments != existing.adjustments) {
          feature = CollageEditorFeature.photoFilters;
        } else if (candidate.crop != existing.crop) {
          feature = CollageEditorFeature.photoCrop;
        } else if (candidate.locked != existing.locked ||
            candidate.visible != existing.visible ||
            candidate.opacity != existing.opacity) {
          feature = CollageEditorFeature.layerManagement;
        }
      }
      _requireFeature(feature);
      return;
    }
    final layers = _state.layers.map((layer) {
      if (layer.id == layerId && layer is PhotoLayer) {
        return updater(layer);
      }
      return layer;
    }).toList();
    _commit(_state.copyWith(layers: layers), recordHistory: recordHistory);
  }

  void updateBackground(
    BackgroundLayer Function(BackgroundLayer bg) updater, {
    bool recordHistory = true,
  }) {
    if (!_requireFeature(CollageEditorFeature.backgroundControls)) return;
    final layers = _state.layers.map((layer) {
      if (layer is BackgroundLayer) return updater(layer);
      return layer;
    }).toList();
    _commit(_state.copyWith(layers: layers), recordHistory: recordHistory);
  }

  void updateBorderConfig(
    BorderConfig nextBorder, {
    bool recordHistory = true,
  }) {
    if (!_requireFeature(CollageEditorFeature.framesAndBorders)) return;
    final layers = _state.layers.map((layer) {
      if (layer is PhotoLayer) {
        return layer.copyWith(
          borderColor: nextBorder.photoBorderColor,
          borderThickness: nextBorder.photoBorderThickness,
          cornerRadii: nextBorder.cornerRadii,
        );
      }
      return layer;
    }).toList();
    _commit(
      _state.copyWith(border: nextBorder, layers: layers),
      recordHistory: recordHistory,
    );
  }

  String addTextLayer({String text = 'Meowoirs · Vol. 04'}) {
    if (!_requireFeature(CollageEditorFeature.addText)) return '';
    final layer = TextLayer(id: _nextId('text'), text: text);
    _commit(
      _state.copyWith(
        layers: [..._state.layers, layer],
        selectedLayerId: layer.id,
      ),
    );
    return layer.id;
  }

  void updateTextLayer(
    String layerId,
    TextLayer Function(TextLayer current) updater, {
    bool recordHistory = true,
  }) {
    if (!_requireFeature(CollageEditorFeature.editText)) return;
    final layers = _state.layers.map((layer) {
      if (layer.id == layerId && layer is TextLayer) return updater(layer);
      return layer;
    }).toList();
    _commit(_state.copyWith(layers: layers), recordHistory: recordHistory);
  }

  String addStickerLayer({required bool isEmoji, required String value}) {
    if (!_requireFeature(CollageEditorFeature.stickersAndDecorations)) {
      return '';
    }
    final layer = StickerLayer(
      id: _nextId('sticker'),
      name: 'Sticker $value',
      isEmoji: isEmoji,
      value: value,
    );
    _commit(
      _state.copyWith(
        layers: [..._state.layers, layer],
        selectedLayerId: layer.id,
      ),
    );
    return layer.id;
  }

  String addShapeLayer(ShapeKind kind) {
    if (!_requireFeature(CollageEditorFeature.stickersAndDecorations)) {
      return '';
    }
    final layer = ShapeLayer(
      id: _nextId('shape'),
      name: 'Shape ${kind.name}',
      shapeKind: kind,
    );
    _commit(
      _state.copyWith(
        layers: [..._state.layers, layer],
        selectedLayerId: layer.id,
      ),
    );
    return layer.id;
  }

  void updateShapeLayer(
    String layerId,
    ShapeLayer Function(ShapeLayer current) updater, {
    bool recordHistory = true,
  }) {
    if (!_requireFeature(CollageEditorFeature.stickersAndDecorations)) return;
    final layers = _state.layers.map((layer) {
      if (layer.id == layerId && layer is ShapeLayer) return updater(layer);
      return layer;
    }).toList();
    _commit(_state.copyWith(layers: layers), recordHistory: recordHistory);
  }

  void updateLayerBlendMode(String layerId, LayerBlendMode blendMode) {
    if (!_requireFeature(CollageEditorFeature.layerManagement)) return;
    final layers = _state.layers.map((layer) {
      if (layer.id != layerId || layer.locked) return layer;
      return switch (layer) {
        TextLayer t => t.copyWith(blendMode: blendMode),
        StickerLayer s => s.copyWith(blendMode: blendMode),
        ShapeLayer sh => sh.copyWith(blendMode: blendMode),
        PhotoLayer p => p,
        BackgroundLayer bg => bg,
      };
    }).toList();
    _commit(_state.copyWith(layers: layers));
  }

  void transformLayer(
    String layerId, {
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    bool recordHistory = false,
  }) {
    if (!_requireFeature(CollageEditorFeature.photoTransform)) return;
    final layers = _state.layers.map((layer) {
      if (layer.id != layerId || layer.locked) return layer;
      return switch (layer) {
        PhotoLayer p => p.copyWith(
          x: x,
          y: y,
          width: width,
          height: height,
          rotation: rotation,
        ),
        TextLayer t => t.copyWith(
          x: x,
          y: y,
          width: width,
          height: height,
          rotation: rotation,
        ),
        StickerLayer s => s.copyWith(
          x: x,
          y: y,
          width: width,
          height: height,
          rotation: rotation,
        ),
        ShapeLayer sh => sh.copyWith(
          x: x,
          y: y,
          width: width,
          height: height,
          rotation: rotation,
        ),
        BackgroundLayer bg => bg,
      };
    }).toList();
    _commit(_state.copyWith(layers: layers), recordHistory: recordHistory);
  }

  void duplicateLayer(String layerId) {
    if (!_requireFeature(CollageEditorFeature.layerManagement)) return;
    final target = _state.layers.where((l) => l.id == layerId).firstOrNull;
    if (target == null || target is BackgroundLayer) return;

    final CollageLayer copy = switch (target) {
      PhotoLayer p => p.copyWith(
        id: _nextId('photo'),
        name: '${p.name} Copy',
        clearSlotId: true,
        x: (p.x + 0.04).clamp(0.0, 0.85),
        y: (p.y + 0.04).clamp(0.0, 0.85),
      ),
      TextLayer t => t.copyWith(
        id: _nextId('text'),
        name: '${t.name} Copy',
        x: (t.x + 0.04).clamp(0.0, 0.85),
        y: (t.y + 0.04).clamp(0.0, 0.85),
      ),
      StickerLayer s => s.copyWith(
        id: _nextId('sticker'),
        name: '${s.name} Copy',
        x: (s.x + 0.04).clamp(0.0, 0.85),
        y: (s.y + 0.04).clamp(0.0, 0.85),
      ),
      ShapeLayer sh => sh.copyWith(
        id: _nextId('shape'),
        name: '${sh.name} Copy',
        x: (sh.x + 0.04).clamp(0.0, 0.85),
        y: (sh.y + 0.04).clamp(0.0, 0.85),
      ),
      BackgroundLayer bg => bg,
    };

    _commit(
      _state.copyWith(
        layers: [..._state.layers, copy],
        selectedLayerId: copy.id,
      ),
    );
  }

  void deleteLayer(String layerId) {
    final target = _state.layers.where((l) => l.id == layerId).firstOrNull;
    if (target == null || target is BackgroundLayer) return;

    if (target is TextLayer) {
      removeTextLayer(layerId);
      return;
    }

    if (target is PhotoLayer) {
      if (!_requireFeature(CollageEditorFeature.photoDelete)) return;
    } else {
      if (!_requireFeature(CollageEditorFeature.layerManagement)) return;
    }

    if (target is PhotoLayer && target.slotId != null) {
      updatePhotoLayer(
        layerId,
        (p) => p.copyWith(
          name: 'Empty Slot',
          clearImage: true,
          panOffset: Offset.zero,
          zoom: 1.0,
          imageRotation: 0.0,
          crop: const CropInsets(),
          adjustments: const PhotoAdjustments(),
        ),
      );
      return;
    }

    final remaining = _state.layers.where((l) => l.id != layerId).toList();
    _commit(
      _state.copyWith(
        layers: remaining,
        clearSelection: _state.selectedLayerId == layerId,
      ),
    );
  }

  void reorderLayer(String layerId, LayerOrderDirection direction) {
    if (!_requireFeature(CollageEditorFeature.layerManagement)) return;
    final idx = _state.layers.indexWhere((l) => l.id == layerId);
    if (idx <= 0) return; // Index 0 is permanently BackgroundLayer.
    final layers = List<CollageLayer>.from(_state.layers);
    final item = layers.removeAt(idx);

    final targetIdx = switch (direction) {
      LayerOrderDirection.forward => (idx + 1).clamp(1, layers.length),
      LayerOrderDirection.backward => (idx - 1).clamp(1, layers.length),
      LayerOrderDirection.front => layers.length,
      LayerOrderDirection.back => 1,
    };
    layers.insert(targetIdx, item);
    _commit(_state.copyWith(layers: layers));
  }

  /// Applies a cohesive film/color grading preset across all photo layers in one step.
  void applyFilmAdjustmentsToAll(PhotoAdjustments adjustments) {
    if (!_requireFeature(CollageEditorFeature.photoFilters)) return;
    final layers = _state.layers.map((layer) {
      if (layer is PhotoLayer) {
        return layer.copyWith(adjustments: adjustments);
      }
      return layer;
    }).toList();
    _commit(_state.copyWith(layers: layers));
  }

  /// Rotates populated photo media across existing layout slots without losing crops or grades.
  void shufflePhotoSlots() {
    if (!_requireFeature(CollageEditorFeature.photoTransform)) return;
    final populated = _state.layers
        .whereType<PhotoLayer>()
        .where((p) => p.hasPhoto)
        .toList();
    if (populated.length < 2) return;

    final rotated = [...populated.sublist(1), populated.first];
    var cursor = 0;
    final layers = _state.layers.map((layer) {
      if (layer is PhotoLayer && layer.hasPhoto) {
        final donor = rotated[cursor++];
        return layer.copyWith(
          name: donor.name,
          imageUri: donor.imageUri,
          imageBytes: donor.imageBytes,
          fitMode: donor.fitMode,
          panOffset: donor.panOffset,
          zoom: donor.zoom,
          imageRotation: donor.imageRotation,
          crop: donor.crop,
          adjustments: donor.adjustments,
        );
      }
      return layer;
    }).toList();
    _commit(_state.copyWith(layers: layers));
  }

  void restoreFromJson(String serialized) {
    if (!_requireFeature(CollageEditorFeature.changeTemplate)) return;
    final nextState = CollageState.deserialize(serialized);
    if (!_access.canOpenShowcaseState(nextState)) {
      _onLockedFeatureAttempt?.call(CollageEditorFeature.changeTemplate);
      return;
    }
    _commit(nextState);
  }
}
