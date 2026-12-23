import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/collage_project.dart';
import '../../data/repositories/collage_repository.dart';
import '../../domain/early_access/collage_access_policy.dart';
import '../../domain/early_access/feature_access_metadata.dart';
import 'collage_branding_renderer.dart';

/// Resolution and memory-safety bounds for exported collage PNGs.
class CollageExportConfig {
  CollageExportConfig._();

  /// Deterministic canvas width used when rendering off-screen/screen-agnostic
  /// collage exports.
  static const double baseLogicalWidth = 540.0;

  /// Default maximum pixel edge for exported PNGs (high quality without
  /// excessive mobile raster memory consumption).
  static const int defaultTargetMaxDimensionPx = 1440;
  static const int minTargetMaxDimensionPx = 720;
  static const int maxTargetMaxDimensionPx = 2048;

  /// Computes a bounded `pixelRatio` so different screen sizes produce a
  /// consistent target resolution without OOM risk on dense displays.
  static double computeControlledPixelRatio({
    required Size logicalSize,
    int targetMaxDimensionPx = defaultTargetMaxDimensionPx,
    double minPixelRatio = 1.0,
    double maxPixelRatio = 4.0,
  }) {
    final maxLogicalEdge = math.max(logicalSize.width, logicalSize.height);
    if (maxLogicalEdge <= 0) {
      return minPixelRatio;
    }
    final clampedTarget = targetMaxDimensionPx.clamp(
      minTargetMaxDimensionPx,
      maxTargetMaxDimensionPx,
    );
    final rawRatio = clampedTarget / maxLogicalEdge;
    return rawRatio.clamp(minPixelRatio, maxPixelRatio);
  }
}

/// Typed failure reasons for [CollageExportService].
enum CollageExportErrorCode {
  accessDenied,
  invalidPhotoCount,
  boundaryUnavailable,
  renderFailed,
  invalidPng,
  ioFailed,
  databaseUpdateFailed,
  archiveFileMissing,
}

/// Immutable result of rendering, validating, and atomically storing a PNG
/// export for a [CollageProject].
@immutable
class CollageExportResult {
  const CollageExportResult._({
    required this.isSuccess,
    this.exportedFilePath,
    this.thumbnailFilePath,
    this.exportedBytes,
    this.updatedProject,
    this.pixelWidth,
    this.pixelHeight,
    this.byteLength,
    this.brandingApplied = false,
    this.brandingCorner,
    this.errorCode,
    this.errorMessage,
  });

  const CollageExportResult.success({
    required String exportedFilePath,
    String? thumbnailFilePath,
    Uint8List? exportedBytes,
    required CollageProject updatedProject,
    required int pixelWidth,
    required int pixelHeight,
    required int byteLength,
    bool brandingApplied = false,
    CollageBrandingCorner? brandingCorner,
  }) : this._(
         isSuccess: true,
         exportedFilePath: exportedFilePath,
         thumbnailFilePath: thumbnailFilePath,
         exportedBytes: exportedBytes,
         updatedProject: updatedProject,
         pixelWidth: pixelWidth,
         pixelHeight: pixelHeight,
         byteLength: byteLength,
         brandingApplied: brandingApplied,
         brandingCorner: brandingCorner,
       );

  const CollageExportResult.failure({
    required CollageExportErrorCode errorCode,
    required String errorMessage,
  }) : this._(
         isSuccess: false,
         errorCode: errorCode,
         errorMessage: errorMessage,
       );

  final bool isSuccess;
  final String? exportedFilePath;
  final String? thumbnailFilePath;
  final Uint8List? exportedBytes;
  final CollageProject? updatedProject;
  final int? pixelWidth;
  final int? pixelHeight;
  final int? byteLength;
  final bool brandingApplied;
  final CollageBrandingCorner? brandingCorner;
  final CollageExportErrorCode? errorCode;
  final String? errorMessage;
}

/// Verified PNG file ready for device gallery Download or native Share Sheet.
///
/// Guarantees that Free users NEVER download or share an unwatermarked PNG,
/// while preserving the exact saved watermark corner when already watermarked.
@immutable
class CollageVerifiedDeliveryFile {
  const CollageVerifiedDeliveryFile._({
    required this.isReady,
    this.filePath,
    this.isTemporaryFile = false,
    this.watermarkApplied = false,
    this.watermarkCorner,
    this.errorCode,
    this.errorMessage,
  });

  const CollageVerifiedDeliveryFile.ready({
    required String filePath,
    required bool isTemporaryFile,
    required bool watermarkApplied,
    CollageBrandingCorner? watermarkCorner,
  }) : this._(
         isReady: true,
         filePath: filePath,
         isTemporaryFile: isTemporaryFile,
         watermarkApplied: watermarkApplied,
         watermarkCorner: watermarkCorner,
       );

  const CollageVerifiedDeliveryFile.failure({
    required CollageExportErrorCode errorCode,
    required String errorMessage,
  }) : this._(
         isReady: false,
         errorCode: errorCode,
         errorMessage: errorMessage,
       );

  final bool isReady;
  final String? filePath;
  final bool isTemporaryFile;
  final bool watermarkApplied;
  final CollageBrandingCorner? watermarkCorner;
  final CollageExportErrorCode? errorCode;
  final String? errorMessage;

  Future<void> disposeTempIfNeeded() async {
    if (!isTemporaryFile || filePath == null) return;
    try {
      final f = File(filePath!);
      if (f.existsSync()) {
        await f.delete();
      }
    } catch (_) {}
  }
}

typedef CollageBoundaryCapturer = Future<Uint8List?> Function({
  required GlobalKey repaintBoundaryKey,
  required int targetMaxDimensionPx,
});

typedef CollagePngValidator = Future<Size?> Function(Uint8List pngBytes);

/// Real PNG rendering, validation, and atomic file export service for
/// Memory Collages.
///
/// - Never falls back to synthetic/stub PNG byte arrays.
/// - Validates both the 8-byte PNG signature and real image decoding.
/// - Writes into `<docsDir>/collages/.tmp_<token>.png.part` first and
///   atomically renames to a unique target path before updating SQLite.
/// - Rolls back the newly created PNG if SQLite persistence fails and leaves
///   previous exported files intact until the new export is fully committed.
class CollageExportService {
  CollageExportService({
    required this.collageRepository,
    CollageBoundaryCapturer? boundaryCapturer,
    CollagePngValidator? pngValidator,
    String Function()? uniqueTokenGenerator,
    math.Random? random,
    CollageBrandingRenderer? brandingRenderer,
  }) : _boundaryCapturer = boundaryCapturer,
       _pngValidator = pngValidator,
       _uniqueTokenGenerator = uniqueTokenGenerator ?? const Uuid().v4,
       _random = random ?? math.Random(),
       _brandingRenderer = brandingRenderer ?? CollageBrandingRenderer();

  static const List<int> _pngMagicSignature = <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
  ];

  final CollageRepository collageRepository;
  final CollageBoundaryCapturer? _boundaryCapturer;
  final CollagePngValidator? _pngValidator;
  final String Function() _uniqueTokenGenerator;
  final math.Random _random;
  final CollageBrandingRenderer _brandingRenderer;

  /// Resolves whether MEOWOIRS branding must be stamped into the exported PNG.
  /// Non-premium users ALWAYS receive branding and cannot disable it.
  static bool resolveEffectiveBranding({
    required CollageProject project,
    FeatureAccessEvaluation? accessEvaluation,
    CollageEditorAccess? editorAccess,
    bool? includeBranding,
  }) {
    if (editorAccess != null) {
      return editorAccess.shouldIncludeBranding(
        premiumShowBrandingPreference:
            includeBranding ?? project.includeAppBranding,
      );
    }
    if (accessEvaluation != null) {
      return CollageBrandingPolicy.shouldIncludeBranding(
        entitlementState: accessEvaluation.entitlementState,
        premiumShowBrandingPreference:
            includeBranding ?? project.includeAppBranding,
      );
    }
    return includeBranding ?? project.includeAppBranding;
  }

  /// Generates a sanitized, unique file name inside `collages/`.
  static String buildExportFileName({
    required String projectId,
    required String uniqueToken,
  }) {
    final safeId = projectId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final safeToken = uniqueToken.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    final idPart = safeId.isEmpty ? 'collage' : safeId;
    final tokenPart = safeToken.isEmpty ? '0' : safeToken;
    return 'meowoirs_collage_${idPart}_$tokenPart.png';
  }

  /// Generates a sanitized, unique thumbnail file name inside `collages/`.
  static String buildThumbnailFileName({
    required String projectId,
    required String uniqueToken,
  }) {
    final safeId = projectId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final safeToken = uniqueToken.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    final idPart = safeId.isEmpty ? 'collage' : safeId;
    final tokenPart = safeToken.isEmpty ? '0' : safeToken;
    return 'meowoirs_thumb_${idPart}_$tokenPart.png';
  }

  /// Parses a persisted corner string into [CollageBrandingCorner].
  static CollageBrandingCorner? parseWatermarkCorner(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    for (final corner in CollageBrandingCorner.values) {
      if (corner.name == trimmed) return corner;
    }
    return null;
  }

  /// Generates a compact aspect-ratio-preserving thumbnail PNG from [pngBytes].
  /// Returns `null` safely if decoding fails or if a synthetic validator is active.
  Future<Uint8List?> generateThumbnailPngBytes(
    Uint8List pngBytes, {
    int maxDimensionPx = 480,
  }) async {
    if (_pngValidator != null || !hasValidPngSignature(pngBytes)) return null;
    ui.Codec? sourceCodec;
    ui.FrameInfo? sourceFrame;
    ui.Picture? picture;
    ui.Image? thumbImage;
    try {
      sourceCodec = await ui.instantiateImageCodec(pngBytes);
      sourceFrame = await sourceCodec.getNextFrame();
      final src = sourceFrame.image;
      final srcW = src.width;
      final srcH = src.height;
      if (srcW <= 0 || srcH <= 0) return null;

      final maxEdge = math.max(srcW, srcH);
      final scale = maxEdge > maxDimensionPx ? maxDimensionPx / maxEdge : 1.0;
      final dstW = math.max(1, (srcW * scale).round());
      final dstH = math.max(1, (srcH * scale).round());

      if (dstW == srcW && dstH == srcH) {
        return pngBytes;
      }

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        src,
        Rect.fromLTWH(0, 0, srcW.toDouble(), srcH.toDouble()),
        Rect.fromLTWH(0, 0, dstW.toDouble(), dstH.toDouble()),
        Paint()..filterQuality = FilterQuality.medium,
      );
      picture = recorder.endRecording();
      thumbImage = await picture.toImage(dstW, dstH);
      final encoded = await thumbImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return encoded?.buffer.asUint8List();
    } catch (_) {
      return null;
    } finally {
      picture?.dispose();
      thumbImage?.dispose();
      sourceFrame?.image.dispose();
      sourceCodec?.dispose();
    }
  }

  /// Checks 8-byte PNG magic header and minimum valid chunk size.
  static bool hasValidPngSignature(Uint8List bytes) {
    if (bytes.length < 33) return false;
    for (var i = 0; i < _pngMagicSignature.length; i++) {
      if (bytes[i] != _pngMagicSignature[i]) return false;
    }
    return true;
  }

  /// Verifies that [bytes] both carry a valid PNG signature and decode cleanly
  /// through Flutter's image codec to positive pixel dimensions.
  Future<Size?> validatePngBytes(Uint8List bytes) async {
    if (!hasValidPngSignature(bytes)) return null;
    if (_pngValidator != null) {
      return _pngValidator(bytes);
    }

    ui.Codec? codec;
    ui.FrameInfo? frame;
    try {
      codec = await ui.instantiateImageCodec(bytes);
      frame = await codec.getNextFrame();
      final width = frame.image.width;
      final height = frame.image.height;
      if (width <= 0 || height <= 0) return null;
      return Size(width.toDouble(), height.toDouble());
    } catch (_) {
      return null;
    } finally {
      frame?.image.dispose();
      codec?.dispose();
    }
  }

  /// Captures a real PNG from [repaintBoundaryKey] using controlled pixel ratio.
  Future<Uint8List?> captureBoundaryPng({
    required GlobalKey repaintBoundaryKey,
    int targetMaxDimensionPx = CollageExportConfig.defaultTargetMaxDimensionPx,
  }) async {
    if (_boundaryCapturer != null) {
      return _boundaryCapturer(
        repaintBoundaryKey: repaintBoundaryKey,
        targetMaxDimensionPx: targetMaxDimensionPx,
      );
    }

    final currentContext = repaintBoundaryKey.currentContext;
    if (currentContext == null) return null;
    final renderObject = currentContext.findRenderObject();
    if (renderObject is! RenderRepaintBoundary || !renderObject.hasSize) {
      return null;
    }
    final size = renderObject.size;
    if (size.width <= 0 || size.height <= 0) return null;

    final pixelRatio = CollageExportConfig.computeControlledPixelRatio(
      logicalSize: size,
      targetMaxDimensionPx: targetMaxDimensionPx,
    );

    ui.Image? image;
    try {
      image = await renderObject.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    } finally {
      image?.dispose();
    }
  }

  /// Captures [repaintBoundaryKey] to real PNG bytes, validates decoding, and
  /// atomically exports & links the PNG to [project].
  Future<CollageExportResult> exportProjectFromBoundary({
    required CollageProject project,
    required GlobalKey repaintBoundaryKey,
    FeatureAccessEvaluation? accessEvaluation,
    CollageEditorAccess? editorAccess,
    int targetMaxDimensionPx = CollageExportConfig.defaultTargetMaxDimensionPx,
    bool enforceValidPhotoCount = true,
    bool? includeBranding,
    CollageBrandingCorner? brandingCornerOverride,
  }) async {
    if (editorAccess != null) {
      if (!editorAccess.canPersistOrExportStateJson(project.editorStateJson)) {
        return const CollageExportResult.failure(
          errorCode: CollageExportErrorCode.accessDenied,
          errorMessage:
              'Collage export blocked: locked premium template requires active Premium entitlement.',
        );
      }
    } else if (accessEvaluation != null && !accessEvaluation.canCreateNew) {
      return CollageExportResult.failure(
        errorCode: CollageExportErrorCode.accessDenied,
        errorMessage:
            'Collage export requires active access (${accessEvaluation.availabilityStatus.name}).',
      );
    }

    if (enforceValidPhotoCount && !project.hasValidPhotoCount) {
      return const CollageExportResult.failure(
        errorCode: CollageExportErrorCode.invalidPhotoCount,
        errorMessage:
            'Selected photo count does not match the template requirements.',
      );
    }

    final boundaryReady =
        _boundaryCapturer != null ||
        (repaintBoundaryKey.currentContext?.findRenderObject()
            is RenderRepaintBoundary);
    if (!boundaryReady) {
      return const CollageExportResult.failure(
        errorCode: CollageExportErrorCode.boundaryUnavailable,
        errorMessage: 'Collage canvas is not ready for export.',
      );
    }

    final pngBytes = await captureBoundaryPng(
      repaintBoundaryKey: repaintBoundaryKey,
      targetMaxDimensionPx: targetMaxDimensionPx,
    );
    if (pngBytes == null || pngBytes.isEmpty) {
      return const CollageExportResult.failure(
        errorCode: CollageExportErrorCode.renderFailed,
        errorMessage: 'Failed to capture collage canvas image.',
      );
    }

    return exportPngBytesForProject(
      project: project,
      pngBytes: pngBytes,
      accessEvaluation: accessEvaluation,
      editorAccess: editorAccess,
      enforceValidPhotoCount: enforceValidPhotoCount,
      includeBranding: includeBranding,
      brandingCornerOverride: brandingCornerOverride,
    );
  }

  /// Validates [pngBytes], atomically stages and renames into
  /// `<docsDir>/collages/`, and updates [project] in SQLite.
  Future<CollageExportResult> exportPngBytesForProject({
    required CollageProject project,
    required Uint8List pngBytes,
    FeatureAccessEvaluation? accessEvaluation,
    CollageEditorAccess? editorAccess,
    bool enforceValidPhotoCount = true,
    bool? includeBranding,
    CollageBrandingCorner? brandingCornerOverride,
    bool reuseExistingWatermarkCorner = false,
  }) async {
    if (editorAccess != null) {
      if (!editorAccess.canPersistOrExportStateJson(project.editorStateJson)) {
        return const CollageExportResult.failure(
          errorCode: CollageExportErrorCode.accessDenied,
          errorMessage:
              'Collage export blocked: locked premium template requires active Premium entitlement.',
        );
      }
    } else if (accessEvaluation != null && !accessEvaluation.canCreateNew) {
      return CollageExportResult.failure(
        errorCode: CollageExportErrorCode.accessDenied,
        errorMessage:
            'Collage export requires active access (${accessEvaluation.availabilityStatus.name}).',
      );
    }

    if (enforceValidPhotoCount && !project.hasValidPhotoCount) {
      return const CollageExportResult.failure(
        errorCode: CollageExportErrorCode.invalidPhotoCount,
        errorMessage:
            'Selected photo count does not match the template requirements.',
      );
    }

    final effectiveBranding = resolveEffectiveBranding(
      project: project,
      accessEvaluation: accessEvaluation,
      editorAccess: editorAccess,
      includeBranding: includeBranding,
    );

    late final Size decodedSize;
    Uint8List finalPngBytes = pngBytes;
    CollageBrandingCorner? selectedCorner;
    if (effectiveBranding && _pngValidator == null) {
      if (!hasValidPngSignature(pngBytes)) {
        return const CollageExportResult.failure(
          errorCode: CollageExportErrorCode.invalidPng,
          errorMessage: 'Rendered output is not a valid decodable PNG image.',
        );
      }
      selectedCorner =
          brandingCornerOverride ??
          (reuseExistingWatermarkCorner
              ? parseWatermarkCorner(project.watermarkCorner)
              : null) ??
          CollageBrandingPolicy.pickRandomCorner(_random);
      final branded = await _brandingRenderer.applyBrandingToPngBytesWithResult(
        pngBytes: pngBytes,
        corner: selectedCorner,
      );
      if (branded == null || !hasValidPngSignature(branded.bytes)) {
        return const CollageExportResult.failure(
          errorCode: CollageExportErrorCode.invalidPng,
          errorMessage: 'Branded output is not a valid decodable PNG image.',
        );
      }
      finalPngBytes = branded.bytes;
      decodedSize = Size(branded.width.toDouble(), branded.height.toDouble());
    } else {
      final initialSize = await validatePngBytes(pngBytes);
      if (initialSize == null) {
        return const CollageExportResult.failure(
          errorCode: CollageExportErrorCode.invalidPng,
          errorMessage: 'Rendered output is not a valid decodable PNG image.',
        );
      }
      decodedSize = initialSize;

      if (effectiveBranding) {
        selectedCorner =
            brandingCornerOverride ??
            (reuseExistingWatermarkCorner
                ? parseWatermarkCorner(project.watermarkCorner)
                : null) ??
            CollageBrandingPolicy.pickRandomCorner(_random);
        finalPngBytes = await _brandingRenderer.applyBrandingToPngBytes(
          pngBytes: pngBytes,
          corner: selectedCorner,
        );
        final brandedSize = await validatePngBytes(finalPngBytes);
        if (brandedSize == null) {
          return const CollageExportResult.failure(
            errorCode: CollageExportErrorCode.invalidPng,
            errorMessage: 'Branded output is not a valid decodable PNG image.',
          );
        }
      }
    }

    late final Directory collagesDir;
    try {
      collagesDir = await collageRepository.resolveCollagesDirectory(
        createIfMissing: true,
      );
    } catch (_) {
      return const CollageExportResult.failure(
        errorCode: CollageExportErrorCode.ioFailed,
        errorMessage: 'Unable to access private collages storage directory.',
      );
    }

    final token = _uniqueTokenGenerator();
    final safeToken = token.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    final tempPath = p.join(
      collagesDir.path,
      '.tmp_${safeToken.isEmpty ? "0" : safeToken}.png.part',
    );
    final finalPath = p.join(
      collagesDir.path,
      buildExportFileName(projectId: project.id, uniqueToken: token),
    );

    final tempFile = File(tempPath);
    var promoted = false;
    try {
      await tempFile.writeAsBytes(finalPngBytes, flush: true);
      await tempFile.rename(finalPath);
      promoted = true;
    } catch (_) {
      return const CollageExportResult.failure(
        errorCode: CollageExportErrorCode.ioFailed,
        errorMessage: 'Failed to write exported PNG file to local storage.',
      );
    } finally {
      if (!promoted && tempFile.existsSync()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }

    // Generate & atomically stage thumbnail PNG inside `<docsDir>/collages/thumbs/`.
    String? thumbFinalPath;
    final thumbBytes = await generateThumbnailPngBytes(finalPngBytes);
    if (thumbBytes != null && thumbBytes.isNotEmpty) {
      final thumbsDir = Directory(p.join(collagesDir.path, 'thumbs'));
      if (!thumbsDir.existsSync()) {
        await thumbsDir.create(recursive: true);
      }
      final thumbTempPath = p.join(
        thumbsDir.path,
        '.tmp_thumb_${safeToken.isEmpty ? "0" : safeToken}.png.part',
      );
      final candidateThumbPath = p.join(
        thumbsDir.path,
        buildThumbnailFileName(projectId: project.id, uniqueToken: token),
      );
      final thumbTempFile = File(thumbTempPath);
      var thumbPromoted = false;
      try {
        await thumbTempFile.writeAsBytes(thumbBytes, flush: true);
        await thumbTempFile.rename(candidateThumbPath);
        thumbPromoted = true;
        thumbFinalPath = candidateThumbPath;
      } catch (_) {
        thumbFinalPath = null;
      } finally {
        if (!thumbPromoted && thumbTempFile.existsSync()) {
          try {
            await thumbTempFile.delete();
          } catch (_) {}
        }
      }
    }

    final metadata = CollageExportMetadata(
      width: decodedSize.width.round(),
      height: decodedSize.height.round(),
      byteLength: finalPngBytes.length,
      watermarked: effectiveBranding,
      watermarkCorner: effectiveBranding ? selectedCorner?.name : null,
      exportedAt: DateTime.now().millisecondsSinceEpoch,
    );

    try {
      final updated = await collageRepository.updateCollage(
        project.copyWith(
          exportedFilePath: finalPath,
          thumbnailFilePath: thumbFinalPath,
          clearThumbnailFile: thumbFinalPath == null,
          includeAppBranding: effectiveBranding,
          watermarkCorner: effectiveBranding ? selectedCorner?.name : null,
          clearWatermarkCorner: !effectiveBranding,
          exportMetadataJson: metadata.serialize(),
        ),
        accessEvaluation: accessEvaluation,
        editorAccess: editorAccess,
      );
      return CollageExportResult.success(
        exportedFilePath: finalPath,
        thumbnailFilePath: thumbFinalPath,
        exportedBytes: finalPngBytes,
        updatedProject: updated,
        pixelWidth: decodedSize.width.round(),
        pixelHeight: decodedSize.height.round(),
        byteLength: finalPngBytes.length,
        brandingApplied: effectiveBranding,
        brandingCorner: selectedCorner,
      );
    } on CollageAccessDeniedException catch (e) {
      await _safeDeleteUncommittedFile(finalPath);
      if (thumbFinalPath != null) {
        await _safeDeleteUncommittedFile(thumbFinalPath);
      }
      return CollageExportResult.failure(
        errorCode: CollageExportErrorCode.accessDenied,
        errorMessage: e.toString(),
      );
    } catch (_) {
      await _safeDeleteUncommittedFile(finalPath);
      if (thumbFinalPath != null) {
        await _safeDeleteUncommittedFile(thumbFinalPath);
      }
      return const CollageExportResult.failure(
        errorCode: CollageExportErrorCode.databaseUpdateFailed,
        errorMessage: 'Failed to update saved collage record after PNG export.',
      );
    }
  }

  /// Prepares a watermark-verified PNG file for device gallery **Download** or
  /// native OS **Share Sheet**.
  ///
  /// - Preserves the exact saved PNG (and its persisted corner watermark) when
  ///   already compliant with the caller's live RevenueCat entitlement.
  /// - If a non-premium user attempts to download or share a legacy/previously-
  ///   Premium record whose PNG lacks MEOWOIRS branding, dynamically stamps the
  ///   mandatory watermark into a temporary delivery copy without deleting or
  ///   mutating the user's saved database record.
  Future<CollageVerifiedDeliveryFile> prepareVerifiedDeliveryFile({
    required CollageProject project,
    required CollageEditorAccess editorAccess,
    Future<Directory> Function()? tempDirProvider,
    CollageBrandingCorner? brandingCornerOverride,
  }) async {
    final rawPath = project.exportedFilePath?.trim() ?? '';
    if (rawPath.isEmpty) {
      return const CollageVerifiedDeliveryFile.failure(
        errorCode: CollageExportErrorCode.archiveFileMissing,
        errorMessage: 'Saved collage image file path is missing.',
      );
    }

    final file = File(p.normalize(rawPath));
    if (!file.existsSync() || file.lengthSync() <= 0) {
      return const CollageVerifiedDeliveryFile.failure(
        errorCode: CollageExportErrorCode.archiveFileMissing,
        errorMessage: 'Saved collage image file could not be found on disk.',
      );
    }

    final persistedCorner = parseWatermarkCorner(project.watermarkCorner);
    final mustEnforceWatermark = editorAccess.mustIncludeBranding;

    // Already compliant: either Premium user (keeps saved branding state) or
    // Free user whose saved PNG already carries mandatory MEOWOIRS branding.
    if (!mustEnforceWatermark || project.includeAppBranding) {
      return CollageVerifiedDeliveryFile.ready(
        filePath: file.path,
        isTemporaryFile: false,
        watermarkApplied: project.includeAppBranding,
        watermarkCorner: persistedCorner,
      );
    }

    // Free user downloading/sharing a legacy or previously-Premium unwatermarked
    // file: dynamically enforce MEOWOIRS watermark into a temp delivery copy.
    try {
      final rawBytes = await file.readAsBytes();
      if (!hasValidPngSignature(rawBytes)) {
        return const CollageVerifiedDeliveryFile.failure(
          errorCode: CollageExportErrorCode.invalidPng,
          errorMessage: 'Saved collage image is not a valid PNG.',
        );
      }
      final corner =
          brandingCornerOverride ??
          persistedCorner ??
          CollageBrandingPolicy.pickRandomCorner(_random);
      final branded = await _brandingRenderer.applyBrandingToPngBytesWithResult(
        pngBytes: rawBytes,
        corner: corner,
      );
      if (branded == null || !hasValidPngSignature(branded.bytes)) {
        return const CollageVerifiedDeliveryFile.failure(
          errorCode: CollageExportErrorCode.renderFailed,
          errorMessage: 'Failed to apply mandatory MEOWOIRS watermark.',
        );
      }

      final tempRoot = await (tempDirProvider ?? getTemporaryDirectory)();
      final deliveryDir = Directory(
        p.join(tempRoot.path, 'meowoirs_collage_share'),
      );
      if (!deliveryDir.existsSync()) {
        await deliveryDir.create(recursive: true);
      }
      final token = _uniqueTokenGenerator().replaceAll(
        RegExp(r'[^a-zA-Z0-9_-]'),
        '',
      );
      final tempPath = p.join(
        deliveryDir.path,
        'verified_${token.isEmpty ? "0" : token}.png',
      );
      final outFile = File(tempPath);
      await outFile.writeAsBytes(branded.bytes, flush: true);

      return CollageVerifiedDeliveryFile.ready(
        filePath: outFile.path,
        isTemporaryFile: true,
        watermarkApplied: true,
        watermarkCorner: corner,
      );
    } catch (_) {
      return const CollageVerifiedDeliveryFile.failure(
        errorCode: CollageExportErrorCode.renderFailed,
        errorMessage: 'Unable to prepare watermarked image for delivery.',
      );
    }
  }

  /// Resolves an existing exported PNG from a read-only saved archive item
  /// (e.g. when Premium expired during the 90-day window) without mutating DB
  /// or re-rendering.
  Future<File?> resolveExistingArchiveExport(CollageProject project) async {
    final rawPath = project.exportedFilePath?.trim() ?? '';
    if (rawPath.isEmpty) return null;

    try {
      final collagesDir = await collageRepository.resolveCollagesDirectory();
      final docsDir = collagesDir.parent;
      if (!CollageRepository.isManagedCollageFilePath(
        rawPath,
        documentsDir: docsDir,
      )) {
        return null;
      }
      final file = File(p.normalize(rawPath));
      if (!file.existsSync() || file.lengthSync() <= 0) {
        return null;
      }
      return file;
    } catch (_) {
      return null;
    }
  }

  Future<void> _safeDeleteUncommittedFile(String path) async {
    try {
      final file = File(path);
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
