import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../domain/early_access/collage_access_policy.dart';
import '../../domain/early_access/feature_access_metadata.dart';
import '../../services/crashlytics/crashlytics_service.dart';
import '../../services/photo_picker/local_photo_storage.dart';
import '../database/daos/cat_dao.dart';
import '../database/daos/collage_dao.dart';
import '../database/daos/memory_dao.dart';
import '../models/collage_project.dart';
import '../models/collage_template.dart';
import '../models/memory.dart';
import '../models/memory_photo_source.dart';
import 'drift_meowoirs_repository.dart' show LocalDatabaseException;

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
  final Map<String, Future<void>> _inFlightByCollageId =
      <String, Future<void>>{};

  Future<T> _runSerialized<T>(
    String lockKey,
    Future<T> Function() action,
  ) async {
    final previous = _inFlightByCollageId[lockKey] ?? Future<void>.value();
    final gate = Completer<void>();
    final queued = previous.catchError((_) {}).then((_) => gate.future);
    _inFlightByCollageId[lockKey] = queued;

    await previous.catchError((_) {});
    try {
      return await action();
    } finally {
      if (!gate.isCompleted) {
        gate.complete();
      }
      if (identical(_inFlightByCollageId[lockKey], queued)) {
        _inFlightByCollageId.remove(lockKey);
      }
    }
  }

  LocalDatabaseException _sanitizedDbError(Object error, String operation) {
    final rawType = error.runtimeType.toString();
    final safeType = RegExp(r'^[A-Za-z0-9_<>., ]{1,64}$').hasMatch(rawType)
        ? rawType
        : 'DatabaseException';
    return LocalDatabaseException(operation: operation, causeType: safeType);
  }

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

  Future<String> _persistSingleUriIfNeeded(
    String rawUri, {
    required Directory docsDir,
  }) async {
    final trimmed = rawUri.trim();
    if (trimmed.isEmpty) return trimmed;
    if (trimmed.startsWith('assets/')) return trimmed;
    if (LocalPhotoStorage.isManagedPhotoPath(trimmed, documentsDir: docsDir)) {
      return trimmed;
    }
    final persisted = await LocalPhotoStorage.persistPickedPhoto(
      XFile(trimmed),
      documentsDirProvider: () async => docsDir,
      idGenerator: _idGenerator,
    );
    return persisted.trim().isEmpty ? trimmed : persisted;
  }

  /// Ensures any readable local source photo path that sits outside
  /// `<docsDir>/meowoirs_photos/` (for instance a temporary `ImagePicker`
  /// cache path) is copied into app-private storage before DB insertion.
  Future<List<String>> _ensurePersistedPhotoUris(
    List<String> rawUris, {
    Directory? resolvedDocsDir,
  }) async {
    if (rawUris.isEmpty) return const <String>[];
    final docsDir =
        resolvedDocsDir ??
        await (documentsDirProvider ?? getApplicationDocumentsDirectory)();

    final result = <String>[];
    for (final raw in rawUris) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;
      result.add(await _persistSingleUriIfNeeded(trimmed, docsDir: docsDir));
    }
    return List<String>.unmodifiable(result);
  }

  /// Ensures any temporary picker path inside [editorStateJson] (`photo.imageUri`
  /// or `background.imagePath`) is also persisted inside `meowoirs_photos/`
  /// prior to saving in SQLite. Returns malformed JSON unchanged.
  Future<String?> _ensurePersistedEditorStateJson(
    String? rawEditorStateJson, {
    required Directory docsDir,
  }) async {
    final trimmed = rawEditorStateJson?.trim();
    if (trimmed == null || trimmed.isEmpty) return rawEditorStateJson;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map) return rawEditorStateJson;
      final rawLayers = decoded['layers'];
      if (rawLayers is! List) return rawEditorStateJson;

      var changed = false;
      for (final rawLayer in rawLayers) {
        if (rawLayer is! Map) continue;
        final type = rawLayer['type'];
        if (type == 'photo') {
          final rawUri = rawLayer['imageUri'];
          if (rawUri is String && rawUri.trim().isNotEmpty) {
            final nextUri = await _persistSingleUriIfNeeded(
              rawUri,
              docsDir: docsDir,
            );
            if (nextUri != rawUri) {
              rawLayer['imageUri'] = nextUri;
              changed = true;
            }
          }
        } else if (type == 'background') {
          final rawPath = rawLayer['imagePath'];
          if (rawPath is String && rawPath.trim().isNotEmpty) {
            final nextPath = await _persistSingleUriIfNeeded(
              rawPath,
              docsDir: docsDir,
            );
            if (nextPath != rawPath) {
              rawLayer['imagePath'] = nextPath;
              changed = true;
            }
          }
        }
      }
      return changed ? jsonEncode(decoded) : rawEditorStateJson;
    } catch (_) {
      return rawEditorStateJson;
    }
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
  /// When [editorAccess] is supplied, enforces the centralized Collage Free/
  /// Premium policy (blocking locked premium showcase templates for Free users
  /// and forcing mandatory MEOWOIRS branding for non-premium users).
  /// When only [accessEvaluation] is supplied and `!accessEvaluation.canCreateNew`,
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
    String? editorStateJson,
    String title = '',
    String? thumbnailFilePath,
    String? watermarkCorner,
    String? exportMetadataJson,
    FeatureAccessEvaluation? accessEvaluation,
    CollageEditorAccess? editorAccess,
  }) async {
    if (editorAccess != null) {
      if (!editorAccess.canPersistOrExportStateJson(editorStateJson)) {
        throw const CollageAccessDeniedException(
          FeatureAvailabilityStatus.premiumEarlyAccessLocked,
        );
      }
    } else if (accessEvaluation != null && !accessEvaluation.canCreateNew) {
      throw CollageAccessDeniedException(accessEvaluation.availabilityStatus);
    }

    final effectiveBranding = editorAccess != null
        ? editorAccess.shouldIncludeBranding(
            premiumShowBrandingPreference: includeAppBranding,
          )
        : includeAppBranding;

    final alignedMemoryIds = _alignMemoryIds(sourcePhotoUris, sourceMemoryIds);
    final docsDir =
        await (documentsDirProvider ?? getApplicationDocumentsDirectory)();
    final persistedUris = await _ensurePersistedPhotoUris(
      sourcePhotoUris,
      resolvedDocsDir: docsDir,
    );
    final persistedEditorJson = await _ensurePersistedEditorStateJson(
      editorStateJson,
      docsDir: docsDir,
    );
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
      includeAppBranding: effectiveBranding,
      exportedFilePath: exportedFilePath,
      editorStateJson: persistedEditorJson,
      title: title,
      thumbnailFilePath: thumbnailFilePath,
      watermarkCorner: watermarkCorner,
      exportMetadataJson: exportMetadataJson,
    );
    try {
      await collageDao.attachedDatabase.transaction(() async {
        await collageDao.insertCollage(project);
      });
    } catch (e, stack) {
      final sanitized = _sanitizedDbError(e, 'createCollage');
      await CrashlyticsService.instance.recordNonFatal(
        sanitized,
        stack,
        reason: 'CollageRepository.createCollage failed',
      );
      Error.throwWithStackTrace(sanitized, stack);
    }
    return project;
  }

  /// Updates an existing [CollageProject] inside a serialized per-ID
  /// transaction, strictly preserving [existing.createdAt] and advancing `updatedAt`.
  Future<CollageProject> updateCollage(
    CollageProject updated, {
    FeatureAccessEvaluation? accessEvaluation,
    CollageEditorAccess? editorAccess,
  }) async {
    if (editorAccess != null) {
      if (!editorAccess.canPersistOrExportStateJson(updated.editorStateJson)) {
        throw const CollageAccessDeniedException(
          FeatureAvailabilityStatus.premiumEarlyAccessLocked,
        );
      }
    } else if (accessEvaluation != null && !accessEvaluation.canCreateNew) {
      throw CollageAccessDeniedException(accessEvaluation.availabilityStatus);
    }

    final effectiveBranding = editorAccess != null
        ? editorAccess.shouldIncludeBranding(
            premiumShowBrandingPreference: updated.includeAppBranding,
          )
        : updated.includeAppBranding;

    return _runSerialized(updated.id, () async {
      final docsDir =
          await (documentsDirProvider ?? getApplicationDocumentsDirectory)();
      final persistedUris = await _ensurePersistedPhotoUris(
        updated.sourcePhotoUris,
        resolvedDocsDir: docsDir,
      );
      final persistedEditorJson = await _ensurePersistedEditorStateJson(
        updated.editorStateJson,
        docsDir: docsDir,
      );

      late final CollageProject existing;
      late final CollageProject saved;
      try {
        await collageDao.attachedDatabase.transaction(() async {
          final current = await collageDao.getCollageById(updated.id);
          if (current == null) {
            throw CollageNotFoundException(updated.id);
          }
          existing = current;

          final nowMs = _clock().millisecondsSinceEpoch;
          final nextUpdatedAt = nowMs >= current.updatedAt
              ? nowMs
              : current.updatedAt;

          saved = updated.copyWith(
            sourcePhotoUris: persistedUris,
            editorStateJson: persistedEditorJson,
            includeAppBranding: effectiveBranding,
            createdAt: current.createdAt,
            updatedAt: nextUpdatedAt,
          );
          await collageDao.updateCollage(saved);
        });
      } on CollageNotFoundException {
        rethrow;
      } catch (e, stack) {
        final sanitized = _sanitizedDbError(e, 'updateCollage');
        await CrashlyticsService.instance.recordNonFatal(
          sanitized,
          stack,
          reason: 'CollageRepository.updateCollage failed',
        );
        Error.throwWithStackTrace(sanitized, stack);
      }

      // Post-commit cleanup of any managed photo copies removed from this collage.
      final nextRefs = saved.allReferencedPhotoUris;
      for (final oldUri in existing.allReferencedPhotoUris) {
        final stillInSaved = nextRefs.any(
          (nextUri) => LocalPhotoStorage.pathsReferToSamePhoto(
            oldUri,
            nextUri,
            documentsDir: docsDir,
          ),
        );
        if (!stillInSaved) {
          await _cleanupManagedPhotoIfUnreferenced(oldUri);
        }
      }

      // Post-commit cleanup of previous exported PNG and thumbnail if replaced/cleared.
      final oldExport = _normalizePath(existing.exportedFilePath);
      final nextExport = _normalizePath(saved.exportedFilePath);
      if (oldExport != null && oldExport != nextExport) {
        await _deleteManagedCollageFileIfUnused(oldExport);
      }
      final oldThumb = _normalizePath(existing.thumbnailFilePath);
      final nextThumb = _normalizePath(saved.thumbnailFilePath);
      if (oldThumb != null && oldThumb != nextThumb) {
        await _deleteManagedCollageFileIfUnused(oldThumb);
      }

      return saved;
    });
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
  /// or saved Collage (including `editorStateJson` photo & background layers and
  /// relocated iOS container paths). Fails safe (`true`) if any reference lookup fails.
  Future<bool> isPhotoUriReferencedAcrossApp(String normalizedPath) async {
    try {
      Directory? docsDir = LocalPhotoStorage.cachedDocumentsDir;
      if (documentsDirProvider != null) {
        try {
          docsDir = await documentsDirProvider!();
        } catch (_) {}
      }

      final collageUris = await collageDao.getAllSourcePhotoUris();
      for (final uri in collageUris) {
        if (LocalPhotoStorage.pathsReferToSamePhoto(
          uri,
          normalizedPath,
          documentsDir: docsDir,
        )) {
          return true;
        }
      }

      final memoryUris = await memoryDao.getAllPhotoUris();
      for (final uri in memoryUris) {
        if (LocalPhotoStorage.pathsReferToSamePhoto(
          uri,
          normalizedPath,
          documentsDir: docsDir,
        )) {
          return true;
        }
      }

      if (catDao != null) {
        final catUris = await catDao!.getAllPhotoUris();
        for (final uri in catUris) {
          if (LocalPhotoStorage.pathsReferToSamePhoto(
            uri,
            normalizedPath,
            documentsDir: docsDir,
          )) {
            return true;
          }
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
  /// - Serialized per-ID inside an atomic SQLite transaction.
  /// - Never deletes original user gallery photos.
  /// - Never deletes shared `meowoirs_photos/` files still used by cats,
  ///   memories, or other collages.
  Future<bool> deleteCollage(String collageId) async {
    return _runSerialized(collageId, () async {
      CollageProject? existing;
      var deletedCount = 0;
      try {
        await collageDao.attachedDatabase.transaction(() async {
          existing = await collageDao.getCollageById(collageId);
          if (existing == null) return;
          deletedCount = await collageDao.deleteCollageById(collageId);
        });
      } catch (e, stack) {
        final sanitized = _sanitizedDbError(e, 'deleteCollage');
        await CrashlyticsService.instance.recordNonFatal(
          sanitized,
          stack,
          reason: 'CollageRepository.deleteCollage failed',
        );
        Error.throwWithStackTrace(sanitized, stack);
      }

      if (existing == null || deletedCount <= 0) {
        return false;
      }

      final exportPath = _normalizePath(existing!.exportedFilePath);
      if (exportPath != null) {
        await _deleteManagedCollageFileIfUnused(exportPath);
      }
      final thumbPath = _normalizePath(existing!.thumbnailFilePath);
      if (thumbPath != null) {
        await _deleteManagedCollageFileIfUnused(thumbPath);
      }

      for (final sourceUri in existing!.allReferencedPhotoUris) {
        await _cleanupManagedPhotoIfUnreferenced(sourceUri);
      }
      return true;
    });
  }

  /// Deletes orphaned files inside `<docsDir>/collages/` that are no longer
  /// referenced by any saved collage in SQLite. Never touches external folders.
  Future<List<String>> cleanupOrphanedExportedFiles({
    bool dryRun = false,
    Duration minAge = Duration.zero,
    DateTime Function()? nowProvider,
  }) async {
    final orphanPaths = <String>[];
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

      final effectiveMinAge = minAge.isNegative ? Duration.zero : minAge;
      final cutoff = effectiveMinAge > Duration.zero
          ? (nowProvider ?? DateTime.now)().subtract(effectiveMinAge)
          : null;

      final scanDirs = <Directory>[
        collagesDir,
        Directory(p.join(collagesDir.path, 'thumbs')),
      ];
      for (final scanDir in scanDirs) {
        if (!scanDir.existsSync()) continue;
        for (final entity in scanDir.listSync(followLinks: false)) {
          if (entity is! File) continue;
          final normalizedPath = p.normalize(entity.path);
          if (!isManagedCollageFilePath(
            normalizedPath,
            documentsDir: docsDir,
          )) {
            continue;
          }
          if (activeExports.contains(normalizedPath) ||
              protectedSources.contains(normalizedPath)) {
            continue;
          }
          if (cutoff != null &&
              (await entity.stat()).modified.isAfter(cutoff)) {
            continue;
          }
          if (dryRun) {
            orphanPaths.add(normalizedPath);
            continue;
          }
          try {
            await entity.delete();
            orphanPaths.add(normalizedPath);
          } catch (_) {}
        }
      }
    } catch (_) {}
    return List<String>.unmodifiable(orphanPaths);
  }

  /// Clears all collage metadata, cleans `<docsDir>/collages/`, and removes any
  /// unreferenced managed copies in `<docsDir>/meowoirs_photos/`.
  Future<void> clearAllCollages() async {
    late final List<String> previousSources;
    try {
      await collageDao.attachedDatabase.transaction(() async {
        previousSources = await collageDao.getAllSourcePhotoUris();
        await collageDao.deleteAllCollages();
      });
    } catch (e, stack) {
      final sanitized = _sanitizedDbError(e, 'clearAllCollages');
      await CrashlyticsService.instance.recordNonFatal(
        sanitized,
        stack,
        reason: 'CollageRepository.clearAllCollages failed',
      );
      Error.throwWithStackTrace(sanitized, stack);
    }

    await cleanupOrphanedExportedFiles();
    for (final uri in previousSources.toSet()) {
      await _cleanupManagedPhotoIfUnreferenced(uri);
    }
  }
}
