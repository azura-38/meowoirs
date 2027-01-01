import 'package:flutter/foundation.dart';

import '../../domain/early_access/feature_access_metadata.dart';
import 'collage_project.dart';

/// Represents an existing MEOWOIRS cat memory photo eligible for selection
/// inside the Memory Collage builder.
@immutable
class MemoryPhotoSource {
  const MemoryPhotoSource({
    required this.memoryId,
    required this.catId,
    required this.catName,
    required this.photoUri,
    required this.resolvedFilePath,
    required this.note,
    required this.createdAt,
    required this.isFileAvailable,
  });

  final String memoryId;
  final String catId;
  final String catName;
  final String photoUri;
  final String? resolvedFilePath;
  final String note;
  final int createdAt;
  final bool isFileAvailable;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MemoryPhotoSource &&
          runtimeType == other.runtimeType &&
          memoryId == other.memoryId &&
          catId == other.catId &&
          catName == other.catName &&
          photoUri == other.photoUri &&
          resolvedFilePath == other.resolvedFilePath &&
          note == other.note &&
          createdAt == other.createdAt &&
          isFileAvailable == other.isFileAvailable;

  @override
  int get hashCode => Object.hash(
    memoryId,
    catId,
    catName,
    photoUri,
    resolvedFilePath,
    note,
    createdAt,
    isFileAvailable,
  );
}

/// Diagnostic inspection summarizing which source photos in a [CollageProject]
/// currently resolve to readable local files versus missing/broken paths.
@immutable
class CollagePhotoHealth {
  CollagePhotoHealth({
    required List<String> validPhotoUris,
    required List<String> missingPhotoUris,
  }) : validPhotoUris = List<String>.unmodifiable(validPhotoUris),
       missingPhotoUris = List<String>.unmodifiable(missingPhotoUris);

  final List<String> validPhotoUris;
  final List<String> missingPhotoUris;

  bool get hasMissingPhotos => missingPhotoUris.isNotEmpty;
  bool get hasAnyValidPhotos => validPhotoUris.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CollagePhotoHealth &&
          runtimeType == other.runtimeType &&
          listEquals(validPhotoUris, other.validPhotoUris) &&
          listEquals(missingPhotoUris, other.missingPhotoUris);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(validPhotoUris),
    Object.hashAll(missingPhotoUris),
  );
}

/// Archive view model combining saved [CollageProject] records with the active
/// Phase 3.1.1 [SavedArchiveAccessMode] policy.
@immutable
class CollageArchiveSnapshot {
  CollageArchiveSnapshot({
    required List<CollageProject> projects,
    required this.accessMode,
    required this.canCreateNew,
    required this.isReadOnly,
  }) : projects = List<CollageProject>.unmodifiable(projects);

  final List<CollageProject> projects;
  final SavedArchiveAccessMode accessMode;
  final bool canCreateNew;
  final bool isReadOnly;

  bool get preservesExistingSavedItems => true;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CollageArchiveSnapshot &&
          runtimeType == other.runtimeType &&
          listEquals(projects, other.projects) &&
          accessMode == other.accessMode &&
          canCreateNew == other.canCreateNew &&
          isReadOnly == other.isReadOnly;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(projects),
    accessMode,
    canCreateNew,
    isReadOnly,
  );
}
