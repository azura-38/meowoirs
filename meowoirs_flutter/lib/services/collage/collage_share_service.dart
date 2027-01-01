import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../data/repositories/collage_repository.dart';
import '../photo_picker/local_photo_storage.dart';

/// Standardized outcome returned by the platform native share sheet bridge.
enum CollagePlatformShareResult { shared, dismissed, unavailable }

/// Abstraction over the native OS share sheet bridge (`Intent.ACTION_SEND` on
/// Android, `UIActivityViewController` on iOS, or an external package adapter).
abstract class CollageSharePlatformClient {
  Future<CollagePlatformShareResult> sharePngFile({
    required String filePath,
    String? subject,
    String? text,
    Rect? sharePositionOrigin,
  });
}

/// Default production client invoking the native platform MethodChannel
/// (`com.limanex.meowoirs/collage_share`).
class MethodChannelSharePlatformClient implements CollageSharePlatformClient {
  const MethodChannelSharePlatformClient({MethodChannel? channel})
    : _channel = channel;

  static const String channelName = 'com.limanex.meowoirs/collage_share';
  static const MethodChannel _defaultChannel = MethodChannel(channelName);

  final MethodChannel? _channel;

  @override
  Future<CollagePlatformShareResult> sharePngFile({
    required String filePath,
    String? subject,
    String? text,
    Rect? sharePositionOrigin,
  }) async {
    final effectiveChannel = _channel ?? _defaultChannel;
    final rawStatus = await effectiveChannel.invokeMethod<String>(
      'sharePngFile',
      <String, Object?>{
        'filePath': filePath,
        if (subject != null) 'subject': subject,
        if (text != null) 'text': text,
        if (sharePositionOrigin != null) ...<String, Object?>{
          'originLeft': sharePositionOrigin.left,
          'originTop': sharePositionOrigin.top,
          'originWidth': sharePositionOrigin.width,
          'originHeight': sharePositionOrigin.height,
        },
      },
    );

    switch (rawStatus) {
      case 'shared':
        return CollagePlatformShareResult.shared;
      case 'dismissed':
        return CollagePlatformShareResult.dismissed;
      default:
        return CollagePlatformShareResult.unavailable;
    }
  }
}

enum CollageShareStatus { shared, dismissed, unavailable, fileMissing, failed }

@immutable
class CollageShareOutcome {
  const CollageShareOutcome({
    required this.status,
    this.errorMessage,
    this.canRetry = false,
  });

  final CollageShareStatus status;
  final String? errorMessage;
  final bool canRetry;

  bool get isSuccess => status == CollageShareStatus.shared;
}

/// Real system share sheet service for Memory Collages.
///
/// - Sends the PNG directly to Android `ACTION_SEND` / iOS `UIActivityViewController`.
/// - Never requests gallery permissions.
/// - Cleans up temporary staging share files in `finally`, while strictly
///   protecting permanent exported collages inside `<docsDir>/collages/` and
///   source photos inside `<docsDir>/meowoirs_photos/`.
class CollageShareService {
  CollageShareService({
    CollageSharePlatformClient? client,
    Future<Directory> Function()? documentsDirProvider,
    Future<Directory> Function()? tempDirProvider,
    String Function()? uniqueTokenGenerator,
    bool? deferTempCleanupOnAndroid,
    Duration staleTempFileMaxAge = defaultStaleTempFileMaxAge,
    DateTime Function()? nowProvider,
  }) : _client = client ?? const MethodChannelSharePlatformClient(),
       _documentsDirProvider = documentsDirProvider,
       _tempDirProvider = tempDirProvider,
       _uniqueTokenGenerator = uniqueTokenGenerator ?? const Uuid().v4,
       _deferTempCleanup =
           deferTempCleanupOnAndroid ?? (!kIsWeb && Platform.isAndroid),
       _staleTempFileMaxAge = staleTempFileMaxAge,
       _nowProvider = nowProvider ?? DateTime.now;

  static const String shareTempDirectoryName = 'meowoirs_collage_share';
  static const Duration defaultStaleTempFileMaxAge = Duration(minutes: 15);

  final CollageSharePlatformClient _client;
  final Future<Directory> Function()? _documentsDirProvider;
  final Future<Directory> Function()? _tempDirProvider;
  final String Function() _uniqueTokenGenerator;
  final bool _deferTempCleanup;
  final Duration _staleTempFileMaxAge;
  final DateTime Function() _nowProvider;

  /// Shares an existing PNG file on disk via the native OS share sheet.
  ///
  /// Set [isTemporaryFile] to `false` when sharing a permanent archive PNG inside
  /// `collages/` so the file is NEVER removed after sharing.
  Future<CollageShareOutcome> shareCollageFile({
    required String pngFilePath,
    String? subject,
    String? text,
    Rect? sharePositionOrigin,
    bool isTemporaryFile = false,
  }) async {
    final trimmedPath = pngFilePath.trim();
    if (trimmedPath.isEmpty) {
      return const CollageShareOutcome(
        status: CollageShareStatus.fileMissing,
        errorMessage: 'Collage PNG file path is empty.',
      );
    }

    final file = File(p.normalize(trimmedPath));
    if (!file.existsSync() || file.lengthSync() <= 0) {
      return const CollageShareOutcome(
        status: CollageShareStatus.fileMissing,
        errorMessage: 'Collage PNG file could not be found for sharing.',
      );
    }

    // On Android, Intent.createChooser returns before the receiving app reads
    // the FileProvider URI, so healthy temporary files stay alive for the
    // chooser handoff and are pruned later by cleanupStaleTempShareFiles().
    var shouldDeleteTemp = isTemporaryFile && !_deferTempCleanup;
    try {
      final result = await _client.sharePngFile(
        filePath: file.path,
        subject: subject,
        text: text,
        sharePositionOrigin: sharePositionOrigin,
      );

      switch (result) {
        case CollagePlatformShareResult.shared:
          return const CollageShareOutcome(status: CollageShareStatus.shared);
        case CollagePlatformShareResult.dismissed:
          return const CollageShareOutcome(
            status: CollageShareStatus.dismissed,
          );
        case CollagePlatformShareResult.unavailable:
          shouldDeleteTemp = isTemporaryFile;
          return const CollageShareOutcome(
            status: CollageShareStatus.unavailable,
            errorMessage: 'System sharing is unavailable on this device.',
            canRetry: true,
          );
      }
    } catch (_) {
      shouldDeleteTemp = isTemporaryFile;
      return const CollageShareOutcome(
        status: CollageShareStatus.failed,
        errorMessage: 'Unable to complete sharing. Please try again.',
        canRetry: true,
      );
    } finally {
      if (shouldDeleteTemp) {
        await _cleanupTempShareFile(file.path);
      }
    }
  }

  /// Writes [pngBytes] into a temporary share staging file, invokes the OS
  /// share sheet, and safely deletes the temporary file once sharing ends.
  Future<CollageShareOutcome> shareCollageBytes({
    required Uint8List pngBytes,
    required String fileName,
    String? subject,
    String? text,
    Rect? sharePositionOrigin,
  }) async {
    if (pngBytes.isEmpty) {
      return const CollageShareOutcome(
        status: CollageShareStatus.fileMissing,
        errorMessage: 'No PNG image data available to share.',
      );
    }

    File? stagedFile;
    try {
      await cleanupStaleTempShareFiles();
      final tempRoot = await (_tempDirProvider ?? getTemporaryDirectory)();
      final shareDir = Directory(p.join(tempRoot.path, shareTempDirectoryName));
      if (!shareDir.existsSync()) {
        await shareDir.create(recursive: true);
      }
      final safeName = p
          .basenameWithoutExtension(fileName)
          .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final token = _uniqueTokenGenerator().replaceAll(
        RegExp(r'[^a-zA-Z0-9_-]'),
        '',
      );
      final stagedPath = p.join(
        shareDir.path,
        '${safeName.isEmpty ? "collage" : safeName}_$token.png',
      );
      stagedFile = File(stagedPath);
      await stagedFile.writeAsBytes(pngBytes, flush: true);

      return await shareCollageFile(
        pngFilePath: stagedFile.path,
        subject: subject,
        text: text,
        sharePositionOrigin: sharePositionOrigin,
        isTemporaryFile: true,
      );
    } catch (_) {
      if (stagedFile != null) {
        await _cleanupTempShareFile(stagedFile.path);
      }
      return const CollageShareOutcome(
        status: CollageShareStatus.failed,
        errorMessage: 'Unable to prepare temporary file for sharing.',
        canRetry: true,
      );
    }
  }

  /// Prunes stale temporary share staging files older than
  /// [_staleTempFileMaxAge] inside `<tempDir>/meowoirs_collage_share/`.
  /// Never touches `collages/` or `meowoirs_photos/`.
  Future<int> cleanupStaleTempShareFiles() async {
    var deleted = 0;
    try {
      final tempRoot = await (_tempDirProvider ?? getTemporaryDirectory)();
      final shareDir = Directory(p.join(tempRoot.path, shareTempDirectoryName));
      if (!shareDir.existsSync()) return 0;

      final cutoff = _nowProvider().subtract(_staleTempFileMaxAge);
      final normalizedShareDir = p.normalize(shareDir.path);
      for (final entity in shareDir.listSync(followLinks: false)) {
        if (entity is! File) continue;
        final normalizedPath = p.normalize(entity.path);
        if (!p.isWithin(normalizedShareDir, normalizedPath)) continue;
        final modified = await entity.lastModified();
        if (modified.isBefore(cutoff)) {
          await _cleanupTempShareFile(normalizedPath);
          if (!entity.existsSync()) {
            deleted++;
          }
        }
      }
    } catch (_) {
      // Never fail sharing due to opportunistic temp cache pruning.
    }
    return deleted;
  }

  Future<void> _cleanupTempShareFile(String rawPath) async {
    try {
      final docsDir =
          await (_documentsDirProvider ?? getApplicationDocumentsDirectory)();
      // Strict guard: never delete permanent exported collages or app-managed
      // source photos even if a caller misflagged `isTemporaryFile`.
      if (CollageRepository.isManagedCollageFilePath(
            rawPath,
            documentsDir: docsDir,
          ) ||
          LocalPhotoStorage.isManagedPhotoPath(
            rawPath,
            documentsDir: docsDir,
          )) {
        return;
      }

      final tempRoot = await (_tempDirProvider ?? getTemporaryDirectory)();
      final normalizedShareDir = p.normalize(
        p.join(tempRoot.path, shareTempDirectoryName),
      );
      final normalizedTarget = p.normalize(rawPath);
      if (!p.isWithin(normalizedShareDir, normalizedTarget)) {
        return;
      }

      final target = File(normalizedTarget);
      if (target.existsSync()) {
        await target.delete();
      }
    } catch (_) {
      // Never propagate post-share temp cleanup errors.
    }
  }
}
