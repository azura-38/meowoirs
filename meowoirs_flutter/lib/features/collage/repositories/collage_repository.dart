import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/providers/database_provider.dart';
import '../models/collage_project.dart';

/// Result of exporting or sharing a rendered collage image.
class CollageExportResult {
  const CollageExportResult({
    required this.isSuccess,
    this.exportedFilePath,
    this.errorMessage,
  });

  final bool isSuccess;
  final String? exportedFilePath;
  final String? errorMessage;
}

/// Optional platform share runner so tests can verify sharing deterministically.
typedef CollageShareRunner = Future<bool> Function(
  String filePath,
  String? caption,
);

/// Local offline-first repository for saving, loading, exporting, and deleting
/// [CollageProject] records.
///
/// ### Data & Photo Safety Guarantees
/// - Collage metadata is persisted locally in SharedPreferences (`saved_collages_v1`).
/// - Generated collage PNG outputs are saved exclusively inside an app-owned
///   `collages/` subdirectory (`<appDocsDir>/collages/collage_<id>.png`).
/// - Deleting a collage or running cleanup NEVER deletes or modifies any
///   original user gallery photo referenced in [CollageProject.sourcePhotoUris].
class CollageRepository {
  CollageRepository({
    required SharedPreferences prefs,
    Future<Directory> Function()? collageOutputDirectoryResolver,
    CollageShareRunner? shareRunner,
  })  : _prefs = prefs,
        _collageOutputDirectoryResolver = collageOutputDirectoryResolver,
        _shareRunner = shareRunner {
    _controller.add(getSavedCollages());
  }

  static const String storageKey = 'saved_collages_v1';
  static const String collageSubdirectoryName = 'collages';

  final SharedPreferences _prefs;
  final Future<Directory> Function()? _collageOutputDirectoryResolver;
  final CollageShareRunner? _shareRunner;

  final _controller = StreamController<List<CollageProject>>.broadcast();

  Stream<List<CollageProject>> get collagesStream => _controller.stream;

  /// Returns all locally saved collages ordered by newest first.
  List<CollageProject> getSavedCollages() {
    final raw = _prefs.getString(storageKey);
    final list = List<CollageProject>.from(CollageProject.decodeList(raw))
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  /// Resolves and creates the app-owned `collages/` output directory.
  Future<Directory> resolveAppOwnedCollageDirectory() async {
    if (_collageOutputDirectoryResolver != null) {
      final dir = await _collageOutputDirectoryResolver();
      if (!dir.existsSync()) {
        await dir.create(recursive: true);
      }
      return dir;
    }
    Directory baseDir;
    try {
      baseDir = await getApplicationDocumentsDirectory();
    } catch (_) {
      baseDir = Directory.systemTemp;
    }
    final collageDir = Directory(p.join(baseDir.path, collageSubdirectoryName));
    if (!collageDir.existsSync()) {
      await collageDir.create(recursive: true);
    }
    return collageDir;
  }

  /// Saves or updates a [CollageProject] metadata record locally.
  Future<CollageProject> saveCollageProject(CollageProject project) async {
    if (!project.hasValidPhotoCount) {
      throw ArgumentError(
        'Invalid photo count (${project.sourcePhotoUris.length}) for template ${project.templateId.storageKey}',
      );
    }
    final current = List<CollageProject>.from(getSavedCollages());
    final existingIdx = current.indexWhere((c) => c.id == project.id);
    if (existingIdx >= 0) {
      current[existingIdx] = project;
    } else {
      current.insert(0, project);
    }
    await _prefs.setString(storageKey, CollageProject.encodeList(current));
    _controller.add(getSavedCollages());
    return project;
  }

  /// Exports rendered PNG bytes to an app-owned file inside `collages/` and
  /// updates the [CollageProject.exportedFilePath].
  Future<CollageExportResult> exportCollageImage({
    required CollageProject project,
    required Uint8List pngBytes,
  }) async {
    if (pngBytes.isEmpty) {
      return const CollageExportResult(
        isSuccess: false,
        errorMessage: 'Generated image buffer was empty.',
      );
    }
    if (!project.hasValidPhotoCount) {
      return const CollageExportResult(
        isSuccess: false,
        errorMessage: 'Selected photo count does not match template requirements.',
      );
    }

    try {
      final dir = await resolveAppOwnedCollageDirectory();
      final sanitizedId = project.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final outputFile = File(
        p.join(dir.path, 'meowoirs_collage_$sanitizedId.png'),
      );
      await outputFile.writeAsBytes(pngBytes, flush: true);

      final updated = project.copyWith(
        exportedFilePath: outputFile.path,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
      await saveCollageProject(updated);

      return CollageExportResult(
        isSuccess: true,
        exportedFilePath: outputFile.path,
      );
    } catch (e) {
      return CollageExportResult(
        isSuccess: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Exports and shares a collage image using the platform share handler.
  Future<CollageExportResult> shareCollage({
    required CollageProject project,
    required Uint8List pngBytes,
  }) async {
    final exportResult = await exportCollageImage(
      project: project,
      pngBytes: pngBytes,
    );
    if (!exportResult.isSuccess || exportResult.exportedFilePath == null) {
      return exportResult;
    }

    if (_shareRunner != null) {
      try {
        final shared = await _shareRunner(
          exportResult.exportedFilePath!,
          project.includeTextOverlay ? project.customCaption : null,
        );
        if (!shared) {
          return const CollageExportResult(
            isSuccess: false,
            errorMessage: 'Share action was cancelled or unavailable.',
          );
        }
      } catch (e) {
        return CollageExportResult(
          isSuccess: false,
          errorMessage: e.toString(),
        );
      }
    }

    return exportResult;
  }

  /// Deletes a saved collage record and removes ONLY the app-generated output file
  /// inside the app-owned `collages/` directory.
  ///
  /// Strictly verifies that no file in [CollageProject.sourcePhotoUris] is ever
  /// deleted, even if paths overlap.
  Future<void> deleteCollage(String collageId) async {
    final current = List<CollageProject>.from(getSavedCollages());
    final targetIndex = current.indexWhere((c) => c.id == collageId);
    if (targetIndex < 0) return;

    final target = current[targetIndex];
    final protectedSourcePaths = target.sourcePhotoUris
        .map((uri) => p.normalize(uri))
        .toSet();

    current.removeAt(targetIndex);
    await _prefs.setString(storageKey, CollageProject.encodeList(current));
    _controller.add(getSavedCollages());

    // Delete ONLY the generated collage file if it resides in the app-owned collages directory
    // and is NOT one of the user's original source photo paths.
    final exportedPath = target.exportedFilePath;
    if (exportedPath != null && exportedPath.isNotEmpty) {
      try {
        final normalizedExport = p.normalize(exportedPath);
        if (!protectedSourcePaths.contains(normalizedExport)) {
          final collageDir = await resolveAppOwnedCollageDirectory();
          final normalizedCollageDir = p.normalize(collageDir.path);
          if (p.isWithin(normalizedCollageDir, normalizedExport)) {
            final file = File(normalizedExport);
            if (file.existsSync()) {
              await file.delete();
            }
          }
        }
      } catch (_) {}
    }
  }

  void dispose() {
    _controller.close();
  }
}

/// Riverpod provider for [CollageRepository].
final collageRepositoryProvider = Provider<CollageRepository>((ref) {
  // Uses the shared preferences instance via preferencesRepository or override
  throw UnimplementedError(
    'collageRepositoryProvider must be initialized or overridden in ProviderScope',
  );
});

/// Stream provider for saved collages.
final savedCollagesStreamProvider =
    StreamProvider<List<CollageProject>>((ref) async* {
  final repo = ref.watch(collageRepositoryProvider);
  yield repo.getSavedCollages();
  yield* repo.collagesStream;
});
