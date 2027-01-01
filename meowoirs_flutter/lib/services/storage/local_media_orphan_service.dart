import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../data/database/daos/cat_dao.dart';
import '../../data/database/daos/collage_dao.dart';
import '../../data/database/daos/memory_dao.dart';
import '../../data/repositories/collage_repository.dart';
import '../crashlytics/crashlytics_service.dart';
import '../photo_picker/local_photo_storage.dart';

/// Immutable summary of an orphan-media scan or cleanup pass.
@immutable
class OrphanCleanupReport {
  const OrphanCleanupReport({
    required this.dryRun,
    this.abortedOnError = false,
    this.scannedPhotosCount = 0,
    this.scannedExportsCount = 0,
    this.referencedInventoryCount = 0,
    this.skippedTooYoungCount = 0,
    this.skippedStagingCount = 0,
    this.photoOrphanCandidates = const <String>[],
    this.exportOrphanCandidates = const <String>[],
    this.deletedCount = 0,
    this.failedDeleteCount = 0,
  });

  final bool dryRun;
  final bool abortedOnError;
  final int scannedPhotosCount;
  final int scannedExportsCount;
  final int referencedInventoryCount;
  final int skippedTooYoungCount;
  final int skippedStagingCount;
  final List<String> photoOrphanCandidates;
  final List<String> exportOrphanCandidates;
  final int deletedCount;
  final int failedDeleteCount;

  List<String> get allOrphanCandidates => List<String>.unmodifiable(<String>[
    ...photoOrphanCandidates,
    ...exportOrphanCandidates,
  ]);
}

/// Conservative, reference-inventory-backed orphan file detector and cleaner
/// scoped strictly to app-managed directories:
/// - `<docsDir>/meowoirs_photos/`
/// - `<docsDir>/collages/`
///
/// Safety guarantees:
/// - Fails closed (`abortedOnError = true`, 0 deletions) if any DAO reference
///   query or directory lookup fails.
/// - Never inspects or deletes original user gallery files or external paths.
/// - Enforces an age grace period ([minAge]) so files from in-flight saves or
///   exports are never raced.
/// - Matches both direct paths and iOS relocated container `meowoirs_photos/`
///   basenames across Cats, Memories, Collage `sourcePhotoUrisJson`, Collage
///   `editorStateJson` (photo layers + background images), and exported PNGs.
class LocalMediaOrphanService {
  LocalMediaOrphanService({
    required CatDao catDao,
    required MemoryDao memoryDao,
    required CollageDao collageDao,
    Future<Directory> Function()? documentsDirProvider,
    DateTime Function()? nowProvider,
  }) : _catDao = catDao,
       _memoryDao = memoryDao,
       _collageDao = collageDao,
       _documentsDirProvider = documentsDirProvider,
       _nowProvider = nowProvider ?? DateTime.now;

  static const Duration defaultMinOrphanAge = Duration(minutes: 10);

  final CatDao _catDao;
  final MemoryDao _memoryDao;
  final CollageDao _collageDao;
  final Future<Directory> Function()? _documentsDirProvider;
  final DateTime Function() _nowProvider;

  /// Scans app-managed media directories against a complete SQLite reference
  /// inventory. Defaults to `dryRun: true` and `minAge: 10 minutes`.
  Future<OrphanCleanupReport> scanAndClean({
    bool dryRun = true,
    Duration minAge = defaultMinOrphanAge,
    Set<String> protectedActivePaths = const <String>{},
  }) async {
    final Directory docsDir;
    final List<String> allReferencedUris;
    try {
      docsDir =
          await (_documentsDirProvider ?? getApplicationDocumentsDirectory)();
      final catUris = await _catDao.getAllPhotoUris();
      final memoryUris = await _memoryDao.getAllPhotoUris();
      final collageSourceUris = await _collageDao.getAllSourcePhotoUris();
      final collageExportPaths = await _collageDao.getAllExportedFilePaths();

      allReferencedUris = <String>[
        ...catUris,
        ...memoryUris,
        ...collageSourceUris,
        ...collageExportPaths,
        ...protectedActivePaths,
      ];
    } catch (e, stack) {
      await CrashlyticsService.instance.recordNonFatal(
        e,
        stack,
        reason: 'LocalMediaOrphanService.scanAndClean inventory fetch aborted',
      );
      return OrphanCleanupReport(dryRun: dryRun, abortedOnError: true);
    }

    final normalizedRefs = <String>{};
    final canonicalRefs = <String>{};
    final relocatedPhotoBasenames = <String>{};
    for (final raw in allReferencedUris) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;
      final normalized = p.normalize(trimmed);
      normalizedRefs.add(normalized);
      try {
        canonicalRefs.add(File(normalized).resolveSymbolicLinksSync());
      } catch (_) {
        // Unresolvable/missing historical path still stays protected via
        // normalizedRefs & relocatedPhotoBasenames.
      }
      final base = LocalPhotoStorage.managedPhotoBasename(
        trimmed,
        documentsDir: docsDir,
      );
      if (base != null) {
        relocatedPhotoBasenames.add(base);
      }
    }

    bool isPathReferenced(
      String candidatePath, {
      required bool checkPhotoBasename,
    }) {
      final norm = p.normalize(candidatePath);
      if (normalizedRefs.contains(norm)) return true;
      try {
        final canonical = File(norm).resolveSymbolicLinksSync();
        if (canonicalRefs.contains(canonical)) return true;
      } catch (_) {}
      if (checkPhotoBasename &&
          relocatedPhotoBasenames.contains(p.basename(norm))) {
        return true;
      }
      return false;
    }

    final safeMinAge = minAge.isNegative ? Duration.zero : minAge;
    final cutoff = _nowProvider().subtract(safeMinAge);

    var scannedPhotosCount = 0;
    var scannedExportsCount = 0;
    var skippedTooYoungCount = 0;
    var skippedStagingCount = 0;
    final photoCandidates = <String>[];
    final exportCandidates = <String>[];

    Future<void> scanDirectory({
      required Directory directory,
      required bool Function(String) insideGuard,
      required bool isPhotosDir,
      required List<String> candidatesOut,
      required void Function() onScanned,
    }) async {
      if (!directory.existsSync()) return;
      final canonicalRoot = directory.resolveSymbolicLinksSync();
      for (final entity in directory.listSync(followLinks: false)) {
        if (entity is! File) continue;
        final normalizedPath = p.normalize(entity.path);
        if (!insideGuard(normalizedPath)) continue;
        try {
          final canonicalFile = entity.resolveSymbolicLinksSync();
          if (!p.isWithin(canonicalRoot, canonicalFile)) continue;
        } catch (_) {
          continue;
        }

        onScanned();
        if (isPathReferenced(normalizedPath, checkPhotoBasename: isPhotosDir)) {
          continue;
        }

        final basename = p.basename(normalizedPath);
        final isStagingPart =
            basename.startsWith('.tmp_') && basename.endsWith('.part');
        final stat = await entity.stat();
        if (stat.modified.isAfter(cutoff)) {
          if (isStagingPart) {
            skippedStagingCount++;
          } else {
            skippedTooYoungCount++;
          }
          continue;
        }
        candidatesOut.add(normalizedPath);
      }
    }

    try {
      final photosDir = Directory(
        p.join(docsDir.path, LocalPhotoStorage.photosDirectoryName),
      );
      await scanDirectory(
        directory: photosDir,
        insideGuard: (path) =>
            LocalPhotoStorage.isManagedPhotoPath(path, documentsDir: docsDir),
        isPhotosDir: true,
        candidatesOut: photoCandidates,
        onScanned: () => scannedPhotosCount++,
      );

      final collagesDir = Directory(
        p.join(docsDir.path, CollageRepository.collagesDirectoryName),
      );
      await scanDirectory(
        directory: collagesDir,
        insideGuard: (path) => CollageRepository.isManagedCollageFilePath(
          path,
          documentsDir: docsDir,
        ),
        isPhotosDir: false,
        candidatesOut: exportCandidates,
        onScanned: () => scannedExportsCount++,
      );
    } catch (e, stack) {
      await CrashlyticsService.instance.recordNonFatal(
        e,
        stack,
        reason: 'LocalMediaOrphanService.scanAndClean filesystem scan aborted',
      );
      return OrphanCleanupReport(
        dryRun: dryRun,
        abortedOnError: true,
        scannedPhotosCount: scannedPhotosCount,
        scannedExportsCount: scannedExportsCount,
        referencedInventoryCount: normalizedRefs.length,
        skippedTooYoungCount: skippedTooYoungCount,
        skippedStagingCount: skippedStagingCount,
      );
    }

    var deletedCount = 0;
    var failedDeleteCount = 0;
    if (!dryRun) {
      for (final path in [...photoCandidates, ...exportCandidates]) {
        try {
          final file = File(path);
          if (file.existsSync()) {
            await file.delete();
            deletedCount++;
          }
        } catch (_) {
          failedDeleteCount++;
        }
      }
      if (failedDeleteCount > 0) {
        await CrashlyticsService.instance.recordNonFatal(
          StateError('OrphanCleanupPartialDelete($failedDeleteCount)'),
          StackTrace.current,
          reason: 'LocalMediaOrphanService failed to delete some orphan files',
        );
      }
    }

    return OrphanCleanupReport(
      dryRun: dryRun,
      abortedOnError: false,
      scannedPhotosCount: scannedPhotosCount,
      scannedExportsCount: scannedExportsCount,
      referencedInventoryCount: normalizedRefs.length,
      skippedTooYoungCount: skippedTooYoungCount,
      skippedStagingCount: skippedStagingCount,
      photoOrphanCandidates: List<String>.unmodifiable(photoCandidates),
      exportOrphanCandidates: List<String>.unmodifiable(exportCandidates),
      deletedCount: deletedCount,
      failedDeleteCount: failedDeleteCount,
    );
  }
}
