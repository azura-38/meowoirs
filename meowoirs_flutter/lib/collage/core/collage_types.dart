import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Defensive JSON parsing helpers shared across persisted collage models.
class CollageJsonParser {
  CollageJsonParser._();

  static double safeDouble(
    Object? raw,
    double fallback, {
    double? min,
    double? max,
  }) {
    final parsed = switch (raw) {
      num n => n.toDouble(),
      String s => double.tryParse(s.trim()),
      _ => null,
    };
    if (parsed == null || !parsed.isFinite) return fallback;
    if (min != null && max != null) return parsed.clamp(min, max).toDouble();
    if (min != null && parsed < min) return min;
    if (max != null && parsed > max) return max;
    return parsed;
  }

  static int safeInt(Object? raw, int fallback, {int? min, int? max}) {
    final parsed = switch (raw) {
      int i => i,
      num n when n.isFinite => n.round(),
      String s => int.tryParse(s.trim()),
      _ => null,
    };
    if (parsed == null) return fallback;
    if (min != null && max != null) return parsed.clamp(min, max);
    if (min != null && parsed < min) return min;
    if (max != null && parsed > max) return max;
    return parsed;
  }

  static bool safeBool(Object? raw, bool fallback) {
    if (raw is bool) return raw;
    if (raw is String) {
      final lower = raw.trim().toLowerCase();
      if (lower == 'true') return true;
      if (lower == 'false') return false;
    }
    return fallback;
  }

  static Color safeColor(Object? raw, int fallbackArgb) {
    final argb = safeInt(raw, fallbackArgb);
    return Color(argb);
  }

  static Map<String, dynamic>? asStringKeyedMap(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }
}

enum CollageAspectRatio {
  square('1:1', 1, 1, 1080, 1080),
  portrait45('4:5', 4, 5, 1080, 1350),
  story916('9:16', 9, 16, 1080, 1920),
  landscape169('16:9', 16, 9, 1920, 1080),
  portrait34('3:4', 3, 4, 1080, 1440),
  custom('Custom', 4, 5, 1200, 1500);

  const CollageAspectRatio(
    this.label,
    this.widthRatio,
    this.heightRatio,
    this.baseWidth,
    this.baseHeight,
  );

  final String label;
  final int widthRatio;
  final int heightRatio;
  final int baseWidth;
  final int baseHeight;

  double get ratio => widthRatio / heightRatio;
}

enum LayerType { background, photo, text, sticker, shape }

enum ImageFitMode { cover, contain, fill }

enum BackgroundKind { solid, gradient, pattern, image }

enum PatternKind { linen, grid, dots, stripes, terrazzo }

enum ShapeKind { rectangle, circle, arch, star, pill, line, diamond }

enum LayerOrderDirection { forward, backward, front, back }

enum LayerBlendMode {
  normal('Normal', BlendMode.srcOver),
  multiply('Multiply', BlendMode.multiply),
  screen('Screen', BlendMode.screen),
  overlay('Overlay', BlendMode.overlay),
  softLight('Soft Light', BlendMode.softLight);

  const LayerBlendMode(this.label, this.flutterBlendMode);

  final String label;
  final BlendMode flutterBlendMode;

  static LayerBlendMode fromName(String? value) {
    return LayerBlendMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => LayerBlendMode.normal,
    );
  }
}

@immutable
class CornerRadii {
  const CornerRadii({
    this.topLeft = 10,
    this.topRight = 10,
    this.bottomRight = 10,
    this.bottomLeft = 10,
    this.linked = true,
  });

  final double topLeft;
  final double topRight;
  final double bottomRight;
  final double bottomLeft;
  final bool linked;

  BorderRadius toBorderRadius([double scale = 1.0]) => BorderRadius.only(
    topLeft: Radius.circular(topLeft * scale),
    topRight: Radius.circular(topRight * scale),
    bottomRight: Radius.circular(bottomRight * scale),
    bottomLeft: Radius.circular(bottomLeft * scale),
  );

  CornerRadii copyWith({
    double? topLeft,
    double? topRight,
    double? bottomRight,
    double? bottomLeft,
    bool? linked,
  }) {
    return CornerRadii(
      topLeft: topLeft ?? this.topLeft,
      topRight: topRight ?? this.topRight,
      bottomRight: bottomRight ?? this.bottomRight,
      bottomLeft: bottomLeft ?? this.bottomLeft,
      linked: linked ?? this.linked,
    );
  }

  Map<String, dynamic> toJson() => {
    'topLeft': topLeft,
    'topRight': topRight,
    'bottomRight': bottomRight,
    'bottomLeft': bottomLeft,
    'linked': linked,
  };

  factory CornerRadii.fromJson(Map<String, dynamic> json) => CornerRadii(
    topLeft: CollageJsonParser.safeDouble(
      json['topLeft'],
      10,
      min: 0,
      max: 120,
    ),
    topRight: CollageJsonParser.safeDouble(
      json['topRight'],
      10,
      min: 0,
      max: 120,
    ),
    bottomRight: CollageJsonParser.safeDouble(
      json['bottomRight'],
      10,
      min: 0,
      max: 120,
    ),
    bottomLeft: CollageJsonParser.safeDouble(
      json['bottomLeft'],
      10,
      min: 0,
      max: 120,
    ),
    linked: CollageJsonParser.safeBool(json['linked'], true),
  );
}

@immutable
class PhotoAdjustments {
  const PhotoAdjustments({
    this.brightness = 1.0,
    this.contrast = 1.0,
    this.saturation = 1.0,
    this.warmth = 0.0,
    this.vignette = 0.0,
  });

  final double brightness;
  final double contrast;
  final double saturation;
  final double warmth;
  final double vignette;

  PhotoAdjustments copyWith({
    double? brightness,
    double? contrast,
    double? saturation,
    double? warmth,
    double? vignette,
  }) {
    return PhotoAdjustments(
      brightness: (brightness ?? this.brightness).clamp(0.5, 1.5),
      contrast: (contrast ?? this.contrast).clamp(0.5, 1.5),
      saturation: (saturation ?? this.saturation).clamp(0.0, 2.0),
      warmth: (warmth ?? this.warmth).clamp(-1.0, 1.0),
      vignette: (vignette ?? this.vignette).clamp(0.0, 1.0),
    );
  }

  /// Build a 4x5 color filter matrix for non-destructive rendering.
  ColorFilter toColorFilter() {
    final b = (brightness - 1.0) * 100.0;
    final c = contrast;
    final t = (1.0 - c) * 128.0 + b;
    final s = saturation;
    final invS = 1.0 - s;
    final rW = 0.2126 * invS;
    final gW = 0.7152 * invS;
    final bW = 0.0722 * invS;
    final warmR = warmth * 18.0;
    final warmB = -warmth * 18.0;

    return ColorFilter.matrix(<double>[
      (rW + s) * c,
      gW * c,
      bW * c,
      0,
      t + warmR,
      rW * c,
      (gW + s) * c,
      bW * c,
      0,
      t,
      rW * c,
      gW * c,
      (bW + s) * c,
      0,
      t + warmB,
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  Map<String, dynamic> toJson() => {
    'brightness': brightness,
    'contrast': contrast,
    'saturation': saturation,
    'warmth': warmth,
    'vignette': vignette,
  };

  factory PhotoAdjustments.fromJson(Map<String, dynamic> json) =>
      PhotoAdjustments(
        brightness: CollageJsonParser.safeDouble(
          json['brightness'],
          1.0,
          min: 0.5,
          max: 1.5,
        ),
        contrast: CollageJsonParser.safeDouble(
          json['contrast'],
          1.0,
          min: 0.5,
          max: 1.5,
        ),
        saturation: CollageJsonParser.safeDouble(
          json['saturation'],
          1.0,
          min: 0.0,
          max: 2.0,
        ),
        warmth: CollageJsonParser.safeDouble(
          json['warmth'],
          0.0,
          min: -1.0,
          max: 1.0,
        ),
        vignette: CollageJsonParser.safeDouble(
          json['vignette'],
          0.0,
          min: 0.0,
          max: 1.0,
        ),
      );
}

@immutable
class CropInsets {
  const CropInsets({
    this.top = 0.0,
    this.right = 0.0,
    this.bottom = 0.0,
    this.left = 0.0,
  });

  final double top;
  final double right;
  final double bottom;
  final double left;

  CropInsets clamped() {
    final t = top.clamp(0.0, 0.4);
    final b = bottom.clamp(0.0, (0.75 - t).clamp(0.0, 0.4));
    final l = left.clamp(0.0, 0.4);
    final r = right.clamp(0.0, (0.75 - l).clamp(0.0, 0.4));
    return CropInsets(top: t, right: r, bottom: b, left: l);
  }

  CropInsets copyWith({
    double? top,
    double? right,
    double? bottom,
    double? left,
  }) {
    return CropInsets(
      top: top ?? this.top,
      right: right ?? this.right,
      bottom: bottom ?? this.bottom,
      left: left ?? this.left,
    ).clamped();
  }

  Map<String, dynamic> toJson() => {
    'top': top,
    'right': right,
    'bottom': bottom,
    'left': left,
  };

  factory CropInsets.fromJson(Map<String, dynamic> json) => CropInsets(
    top: CollageJsonParser.safeDouble(json['top'], 0.0, min: 0.0, max: 0.4),
    right: CollageJsonParser.safeDouble(json['right'], 0.0, min: 0.0, max: 0.4),
    bottom: CollageJsonParser.safeDouble(
      json['bottom'],
      0.0,
      min: 0.0,
      max: 0.4,
    ),
    left: CollageJsonParser.safeDouble(json['left'], 0.0, min: 0.0, max: 0.4),
  ).clamped();
}

@immutable
class BorderConfig {
  const BorderConfig({
    this.canvasBorderThickness = 32,
    this.canvasBorderColor = const Color(0xFFF5F2EB),
    this.photoSpacing = 18,
    this.photoBorderThickness = 0,
    this.photoBorderColor = const Color(0xFFFFFFFF),
    this.cornerRadii = const CornerRadii(),
  });

  final double canvasBorderThickness;
  final Color canvasBorderColor;
  final double photoSpacing;
  final double photoBorderThickness;
  final Color photoBorderColor;
  final CornerRadii cornerRadii;

  BorderConfig copyWith({
    double? canvasBorderThickness,
    Color? canvasBorderColor,
    double? photoSpacing,
    double? photoBorderThickness,
    Color? photoBorderColor,
    CornerRadii? cornerRadii,
  }) {
    return BorderConfig(
      canvasBorderThickness:
          canvasBorderThickness ?? this.canvasBorderThickness,
      canvasBorderColor: canvasBorderColor ?? this.canvasBorderColor,
      photoSpacing: photoSpacing ?? this.photoSpacing,
      photoBorderThickness: photoBorderThickness ?? this.photoBorderThickness,
      photoBorderColor: photoBorderColor ?? this.photoBorderColor,
      cornerRadii: cornerRadii ?? this.cornerRadii,
    );
  }

  Map<String, dynamic> toJson() => {
    'canvasBorderThickness': canvasBorderThickness,
    'canvasBorderColor': canvasBorderColor.toARGB32(),
    'photoSpacing': photoSpacing,
    'photoBorderThickness': photoBorderThickness,
    'photoBorderColor': photoBorderColor.toARGB32(),
    'cornerRadii': cornerRadii.toJson(),
  };

  factory BorderConfig.fromJson(Map<String, dynamic> json) {
    final radiiMap = CollageJsonParser.asStringKeyedMap(json['cornerRadii']);
    return BorderConfig(
      canvasBorderThickness: CollageJsonParser.safeDouble(
        json['canvasBorderThickness'],
        32,
        min: 0,
        max: 160,
      ),
      canvasBorderColor: CollageJsonParser.safeColor(
        json['canvasBorderColor'],
        0xFFF5F2EB,
      ),
      photoSpacing: CollageJsonParser.safeDouble(
        json['photoSpacing'],
        18,
        min: 0,
        max: 120,
      ),
      photoBorderThickness: CollageJsonParser.safeDouble(
        json['photoBorderThickness'],
        0,
        min: 0,
        max: 48,
      ),
      photoBorderColor: CollageJsonParser.safeColor(
        json['photoBorderColor'],
        0xFFFFFFFF,
      ),
      cornerRadii: radiiMap != null
          ? CornerRadii.fromJson(radiiMap)
          : const CornerRadii(),
    );
  }
}

@immutable
class CollagePhotoInput {
  const CollagePhotoInput({
    required this.uri,
    this.label = 'Photo',
    this.bytes,
  });

  /// Local file path, asset path, or memory key. Original files are never mutated.
  final String uri;
  final String label;
  final Uint8List? bytes;
}

@immutable
class CollageExportResult {
  const CollageExportResult({
    required this.bytes,
    required this.width,
    required this.height,
    required this.mimeType,
    this.savedGalleryPath,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final String mimeType;
  final String? savedGalleryPath;
}
