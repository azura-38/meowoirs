import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../domain/early_access/feature_access_metadata.dart';
import '../../services/photo_picker/local_photo_storage.dart';
import '../database/daos/cat_dao.dart';
import '../database/daos/collage_dao.dart';
import '../database/daos/memory_dao.dart';
import '../models/collage_project.dart';
import '../models/collage_template.dart';
import '../models/memory.dart';
import '../models/memory_photo_source.dart';

/// Raised when attempting to create or mutate a collage while early access is
/// locked or the user's entitlement state is unresolved.
class CollageAccessDeniedException implements Exception {
  const CollageAccessDeniedException(this.status);

  final FeatureAvailabilityStatus status;

  @override
  String toString() => 'CollageAccessDeniedException(status: ${status.name})';
}

/// Raised when updating a collage ID that does not exist in local storage.
class CollageNotFoundException implements Exception {
  const CollageNotFoundException(this.collageId);

  final String collageId;

  @override
  String toString() => 'CollageNotFoundException(id: $collageId)';
}

/// Local SQLite & file-safe repository for Memory Collage projects.
///
/// Key safety invariants:
/// - Newly picked device photos are copied into `<docsDir>/meowoirs_photos/` via
///   [LocalPhotoStorage.persistPickedPhoto] before metadata is stored; raw
///   temporary picker paths are never persisted directly when readable on disk.
/// - Deleting or cleaning up collages NEVER deletes original device gallery
///   photos or files still referenced by cats, memories, or other collages.
/// - Generated PNG files are stored and cleaned strictly inside `<docsDir>/collages/`.
/// - Read-only archive access during expired/unknown entitlement preserves all
///   previously saved collages untouched.
class CollageRepository {
  CollageRepository({
    required this.collageDao,
    required this.memoryDao,
    this.catDao,
    this.documentsDirProvider,
    DateTime Function()? clock,
    String Function()? idGenerator,
  }) : _clock = clock ?? DateTime.now,
       _idGenerator = idGenerator ?? const Uuid().v4;

  static const String collagesDirectoryName = 'collages';

  final CollageDao collageDao;
  final MemoryDao memoryDao;
  final CatDao? catDao;
  final Future<Directory> Function()? documentsDirProvider;
  final DateTime Function() _clock;
  final String Function() _idGenerator;

  String? _normalizePath(String? rawPath) {
    final trimmed = rawPath?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return p.normalize(trimmed);
  }

  /// Resolves `<docsDir>/collages/` without creating it unless requested.
  Future<Directory> resolveCollagesDirectory({
    bool createIfMissing = false,
  }) async {
    final docsDir =
        await (documentsDirProvider ?? getApplicationDocumentsDirectory)();
    final collagesDir = Directory(p.join(docsDir.path, collagesDirectoryName));
    if (createIfMissing && !collagesDir.existsSync()) {
      await collagesDir.create(recursive: true);
    }
    return collagesDir;
  }

  /// Returns `true` strictly when [rawPath] resides inside `<docsDir>/collages/`.
  /// Rejects external gallery files and `..` path traversal attempts.
  static bool isManagedCollageFilePath(
    String rawPath, {
    required Directory documentsDir,
  }) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty || trimmed.contains('\u0000')) return false;
    final collagesDir = p.normalize(
      p.join(documentsDir.path, collagesDirectoryName),
    );
    final normalizedTarget = p.normalize(trimmed);
    return p.isWithin(collagesDir, normalizedTarget);
  }

  /// Copies a single [XFile] picked from the device into `<docsDir>/meowoirs_photos/`.
  Future<String> persistPickedPhoto(XFile pickedFile) {
    return LocalPhotoStorage.persistPickedPhoto(
      pickedFile,
      documentsDirProvider: documentsDirProvider,
      idGenerator: _idGenerator,
    );
  }

  /// Persists multiple picked device photos into `<docsDir>/meowoirs_photos/`.
  Future<List<String>> persistPickedPhotos(List<XFile> pickedFiles) async {
    final persisted = <String>[];
    for (final picked in pickedFiles) {
      if (picked.path.trim().isEmpty) continue;
      final path = await persistPickedPhoto(picked);
      if (path.trim().isNotEmpty) {
        persisted.add(path);
      }
    }
    return List<String>.unmodifiable(persisted);
  }

  /// Ensures any readable local source photo path that sits outside
  /// `<docsDir>/meowoirs_photos/` (for instance a temporary `ImagePicker`
  /// cache path) is copied into app-private storage before DB insertion.
  Future<List<String>> _ensurePersistedPhotoUris(List<String> rawUris) async {
    if (rawUris.isEmpty) return const <String>[];
    final docsDir =
        await (documentsDirProvider ?? getApplicationDocumentsDirectory)();

    final result = <String>[];
    for (final raw in rawUris) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;

      if (LocalPhotoStorage.isManagedPhotoPath(
        trimmed,
        documentsDir: docsDir,
      )) {
        result.add(trimmed);
        continue;
      }

      final persisted = await LocalPhotoStorage.persistPickedPhoto(
        XFile(trimmed),
        documentsDirProvider: () async => docsDir,
        idGenerator: _idGenerator,
      );
      result.add(persisted.trim().isEmpty ? trimmed : persisted);
    }
    return List<String>.unmodifiable(result);
  }

  /// Safely resolves a stored photo URI without throwing on missing or broken paths.
  File? resolvePhotoFileSync(String? uri, {Directory? documentsDir}) {
    return LocalPhotoStorage.resolveExistingFileSync(
      uri,
      documentsDir: documentsDir,
    );
  }

  /// Inspects all [CollageProject.sourcePhotoUris] on disk, separating valid
  /// readable files from missing or broken paths.
  Future<CollagePhotoHealth> inspectProjectPhotos(
    CollageProject project,
  ) async {
    Directory? docsDir;
    try {
      docsDir =
          await (documentsDirProvider ?? getApplicationDocumentsDirectory)();
    } catch (_) {
      docsDir = LocalPhotoStorage.cachedDocumentsDir;
    }

    final valid = <String>[];
    final missing = <String>[];
    for (final uri in project.sourcePhotoUris) {
      final resolved = LocalPhotoStorage.resolveExistingFileSync(
        uri,
        documentsDir: docsDir,
      );
      if (resolved != null) {
        valid.add(resolved.path);
      } else {
        missing.add(uri);
      }
    }
    return CollagePhotoHealth(validPhotoUris: valid, missingPhotoUris: missing);
  }

  Future<List<MemoryPhotoSource>> _mapMemorySources(
    List<Memory> memories, {
    required bool onlyAvailable,
  }) async {
    Directory? docsDir;
    try {
      docsDir =
          await (documentsDirProvider ?? getApplicationDocumentsDirectory)();
    } catch (_) {
      docsDir = LocalPhotoStorage.cachedDocumentsDir;
    }

    final sources = <MemoryPhotoSource>[];
    for (final memory in memories) {
      final rawUri = memory.photoUri?.trim();
      if (rawUri == null || rawUri.isEmpty) continue;

      final resolved = LocalPhotoStorage.resolveExistingFileSync(
        rawUri,
        documentsDir: docsDir,
      );
      final isAvailable = resolved != null;
      if (onlyAvailable && !isAvailable) continue;

      sources.add(
        MemoryPhotoSource(
          memoryId: memory.id,
          catId: memory.catId,
          catName: memory.catName,
          photoUri: rawUri,
          resolvedFilePath: resolved?.path,
          note: memory.note,
          createdAt: memory.createdAt,
          isFileAvailable: isAvailable,
        ),
      );
    }
    return List<MemoryPhotoSource>.unmodifiable(sources);
  }

  /// Returns selectable photos from existing MEOWOIRS memories without
  /// duplicating managed files, optionally scoped to [catId].
  Future<List<MemoryPhotoSource>> getSelectableMemoryPhotos({
    String? catId,
    bool onlyAvailable = true,
  }) async {
    final memories = await memoryDao.getMemoriesWithPhotos(catId: catId);
    return _mapMemorySources(memories, onlyAvailable: onlyAvailable);
  }

  /// Reactive stream of selectable photos from existing MEOWOIRS memories.
  Stream<List<MemoryPhotoSource>> watchSelectableMemoryPhotos({
    String? catId,
    bool onlyAvailable = true,
  }) {
    final stream = (catId != null && catId.trim().isNotEmpty)
        ? memoryDao.watchMemoriesForCat(catId.trim())
        : memoryDao.watchAllMemories();
    return stream.asyncMap(
      (memories) => _mapMemorySources(memories, onlyAvailable: onlyAvailable),
    );
  }

  /// Creates and stores a new [CollageProject] (`createdAt == updatedAt`).
  ///
  /// When [accessEvaluation] is supplied and `!accessEvaluation.canCreateNew`,
  /// fails closed by throwing [CollageAccessDeniedException].
  Future<CollageProject> createCollage({
    required CollageTemplateId templateId,
    required List<String> sourcePhotoUris,
    List<String?> sourceMemoryIds = const <String?>[],
    bool includeTextOverlay = false,
    CollagePresetQuote presetQuote = CollagePresetQuote.none,
    String customCaption = '',
    String? catId,
    String? catName,
    String? memoryDateIso,
    bool includeAppBranding = false,
    String? exportedFilePath,
    FeatureAccessEvaluation? accessEvaluation,
  }) async {
    if (accessEvaluation != null && !accessEvaluation.canCreateNew) {
      throw CollageAccessDeniedException(accessEvaluation.availabilityStatus);
    }

    final alignedMemoryIds = _alignMemoryIds(sourcePhotoUris, sourceMemoryIds);
    final persistedUris = await _ensurePersistedPhotoUris(sourcePhotoUris);
    final nowMs = _clock().millisecondsSinceEpoch;
    final project = CollageProject(
      id: _idGenerator(),
      templateId: templateId,
      sourcePhotoUris: persistedUris,
      sourceMemoryIds: alignedMemoryIds,
      createdAt: nowMs,
      updatedAt: nowMs,
      includeTextOverlay: includeTextOverlay,
      presetQuote: presetQuote,
      customCaption: customCaption,
      catId: catId,
      catName: catName,
      memoryDateIso: memoryDateIso,
      includeAppBranding: includeAppBranding,
      exportedFilePath: exportedFilePath,
    );
    await collageDao.insertCollage(project);
    return project;
  }

  /// Updates an existing [CollageProject], strictly preserving [existing.createdAt]
  /// and advancing `updatedAt`.
  Future<CollageProject> updateCollage(
    CollageProject updated, {
    FeatureAccessEvaluation? accessEvaluation,
  }) async {
    if (accessEvaluation != null && !accessEvaluation.canCreateNew) {
      throw CollageAccessDeniedException(accessEvaluation.availabilityStatus);
    }

    final existing = await collageDao.getCollageById(updated.id);
    if (existing == null) {
      throw CollageNotFoundException(updated.id);
    }

    final persistedUris = await _ensurePersistedPhotoUris(
      updated.sourcePhotoUris,
    );
    final nowMs = _clock().millisecondsSinceEpoch;
    final nextUpdatedAt = nowMs >= existing.updatedAt
        ? nowMs
        : existing.updatedAt;

    final saved = updated.copyWith(
      sourcePhotoUris: persistedUris,
      createdAt: existing.createdAt,
      updatedAt: nextUpdatedAt,
    );
    await collageDao.updateCollage(saved);

    // Post-commit cleanup of any managed photo copies removed from this collage.
    final nextNormalizedUris = saved.sourcePhotoUris
        .map(_normalizePath)
        .whereType<String>()
        .toSet();
    for (final oldUri in existing.sourcePhotoUris) {
      final normalizedOld = _normalizePath(oldUri);
      if (normalizedOld != null &&
          !nextNormalizedUris.contains(normalizedOld)) {
        await _cleanupManagedPhotoIfUnreferenced(normalizedOld);
      }
    }

    // Post-commit cleanup of previous exported PNG if replaced/cleared.
    final oldExport = _normalizePath(existing.exportedFilePath);
    final nextExport = _normalizePath(saved.exportedFilePath);
    if (oldExport != null && oldExport != nextExport) {
      await _deleteManagedCollageFileIfUnused(oldExport);
    }

    return saved;
  }

  List<String?> _alignMemoryIds(List<String> uris, List<String?> ids) {
    if (ids.isEmpty) return List<String?>.filled(uris.length, null);
    if (ids.length != uris.length) {
      throw ArgumentError('sourceMemoryIds must align with sourcePhotoUris');
    }
    return List<String?>.unmodifiable(ids);
  }

  Stream<List<CollageProject>> watchSavedCollages() =>
      collageDao.watchAllCollages();

  Future<List<CollageProject>> getSavedCollages() =>
      collageDao.getAllCollages();

  Stream<CollageProject?> watchCollageById(String collageId) =>
      collageDao.watchCollageById(collageId);

  Future<CollageProject?> getCollageById(String collageId) =>
      collageDao.getCollageById(collageId);

  /// Combines saved [projects] with Phase 3.1.1 [FeatureAccessEvaluation] so
  /// UI layers respect read-only archive preservation when Premium expires.
  CollageArchiveSnapshot buildArchiveSnapshot({
    required List<CollageProject> projects,
    required FeatureAccessEvaluation evaluation,
  }) {
    return CollageArchiveSnapshot(
      projects: projects,
      accessMode: evaluation.savedArchiveAccessMode,
      canCreateNew: evaluation.canCreateNew,
      isReadOnly: evaluation.isSavedArchiveReadOnly,
    );
  }

  /// Checks whether [normalizedPath] is still referenced by any Cat, Memory,
  /// or saved Collage. Fails safe (`true`) if any reference lookup fails.
  Future<bool> isPhotoUriReferencedAcrossApp(String normalizedPath) async {
    try {
      final target = p.normalize(normalizedPath);
      final collageUris = await collageDao.getAllSourcePhotoUris();
      for (final uri in collageUris) {
        if (_normalizePath(uri) == target) return true;
      }

      final memoryUris = await memoryDao.getAllPhotoUris();
      for (final uri in memoryUris) {
        if (_normalizePath(uri) == target) return true;
      }

      if (catDao != null) {
        final catUris = await catDao!.getAllPhotoUris();
        for (final uri in catUris) {
          if (_normalizePath(uri) == target) return true;
        }
      }
      return false;
    } catch (_) {
      return true;
    }
  }

  Future<void> _cleanupManagedPhotoIfUnreferenced(String rawPath) async {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) return;
    try {
      await LocalPhotoStorage.deleteManagedPhotoIfUnused(
        trimmed,
        documentsDirProvider: documentsDirProvider,
        isReferencedElsewhere: isPhotoUriReferencedAcrossApp,
      );
    } catch (_) {
      // Never propagate post-commit cleanup failures.
    }
  }

  Future<bool> _deleteManagedCollageFileIfUnused(String? rawPath) async {
    final trimmed = rawPath?.trim() ?? '';
    if (trimmed.isEmpty) return false;

    try {
      final docsDir =
          await (documentsDirProvider ?? getApplicationDocumentsDirectory)();
      if (!isManagedCollageFilePath(trimmed, documentsDir: docsDir)) {
        return false;
      }

      final target = p.normalize(trimmed);

      // Protect exported paths still referenced by any remaining collage, and
      // never delete any path matching a source photo URI.
      final activeExports = (await collageDao.getAllExportedFilePaths())
          .map(_normalizePath)
          .whereType<String>()
          .toSet();
      if (activeExports.contains(target)) {
        return false;
      }

      final activeSources = (await collageDao.getAllSourcePhotoUris())
          .map(_normalizePath)
          .whereType<String>()
          .toSet();
      if (activeSources.contains(target)) {
        return false;
      }

      final file = File(target);
      if (!file.existsSync()) return false;
      await file.delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Safely deletes a saved collage record and its own app-managed artifacts.
  ///
  /// - Never deletes original user gallery photos.
  /// - Never deletes shared `meowoirs_photos/` files still used by cats,
  ///   memories, or other collages.
  Future<bool> deleteCollage(String collageId) async {
    final existing = await collageDao.getCollageById(collageId);
    if (existing == null) {
      return false;
    }

    final deletedCount = await collageDao.deleteCollageById(collageId);
    if (deletedCount <= 0) {
      return false;
    }

    final exportPath = _normalizePath(existing.exportedFilePath);
    if (exportPath != null) {
      await _deleteManagedCollageFileIfUnused(exportPath);
    }

    for (final sourceUri in existing.sourcePhotoUris) {
      await _cleanupManagedPhotoIfUnreferenced(sourceUri);
    }
    return true;
  }

  /// Deletes orphaned files inside `<docsDir>/collages/` that are no longer
  /// referenced by any saved collage in SQLite. Never touches external folders.
  Future<List<String>> cleanupOrphanedExportedFiles() async {
    final deletedPaths = <String>[];
    try {
      final docsDir =
          await (documentsDirProvider ?? getApplicationDocumentsDirectory)();
      final collagesDir = Directory(
        p.join(docsDir.path, collagesDirectoryName),
      );
      if (!collagesDir.existsSync()) {
        return const <String>[];
      }

      final activeExports = (await collageDao.getAllExportedFilePaths())
          .map(_normalizePath)
          .whereType<String>()
          .toSet();
      final protectedSources = (await collageDao.getAllSourcePhotoUris())
          .map(_normalizePath)
          .whereType<String>()
          .toSet();

      for (final entity in collagesDir.listSync(followLinks: false)) {
        if (entity is! File) continue;
        final normalizedPath = p.normalize(entity.path);
        if (!isManagedCollageFilePath(normalizedPath, documentsDir: docsDir)) {
          continue;
        }
        if (activeExports.contains(normalizedPath) ||
            protectedSources.contains(normalizedPath)) {
          continue;
        }
        try {
          await entity.delete();
          deletedPaths.add(normalizedPath);
        } catch (_) {}
      }
    } catch (_) {}
    return List<String>.unmodifiable(deletedPaths);
  }

  /// Clears all collage metadata, cleans `<docsDir>/collages/`, and removes any
  /// unreferenced managed copies in `<docsDir>/meowoirs_photos/`.
  Future<void> clearAllCollages() async {
    final previousSources = await collageDao.getAllSourcePhotoUris();
    await collageDao.deleteAllCollages();
    await cleanupOrphanedExportedFiles();
    for (final uri in previousSources.toSet()) {
      await _cleanupManagedPhotoIfUnreferenced(uri);
    }
  }
}
