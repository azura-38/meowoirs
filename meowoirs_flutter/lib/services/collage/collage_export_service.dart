import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../data/models/collage_project.dart';
import '../../data/repositories/collage_repository.dart';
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
    bool? includeBranding,
  }) {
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
    int targetMaxDimensionPx = CollageExportConfig.defaultTargetMaxDimensionPx,
    bool enforceValidPhotoCount = true,
    bool? includeBranding,
    CollageBrandingCorner? brandingCornerOverride,
  }) async {
    if (accessEvaluation != null && !accessEvaluation.canCreateNew) {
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
    bool enforceValidPhotoCount = true,
    bool? includeBranding,
    CollageBrandingCorner? brandingCornerOverride,
  }) async {
    if (accessEvaluation != null && !accessEvaluation.canCreateNew) {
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

    try {
      final updated = await collageRepository.updateCollage(
        project.copyWith(
          exportedFilePath: finalPath,
          includeAppBranding: effectiveBranding,
        ),
        accessEvaluation: accessEvaluation,
      );
      return CollageExportResult.success(
        exportedFilePath: finalPath,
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
      return CollageExportResult.failure(
        errorCode: CollageExportErrorCode.accessDenied,
        errorMessage: e.toString(),
      );
    } catch (_) {
      await _safeDeleteUncommittedFile(finalPath);
      return const CollageExportResult.failure(
        errorCode: CollageExportErrorCode.databaseUpdateFailed,
        errorMessage: 'Failed to update saved collage record after PNG export.',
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
