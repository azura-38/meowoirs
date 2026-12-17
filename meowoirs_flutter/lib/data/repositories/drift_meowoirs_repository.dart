import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../services/crashlytics/crashlytics_service.dart';
import '../../services/photo_picker/local_photo_storage.dart';
import '../database/daos/cat_dao.dart';
import '../database/daos/collage_dao.dart';
import '../database/daos/memory_dao.dart';
import '../models/cat.dart';
import '../models/memory.dart';
import 'meowoirs_repository.dart';
import 'preferences_repository.dart';

/// Sanitized database failure raised to callers so even uncaught repository
/// errors never expose bound user content (cat names, notes, moods, photo URIs).
class LocalDatabaseException implements Exception {
  const LocalDatabaseException({
    required this.operation,
    required this.causeType,
  });

  final String operation;
  final String causeType;

  @override
  String toString() => 'LocalDatabaseException: $operation failed ($causeType)';
}

/// Drift-backed persistent implementation of MeowoirsRepository.
/// Exact parity with RoomMeowoirsRepository in MeowoirsRepository.kt.
class DriftMeowoirsRepository implements MeowoirsRepository {
  DriftMeowoirsRepository({
    required this.catDao,
    required this.memoryDao,
    this.collageDao,
    this.preferencesRepository,
    this.documentsDirProvider,
  });

  final CatDao catDao;
  final MemoryDao memoryDao;
  final CollageDao? collageDao;
  final PreferencesRepository? preferencesRepository;
  final Future<Directory> Function()? documentsDirProvider;

  String? _normalizePhotoUri(String? rawUri) {
    final trimmed = rawUri?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return p.normalize(trimmed);
  }

  /// Returns whether any saved [Cat], [Memory], or Collage row currently
  /// references [normalizedTarget] (one-shot DAO check across direct paths and
  /// relocated iOS `meowoirs_photos/` paths without stream subscriptions).
  Future<bool> isPhotoUriReferenced(String normalizedTarget) async {
    Directory? docsDir = LocalPhotoStorage.cachedDocumentsDir;
    if (documentsDirProvider != null) {
      try {
        docsDir = await documentsDirProvider!();
      } catch (_) {}
    }
    final catUris = await catDao.getAllPhotoUris();
    final memoryUris = await memoryDao.getAllPhotoUris();
    final collageUris =
        await collageDao?.getAllSourcePhotoUris() ?? const <String>[];
    for (final uri in [...catUris, ...memoryUris, ...collageUris]) {
      if (LocalPhotoStorage.pathsReferToSamePhoto(
        uri,
        normalizedTarget,
        documentsDir: docsDir,
      )) {
        return true;
      }
    }
    return false;
  }

  Future<void> _cleanupManagedPhotoIfUnreferenced(String? photoUri) async {
    final trimmed = photoUri?.trim();
    if (trimmed == null || trimmed.isEmpty) return;
    try {
      await LocalPhotoStorage.deleteManagedPhotoIfUnused(
        trimmed,
        documentsDirProvider: documentsDirProvider,
        isReferencedElsewhere: isPhotoUriReferenced,
      );
    } catch (_) {
      // Never allow post-commit orphan cleanup to fail an already succeeded DB op.
    }
  }

  /// Strips potentially user-generated SQL query arguments (cat names, notes,
  /// photo URIs) from Drift/SQLite exceptions before forwarding diagnostics or
  /// throwing to callers.
  LocalDatabaseException sanitizedDiagnosticError(
    Object error,
    String operation,
  ) {
    final rawType = error.runtimeType.toString();
    final safeType = RegExp(r'^[A-Za-z0-9_<>., ]{1,64}$').hasMatch(rawType)
        ? rawType
        : 'DatabaseException';
    return LocalDatabaseException(operation: operation, causeType: safeType);
  }

  @override
  Stream<List<Cat>> getCats() {
    return catDao.watchAllCats();
  }

  @override
  Stream<List<Memory>> getRecentMemories({int limit = 10}) {
    return memoryDao.watchRecentMemories(limit);
  }

  @override
  Stream<List<Memory>> getAllMemories() {
    return memoryDao.watchAllMemories();
  }

  @override
  Stream<Cat?> getCatById(String catId) {
    return catDao.watchCatById(catId);
  }

  @override
  Stream<List<Memory>> getMemoriesForCat(String catId) {
    return memoryDao.watchMemoriesForCat(catId);
  }

  @override
  Stream<int> getMemoryCountForCat(String catId) {
    return memoryDao.watchMemoryCountForCat(catId);
  }

  @override
  Future<void> addCat(Cat cat) async {
    try {
      await catDao.insertCat(cat);
    } catch (e, stack) {
      final sanitized = sanitizedDiagnosticError(e, 'addCat');
      await CrashlyticsService.instance.recordNonFatal(
        sanitized,
        stack,
        reason: 'DriftMeowoirsRepository.addCat failed',
      );
      Error.throwWithStackTrace(sanitized, stack);
    }
  }

  @override
  Future<void> updateCat(Cat cat) async {
    String? previousPhotoUri;
    try {
      previousPhotoUri = (await catDao.getCatById(cat.id))?.photoUri;
      await catDao.attachedDatabase.transaction(() async {
        await catDao.updateCat(cat);
        // Denormalized catName synchronization across memories and collages
        await memoryDao.updateCatNameForMemories(cat.id, cat.name);
        await collageDao?.updateCatNameForCollages(cat.id, cat.name);
      });
    } catch (e, stack) {
      final sanitized = sanitizedDiagnosticError(e, 'updateCat');
      await CrashlyticsService.instance.recordNonFatal(
        sanitized,
        stack,
        reason: 'DriftMeowoirsRepository.updateCat failed',
      );
      Error.throwWithStackTrace(sanitized, stack);
    }

    if (previousPhotoUri != null &&
        _normalizePhotoUri(previousPhotoUri) !=
            _normalizePhotoUri(cat.photoUri)) {
      await _cleanupManagedPhotoIfUnreferenced(previousPhotoUri);
    }
  }

  @override
  Future<void> deleteCat(String catId) async {
    String? deletedPhotoUri;
    try {
      deletedPhotoUri = (await catDao.getCatById(catId))?.photoUri;
      await catDao.attachedDatabase.transaction(() async {
        await catDao.deleteCatById(catId);
        await collageDao?.clearCatReference(catId);
      });
      // Clear favorite cat preference if it matches deleted cat
      await preferencesRepository?.clearFavoriteCatIfMatches(catId);
    } catch (e, stack) {
      final sanitized = sanitizedDiagnosticError(e, 'deleteCat');
      await CrashlyticsService.instance.recordNonFatal(
        sanitized,
        stack,
        reason: 'DriftMeowoirsRepository.deleteCat failed',
      );
      Error.throwWithStackTrace(sanitized, stack);
    }

    await _cleanupManagedPhotoIfUnreferenced(deletedPhotoUri);
  }

  @override
  Stream<Memory?> getMemoryById(String memoryId) {
    return memoryDao.watchMemoryById(memoryId);
  }

  @override
  Future<void> addMemory(Memory memory) async {
    try {
      await memoryDao.insertMemory(memory);
    } catch (e, stack) {
      final sanitized = sanitizedDiagnosticError(e, 'addMemory');
      await CrashlyticsService.instance.recordNonFatal(
        sanitized,
        stack,
        reason: 'DriftMeowoirsRepository.addMemory failed',
      );
      Error.throwWithStackTrace(sanitized, stack);
    }
  }

  @override
  Future<void> updateMemory(Memory memory) async {
    String? previousPhotoUri;
    try {
      previousPhotoUri = (await memoryDao.getMemoryById(memory.id))?.photoUri;
      await memoryDao.updateMemory(memory);
    } catch (e, stack) {
      final sanitized = sanitizedDiagnosticError(e, 'updateMemory');
      await CrashlyticsService.instance.recordNonFatal(
        sanitized,
        stack,
        reason: 'DriftMeowoirsRepository.updateMemory failed',
      );
      Error.throwWithStackTrace(sanitized, stack);
    }

    if (previousPhotoUri != null &&
        _normalizePhotoUri(previousPhotoUri) !=
            _normalizePhotoUri(memory.photoUri)) {
      await _cleanupManagedPhotoIfUnreferenced(previousPhotoUri);
    }
  }

  @override
  Future<void> deleteMemory(String memoryId) async {
    String? deletedPhotoUri;
    try {
      deletedPhotoUri = (await memoryDao.getMemoryById(memoryId))?.photoUri;
      await memoryDao.deleteMemoryById(memoryId);
    } catch (e, stack) {
      final sanitized = sanitizedDiagnosticError(e, 'deleteMemory');
      await CrashlyticsService.instance.recordNonFatal(
        sanitized,
        stack,
        reason: 'DriftMeowoirsRepository.deleteMemory failed',
      );
      Error.throwWithStackTrace(sanitized, stack);
    }

    await _cleanupManagedPhotoIfUnreferenced(deletedPhotoUri);
  }

  /// Clears all user-created local content (collages, memories, cats, favorite
  /// cat preference, and app-owned files under `meowoirs_photos/` and
  /// `collages/`) without touching external gallery photos or Legal/Diagnostics
  /// consent records.
  Future<void> clearAllLocalUserData() async {
    try {
      await catDao.attachedDatabase.transaction(() async {
        await collageDao?.deleteAllCollages();
        await memoryDao.deleteAllMemories();
        await catDao.deleteAllCats();
      });
      await preferencesRepository?.clearFavoriteCat();
    } catch (e, stack) {
      final sanitized = sanitizedDiagnosticError(e, 'clearAllLocalUserData');
      await CrashlyticsService.instance.recordNonFatal(
        sanitized,
        stack,
        reason: 'DriftMeowoirsRepository.clearAllLocalUserData failed',
      );
      Error.throwWithStackTrace(sanitized, stack);
    }

    await _deleteAllFilesInsideManagedDirectory(
      LocalPhotoStorage.photosDirectoryName,
    );
    await _deleteAllFilesInsideManagedDirectory('collages');
  }

  Future<void> _deleteAllFilesInsideManagedDirectory(String subdirName) async {
    try {
      final docsDir =
          await (documentsDirProvider ?? getApplicationDocumentsDirectory)();
      final normalizedRoot = p.normalize(p.join(docsDir.path, subdirName));
      final targetDir = Directory(normalizedRoot);
      if (!targetDir.existsSync()) return;

      for (final entity in targetDir.listSync(followLinks: false)) {
        if (entity is! File) continue;
        final normalizedFile = p.normalize(entity.path);
        if (!p.isWithin(normalizedRoot, normalizedFile)) continue;
        try {
          await entity.delete();
        } catch (_) {}
      }
    } catch (_) {
      // Never propagate post-commit file cleanup failures.
    }
  }
}
