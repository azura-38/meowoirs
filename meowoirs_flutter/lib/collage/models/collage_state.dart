import 'dart:convert';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';

import '../core/collage_types.dart';
import 'collage_layer.dart';

/// Outcome of non-destructive [CollageState.tryDeserialize].
@immutable
class CollageStateLoadResult {
  const CollageStateLoadResult({
    required this.state,
    this.wasRecovered = false,
    this.skippedCorruptLayers = 0,
    this.isCorrupt = false,
  });

  final CollageState? state;
  final bool wasRecovered;
  final int skippedCorruptLayers;
  final bool isCorrupt;
}

@immutable
class CollageState {
  static const int currentSchemaVersion = 1;

  const CollageState({
    required this.id,
    required this.title,
    required this.aspectRatio,
    this.customWidth = 1200,
    this.customHeight = 1500,
    required this.layoutId,
    required this.border,
    required this.layers,
    this.selectedLayerId,
    this.schemaVersion = currentSchemaVersion,
  });

  final String id;
  final String title;
  final CollageAspectRatio aspectRatio;
  final int customWidth;
  final int customHeight;
  final String layoutId;
  final BorderConfig border;
  final List<CollageLayer> layers;
  final String? selectedLayerId;
  final int schemaVersion;

  Size exportDimensions({double scale = 1.0}) {
    final safeScale = scale.clamp(0.25, 4.0);
    if (aspectRatio == CollageAspectRatio.custom) {
      return Size(
        (customWidth.clamp(240, 4096) * safeScale).roundToDouble(),
        (customHeight.clamp(240, 4096) * safeScale).roundToDouble(),
      );
    }
    return Size(
      (aspectRatio.baseWidth * safeScale).roundToDouble(),
      (aspectRatio.baseHeight * safeScale).roundToDouble(),
    );
  }

  double get aspectRatioValue {
    if (aspectRatio == CollageAspectRatio.custom) {
      return customWidth.clamp(240, 4096) / customHeight.clamp(240, 4096);
    }
    return aspectRatio.ratio;
  }

  BackgroundLayer get backgroundLayer {
    for (final layer in layers) {
      if (layer is BackgroundLayer) return layer;
    }
    return const BackgroundLayer(id: 'layer-bg');
  }

  CollageLayer? get selectedLayer {
    if (selectedLayerId == null) return null;
    for (final layer in layers) {
      if (layer.id == selectedLayerId) return layer;
    }
    return null;
  }

  CollageState copyWith({
    String? title,
    CollageAspectRatio? aspectRatio,
    int? customWidth,
    int? customHeight,
    String? layoutId,
    BorderConfig? border,
    List<CollageLayer>? layers,
    String? selectedLayerId,
    bool clearSelection = false,
  }) {
    return CollageState(
      id: id,
      title: title ?? this.title,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      customWidth: customWidth ?? this.customWidth,
      customHeight: customHeight ?? this.customHeight,
      layoutId: layoutId ?? this.layoutId,
      border: border ?? this.border,
      layers: layers ?? this.layers,
      selectedLayerId: clearSelection
          ? null
          : (selectedLayerId ?? this.selectedLayerId),
      schemaVersion: schemaVersion,
    );
  }

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'id': id,
    'title': title,
    'aspectRatio': aspectRatio.name,
    'customWidth': customWidth,
    'customHeight': customHeight,
    'layoutId': layoutId,
    'border': border.toJson(),
    'layers': layers.map((l) => l.toJson()).toList(),
    'selectedLayerId': selectedLayerId,
  };

  String serialize() => jsonEncode(toJson());

  factory CollageState.deserialize(String raw) {
    final decoded = jsonDecode(raw);
    final map = CollageJsonParser.asStringKeyedMap(decoded);
    if (map == null) {
      throw const FormatException(
        'CollageState JSON root must be a JSON object.',
      );
    }
    return CollageState.fromJson(map);
  }

  /// Non-destructive deserialization: recovers valid layers even when
  /// individual layer entries are corrupted, or reports `isCorrupt = true`
  /// cleanly without throwing when the outer JSON is unreadable.
  static CollageStateLoadResult tryDeserialize(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return const CollageStateLoadResult(state: null);
    }
    try {
      final decoded = jsonDecode(trimmed);
      final map = CollageJsonParser.asStringKeyedMap(decoded);
      if (map == null) {
        return const CollageStateLoadResult(state: null, isCorrupt: true);
      }
      final parsed = _parseWithStats(map);
      return CollageStateLoadResult(
        state: parsed.state,
        wasRecovered: parsed.skippedLayers > 0,
        skippedCorruptLayers: parsed.skippedLayers,
      );
    } catch (_) {
      return const CollageStateLoadResult(state: null, isCorrupt: true);
    }
  }

  static ({CollageState state, int skippedLayers}) _parseWithStats(
    Map<String, dynamic> json,
  ) {
    final rawLayers = json['layers'] is List<dynamic>
        ? json['layers'] as List<dynamic>
        : const <dynamic>[];
    final parsedLayers = <CollageLayer>[];
    var skipped = 0;

    for (final rawEntry in rawLayers) {
      final layerMap = CollageJsonParser.asStringKeyedMap(rawEntry);
      if (layerMap == null) {
        skipped++;
        continue;
      }
      try {
        parsedLayers.add(CollageLayer.fromJson(layerMap));
      } catch (_) {
        skipped++;
      }
    }

    if (!parsedLayers.any((l) => l is BackgroundLayer)) {
      parsedLayers.insert(0, const BackgroundLayer(id: 'layer-bg'));
    }

    final borderMap = CollageJsonParser.asStringKeyedMap(json['border']);
    final schemaVersion = CollageJsonParser.safeInt(
      json['schemaVersion'],
      1,
      min: 1,
      max: currentSchemaVersion + 100,
    );
    final rawId = json['id'] as String?;
    final rawLayout = json['layoutId'] as String?;

    final state = CollageState(
      schemaVersion: schemaVersion,
      id: (rawId != null && rawId.trim().isNotEmpty)
          ? rawId
          : 'project-restored',
      title: json['title'] is String
          ? json['title'] as String
          : 'Untitled Collage',
      aspectRatio: CollageAspectRatio.values.firstWhere(
        (a) => a.name == json['aspectRatio'],
        orElse: () => CollageAspectRatio.portrait45,
      ),
      customWidth: CollageJsonParser.safeInt(
        json['customWidth'],
        1200,
        min: 240,
        max: 4096,
      ),
      customHeight: CollageJsonParser.safeInt(
        json['customHeight'],
        1500,
        min: 240,
        max: 4096,
      ),
      layoutId: (rawLayout != null && rawLayout.trim().isNotEmpty)
          ? rawLayout
          : '4-magazine-asym',
      border: borderMap != null
          ? BorderConfig.fromJson(borderMap)
          : const BorderConfig(),
      layers: parsedLayers,
      selectedLayerId: json['selectedLayerId'] is String
          ? json['selectedLayerId'] as String
          : null,
    );
    return (state: state, skippedLayers: skipped);
  }

  factory CollageState.fromJson(Map<String, dynamic> json) =>
      _parseWithStats(json).state;
}
