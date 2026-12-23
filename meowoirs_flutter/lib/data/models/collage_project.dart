import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'collage_template.dart';

/// Optional emotional preset caption keys for collage text overlays.
enum CollagePresetQuote {
  none('none'),
  favoriteMoments('favorite_moments'),
  littlePaws('little_paws'),
  storyWorthKeeping('story_worth_keeping');

  const CollagePresetQuote(this.storageKey);

  final String storageKey;

  static CollagePresetQuote fromStorageKey(String? key) {
    for (final value in CollagePresetQuote.values) {
      if (value.storageKey == key) return value;
    }
    return CollagePresetQuote.none;
  }
}

@immutable
class CollageExportMetadata {
  const CollageExportMetadata({
    required this.width,
    required this.height,
    required this.byteLength,
    required this.watermarked,
    this.mimeType = 'image/png',
    this.watermarkCorner,
    this.exportedAt,
  });

  final int width;
  final int height;
  final int byteLength;
  final bool watermarked;
  final String mimeType;
  final String? watermarkCorner;
  final int? exportedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'width': width,
    'height': height,
    'byteLength': byteLength,
    'watermarked': watermarked,
    'mimeType': mimeType,
    if (watermarkCorner != null) 'watermarkCorner': watermarkCorner,
    if (exportedAt != null) 'exportedAt': exportedAt,
  };

  String serialize() => jsonEncode(toJson());

  static CollageExportMetadata? tryParse(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map) return null;
      return CollageExportMetadata(
        width: (decoded['width'] as num?)?.toInt() ?? 0,
        height: (decoded['height'] as num?)?.toInt() ?? 0,
        byteLength: (decoded['byteLength'] as num?)?.toInt() ?? 0,
        watermarked: (decoded['watermarked'] as bool?) ?? false,
        mimeType: (decoded['mimeType'] as String?) ?? 'image/png',
        watermarkCorner: decoded['watermarkCorner'] as String?,
        exportedAt: (decoded['exportedAt'] as num?)?.toInt(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CollageExportMetadata &&
          runtimeType == other.runtimeType &&
          width == other.width &&
          height == other.height &&
          byteLength == other.byteLength &&
          watermarked == other.watermarked &&
          mimeType == other.mimeType &&
          watermarkCorner == other.watermarkCorner &&
          exportedAt == other.exportedAt;

  @override
  int get hashCode => Object.hash(
    width,
    height,
    byteLength,
    watermarked,
    mimeType,
    watermarkCorner,
    exportedAt,
  );
}

/// Immutable data model representing a locally stored Memory Collage project.
///
/// - [sourcePhotoUris] hold persistent app-private or existing memory photo
///   paths and NEVER trigger deletion of original device gallery files.
/// - [exportedFilePath] points to a rendered PNG inside `<docsDir>/collages/`.
/// - [thumbnailFilePath] points to a lightweight preview PNG inside `<docsDir>/collages/`.
/// - [watermarkCorner] preserves the corner placement (`topLeft`, `topRight`,
///   `bottomLeft`, `bottomRight`) so Save, Download, and Share remain visually identical.
@immutable
class CollageProject {
  CollageProject({
    required this.id,
    required this.templateId,
    required List<String> sourcePhotoUris,
    List<String?> sourceMemoryIds = const <String?>[],
    required this.createdAt,
    required this.updatedAt,
    this.includeTextOverlay = false,
    this.presetQuote = CollagePresetQuote.none,
    this.customCaption = '',
    this.catId,
    this.catName,
    this.memoryDateIso,
    this.includeAppBranding = false,
    this.exportedFilePath,
    this.editorStateJson,
    this.title = '',
    this.thumbnailFilePath,
    this.watermarkCorner,
    this.exportMetadataJson,
  }) : sourcePhotoUris = List<String>.unmodifiable(sourcePhotoUris),
       sourceMemoryIds = List<String?>.unmodifiable(
         sourceMemoryIds.isEmpty
             ? List<String?>.filled(sourcePhotoUris.length, null)
             : sourceMemoryIds,
       ) {
    if (this.sourceMemoryIds.length != this.sourcePhotoUris.length) {
      throw ArgumentError('sourceMemoryIds must align with sourcePhotoUris');
    }
  }

  final String id;
  final CollageTemplateId templateId;
  final List<String> sourcePhotoUris;

  /// Memory ID for each source URI, kept index-aligned with [sourcePhotoUris].
  /// Null entries identify device-gallery or legacy sources.
  final List<String?> sourceMemoryIds;
  final int createdAt;
  final int updatedAt;
  final bool includeTextOverlay;
  final CollagePresetQuote presetQuote;
  final String customCaption;
  final String? catId;
  final String? catName;
  final String? memoryDateIso;
  final bool includeAppBranding;
  final String? exportedFilePath;
  final String? editorStateJson;
  final String title;
  final String? thumbnailFilePath;
  final String? watermarkCorner;
  final String? exportMetadataJson;

  CollageExportMetadata? get exportMetadata =>
      CollageExportMetadata.tryParse(exportMetadataJson);

  CollageTemplateDefinition get template =>
      CollageTemplateDefinition.byId(templateId);

  bool get hasValidPhotoCount =>
      template.isValidPhotoCount(sourcePhotoUris.length);

  /// All unique photo URIs referenced across [sourcePhotoUris] AND serialized
  /// [editorStateJson] layers (both photo layers and image backgrounds).
  List<String> get allReferencedPhotoUris {
    final seen = <String>{};
    final result = <String>[];
    void addUri(String raw) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return;
      if (seen.add(trimmed)) {
        result.add(trimmed);
      }
    }

    for (final uri in sourcePhotoUris) {
      addUri(uri);
    }
    for (final uri in extractEditorStatePhotoUris(editorStateJson)) {
      addUri(uri);
    }
    return List<String>.unmodifiable(result);
  }

  /// Defensively parses [editorStateJson] and returns all non-empty image URIs
  /// referenced by `photo` layers (`imageUri`) or `background` layers
  /// (`imagePath`). Never throws on null or malformed JSON.
  static List<String> extractEditorStatePhotoUris(String? editorStateJson) {
    final trimmed = editorStateJson?.trim();
    if (trimmed == null || trimmed.isEmpty) return const <String>[];
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map) return const <String>[];
      final rawLayers = decoded['layers'];
      if (rawLayers is! List) return const <String>[];

      final seen = <String>{};
      final result = <String>[];
      void addCandidate(Object? candidate) {
        if (candidate is! String) return;
        final uri = candidate.trim();
        if (uri.isEmpty) return;
        if (seen.add(uri)) {
          result.add(uri);
        }
      }

      for (final layer in rawLayers) {
        if (layer is! Map) continue;
        final type = layer['type'];
        if (type == 'photo') {
          addCandidate(layer['imageUri']);
        } else if (type == 'background') {
          addCandidate(layer['imagePath']);
        }
      }
      return List<String>.unmodifiable(result);
    } catch (_) {
      return const <String>[];
    }
  }

  /// Encodes [uris] into a compact JSON array string for SQLite storage.
  static String encodeSourcePhotoUris(
    List<String> uris, {
    List<String?> sourceMemoryIds = const <String?>[],
  }) {
    if (sourceMemoryIds.isEmpty) {
      return jsonEncode(uris);
    }
    if (sourceMemoryIds.length != uris.length) {
      throw ArgumentError('sourceMemoryIds must align with sourcePhotoUris');
    }
    if (sourceMemoryIds.every((id) => id == null)) return jsonEncode(uris);
    return jsonEncode(<String, Object?>{
      'version': 2,
      'photos': uris,
      'sourceMemoryIds': sourceMemoryIds,
    });
  }

  static CollageSourcePhotoData decodeSourcePhotoData(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is List<dynamic>) {
        final uris = decoded
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
        return CollageSourcePhotoData(
          photoUris: uris,
          sourceMemoryIds: List<String?>.filled(uris.length, null),
        );
      }
      if (decoded is Map<String, dynamic> && decoded['photos'] is List) {
        final uris = (decoded['photos'] as List)
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
        final rawIds = decoded['sourceMemoryIds'];
        final ids = rawIds is List
            ? rawIds
                  .map((id) => id is String && id.trim().isNotEmpty ? id : null)
                  .toList()
            : const <String?>[];
        return CollageSourcePhotoData(
          photoUris: uris,
          sourceMemoryIds: List<String?>.generate(
            uris.length,
            (index) => index < ids.length ? ids[index] : null,
          ),
        );
      }
    } catch (_) {}
    return const CollageSourcePhotoData(
      photoUris: <String>[],
      sourceMemoryIds: <String?>[],
    );
  }

  /// Safely decodes a JSON array string of source photo URIs, returning an
  /// empty list if the raw string is malformed or not a JSON list.
  static List<String> decodeSourcePhotoUris(String rawJson) {
    try {
      return decodeSourcePhotoData(rawJson).photoUris;
    } catch (_) {
      return const <String>[];
    }
  }

  CollageProject copyWith({
    String? id,
    CollageTemplateId? templateId,
    List<String>? sourcePhotoUris,
    List<String?>? sourceMemoryIds,
    int? createdAt,
    int? updatedAt,
    bool? includeTextOverlay,
    CollagePresetQuote? presetQuote,
    String? customCaption,
    String? catId,
    bool clearCat = false,
    String? catName,
    String? memoryDateIso,
    bool clearMemoryDate = false,
    bool? includeAppBranding,
    String? exportedFilePath,
    bool clearExportedFile = false,
    String? editorStateJson,
    bool clearEditorState = false,
    String? title,
    String? thumbnailFilePath,
    bool clearThumbnailFile = false,
    String? watermarkCorner,
    bool clearWatermarkCorner = false,
    String? exportMetadataJson,
    bool clearExportMetadata = false,
  }) {
    final nextPhotoUris = sourcePhotoUris ?? this.sourcePhotoUris;
    final nextMemoryIds =
        sourceMemoryIds ??
        (listEquals(nextPhotoUris, this.sourcePhotoUris)
            ? this.sourceMemoryIds
            : List<String?>.filled(nextPhotoUris.length, null));
    return CollageProject(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      sourcePhotoUris: nextPhotoUris,
      sourceMemoryIds: nextMemoryIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      includeTextOverlay: includeTextOverlay ?? this.includeTextOverlay,
      presetQuote: presetQuote ?? this.presetQuote,
      customCaption: customCaption ?? this.customCaption,
      catId: clearCat ? null : (catId ?? this.catId),
      catName: clearCat ? null : (catName ?? this.catName),
      memoryDateIso: clearMemoryDate
          ? null
          : (memoryDateIso ?? this.memoryDateIso),
      includeAppBranding: includeAppBranding ?? this.includeAppBranding,
      exportedFilePath: clearExportedFile
          ? null
          : (exportedFilePath ?? this.exportedFilePath),
      editorStateJson: clearEditorState
          ? null
          : (editorStateJson ?? this.editorStateJson),
      title: title ?? this.title,
      thumbnailFilePath: clearThumbnailFile
          ? null
          : (thumbnailFilePath ?? this.thumbnailFilePath),
      watermarkCorner: clearWatermarkCorner
          ? null
          : (watermarkCorner ?? this.watermarkCorner),
      exportMetadataJson: clearExportMetadata
          ? null
          : (exportMetadataJson ?? this.exportMetadataJson),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'templateId': templateId.storageKey,
      'sourcePhotoUris': sourcePhotoUris,
      'sourceMemoryIds': sourceMemoryIds,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'includeTextOverlay': includeTextOverlay,
      'presetQuote': presetQuote.storageKey,
      'customCaption': customCaption,
      'catId': catId,
      'catName': catName,
      'memoryDateIso': memoryDateIso,
      'includeAppBranding': includeAppBranding,
      'exportedFilePath': exportedFilePath,
      'editorStateJson': editorStateJson,
      'title': title,
      'thumbnailFilePath': thumbnailFilePath,
      'watermarkCorner': watermarkCorner,
      'exportMetadataJson': exportMetadataJson,
    };
  }

  factory CollageProject.fromJson(Map<String, dynamic> json) {
    final rawUris = (json['sourcePhotoUris'] as List<dynamic>?) ?? const [];
    final rawMemoryIds =
        (json['sourceMemoryIds'] as List<dynamic>?) ?? const [];
    final validUris = rawUris.indexed
        .where(
          (entry) =>
              entry.$2 is String && (entry.$2 as String).trim().isNotEmpty,
        )
        .toList(growable: false);
    return CollageProject(
      id: (json['id'] as String?) ?? '',
      templateId: CollageTemplateId.fromStorageKey(
        json['templateId'] as String?,
      ),
      sourcePhotoUris: validUris
          .map((entry) => (entry.$2 as String).trim())
          .toList(growable: false),
      sourceMemoryIds: List<String?>.generate(validUris.length, (index) {
        final sourceIndex = validUris[index].$1;
        return sourceIndex < rawMemoryIds.length &&
                rawMemoryIds[sourceIndex] is String
            ? rawMemoryIds[sourceIndex] as String
            : null;
      }),
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
      updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
      includeTextOverlay: (json['includeTextOverlay'] as bool?) ?? false,
      presetQuote: CollagePresetQuote.fromStorageKey(
        json['presetQuote'] as String?,
      ),
      customCaption: (json['customCaption'] as String?) ?? '',
      catId: json['catId'] as String?,
      catName: json['catName'] as String?,
      memoryDateIso: json['memoryDateIso'] as String?,
      includeAppBranding: (json['includeAppBranding'] as bool?) ?? false,
      exportedFilePath: json['exportedFilePath'] as String?,
      editorStateJson: json['editorStateJson'] as String?,
      title: (json['title'] as String?) ?? '',
      thumbnailFilePath: json['thumbnailFilePath'] as String?,
      watermarkCorner: json['watermarkCorner'] as String?,
      exportMetadataJson: json['exportMetadataJson'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CollageProject &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          templateId == other.templateId &&
          listEquals(sourcePhotoUris, other.sourcePhotoUris) &&
          listEquals(sourceMemoryIds, other.sourceMemoryIds) &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          includeTextOverlay == other.includeTextOverlay &&
          presetQuote == other.presetQuote &&
          customCaption == other.customCaption &&
          catId == other.catId &&
          catName == other.catName &&
          memoryDateIso == other.memoryDateIso &&
          includeAppBranding == other.includeAppBranding &&
          exportedFilePath == other.exportedFilePath &&
          editorStateJson == other.editorStateJson &&
          title == other.title &&
          thumbnailFilePath == other.thumbnailFilePath &&
          watermarkCorner == other.watermarkCorner &&
          exportMetadataJson == other.exportMetadataJson;

  @override
  int get hashCode => Object.hash(
    id,
    templateId,
    Object.hashAll(sourcePhotoUris),
    Object.hashAll(sourceMemoryIds),
    createdAt,
    updatedAt,
    includeTextOverlay,
    presetQuote,
    customCaption,
    catId,
    catName,
    memoryDateIso,
    includeAppBranding,
    exportedFilePath,
    editorStateJson,
    title,
    thumbnailFilePath,
    watermarkCorner,
    exportMetadataJson,
  );
}

@immutable
class CollageSourcePhotoData {
  const CollageSourcePhotoData({
    required this.photoUris,
    required this.sourceMemoryIds,
  });

  final List<String> photoUris;
  final List<String?> sourceMemoryIds;
}
