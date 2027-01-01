import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

import '../ads/ad_entitlement_state.dart';

/// Four corner placements supported for MEOWOIRS collage export branding.
enum CollageBrandingCorner { topLeft, topRight, bottomLeft, bottomRight }

/// Authoritative policy deciding whether exported collages receive MEOWOIRS
/// branding and which random corner is used for each export.
class CollageBrandingPolicy {
  CollageBrandingPolicy._();

  /// Returns `true` when the exported collage MUST include MEOWOIRS branding:
  /// - Non-premium (`free`, `unknown`, `loading`, `error`): ALWAYS `true`
  ///   (Free users cannot disable branding, including after the 90d+12h unlock).
  /// - Confirmed `premium`: follows [premiumShowBrandingPreference]
  ///   (`false` = Hide branding by default, `true` = Show branding).
  static bool shouldIncludeBranding({
    required PremiumEntitlementState entitlementState,
    required bool premiumShowBrandingPreference,
  }) {
    if (entitlementState == PremiumEntitlementState.premium) {
      return premiumShowBrandingPreference;
    }
    return true;
  }

  /// Selects a random corner uniformly across all four corners on each export.
  static CollageBrandingCorner pickRandomCorner([math.Random? random]) {
    final rng = random ?? math.Random();
    return CollageBrandingCorner.values[rng.nextInt(
      CollageBrandingCorner.values.length,
    )];
  }
}

/// Immutable encoded output of [CollageBrandingRenderer].
@immutable
class CollageBrandingRenderResult {
  const CollageBrandingRenderResult({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;
}

/// Renders the MEOWOIRS app logo and `'MEOWOIRS'` branding pill directly into
/// exported PNG image bytes at the chosen corner.
class CollageBrandingRenderer {
  CollageBrandingRenderer({Future<ui.Image?> Function()? logoLoader})
    : _logoLoader = logoLoader;

  /// Canonical bundled MEOWOIRS app logo asset.
  static const String logoAssetPath = 'assets/images/app_icon.png';

  /// Required brand wordmark rendered beside the logo.
  static const String brandText = 'MEOWOIRS';

  final Future<ui.Image?> Function()? _logoLoader;

  /// Computes a balanced corner badge rectangle scaled cleanly to [imageSize]
  /// so branding stays legible inside its corner without obscuring central
  /// photo subjects.
  static Rect computeBadgeRect({
    required Size imageSize,
    required CollageBrandingCorner corner,
  }) {
    final w = imageSize.width <= 0 ? 1.0 : imageSize.width;
    final h = imageSize.height <= 0 ? 1.0 : imageSize.height;
    final minEdge = math.min(w, h);

    final margin = math.min(
      (minEdge * 0.032).clamp(6.0, 44.0),
      math.min(w, h) * 0.06,
    );
    final rawHeight = (minEdge * 0.072).clamp(22.0, 72.0);
    final badgeHeight = math.min(rawHeight, math.max(12.0, h * 0.24));
    final rawWidth = (badgeHeight * 3.55).clamp(72.0, 260.0);
    final maxAllowedWidth = math.max(24.0, w * 0.42);
    final badgeWidth = math.min(rawWidth, maxAllowedWidth);

    final left = switch (corner) {
      CollageBrandingCorner.topLeft ||
      CollageBrandingCorner.bottomLeft => margin,
      CollageBrandingCorner.topRight || CollageBrandingCorner.bottomRight =>
        math.max(0.0, w - margin - badgeWidth),
    };
    final top = switch (corner) {
      CollageBrandingCorner.topLeft || CollageBrandingCorner.topRight => margin,
      CollageBrandingCorner.bottomLeft || CollageBrandingCorner.bottomRight =>
        math.max(0.0, h - margin - badgeHeight),
    };

    return Rect.fromLTWH(left, top, badgeWidth, badgeHeight);
  }

  Future<ui.Image?> _loadBundledLogoImage() async {
    if (_logoLoader != null) {
      return _logoLoader();
    }
    ui.Codec? codec;
    try {
      final data = await rootBundle.load(logoAssetPath);
      final bytes = data.buffer.asUint8List();
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      return frame.image;
    } catch (_) {
      return null;
    } finally {
      codec?.dispose();
    }
  }

  /// Composites the MEOWOIRS logo + text badge onto [pngBytes] at [corner] and
  /// returns newly encoded PNG bytes along with decoded dimensions.
  /// Returns `null` if [pngBytes] cannot be decoded or encoded.
  Future<CollageBrandingRenderResult?> applyBrandingToPngBytesWithResult({
    required Uint8List pngBytes,
    required CollageBrandingCorner corner,
  }) async {
    ui.Codec? sourceCodec;
    ui.FrameInfo? sourceFrame;
    ui.Image? logoImage;
    ui.Picture? picture;
    ui.Image? compositedImage;
    final ownsLogoImage = _logoLoader == null;

    try {
      sourceCodec = await ui.instantiateImageCodec(pngBytes);
      sourceFrame = await sourceCodec.getNextFrame();
      final baseImage = sourceFrame.image;
      final width = baseImage.width;
      final height = baseImage.height;
      if (width <= 0 || height <= 0) {
        return null;
      }

      logoImage = await _loadBundledLogoImage();

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImage(baseImage, Offset.zero, Paint());

      final badgeRect = computeBadgeRect(
        imageSize: Size(width.toDouble(), height.toDouble()),
        corner: corner,
      );
      final rRect = RRect.fromRectAndRadius(
        badgeRect,
        Radius.circular(badgeRect.height * 0.34),
      );

      // Subtle warm dark-brown pill with crisp orange border so branding reads
      // cleanly over both light and dark cat photos.
      canvas.drawRRect(rRect, Paint()..color = const Color(0xD92D241E));
      canvas.drawRRect(
        rRect,
        Paint()
          ..color = const Color(0xCCDE8E70)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.0, badgeRect.height * 0.045),
      );

      final innerPadding = badgeRect.height * 0.16;
      final logoSize = math.max(8.0, badgeRect.height - innerPadding * 2);
      final logoRect = Rect.fromLTWH(
        badgeRect.left + innerPadding,
        badgeRect.top + innerPadding,
        logoSize,
        logoSize,
      );

      if (logoImage != null) {
        canvas.save();
        canvas.clipRRect(
          RRect.fromRectAndRadius(logoRect, Radius.circular(logoSize * 0.24)),
        );
        canvas.drawImageRect(
          logoImage,
          Rect.fromLTWH(
            0,
            0,
            logoImage.width.toDouble(),
            logoImage.height.toDouble(),
          ),
          logoRect,
          Paint()..filterQuality = FilterQuality.medium,
        );
        canvas.restore();
      } else {
        // Fallback warm orange circular paw emblem when asset bundle is unavailable.
        canvas.drawCircle(
          logoRect.center,
          logoSize * 0.45,
          Paint()..color = const Color(0xFFC05C3A),
        );
        canvas.drawCircle(
          logoRect.center.translate(0, logoSize * 0.08),
          logoSize * 0.17,
          Paint()..color = const Color(0xFFFDFCF8),
        );
      }

      final textLeft = logoRect.right + innerPadding * 0.85;
      final availableTextWidth = math.max(
        10.0,
        badgeRect.right - innerPadding - textLeft,
      );
      final fontSize = (badgeRect.height * 0.38).clamp(7.0, 24.0);
      final textPainter = TextPainter(
        text: TextSpan(
          text: brandText,
          style: TextStyle(
            color: const Color(0xFFFDFCF8),
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: math.max(0.4, fontSize * 0.11),
            height: 1.0,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: availableTextWidth);

      final textOffset = Offset(
        textLeft + math.max(0.0, (availableTextWidth - textPainter.width) / 2),
        badgeRect.top + (badgeRect.height - textPainter.height) / 2,
      );
      textPainter.paint(canvas, textOffset);

      picture = recorder.endRecording();
      compositedImage = await picture.toImage(width, height);
      final encoded = await compositedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (encoded == null) {
        return null;
      }
      return CollageBrandingRenderResult(
        bytes: encoded.buffer.asUint8List(),
        width: width,
        height: height,
      );
    } catch (_) {
      return null;
    } finally {
      picture?.dispose();
      compositedImage?.dispose();
      if (ownsLogoImage) {
        logoImage?.dispose();
      }
      sourceFrame?.image.dispose();
      sourceCodec?.dispose();
    }
  }

  /// Composites the MEOWOIRS logo + text badge onto [pngBytes] at [corner] and
  /// returns newly encoded PNG bytes.
  Future<Uint8List> applyBrandingToPngBytes({
    required Uint8List pngBytes,
    required CollageBrandingCorner corner,
  }) async {
    final result = await applyBrandingToPngBytesWithResult(
      pngBytes: pngBytes,
      corner: corner,
    );
    return result?.bytes ?? pngBytes;
  }
}
