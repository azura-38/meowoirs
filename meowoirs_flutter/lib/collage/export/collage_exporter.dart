import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

import '../core/collage_types.dart';
import '../models/collage_state.dart';

enum ExportWatermarkMode { standard, none, custom }

enum ExportWatermarkPosition {
  topLeft,
  topRight,
  center,
  bottomLeft,
  bottomRight,
}

/// Self-contained watermark & photographer signature configuration for exports.
/// Keeps the collage module decoupled from billing/subscription SDKs—host apps
/// simply pass `mode: ExportWatermarkMode.none` or `.custom` for Pro users.
@immutable
class ExportWatermarkConfig {
  const ExportWatermarkConfig({
    this.mode = ExportWatermarkMode.standard,
    this.text = '© MEOWOIRS STUDIO',
    this.position = ExportWatermarkPosition.bottomRight,
    this.fontFamily = 'Plus Jakarta Sans',
    this.fontSize = 20.0,
    this.opacity = 0.85,
    this.frostedBadge = true,
    this.textColor = const Color(0xFFF5F4F0),
    this.italic = false,
    this.showStudioBadge = false,
    this.studioBadgeLabel = 'PRO',
  });

  final ExportWatermarkMode mode;
  final String text;
  final ExportWatermarkPosition position;
  final String fontFamily;
  final double fontSize;
  final double opacity;
  final bool frostedBadge;
  final Color textColor;
  final bool italic;
  final bool showStudioBadge;
  final String studioBadgeLabel;
}

/// High-resolution composition export engine.
/// Captures the exact preview RepaintBoundary scaled to target pixel dimensions
/// (preserving aspect ratio, Unicode text, cropping, stickers, layer order,
/// and optional watermark/photographer signature) and writes to local gallery.
class CollageExporter {
  static Future<CollageExportResult> exportFromBoundary({
    required GlobalKey boundaryKey,
    required CollageState state,
    double resolutionScale = 2.0,
    int? maxDimensionPx,
    bool saveToGallery = true,
    ExportWatermarkConfig watermark = const ExportWatermarkConfig(),
    Future<bool> Function()? ensureGalleryPermission,
    Future<void> Function(String filePath)? gallerySaver,
    Future<Directory> Function()? tempDirProvider,
  }) async {
    final boundary =
        boundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('Collage canvas is not mounted for export.');
    }

    final targetSize = state.exportDimensions(scale: resolutionScale);
    final logicalSize = boundary.size;
    final logicalWidth = logicalSize.width;
    final logicalHeight = logicalSize.height;
    if (logicalWidth <= 0 || logicalHeight <= 0) {
      throw StateError('Collage canvas has zero width.');
    }

    var desiredWidth = targetSize.width;
    if (maxDimensionPx != null && maxDimensionPx > 0) {
      final maxTargetEdge = math.max(targetSize.width, targetSize.height);
      if (maxTargetEdge > maxDimensionPx) {
        desiredWidth = targetSize.width * (maxDimensionPx / maxTargetEdge);
      }
      final maxLogicalEdge = math.max(logicalWidth, logicalHeight);
      final maxRatioForCap = maxDimensionPx / maxLogicalEdge;
      final minRatio = maxRatioForCap < 1.0
          ? maxRatioForCap.clamp(0.5, 1.0)
          : 1.0;
      final upperRatio = maxRatioForCap.clamp(minRatio, 4.0);
      final boundedPixelRatio = (desiredWidth / logicalWidth).clamp(
        minRatio,
        upperRatio,
      );
      return _captureAndEncode(
        boundary: boundary,
        pixelRatio: boundedPixelRatio,
        resolutionScale: resolutionScale,
        saveToGallery: saveToGallery,
        watermark: watermark,
        ensureGalleryPermission: ensureGalleryPermission,
        gallerySaver: gallerySaver,
        tempDirProvider: tempDirProvider,
      );
    }

    final pixelRatio = (desiredWidth / logicalWidth).clamp(1.0, 4.0);
    return _captureAndEncode(
      boundary: boundary,
      pixelRatio: pixelRatio,
      resolutionScale: resolutionScale,
      saveToGallery: saveToGallery,
      watermark: watermark,
      ensureGalleryPermission: ensureGalleryPermission,
      gallerySaver: gallerySaver,
      tempDirProvider: tempDirProvider,
    );
  }

  static Future<CollageExportResult> _captureAndEncode({
    required RenderRepaintBoundary boundary,
    required double pixelRatio,
    required double resolutionScale,
    required bool saveToGallery,
    required ExportWatermarkConfig watermark,
    Future<bool> Function()? ensureGalleryPermission,
    Future<void> Function(String filePath)? gallerySaver,
    Future<Directory> Function()? tempDirProvider,
  }) async {
    final ui.Image captured = await boundary.toImage(pixelRatio: pixelRatio);
    ui.Image finalImage = captured;

    try {
      final shouldStamp =
          watermark.showStudioBadge ||
          watermark.mode == ExportWatermarkMode.standard ||
          (watermark.mode == ExportWatermarkMode.custom &&
              watermark.text.trim().isNotEmpty);

      if (shouldStamp) {
        finalImage = await _compositeWatermark(
          captured,
          watermark,
          resolutionScale,
        );
      }

      final ByteData? byteData = await finalImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) {
        throw StateError('Failed to encode collage image to PNG.');
      }
      final bytes = byteData.buffer.asUint8List();
      String? savedPath;

      if (saveToGallery) {
        final hasPermission = ensureGalleryPermission != null
            ? await ensureGalleryPermission()
            : (await Gal.hasPermission(toAlbum: false) ||
                  await Gal.requestPermission(toAlbum: false));
        if (!hasPermission) {
          throw StateError('Gallery save permission was denied.');
        }

        final dir = await (tempDirProvider ?? getTemporaryDirectory)();
        final file = File(
          '${dir.path}/meowoirs_${DateTime.now().millisecondsSinceEpoch}.png',
        );
        await file.writeAsBytes(bytes, flush: true);
        if (gallerySaver != null) {
          await gallerySaver(file.path);
        } else {
          await Gal.putImage(file.path, album: 'MEOWOIRS');
        }
        savedPath = file.path;
      }

      return CollageExportResult(
        bytes: bytes,
        width: finalImage.width,
        height: finalImage.height,
        mimeType: 'image/png',
        savedGalleryPath: savedPath,
      );
    } finally {
      if (!identical(finalImage, captured)) {
        finalImage.dispose();
      }
      captured.dispose();
    }
  }

  static Future<ui.Image> _compositeWatermark(
    ui.Image baseImage,
    ExportWatermarkConfig config,
    double scale,
  ) async {
    final recorder = ui.PictureRecorder();
    final width = baseImage.width.toDouble();
    final height = baseImage.height.toDouble();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width, height));

    canvas.drawImage(baseImage, Offset.zero, Paint());

    final isStandard =
        config.mode == ExportWatermarkMode.standard ||
        config.mode == ExportWatermarkMode.none;
    final baseLabel = isStandard
        ? (config.showStudioBadge ? 'MEOWOIRS' : 'MADE WITH MEOWOIRS')
        : (config.text.trim().isEmpty ? 'MEOWOIRS' : config.text.trim());
    final label = config.showStudioBadge
        ? '$baseLabel  ·  ${config.studioBadgeLabel}'
        : baseLabel;
    final effectiveSize = (isStandard ? 14.0 : config.fontSize) * scale;
    final clampedOpacity = config.opacity.clamp(0.2, 1.0);

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: config.fontFamily,
          fontSize: effectiveSize,
          fontStyle: config.italic ? FontStyle.italic : FontStyle.normal,
          fontWeight: FontWeight.w600,
          letterSpacing: isStandard ? 1.5 * scale : 0.6 * scale,
          color: config.textColor.withValues(alpha: clampedOpacity),
          shadows: config.frostedBadge
              ? null
              : [
                  Shadow(
                    color: Colors.black.withValues(
                      alpha: 0.55 * clampedOpacity,
                    ),
                    blurRadius: 6 * scale,
                    offset: Offset(0, 1.5 * scale),
                  ),
                ],
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: width - 48 * scale);

    final padX = (config.frostedBadge ? 14.0 : 6.0) * scale;
    final padY = (config.frostedBadge ? 7.0 : 4.0) * scale;
    final margin = 24.0 * scale;
    final boxW = textPainter.width + padX * 2;
    final boxH = textPainter.height + padY * 2;

    final Offset origin = switch (isStandard
        ? ExportWatermarkPosition.bottomRight
        : config.position) {
      ExportWatermarkPosition.topLeft => Offset(margin, margin),
      ExportWatermarkPosition.topRight => Offset(width - margin - boxW, margin),
      ExportWatermarkPosition.bottomLeft => Offset(
        margin,
        height - margin - boxH,
      ),
      ExportWatermarkPosition.center => Offset(
        (width - boxW) / 2,
        (height - boxH) / 2,
      ),
      ExportWatermarkPosition.bottomRight => Offset(
        width - margin - boxW,
        height - margin - boxH,
      ),
    };

    if (config.frostedBadge || isStandard) {
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(origin.dx, origin.dy, boxW, boxH),
        Radius.circular(6 * scale),
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = const Color(0xFF111214)
              .withValues(alpha: 0.72 * clampedOpacity),
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = scale
          ..color = Colors.white.withValues(alpha: 0.16 * clampedOpacity),
      );
    }

    textPainter.paint(canvas, Offset(origin.dx + padX, origin.dy + padY));
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(baseImage.width, baseImage.height);
    } finally {
      picture.dispose();
    }
  }
}
