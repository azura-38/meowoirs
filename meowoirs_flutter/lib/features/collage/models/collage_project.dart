import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'collage_template.dart';

/// Emotional preset caption keys optional for collage text overlays.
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

/// Immutable domain model representing a locally persisted Meowoirs Collage project.
///
/// - [sourcePhotoUris] are references to the user's selected gallery/memory photos
///   and are NEVER deleted when a collage is deleted or cleaned up.
/// - [exportedFilePath] points to the rendered collage image inside the app-owned
///   `collages/` directory.
/// - [includeTextOverlay] defaults to `false` so text is never forced onto exported
///   collages unless explicitly chosen by the user.
/// - [includeAppBranding] defaults to `false` so app branding is never placed over
///   user photos unless explicitly selected.
@immutable
class CollageProject {
  const CollageProject({
    required this.id,
    required this.templateId,
    required this.sourcePhotoUris,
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
  });

  final String id;
  final CollageTemplateId templateId;
  final List<String> sourcePhotoUris;
  final int createdAt;
  final int updatedAt;

  /// Whether any text overlay (preset quote, custom caption, cat name, or date)
  /// should appear on the collage. Defaults to `false`.
  final bool includeTextOverlay;

  final CollagePresetQuote presetQuote;
  final String customCaption;
  final String? catId;
  final String? catName;
  final String? memoryDateIso;

  /// Whether subtle Meowoirs branding is included. Defaults to `false`.
  final bool includeAppBranding;

  /// Path to the generated PNG inside the app-owned `collages/` folder.
  final String? exportedFilePath;

  CollageTemplateDefinition get template =>
      CollageTemplateDefinition.byId(templateId);

  bool get hasValidPhotoCount =>
      template.isValidPhotoCount(sourcePhotoUris.length);

  CollageProject copyWith({
    String? id,
    CollageTemplateId? templateId,
    List<String>? sourcePhotoUris,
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
  }) {
    return CollageProject(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      sourcePhotoUris: sourcePhotoUris ?? this.sourcePhotoUris,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      includeTextOverlay: includeTextOverlay ?? this.includeTextOverlay,
      presetQuote: presetQuote ?? this.presetQuote,
      customCaption: customCaption ?? this.customCaption,
      catId: clearCat ? null : (catId ?? this.catId),
      catName: clearCat ? null : (catName ?? this.catName),
      memoryDateIso:
          clearMemoryDate ? null : (memoryDateIso ?? this.memoryDateIso),
      includeAppBranding: includeAppBranding ?? this.includeAppBranding,
      exportedFilePath: clearExportedFile
          ? null
          : (exportedFilePath ?? this.exportedFilePath),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'templateId': templateId.storageKey,
      'sourcePhotoUris': sourcePhotoUris,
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
    };
  }

  factory CollageProject.fromJson(Map<String, dynamic> json) {
    final rawUris = (json['sourcePhotoUris'] as List<dynamic>?) ?? const [];
    return CollageProject(
      id: (json['id'] as String?) ?? '',
      templateId: CollageTemplateId.fromStorageKey(
        json['templateId'] as String?,
      ),
      sourcePhotoUris: rawUris.whereType<String>().toList(growable: false),
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
      updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
      includeTextOverlay: json['includeTextOverlay'] == true,
      presetQuote: CollagePresetQuote.fromStorageKey(
        json['presetQuote'] as String?,
      ),
      customCaption: (json['customCaption'] as String?) ?? '',
      catId: json['catId'] as String?,
      catName: json['catName'] as String?,
      memoryDateIso: json['memoryDateIso'] as String?,
      includeAppBranding: json['includeAppBranding'] == true,
      exportedFilePath: json['exportedFilePath'] as String?,
    );
  }

  static String encodeList(List<CollageProject> projects) {
    return jsonEncode(projects.map((p) => p.toJson()).toList());
  }

  static List<CollageProject> decodeList(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CollageProject.fromJson)
          .where((p) => p.id.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }
}
