import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../data/repositories/drift_meowoirs_repository.dart';
import '../../data/repositories/meowoirs_repository.dart';

/// Non-destructive local photo persistence helper for Meowoirs.
///
/// Copies newly picked images out of OS-managed temporary picker caches into
/// the application's private documents subdirectory (`meowoirs_photos/`) so
/// attachments survive cache eviction and app restarts while keeping user
/// photos strictly on-device and preserving gallery originals.
class LocalPhotoStorage {
  LocalPhotoStorage._();

  static const String photosDirectoryName = 'meowoirs_photos';
  static const Uuid _uuid = Uuid();
  static Directory? _cachedDocumentsDir;

  /// Returns the cached application documents directory if warmed up, or `null`.
  static Directory? get cachedDocumentsDir => _cachedDocumentsDir;

  /// Pre-resolves and caches the application documents directory for synchronous
  /// iOS container relocation lookups in [resolveExistingFileSync].
  static Future<Directory?> warmUpDocumentsDirectory({
    Future<Directory> Function()? documentsDirProvider,
  }) async {
    try {
      final dir =
          await (documentsDirProvider ?? getApplicationDocumentsDirectory)();
      _cachedDocumentsDir = dir;
      return dir;
    } catch (_) {
      return null;
    }
  }

  /// Overrides or resets [cachedDocumentsDir] in unit and widget tests.
  @visibleForTesting
  static void setCachedDocumentsDirForTesting(Directory? dir) {
    _cachedDocumentsDir = dir;
  }

  /// Copies [pickedFile] into `<documentsDir>/meowoirs_photos/<id><ext>`.
  ///
  /// Returns the original `pickedFile.path` unchanged if the source is empty,
  /// does not exist on disk (e.g. unit-test mocks or content URIs), or if copying
  /// fails — ensuring photo selection never throws or loses the selection.
  static Future<String> persistPickedPhoto(
    XFile pickedFile, {
    Future<Directory> Function()? documentsDirProvider,
    String Function()? idGenerator,
  }) async {
    final sourcePath = pickedFile.path.trim();
    if (sourcePath.isEmpty) {
      return pickedFile.path;
    }

    try {
      final sourceFile = File(sourcePath);
      if (!sourceFile.existsSync()) {
        return pickedFile.path;
      }

      final docsDir =
          await (documentsDirProvider ?? getApplicationDocumentsDirectory)();
      if (documentsDirProvider == null) {
        _cachedDocumentsDir = docsDir;
      }
      final photosDir = Directory(p.join(docsDir.path, photosDirectoryName));
      if (!photosDir.existsSync()) {
        await photosDir.create(recursive: true);
      }

      // Already safely stored inside the app's own meowoirs_photos directory.
      if (_isInsideDirectory(sourceFile.path, photosDir.path)) {
        return sourceFile.path;
      }

      final ext = _normalizedExtension(sourcePath);
      final fileId = (idGenerator ?? _uuid.v4)();
      final targetPath = p.join(photosDir.path, '$fileId$ext');
      final copied = await sourceFile.copy(targetPath);

      if (copied.existsSync() && copied.lengthSync() > 0) {
        return copied.path;
      }
      return pickedFile.path;
    } catch (_) {
      return pickedFile.path;
    }
  }

  /// Resolves a stored photo path on disk without altering the database schema.
  ///
  /// Falls back to `<documentsDir>/meowoirs_photos/<basename>` if [rawPath]
  /// belongs to an earlier iOS container UUID path after an app reinstall/update.
  /// Returns `null` safely for null, empty, missing, or invalid paths.
  static File? resolveExistingFileSync(
    String? rawPath, {
    Directory? documentsDir,
  }) {
    if (rawPath == null) return null;
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty || trimmed.contains('\u0000')) return null;

    try {
      final direct = File(trimmed);
      if (direct.existsSync()) return direct;
    } catch (_) {
      return null;
    }

    final effectiveDocsDir = documentsDir ?? _cachedDocumentsDir;
    if (effectiveDocsDir == null) return null;

    final hasPhotosSegment =
        trimmed.contains('$photosDirectoryName/') ||
        trimmed.contains('$photosDirectoryName\\') ||
        trimmed.contains('$photosDirectoryName${Platform.pathSeparator}');
    if (!hasPhotosSegment || trimmed.endsWith('/') || trimmed.endsWith('\\')) {
      return null;
    }

    try {
      final parentName = p.basename(p.normalize(p.dirname(trimmed)));
      final basename = p.basename(trimmed);
      if (parentName != photosDirectoryName ||
          basename.isEmpty ||
          basename == '.' ||
          basename == '..') {
        return null;
      }
      final photosDir = p.join(effectiveDocsDir.path, photosDirectoryName);
      final relocated = File(p.join(photosDir, basename));
      if (!_isInsideDirectory(relocated.path, photosDir)) {
        return null;
      }
      if (relocated.existsSync()) {
        return relocated;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static bool _isInsideDirectory(String filePath, String directoryPath) {
    final normalizedFile = p.normalize(filePath);
    final normalizedDir = p.normalize(directoryPath);
    return p.isWithin(normalizedDir, normalizedFile);
  }

  /// Returns `true` only when [rawPath] resolves strictly inside
  /// `<documentsDir>/meowoirs_photos/`. Never matches gallery originals or
  /// external paths (including `..` traversal attempts).
  static bool isManagedPhotoPath(
    String rawPath, {
    required Directory documentsDir,
  }) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) return false;
    final photosDir = p.normalize(
      p.join(documentsDir.path, photosDirectoryName),
    );
    final normalizedTarget = p.normalize(trimmed);
    return p.isWithin(photosDir, normalizedTarget);
  }

  /// Safely deletes an app-managed photo file inside `meowoirs_photos/` if and
  /// only if no remaining database record references it.
  ///
  /// Never deletes gallery originals or files outside `meowoirs_photos/`, and
  /// never throws on missing or inaccessible paths.
  static Future<bool> deleteManagedPhotoIfUnused(
    String? rawPath, {
    required Future<bool> Function(String normalizedPath) isReferencedElsewhere,
    Future<Directory> Function()? documentsDirProvider,
  }) async {
    final trimmed = rawPath?.trim() ?? '';
    if (trimmed.isEmpty) return false;

    try {
      final docsDir =
          await (documentsDirProvider ?? getApplicationDocumentsDirectory)();
      if (documentsDirProvider == null) {
        _cachedDocumentsDir = docsDir;
      }
      if (!isManagedPhotoPath(trimmed, documentsDir: docsDir)) {
        return false;
      }

      final normalizedPath = p.normalize(trimmed);
      if (await isReferencedElsewhere(normalizedPath)) {
        return false;
      }

      final file = File(normalizedPath);
      if (!file.existsSync()) {
        return false;
      }
      for (var attempt = 0; attempt < 4; attempt++) {
        try {
          await file.delete();
          return true;
        } on FileSystemException {
          if (attempt == 3 || !file.existsSync()) {
            return !file.existsSync();
          }
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      }
      return !file.existsSync();
    } catch (_) {
      return false;
    }
  }

  /// Checks whether any saved record in [repository] still references
  /// [normalizedPath]. Fails safe (`true`) on stream/database errors so
  /// potentially referenced photos are never deleted.
  static Future<bool> isPhotoReferencedInRepository(
    MeowoirsRepository repository,
    String normalizedPath,
  ) async {
    try {
      if (repository is DriftMeowoirsRepository) {
        return await repository.isPhotoUriReferenced(normalizedPath);
      }
      final cats = await repository.getCats().first;
      final memories = await repository.getAllMemories().first;
      for (final cat in cats) {
        final raw = cat.photoUri?.trim();
        if (raw != null &&
            raw.isNotEmpty &&
            p.normalize(raw) == normalizedPath) {
          return true;
        }
      }
      for (final memory in memories) {
        final raw = memory.photoUri?.trim();
        if (raw != null &&
            raw.isNotEmpty &&
            p.normalize(raw) == normalizedPath) {
          return true;
        }
      }
      return false;
    } catch (_) {
      return true;
    }
  }

  static String _normalizedExtension(String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    if (RegExp(r'^\.[a-z0-9]{1,8}$').hasMatch(ext)) {
      return ext;
    }
    return '.jpg';
  }
}

/// Tracks temporary managed photo files copied into `meowoirs_photos/`
/// during an active Add/Edit form session so cancelled or abandoned forms
/// delete only their own unsaved temporary copies without touching saved
/// records, gallery originals, or original photos during an edit.
class FormPhotoSessionTracker {
  FormPhotoSessionTracker({this.documentsDirProvider});

  final Future<Directory> Function()? documentsDirProvider;
  final Set<String> _sessionOwnedPaths = <String>{};
  bool _isDisposed = false;
  bool _isSaved = false;

  bool get isDisposed => _isDisposed;
  Set<String> get ownedPaths => Set.unmodifiable(_sessionOwnedPaths);

  /// Records [persistedPath] only when [LocalPhotoStorage.persistPickedPhoto]
  /// created a new managed copy distinct from [sourcePath].
  void trackPersistedCopy({
    required String sourcePath,
    required String persistedPath,
  }) {
    final trimmedSource = sourcePath.trim();
    final trimmedPersisted = persistedPath.trim();
    if (trimmedSource.isEmpty || trimmedPersisted.isEmpty) return;
    if (p.normalize(trimmedSource) == p.normalize(trimmedPersisted)) return;
    _sessionOwnedPaths.add(p.normalize(trimmedPersisted));
  }

  /// Cleans up a newly copied file if the form was cancelled or disposed while
  /// [LocalPhotoStorage.persistPickedPhoto] was still running asynchronously.
  Future<void> cleanupOrphanedCopy({
    required String sourcePath,
    required String persistedPath,
    required Future<bool> Function(String normalizedPath) isReferencedElsewhere,
  }) async {
    final trimmedSource = sourcePath.trim();
    final trimmedPersisted = persistedPath.trim();
    if (trimmedSource.isEmpty || trimmedPersisted.isEmpty) return;
    if (p.normalize(trimmedSource) == p.normalize(trimmedPersisted)) return;
    await LocalPhotoStorage.deleteManagedPhotoIfUnused(
      p.normalize(trimmedPersisted),
      isReferencedElsewhere: isReferencedElsewhere,
      documentsDirProvider: documentsDirProvider,
    );
  }

  /// Transfers ownership of [finalSavedPhotoUri] (if any) to the saved record
  /// and removes any abandoned intermediate picks created in this session.
  Future<void> markSavedAndCleanupUnused({
    required String? finalSavedPhotoUri,
    required Future<bool> Function(String normalizedPath) isReferencedElsewhere,
  }) async {
    _isSaved = true;
    final normalizedFinal =
        (finalSavedPhotoUri != null && finalSavedPhotoUri.trim().isNotEmpty)
        ? p.normalize(finalSavedPhotoUri.trim())
        : null;

    final staleSessionPaths = _sessionOwnedPaths
        .where((path) => path != normalizedFinal)
        .toList();
    _sessionOwnedPaths.clear();

    for (final path in staleSessionPaths) {
      await LocalPhotoStorage.deleteManagedPhotoIfUnused(
        path,
        isReferencedElsewhere: isReferencedElsewhere,
        documentsDirProvider: documentsDirProvider,
      );
    }
  }

  /// Deletes all unsaved session-owned copies when cancelled, navigated back,
  /// or disposed before saving. Safe to invoke multiple times.
  Future<void> cleanupUnsaved({
    required Future<bool> Function(String normalizedPath) isReferencedElsewhere,
  }) async {
    _isDisposed = true;
    if (_isSaved || _sessionOwnedPaths.isEmpty) {
      _sessionOwnedPaths.clear();
      return;
    }

    final pathsToDelete = _sessionOwnedPaths.toList();
    _sessionOwnedPaths.clear();

    for (final path in pathsToDelete) {
      await LocalPhotoStorage.deleteManagedPhotoIfUnused(
        path,
        isReferencedElsewhere: isReferencedElsewhere,
        documentsDirProvider: documentsDirProvider,
      );
    }
  }
}
