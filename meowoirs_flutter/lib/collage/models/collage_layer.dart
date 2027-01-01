import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/collage_types.dart';

/// Base immutable model for every layer rendered on the MEOWOIRS collage canvas.
@immutable
sealed class CollageLayer {
  const CollageLayer({
    required this.id,
    required this.type,
    required this.name,
    this.visible = true,
    this.locked = false,
    this.opacity = 1.0,
    this.blendMode = LayerBlendMode.normal,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.rotation = 0.0,
  });

  final String id;
  final LayerType type;
  final String name;
  final bool visible;
  final bool locked;
  final double opacity;
  final LayerBlendMode blendMode;

  /// Normalized coordinates (0..1) relative to canvas dimensions.
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation; // degrees

  Map<String, dynamic> toJson();

  static CollageLayer fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? 'photo';
    return switch (typeName) {
      'background' => BackgroundLayer.fromJson(json),
      'photo' => PhotoLayer.fromJson(json),
      'text' => TextLayer.fromJson(json),
      'sticker' => StickerLayer.fromJson(json),
      'shape' => ShapeLayer.fromJson(json),
      _ => PhotoLayer.fromJson(json),
    };
  }
}

@immutable
final class BackgroundLayer extends CollageLayer {
  const BackgroundLayer({
    required super.id,
    super.name = 'Canvas Background',
    super.visible = true,
    super.locked = true,
    super.opacity = 1.0,
    this.kind = BackgroundKind.solid,
    this.color = const Color(0xFFF5F2EB),
    this.gradientStart = const Color(0xFFFAF7F0),
    this.gradientEnd = const Color(0xFFE8DFCF),
    this.gradientAngle = 135,
    this.patternKind = PatternKind.linen,
    this.patternColor = const Color(0xFFD8CEBC),
    this.patternBgColor = const Color(0xFFF4F0E6),
    this.imagePath,
    this.imageBytes,
  }) : super(
         type: LayerType.background,
         x: 0,
         y: 0,
         width: 1,
         height: 1,
         rotation: 0,
       );

  final BackgroundKind kind;
  final Color color;
  final Color gradientStart;
  final Color gradientEnd;
  final double gradientAngle;
  final PatternKind patternKind;
  final Color patternColor;
  final Color patternBgColor;
  final String? imagePath;
  final Uint8List? imageBytes;

  BackgroundLayer copyWith({
    BackgroundKind? kind,
    Color? color,
    Color? gradientStart,
    Color? gradientEnd,
    double? gradientAngle,
    PatternKind? patternKind,
    Color? patternColor,
    Color? patternBgColor,
    String? imagePath,
    Uint8List? imageBytes,
    bool clearImage = false,
  }) {
    return BackgroundLayer(
      id: id,
      name: name,
      visible: visible,
      locked: locked,
      opacity: opacity,
      kind: kind ?? this.kind,
      color: color ?? this.color,
      gradientStart: gradientStart ?? this.gradientStart,
      gradientEnd: gradientEnd ?? this.gradientEnd,
      gradientAngle: gradientAngle ?? this.gradientAngle,
      patternKind: patternKind ?? this.patternKind,
      patternColor: patternColor ?? this.patternColor,
      patternBgColor: patternBgColor ?? this.patternBgColor,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
      imageBytes: clearImage ? null : (imageBytes ?? this.imageBytes),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': 'background',
    'name': name,
    'kind': kind.name,
    'color': color.toARGB32(),
    'gradientStart': gradientStart.toARGB32(),
    'gradientEnd': gradientEnd.toARGB32(),
    'gradientAngle': gradientAngle,
    'patternKind': patternKind.name,
    'patternColor': patternColor.toARGB32(),
    'patternBgColor': patternBgColor.toARGB32(),
    'imagePath': imagePath,
  };

  static BackgroundLayer fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] as String?;
    return BackgroundLayer(
      id: (rawId != null && rawId.trim().isNotEmpty) ? rawId : 'layer-bg',
      name: json['name'] as String? ?? 'Canvas Background',
      kind: BackgroundKind.values.firstWhere(
        (k) => k.name == json['kind'],
        orElse: () => BackgroundKind.solid,
      ),
      color: CollageJsonParser.safeColor(json['color'], 0xFFF5F2EB),
      gradientStart: CollageJsonParser.safeColor(
        json['gradientStart'],
        0xFFFAF7F0,
      ),
      gradientEnd: CollageJsonParser.safeColor(json['gradientEnd'], 0xFFE8DFCF),
      gradientAngle: CollageJsonParser.safeDouble(
        json['gradientAngle'],
        135,
        min: 0,
        max: 360,
      ),
      patternKind: PatternKind.values.firstWhere(
        (p) => p.name == json['patternKind'],
        orElse: () => PatternKind.linen,
      ),
      patternColor: CollageJsonParser.safeColor(
        json['patternColor'],
        0xFFD8CEBC,
      ),
      patternBgColor: CollageJsonParser.safeColor(
        json['patternBgColor'],
        0xFFF4F0E6,
      ),
      imagePath: json['imagePath'] is String
          ? (json['imagePath'] as String).trim().isEmpty
                ? null
                : (json['imagePath'] as String)
          : null,
    );
  }
}

@immutable
final class PhotoLayer extends CollageLayer {
  const PhotoLayer({
    required super.id,
    required super.name,
    super.visible = true,
    super.locked = false,
    super.opacity = 1.0,
    required super.x,
    required super.y,
    required super.width,
    required super.height,
    super.rotation = 0.0,
    this.slotId,
    this.imageUri,
    this.imageBytes,
    this.fitMode = ImageFitMode.cover,
    this.panOffset = Offset.zero,
    this.zoom = 1.0,
    this.imageRotation = 0.0,
    this.crop = const CropInsets(),
    this.adjustments = const PhotoAdjustments(),
    this.borderColor = const Color(0xFFFFFFFF),
    this.borderThickness = 0.0,
    this.cornerRadii = const CornerRadii(),
  }) : super(type: LayerType.photo);

  final String? slotId;
  final String? imageUri;
  final Uint8List? imageBytes;
  final ImageFitMode fitMode;
  final Offset panOffset; // Normalized -1..1
  final double zoom; // 1.0..4.0
  final double imageRotation; // degrees inside slot
  final CropInsets crop;
  final PhotoAdjustments adjustments;
  final Color borderColor;
  final double borderThickness;
  final CornerRadii cornerRadii;

  bool get hasPhoto => imageUri != null || imageBytes != null;

  PhotoLayer copyWith({
    String? id,
    String? name,
    bool? visible,
    bool? locked,
    double? opacity,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    String? slotId,
    bool clearSlotId = false,
    String? imageUri,
    Uint8List? imageBytes,
    bool clearImage = false,
    ImageFitMode? fitMode,
    Offset? panOffset,
    double? zoom,
    double? imageRotation,
    CropInsets? crop,
    PhotoAdjustments? adjustments,
    Color? borderColor,
    double? borderThickness,
    CornerRadii? cornerRadii,
  }) {
    return PhotoLayer(
      id: id ?? this.id,
      name: name ?? this.name,
      visible: visible ?? this.visible,
      locked: locked ?? this.locked,
      opacity: opacity ?? this.opacity,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      slotId: clearSlotId ? null : (slotId ?? this.slotId),
      imageUri: clearImage ? null : (imageUri ?? this.imageUri),
      imageBytes: clearImage ? null : (imageBytes ?? this.imageBytes),
      fitMode: fitMode ?? this.fitMode,
      panOffset: panOffset ?? this.panOffset,
      zoom: (zoom ?? this.zoom).clamp(1.0, 4.0),
      imageRotation: imageRotation ?? this.imageRotation,
      crop: (crop ?? this.crop).clamped(),
      adjustments: adjustments ?? this.adjustments,
      borderColor: borderColor ?? this.borderColor,
      borderThickness: borderThickness ?? this.borderThickness,
      cornerRadii: cornerRadii ?? this.cornerRadii,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': 'photo',
    'name': name,
    'visible': visible,
    'locked': locked,
    'opacity': opacity,
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'rotation': rotation,
    'slotId': slotId,
    'imageUri': imageUri,
    'fitMode': fitMode.name,
    'panX': panOffset.dx,
    'panY': panOffset.dy,
    'zoom': zoom,
    'imageRotation': imageRotation,
    'crop': crop.toJson(),
    'adjustments': adjustments.toJson(),
    'borderColor': borderColor.toARGB32(),
    'borderThickness': borderThickness,
    'cornerRadii': cornerRadii.toJson(),
  };

  factory PhotoLayer.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] as String?;
    final cropMap = CollageJsonParser.asStringKeyedMap(json['crop']);
    final adjMap = CollageJsonParser.asStringKeyedMap(json['adjustments']);
    final radiiMap = CollageJsonParser.asStringKeyedMap(json['cornerRadii']);
    return PhotoLayer(
      id: (rawId != null && rawId.trim().isNotEmpty) ? rawId : 'photo-restored',
      name: json['name'] as String? ?? 'Photo',
      visible: CollageJsonParser.safeBool(json['visible'], true),
      locked: CollageJsonParser.safeBool(json['locked'], false),
      opacity: CollageJsonParser.safeDouble(
        json['opacity'],
        1.0,
        min: 0.0,
        max: 1.0,
      ),
      x: CollageJsonParser.safeDouble(json['x'], 0.0, min: -1.0, max: 2.0),
      y: CollageJsonParser.safeDouble(json['y'], 0.0, min: -1.0, max: 2.0),
      width: CollageJsonParser.safeDouble(
        json['width'],
        0.5,
        min: 0.02,
        max: 2.0,
      ),
      height: CollageJsonParser.safeDouble(
        json['height'],
        0.5,
        min: 0.02,
        max: 2.0,
      ),
      rotation: CollageJsonParser.safeDouble(
        json['rotation'],
        0.0,
        min: -3600,
        max: 3600,
      ),
      slotId: json['slotId'] is String ? json['slotId'] as String : null,
      imageUri: json['imageUri'] is String ? json['imageUri'] as String : null,
      fitMode: ImageFitMode.values.firstWhere(
        (f) => f.name == json['fitMode'],
        orElse: () => ImageFitMode.cover,
      ),
      panOffset: Offset(
        CollageJsonParser.safeDouble(json['panX'], 0.0, min: -2.0, max: 2.0),
        CollageJsonParser.safeDouble(json['panY'], 0.0, min: -2.0, max: 2.0),
      ),
      zoom: CollageJsonParser.safeDouble(json['zoom'], 1.0, min: 1.0, max: 4.0),
      imageRotation: CollageJsonParser.safeDouble(
        json['imageRotation'],
        0.0,
        min: -3600,
        max: 3600,
      ),
      crop: cropMap != null ? CropInsets.fromJson(cropMap) : const CropInsets(),
      adjustments: adjMap != null
          ? PhotoAdjustments.fromJson(adjMap)
          : const PhotoAdjustments(),
      borderColor: CollageJsonParser.safeColor(json['borderColor'], 0xFFFFFFFF),
      borderThickness: CollageJsonParser.safeDouble(
        json['borderThickness'],
        0.0,
        min: 0.0,
        max: 48.0,
      ),
      cornerRadii: radiiMap != null
          ? CornerRadii.fromJson(radiiMap)
          : const CornerRadii(),
    );
  }
}

@immutable
final class TextLayer extends CollageLayer {
  const TextLayer({
    required super.id,
    super.name = 'Text Layer',
    super.visible = true,
    super.locked = false,
    super.opacity = 1.0,
    super.blendMode = LayerBlendMode.normal,
    super.x = 0.14,
    super.y = 0.78,
    super.width = 0.72,
    super.height = 0.14,
    super.rotation = 0.0,
    required this.text,
    this.fontFamily = 'Fraunces',
    this.fontSize = 54,
    this.color = const Color(0xFF18181B),
    this.bold = false,
    this.italic = false,
    this.alignment = TextAlign.center,
    this.letterSpacing = 0.5,
    this.lineHeight = 1.2,
    this.backgroundColor = const Color(0xE0F5F2EB),
    this.backgroundPadding = 16,
    this.outlineColor = const Color(0xFF18181B),
    this.outlineWidth = 0,
    this.shadowColor = const Color(0x40000000),
    this.shadowBlur = 0,
    this.shadowOffset = const Offset(0, 4),
  }) : super(type: LayerType.text);

  final String text;
  final String fontFamily;
  final double fontSize;
  final Color color;
  final bool bold;
  final bool italic;
  final TextAlign alignment;
  final double letterSpacing;
  final double lineHeight;
  final Color backgroundColor;
  final double backgroundPadding;
  final Color outlineColor;
  final double outlineWidth;
  final Color shadowColor;
  final double shadowBlur;
  final Offset shadowOffset;

  TextLayer copyWith({
    String? id,
    String? name,
    bool? visible,
    bool? locked,
    double? opacity,
    LayerBlendMode? blendMode,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    String? text,
    String? fontFamily,
    double? fontSize,
    Color? color,
    bool? bold,
    bool? italic,
    TextAlign? alignment,
    double? letterSpacing,
    double? lineHeight,
    Color? backgroundColor,
    double? backgroundPadding,
    Color? outlineColor,
    double? outlineWidth,
    Color? shadowColor,
    double? shadowBlur,
    Offset? shadowOffset,
  }) {
    return TextLayer(
      id: id ?? this.id,
      name: name ?? this.name,
      visible: visible ?? this.visible,
      locked: locked ?? this.locked,
      opacity: opacity ?? this.opacity,
      blendMode: blendMode ?? this.blendMode,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      text: text ?? this.text,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      color: color ?? this.color,
      bold: bold ?? this.bold,
      italic: italic ?? this.italic,
      alignment: alignment ?? this.alignment,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      lineHeight: lineHeight ?? this.lineHeight,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      backgroundPadding: backgroundPadding ?? this.backgroundPadding,
      outlineColor: outlineColor ?? this.outlineColor,
      outlineWidth: outlineWidth ?? this.outlineWidth,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      shadowOffset: shadowOffset ?? this.shadowOffset,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': 'text',
    'name': name,
    'visible': visible,
    'locked': locked,
    'opacity': opacity,
    'blendMode': blendMode.name,
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'rotation': rotation,
    'text': text,
    'fontFamily': fontFamily,
    'fontSize': fontSize,
    'color': color.toARGB32(),
    'bold': bold,
    'italic': italic,
    'alignment': alignment.name,
    'letterSpacing': letterSpacing,
    'lineHeight': lineHeight,
    'backgroundColor': backgroundColor.toARGB32(),
    'backgroundPadding': backgroundPadding,
    'outlineColor': outlineColor.toARGB32(),
    'outlineWidth': outlineWidth,
    'shadowColor': shadowColor.toARGB32(),
    'shadowBlur': shadowBlur,
    'shadowOffsetX': shadowOffset.dx,
    'shadowOffsetY': shadowOffset.dy,
  };

  factory TextLayer.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] as String?;
    return TextLayer(
      id: (rawId != null && rawId.trim().isNotEmpty) ? rawId : 'text-restored',
      name: json['name'] as String? ?? 'Text Layer',
      visible: CollageJsonParser.safeBool(json['visible'], true),
      locked: CollageJsonParser.safeBool(json['locked'], false),
      opacity: CollageJsonParser.safeDouble(
        json['opacity'],
        1.0,
        min: 0.0,
        max: 1.0,
      ),
      blendMode: LayerBlendMode.fromName(json['blendMode'] as String?),
      x: CollageJsonParser.safeDouble(json['x'], 0.14, min: -1.0, max: 2.0),
      y: CollageJsonParser.safeDouble(json['y'], 0.78, min: -1.0, max: 2.0),
      width: CollageJsonParser.safeDouble(
        json['width'],
        0.72,
        min: 0.02,
        max: 2.0,
      ),
      height: CollageJsonParser.safeDouble(
        json['height'],
        0.14,
        min: 0.02,
        max: 2.0,
      ),
      rotation: CollageJsonParser.safeDouble(
        json['rotation'],
        0.0,
        min: -3600,
        max: 3600,
      ),
      text: json['text'] is String ? json['text'] as String : '',
      fontFamily: json['fontFamily'] as String? ?? 'Fraunces',
      fontSize: CollageJsonParser.safeDouble(
        json['fontSize'],
        54,
        min: 8,
        max: 240,
      ),
      color: CollageJsonParser.safeColor(json['color'], 0xFF18181B),
      bold: CollageJsonParser.safeBool(json['bold'], false),
      italic: CollageJsonParser.safeBool(json['italic'], false),
      alignment: TextAlign.values.firstWhere(
        (a) => a.name == json['alignment'],
        orElse: () => TextAlign.center,
      ),
      letterSpacing: CollageJsonParser.safeDouble(
        json['letterSpacing'],
        0.5,
        min: -10,
        max: 40,
      ),
      lineHeight: CollageJsonParser.safeDouble(
        json['lineHeight'],
        1.2,
        min: 0.6,
        max: 3.5,
      ),
      backgroundColor: CollageJsonParser.safeColor(
        json['backgroundColor'],
        0xE0F5F2EB,
      ),
      backgroundPadding: CollageJsonParser.safeDouble(
        json['backgroundPadding'],
        16,
        min: 0,
        max: 120,
      ),
      outlineColor: CollageJsonParser.safeColor(
        json['outlineColor'],
        0xFF18181B,
      ),
      outlineWidth: CollageJsonParser.safeDouble(
        json['outlineWidth'],
        0,
        min: 0,
        max: 24,
      ),
      shadowColor: CollageJsonParser.safeColor(json['shadowColor'], 0x40000000),
      shadowBlur: CollageJsonParser.safeDouble(
        json['shadowBlur'],
        0,
        min: 0,
        max: 48,
      ),
      shadowOffset: Offset(
        CollageJsonParser.safeDouble(
          json['shadowOffsetX'],
          0,
          min: -100,
          max: 100,
        ),
        CollageJsonParser.safeDouble(
          json['shadowOffsetY'],
          4,
          min: -100,
          max: 100,
        ),
      ),
    );
  }
}

@immutable
final class StickerLayer extends CollageLayer {
  const StickerLayer({
    required super.id,
    super.name = 'Sticker',
    super.visible = true,
    super.locked = false,
    super.opacity = 1.0,
    super.blendMode = LayerBlendMode.normal,
    super.x = 0.4,
    super.y = 0.4,
    super.width = 0.18,
    super.height = 0.18,
    super.rotation = 0.0,
    required this.isEmoji,
    required this.value,
    this.tintColor = const Color(0xFFE5A93C),
  }) : super(type: LayerType.sticker);

  final bool isEmoji;
  final String value;
  final Color tintColor;

  StickerLayer copyWith({
    String? id,
    String? name,
    bool? visible,
    bool? locked,
    double? opacity,
    LayerBlendMode? blendMode,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    bool? isEmoji,
    String? value,
    Color? tintColor,
  }) {
    return StickerLayer(
      id: id ?? this.id,
      name: name ?? this.name,
      visible: visible ?? this.visible,
      locked: locked ?? this.locked,
      opacity: opacity ?? this.opacity,
      blendMode: blendMode ?? this.blendMode,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      isEmoji: isEmoji ?? this.isEmoji,
      value: value ?? this.value,
      tintColor: tintColor ?? this.tintColor,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': 'sticker',
    'name': name,
    'visible': visible,
    'locked': locked,
    'opacity': opacity,
    'blendMode': blendMode.name,
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'rotation': rotation,
    'isEmoji': isEmoji,
    'value': value,
    'tintColor': tintColor.toARGB32(),
  };

  factory StickerLayer.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] as String?;
    return StickerLayer(
      id: (rawId != null && rawId.trim().isNotEmpty)
          ? rawId
          : 'sticker-restored',
      name: json['name'] as String? ?? 'Sticker',
      visible: CollageJsonParser.safeBool(json['visible'], true),
      locked: CollageJsonParser.safeBool(json['locked'], false),
      opacity: CollageJsonParser.safeDouble(
        json['opacity'],
        1.0,
        min: 0.0,
        max: 1.0,
      ),
      blendMode: LayerBlendMode.fromName(json['blendMode'] as String?),
      x: CollageJsonParser.safeDouble(json['x'], 0.4, min: -1.0, max: 2.0),
      y: CollageJsonParser.safeDouble(json['y'], 0.4, min: -1.0, max: 2.0),
      width: CollageJsonParser.safeDouble(
        json['width'],
        0.18,
        min: 0.02,
        max: 2.0,
      ),
      height: CollageJsonParser.safeDouble(
        json['height'],
        0.18,
        min: 0.02,
        max: 2.0,
      ),
      rotation: CollageJsonParser.safeDouble(
        json['rotation'],
        0.0,
        min: -3600,
        max: 3600,
      ),
      isEmoji: CollageJsonParser.safeBool(json['isEmoji'], true),
      value: json['value'] is String ? json['value'] as String : '🐾',
      tintColor: CollageJsonParser.safeColor(json['tintColor'], 0xFFE5A93C),
    );
  }
}

@immutable
final class ShapeLayer extends CollageLayer {
  const ShapeLayer({
    required super.id,
    super.name = 'Shape',
    super.visible = true,
    super.locked = false,
    super.opacity = 0.9,
    super.blendMode = LayerBlendMode.normal,
    super.x = 0.35,
    super.y = 0.35,
    super.width = 0.24,
    super.height = 0.2,
    super.rotation = 0.0,
    required this.shapeKind,
    this.fillColor = const Color(0xFFE5A93C),
    this.strokeColor = const Color(0xFF18181B),
    this.strokeWidth = 0.0,
    this.cornerRadius = 12.0,
  }) : super(type: LayerType.shape);

  final ShapeKind shapeKind;
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;
  final double cornerRadius;

  ShapeLayer copyWith({
    String? id,
    String? name,
    bool? visible,
    bool? locked,
    double? opacity,
    LayerBlendMode? blendMode,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    ShapeKind? shapeKind,
    Color? fillColor,
    Color? strokeColor,
    double? strokeWidth,
    double? cornerRadius,
  }) {
    return ShapeLayer(
      id: id ?? this.id,
      name: name ?? this.name,
      visible: visible ?? this.visible,
      locked: locked ?? this.locked,
      opacity: opacity ?? this.opacity,
      blendMode: blendMode ?? this.blendMode,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      shapeKind: shapeKind ?? this.shapeKind,
      fillColor: fillColor ?? this.fillColor,
      strokeColor: strokeColor ?? this.strokeColor,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      cornerRadius: cornerRadius ?? this.cornerRadius,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': 'shape',
    'name': name,
    'visible': visible,
    'locked': locked,
    'opacity': opacity,
    'blendMode': blendMode.name,
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'rotation': rotation,
    'shapeKind': shapeKind.name,
    'fillColor': fillColor.toARGB32(),
    'strokeColor': strokeColor.toARGB32(),
    'strokeWidth': strokeWidth,
    'cornerRadius': cornerRadius,
  };

  factory ShapeLayer.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] as String?;
    return ShapeLayer(
      id: (rawId != null && rawId.trim().isNotEmpty) ? rawId : 'shape-restored',
      name: json['name'] as String? ?? 'Shape',
      visible: CollageJsonParser.safeBool(json['visible'], true),
      locked: CollageJsonParser.safeBool(json['locked'], false),
      opacity: CollageJsonParser.safeDouble(
        json['opacity'],
        0.9,
        min: 0.0,
        max: 1.0,
      ),
      blendMode: LayerBlendMode.fromName(json['blendMode'] as String?),
      x: CollageJsonParser.safeDouble(json['x'], 0.35, min: -1.0, max: 2.0),
      y: CollageJsonParser.safeDouble(json['y'], 0.35, min: -1.0, max: 2.0),
      width: CollageJsonParser.safeDouble(
        json['width'],
        0.24,
        min: 0.02,
        max: 2.0,
      ),
      height: CollageJsonParser.safeDouble(
        json['height'],
        0.2,
        min: 0.02,
        max: 2.0,
      ),
      rotation: CollageJsonParser.safeDouble(
        json['rotation'],
        0.0,
        min: -3600,
        max: 3600,
      ),
      shapeKind: ShapeKind.values.firstWhere(
        (s) => s.name == json['shapeKind'],
        orElse: () => ShapeKind.rectangle,
      ),
      fillColor: CollageJsonParser.safeColor(json['fillColor'], 0xFFE5A93C),
      strokeColor: CollageJsonParser.safeColor(json['strokeColor'], 0xFF18181B),
      strokeWidth: CollageJsonParser.safeDouble(
        json['strokeWidth'],
        0.0,
        min: 0.0,
        max: 48.0,
      ),
      cornerRadius: CollageJsonParser.safeDouble(
        json['cornerRadius'],
        12.0,
        min: 0.0,
        max: 240.0,
      ),
    );
  }
}
