import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;

/// Abstraction over `gal` for deterministic gallery save & permission tests.
abstract class CollageGalleryPlatformClient {
  Future<bool> hasAccess();

  Future<bool> requestAccess();

  Future<void> saveImageFile(String path);
}

/// Scoped-storage (Android 10+) and Photos add-only (iOS) gallery client.
/// Saves downloaded collages into the `'MEOWOIRS'` album when supported,
/// falling back cleanly to the default Photos library if album creation is
/// restricted by add-only permissions.
class GalGalleryPlatformClient implements CollageGalleryPlatformClient {
  const GalGalleryPlatformClient({this.albumName = 'MEOWOIRS'});

  final String albumName;

  @override
  Future<bool> hasAccess() => Gal.hasPermission(toAlbum: false);

  @override
  Future<bool> requestAccess() => Gal.requestPermission(toAlbum: false);

  @override
  Future<void> saveImageFile(String path) async {
    try {
      await Gal.putImage(path, album: albumName);
    } on GalException catch (e) {
      if (e.type == GalExceptionType.permissionDenied) {
        rethrow;
      }
      await Gal.putImage(path);
    }
  }
}

enum CollageGallerySaveStatus {
  saved,
  permissionDenied,
  insufficientStorage,
  unsupportedFormat,
  fileMissing,
  failed,
}

@immutable
class CollageGallerySaveOutcome {
  const CollageGallerySaveOutcome({
    required this.status,
    this.errorMessage,
    this.canRetry = false,
  });

  final CollageGallerySaveStatus status;
  final String? errorMessage;
  final bool canRetry;

  bool get isSuccess => status == CollageGallerySaveStatus.saved;
}

/// Saves exported Memory Collage PNGs to the user's device gallery without
/// requesting unnecessary broad storage permissions and without crashing on denial.
class CollageGalleryService {
  CollageGalleryService({CollageGalleryPlatformClient? client})
    : _client = client ?? const GalGalleryPlatformClient();

  final CollageGalleryPlatformClient _client;

  /// Requests minimal gallery write permission only if needed, then saves
  /// [pngFilePath] to the platform photo library.
  Future<CollageGallerySaveOutcome> saveToGallery({
    required String pngFilePath,
  }) async {
    final trimmedPath = pngFilePath.trim();
    if (trimmedPath.isEmpty) {
      return const CollageGallerySaveOutcome(
        status: CollageGallerySaveStatus.fileMissing,
        errorMessage: 'Exported collage PNG path is empty.',
      );
    }

    final file = File(p.normalize(trimmedPath));
    if (!file.existsSync() || file.lengthSync() <= 0) {
      return const CollageGallerySaveOutcome(
        status: CollageGallerySaveStatus.fileMissing,
        errorMessage: 'Exported collage PNG could not be found on disk.',
      );
    }

    try {
      final alreadyGranted = await _client.hasAccess();
      final granted = alreadyGranted ? true : await _client.requestAccess();
      if (!granted) {
        return const CollageGallerySaveOutcome(
          status: CollageGallerySaveStatus.permissionDenied,
          errorMessage:
              'Gallery save permission was denied. Grant access and try again.',
          canRetry: true,
        );
      }

      await _client.saveImageFile(file.path);
      return const CollageGallerySaveOutcome(
        status: CollageGallerySaveStatus.saved,
      );
    } on GalException catch (e) {
      switch (e.type) {
        case GalExceptionType.permissionDenied:
          return const CollageGallerySaveOutcome(
            status: CollageGallerySaveStatus.permissionDenied,
            errorMessage:
                'Gallery save permission was denied. Grant access and try again.',
            canRetry: true,
          );
        case GalExceptionType.notEnoughSpace:
          return const CollageGallerySaveOutcome(
            status: CollageGallerySaveStatus.insufficientStorage,
            errorMessage: 'Not enough device storage to save the collage.',
            canRetry: true,
          );
        case GalExceptionType.notSupportedFormat:
          return const CollageGallerySaveOutcome(
            status: CollageGallerySaveStatus.unsupportedFormat,
            errorMessage: 'Unsupported image format for device gallery.',
            canRetry: false,
          );
        case GalExceptionType.unexpected:
          return const CollageGallerySaveOutcome(
            status: CollageGallerySaveStatus.failed,
            errorMessage:
                'Failed to save collage to gallery. Please try again.',
            canRetry: true,
          );
      }
    } catch (_) {
      return const CollageGallerySaveOutcome(
        status: CollageGallerySaveStatus.failed,
        errorMessage: 'Failed to save collage to gallery. Please try again.',
        canRetry: true,
      );
    }
  }
}
