import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';

import '../../domain/early_access/collage_access_policy.dart';
import '../../services/photo_picker/local_photo_storage.dart';
import '../controllers/collage_controller.dart';
import '../core/collage_types.dart';
import '../layouts/layout_model.dart';
import '../models/collage_layer.dart';

/// Interactive multi-layer collage canvas with pinch-to-zoom, pan, rotation,
/// smart center snap guides, selection handles, and slot-to-slot photo swapping.
class CollageCanvas extends StatefulWidget {
  const CollageCanvas({
    super.key,
    required this.controller,
    this.repaintBoundaryKey,
    this.isPreviewMode = false,
    this.isExporting = false,
    this.onRequestPhotoPick,
    this.onLayerTapped,
  });

  final CollageController controller;
  final GlobalKey? repaintBoundaryKey;
  final bool isPreviewMode;
  final bool isExporting;
  final ValueChanged<String>? onRequestPhotoPick;
  final ValueChanged<CollageLayer>? onLayerTapped;

  @override
  State<CollageCanvas> createState() => _CollageCanvasState();
}

class _ExitingLayerSnapshot {
  const _ExitingLayerSnapshot({
    required this.layer,
    required this.rect,
    required this.scale,
    required this.isFreeform,
  });

  final CollageLayer layer;
  final Rect rect;
  final double scale;
  final bool isFreeform;
}

class _CollageCanvasState extends State<CollageCanvas> {
  bool _showCenterVGuide = false;
  bool _showCenterHGuide = false;
  double _gestureStartZoom = 1.0;
  double _gestureStartRotation = 0.0;
  double _gestureStartW = 0.2;
  double _gestureStartH = 0.2;

  Map<String, _ExitingLayerSnapshot> _lastRenderedLayers = {};
  final Map<String, _ExitingLayerSnapshot> _exitingLayers = {};

  bool get _hideEditorChrome => widget.isPreviewMode || widget.isExporting;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant CollageCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      widget.controller.addListener(_handleControllerChanged);
      _lastRenderedLayers = {};
      _exitingLayers.clear();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    super.dispose();
  }

  void _handleControllerChanged() {
    if (_hideEditorChrome) {
      if (_exitingLayers.isNotEmpty) {
        _exitingLayers.clear();
      }
      return;
    }

    final currentVisibleIds = {
      for (final layer in widget.controller.state.layers)
        if (layer.visible && layer is! BackgroundLayer) layer.id,
    };

    var changed = false;

    // Cancel exit if a layer re-entered (e.g., via Undo or visibility toggle).
    final revivedIds = _exitingLayers.keys
        .where(currentVisibleIds.contains)
        .toList(growable: false);
    for (final id in revivedIds) {
      _exitingLayers.remove(id);
      changed = true;
    }

    // Snapshot any previously visible layer that was removed or hidden.
    for (final entry in _lastRenderedLayers.entries) {
      if (!currentVisibleIds.contains(entry.key) &&
          !_exitingLayers.containsKey(entry.key)) {
        _exitingLayers[entry.key] = entry.value;
        changed = true;
      }
    }

    if (changed && mounted) {
      setState(() {});
    }
  }

  void _completeLayerExit(String layerId) {
    if (!mounted) return;
    if (_exitingLayers.remove(layerId) != null) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final state = widget.controller.state;
        final layout = LayoutEngine.byId(state.layoutId);
        final isFreeform = layout.style == LayoutStyle.freeform;

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: AspectRatio(
              aspectRatio: state.aspectRatioValue,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final canvasSize = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  final scale =
                      canvasSize.width / state.exportDimensions().width;
                  final nextRendered = <String, _ExitingLayerSnapshot>{};
                  final activeLayerWidgets = <Widget>[];

                  for (final layer in state.layers) {
                    if (!layer.visible || layer is BackgroundLayer) continue;
                    final rect = _computeLayerRect(
                      layer: layer,
                      canvasSize: canvasSize,
                      scale: scale,
                      isFreeform: isFreeform,
                    );
                    nextRendered[layer.id] = _ExitingLayerSnapshot(
                      layer: layer,
                      rect: rect,
                      scale: scale,
                      isFreeform: isFreeform,
                    );
                    activeLayerWidgets.add(
                      _buildLayerWidget(
                        layer: layer,
                        rect: rect,
                        canvasSize: canvasSize,
                        scale: scale,
                        isFreeform: isFreeform,
                        isSelected:
                            !_hideEditorChrome &&
                            state.selectedLayerId == layer.id,
                      ),
                    );
                  }
                  _lastRenderedLayers = nextRendered;

                  return RepaintBoundary(
                    key: widget.repaintBoundaryKey,
                    child: GestureDetector(
                      onTap: _hideEditorChrome
                          ? null
                          : () => widget.controller.selectLayer(null),
                      child: ClipRect(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // 1. Background Layer
                            _BackgroundRenderer(layer: state.backgroundLayer),

                            // 2. Active Photo, Shape, Sticker, and Text Layers in exact z-order
                            ...activeLayerWidgets,

                            // 2b. Exiting Layers playing physics spring-out before unmounting
                            if (!_hideEditorChrome)
                              for (final exiting in _exitingLayers.values)
                                _buildExitingLayerWidget(exiting),

                            // 3. Smart Alignment Snap Guides (hidden in preview/export)
                            if (!_hideEditorChrome && _showCenterVGuide)
                              Positioned(
                                left: canvasSize.width / 2 - 0.5,
                                top: 0,
                                bottom: 0,
                                child: Container(
                                  width: 1,
                                  color: const Color(0xFFE5A93C),
                                ),
                              ),
                            if (!_hideEditorChrome && _showCenterHGuide)
                              Positioned(
                                top: canvasSize.height / 2 - 0.5,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 1,
                                  color: const Color(0xFFE5A93C),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Rect _computeLayerRect({
    required CollageLayer layer,
    required Size canvasSize,
    required double scale,
    required bool isFreeform,
  }) {
    final border = widget.controller.state.border;
    return layer is PhotoLayer && layer.slotId != null
        ? LayoutEngine.computeSlotRect(
            x: layer.x,
            y: layer.y,
            width: layer.width,
            height: layer.height,
            canvasSize: canvasSize,
            canvasBorderThickness: border.canvasBorderThickness * scale,
            photoSpacing: border.photoSpacing * scale,
            isFreeform: isFreeform,
          )
        : Rect.fromLTWH(
            layer.x * canvasSize.width,
            layer.y * canvasSize.height,
            layer.width * canvasSize.width,
            layer.height * canvasSize.height,
          );
  }

  Widget _buildExitingLayerWidget(_ExitingLayerSnapshot snapshot) {
    final layer = snapshot.layer;
    final rect = snapshot.rect;
    final isOverlay =
        layer is! PhotoLayer || layer.slotId == null || snapshot.isFreeform;

    final Widget content = switch (layer) {
      PhotoLayer photo => _buildPhotoContent(photo, snapshot.scale),
      TextLayer text => _buildTextContent(text, snapshot.scale),
      StickerLayer sticker => _buildStickerContent(sticker, rect.size),
      ShapeLayer shape => _buildShapeContent(shape, snapshot.scale),
      BackgroundLayer _ => const SizedBox.shrink(),
    };

    final blendedContent =
        layer.blendMode == LayerBlendMode.normal || layer is PhotoLayer
        ? content
        : _BlendModeLayer(
            blendMode: layer.blendMode.flutterBlendMode,
            child: content,
          );

    return Positioned(
      key: ValueKey('layer-exit-pos-${layer.id}'),
      left: rect.left,
      top: rect.top,
      width: rect.width,
      height: rect.height,
      child: IgnorePointer(
        child: _SpringLayerShell(
          key: ValueKey('layer-exit-spring-${layer.id}'),
          isSelected: false,
          isOverlay: isOverlay,
          animateEntrance: false,
          isExiting: true,
          onExitComplete: () => _completeLayerExit(layer.id),
          layerOpacity: layer.opacity.clamp(0.0, 1.0),
          child: Transform.rotate(
            angle: layer.rotation * math.pi / 180.0,
            child: blendedContent,
          ),
        ),
      ),
    );
  }

  Widget _buildLayerWidget({
    required CollageLayer layer,
    required Rect rect,
    required Size canvasSize,
    required double scale,
    required bool isFreeform,
    required bool isSelected,
  }) {
    Widget content = switch (layer) {
      PhotoLayer photo => _buildPhotoContent(photo, scale),
      TextLayer text => _buildTextContent(text, scale),
      StickerLayer sticker => _buildStickerContent(sticker, rect.size),
      ShapeLayer shape => _buildShapeContent(shape, scale),
      BackgroundLayer _ => const SizedBox.shrink(),
    };

    if (layer.blendMode != LayerBlendMode.normal && layer is! PhotoLayer) {
      content = _BlendModeLayer(
        blendMode: layer.blendMode.flutterBlendMode,
        child: content,
      );
    }

    final canTransform = widget.controller.canUseFeature(
      CollageEditorFeature.photoTransform,
    );

    final decoratedContent = Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: content),
        if (!_hideEditorChrome)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: isSelected ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                child: AnimatedScale(
                  scale: isSelected ? 1.0 : 0.94,
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutBack,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFFE5A93C),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      // Corner Transform Indicator Handles (Premium only)
                      if (canTransform)
                        for (final align in const [
                          Alignment.topLeft,
                          Alignment.topRight,
                          Alignment.bottomLeft,
                          Alignment.bottomRight,
                        ])
                          Align(
                            alignment: align,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5A93C),
                                border: Border.all(
                                  color: const Color(0xFF111214),
                                  width: 1.5,
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    final isOverlay =
        layer is! PhotoLayer || layer.slotId == null || isFreeform;

    return Positioned(
      key: ValueKey('layer-pos-${layer.id}'),
      left: rect.left,
      top: rect.top,
      width: rect.width,
      height: rect.height,
      child: _SpringLayerShell(
        key: ValueKey('layer-spring-${layer.id}'),
        isSelected: isSelected,
        isOverlay: isOverlay,
        animateEntrance: !_hideEditorChrome,
        layerOpacity: layer.opacity.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: layer.rotation * math.pi / 180.0,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _hideEditorChrome
                ? null
                : () {
                    widget.controller.selectLayer(layer.id);
                    widget.onLayerTapped?.call(layer);
                    if (layer is PhotoLayer && !layer.hasPhoto) {
                      widget.onRequestPhotoPick?.call(layer.id);
                    }
                  },
            onScaleStart: _hideEditorChrome || layer.locked || !canTransform
                ? null
                : (details) {
                    widget.controller.selectLayer(layer.id);
                    widget.controller.beginHistoryBatch();
                    if (layer is PhotoLayer && layer.slotId != null) {
                      _gestureStartZoom = layer.zoom;
                      _gestureStartRotation = layer.imageRotation;
                    } else {
                      _gestureStartW = layer.width;
                      _gestureStartH = layer.height;
                      _gestureStartRotation = layer.rotation;
                    }
                  },
            onScaleUpdate:
                widget.isPreviewMode || layer.locked || !canTransform
                ? null
                : (details) {
                    if (layer is PhotoLayer &&
                        layer.slotId != null &&
                        layer.hasPhoto) {
                      // Pan, pinch-to-zoom, and rotate photo non-destructively inside slot
                      final nextZoom = (_gestureStartZoom * details.scale)
                          .clamp(1.0, 4.0);
                      final dx = details.focalPointDelta.dx / rect.width;
                      final dy = details.focalPointDelta.dy / rect.height;
                      final nextPan = Offset(
                        (layer.panOffset.dx + dx).clamp(-1.0, 1.0),
                        (layer.panOffset.dy + dy).clamp(-1.0, 1.0),
                      );
                      final nextRot =
                          _gestureStartRotation +
                          (details.rotation * 180 / math.pi);
                      widget.controller.updatePhotoLayer(
                        layer.id,
                        (p) => p.copyWith(
                          zoom: nextZoom,
                          panOffset: nextPan,
                          imageRotation: nextRot,
                        ),
                        recordHistory: false,
                      );
                    } else {
                      // Reposition, pinch-resize, and rotate freeform overlays with center snap
                      var nextX =
                          (layer.x +
                                  details.focalPointDelta.dx / canvasSize.width)
                              .clamp(-0.2, 0.95);
                      var nextY =
                          (layer.y +
                                  details.focalPointDelta.dy /
                                      canvasSize.height)
                              .clamp(-0.2, 0.95);
                      final nextW = (_gestureStartW * details.scale).clamp(
                        0.08,
                        1.0,
                      );
                      final nextH = (_gestureStartH * details.scale).clamp(
                        0.06,
                        1.0,
                      );
                      final centerX = nextX + nextW / 2;
                      final centerY = nextY + nextH / 2;

                      final snapV = (centerX - 0.5).abs() < 0.018;
                      final snapH = (centerY - 0.5).abs() < 0.018;
                      if (snapV) nextX = 0.5 - nextW / 2;
                      if (snapH) nextY = 0.5 - nextH / 2;

                      setState(() {
                        _showCenterVGuide = snapV;
                        _showCenterHGuide = snapH;
                      });

                      widget.controller.transformLayer(
                        layer.id,
                        x: nextX,
                        y: nextY,
                        width: nextW,
                        height: nextH,
                        rotation:
                            _gestureStartRotation +
                            (details.rotation * 180 / math.pi),
                      );
                    }
                  },
            onScaleEnd: _hideEditorChrome || layer.locked || !canTransform
                ? null
                : (_) {
                    if (_showCenterVGuide || _showCenterHGuide) {
                      setState(() {
                        _showCenterVGuide = false;
                        _showCenterHGuide = false;
                      });
                    }
                    // Commit single Undo history entry for the entire gesture
                    widget.controller.commitHistoryBatch();
                  },
            child: decoratedContent,
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoContent(PhotoLayer photo, double scale) {
    final radius = photo.cornerRadii.toBorderRadius(scale);
    final fit = switch (photo.fitMode) {
      ImageFitMode.cover => BoxFit.cover,
      ImageFitMode.contain => BoxFit.contain,
      ImageFitMode.fill => BoxFit.fill,
    };

    Widget brokenFallback() => Container(
      color: const Color(0xFF1F2227),
      alignment: Alignment.center,
      child: const Icon(
        Icons.broken_image_outlined,
        color: Color(0xFF9CA3AF),
        size: 28,
      ),
    );

    Widget inner;
    if (!photo.hasPhoto) {
      if (_hideEditorChrome) {
        return const SizedBox.shrink();
      }
      inner = Container(
        color: const Color(0xFF1F2227),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(4),
        child: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                color: Color(0xFF9CA3AF),
                size: 28,
              ),
              SizedBox(height: 6),
              Text(
                'Tap to add photo',
                style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
              ),
            ],
          ),
        ),
      );
    } else {
      final imageWidget = photo.imageBytes != null
          ? Image.memory(
              photo.imageBytes!,
              fit: fit,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => brokenFallback(),
            )
          : (photo.imageUri!.startsWith('assets/')
                ? Image.asset(
                    photo.imageUri!,
                    fit: fit,
                    errorBuilder: (_, _, _) => brokenFallback(),
                  )
                : Image.file(
                    LocalPhotoStorage.resolveExistingFileSync(photo.imageUri) ??
                        File(photo.imageUri!),
                    fit: fit,
                    cacheWidth: 1440,
                    errorBuilder: (_, _, _) => brokenFallback(),
                  ));

      final cropScaleX =
          1.0 / (1.0 - photo.crop.left - photo.crop.right).clamp(0.25, 1.0);
      final cropScaleY =
          1.0 / (1.0 - photo.crop.top - photo.crop.bottom).clamp(0.25, 1.0);
      final cropScale = math.max(cropScaleX, cropScaleY);
      final cropOffsetX = (photo.crop.left - photo.crop.right) * 0.5;
      final cropOffsetY = (photo.crop.top - photo.crop.bottom) * 0.5;

      inner = ColorFiltered(
        colorFilter: photo.adjustments.toColorFilter(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(
              child: FractionalTranslation(
                translation: Offset(
                  photo.panOffset.dx * 0.5 - cropOffsetX,
                  photo.panOffset.dy * 0.5 - cropOffsetY,
                ),
                child: Transform.rotate(
                  angle: photo.imageRotation * math.pi / 180.0,
                  child: Transform.scale(
                    scale: photo.zoom * cropScale,
                    child: SizedBox.expand(child: imageWidget),
                  ),
                ),
              ),
            ),
            if (photo.adjustments.vignette > 0.001)
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      radius: 0.92,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(
                          alpha: (photo.adjustments.vignette * 0.65).clamp(
                            0.0,
                            0.75,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    final contentKey = ValueKey(
      photo.hasPhoto
          ? 'photo-${photo.imageUri ?? photo.imageBytes?.length ?? 1}'
          : 'photo-empty',
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: photo.borderThickness > 0
            ? Border.all(
                color: photo.borderColor,
                width: photo.borderThickness * scale,
              )
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          reverseDuration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeInBack,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.86, end: 1.0).animate(animation),
                child: child,
              ),
            );
          },
          child: KeyedSubtree(key: contentKey, child: inner),
        ),
      ),
    );
  }

  Widget _buildTextContent(TextLayer layer, double scale) {
    final textStyle = TextStyle(
      fontFamily: layer.fontFamily,
      fontSize: layer.fontSize * scale,
      color: layer.color,
      fontWeight: layer.bold ? FontWeight.w700 : FontWeight.w400,
      fontStyle: layer.italic ? FontStyle.italic : FontStyle.normal,
      letterSpacing: layer.letterSpacing * scale,
      height: layer.lineHeight,
      shadows: layer.shadowBlur > 0
          ? [
              Shadow(
                color: layer.shadowColor,
                blurRadius: layer.shadowBlur * scale,
                offset: layer.shadowOffset * scale,
              ),
            ]
          : null,
    );

    final outlineStyle = layer.outlineWidth > 0
        ? TextStyle(
            fontFamily: layer.fontFamily,
            fontSize: layer.fontSize * scale,
            fontWeight: layer.bold ? FontWeight.w700 : FontWeight.w400,
            fontStyle: layer.italic ? FontStyle.italic : FontStyle.normal,
            letterSpacing: layer.letterSpacing * scale,
            height: layer.lineHeight,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = layer.outlineWidth * scale
              ..color = layer.outlineColor,
          )
        : null;

    return Container(
      padding: EdgeInsets.all(layer.backgroundPadding * scale),
      decoration: BoxDecoration(
        color: layer.backgroundColor,
        borderRadius: BorderRadius.circular(8 * scale),
      ),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (outlineStyle != null)
            Text(layer.text, textAlign: layer.alignment, style: outlineStyle),
          Text(layer.text, textAlign: layer.alignment, style: textStyle),
        ],
      ),
    );
  }

  Widget _buildStickerContent(StickerLayer layer, Size size) {
    if (layer.isEmoji) {
      return FittedBox(
        fit: BoxFit.contain,
        child: Text(layer.value, style: const TextStyle(fontSize: 96)),
      );
    }
    return Icon(
      Icons.auto_awesome,
      color: layer.tintColor,
      size: size.shortestSide * 0.8,
    );
  }

  Widget _buildShapeContent(ShapeLayer layer, double scale) {
    if (layer.shapeKind == ShapeKind.star ||
        layer.shapeKind == ShapeKind.diamond ||
        layer.shapeKind == ShapeKind.line) {
      return CustomPaint(
        painter: _VectorShapePainter(
          kind: layer.shapeKind,
          fillColor: layer.fillColor,
          strokeColor: layer.strokeColor,
          strokeWidth: layer.strokeWidth * scale,
        ),
      );
    }

    final shape = switch (layer.shapeKind) {
      ShapeKind.circle => BoxShape.circle,
      _ => BoxShape.rectangle,
    };
    final radius = switch (layer.shapeKind) {
      ShapeKind.circle => null,
      ShapeKind.pill => BorderRadius.circular(999),
      ShapeKind.arch => const BorderRadius.vertical(top: Radius.circular(999)),
      _ => BorderRadius.circular(layer.cornerRadius * scale),
    };

    return Container(
      decoration: BoxDecoration(
        color: layer.fillColor,
        shape: shape,
        borderRadius: radius,
        border: layer.strokeWidth > 0
            ? Border.all(
                color: layer.strokeColor,
                width: layer.strokeWidth * scale,
              )
            : null,
      ),
    );
  }
}

class _VectorShapePainter extends CustomPainter {
  const _VectorShapePainter({
    required this.kind,
    required this.fillColor,
    required this.strokeColor,
    required this.strokeWidth,
  });

  final ShapeKind kind;
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    if (kind == ShapeKind.line) {
      final linePaint = Paint()
        ..color = fillColor
        ..strokeWidth = math.max(2.0, size.height * 0.2)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        linePaint,
      );
      return;
    }

    final path = Path();
    if (kind == ShapeKind.diamond) {
      path
        ..moveTo(size.width / 2, 0)
        ..lineTo(size.width, size.height / 2)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(0, size.height / 2)
        ..close();
    } else {
      final cx = size.width / 2;
      final cy = size.height / 2;
      final outerR = math.min(cx, cy);
      final innerR = outerR * 0.42;
      for (var i = 0; i < 10; i++) {
        final angle = -math.pi / 2 + i * (math.pi / 5);
        final r = i.isEven ? outerR : innerR;
        final pt = Offset(cx + math.cos(angle) * r, cy + math.sin(angle) * r);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
    }

    canvas.drawPath(path, fillPaint);
    if (strokeWidth > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VectorShapePainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Physics-based spring wrapper for Flutter collage layers:
/// smoothly springs newly added layers into place, lifts selected layers,
/// and plays a tactile spring recoil when layers are removed from the canvas.
class _SpringLayerShell extends StatefulWidget {
  const _SpringLayerShell({
    super.key,
    required this.isSelected,
    required this.isOverlay,
    required this.animateEntrance,
    required this.layerOpacity,
    required this.child,
    this.isExiting = false,
    this.onExitComplete,
  });

  final bool isSelected;
  final bool isOverlay;
  final bool animateEntrance;
  final double layerOpacity;
  final Widget child;
  final bool isExiting;
  final VoidCallback? onExitComplete;

  @override
  State<_SpringLayerShell> createState() => _SpringLayerShellState();
}

class _SpringLayerShellState extends State<_SpringLayerShell>
    with TickerProviderStateMixin {
  static const _overlayEntranceSpring = SpringDescription(
    mass: 0.72,
    stiffness: 420.0,
    damping: 20.0,
  );
  static const _photoEntranceSpring = SpringDescription(
    mass: 0.84,
    stiffness: 340.0,
    damping: 23.0,
  );
  static const _selectionSpring = SpringDescription(
    mass: 0.7,
    stiffness: 480.0,
    damping: 26.0,
  );
  static const _exitSpring = SpringDescription(
    mass: 0.64,
    stiffness: 500.0,
    damping: 26.0,
  );

  late final AnimationController _entranceController;
  late final AnimationController _selectionController;
  late final AnimationController _exitController;
  bool _exitStarted = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController.unbounded(
      vsync: this,
      value: widget.animateEntrance ? 0.0 : 1.0,
    );
    _selectionController = AnimationController.unbounded(
      vsync: this,
      value: widget.isSelected ? 1.0 : 0.0,
    );
    _exitController = AnimationController.unbounded(vsync: this, value: 0.0);

    if (widget.animateEntrance && !widget.isExiting) {
      final spring = widget.isOverlay
          ? _overlayEntranceSpring
          : _photoEntranceSpring;
      _entranceController.animateWith(SpringSimulation(spring, 0.0, 1.0, 0.8));
    }

    if (widget.isExiting) {
      _startExitSpring();
    }
  }

  void _startExitSpring() {
    if (_exitStarted) return;
    _exitStarted = true;
    _exitController
        .animateWith(SpringSimulation(_exitSpring, 0.0, 1.0, 1.4))
        .whenCompleteOrCancel(() {
          if (mounted && widget.isExiting) {
            widget.onExitComplete?.call();
          }
        });
  }

  @override
  void didUpdateWidget(covariant _SpringLayerShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isExiting && widget.isExiting) {
      _startExitSpring();
    }
    if (oldWidget.isSelected != widget.isSelected && !widget.isExiting) {
      final target = widget.isSelected ? 1.0 : 0.0;
      _selectionController.animateWith(
        SpringSimulation(
          _selectionSpring,
          _selectionController.value,
          target,
          widget.isSelected ? 2.4 : -1.2,
        ),
      );
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _selectionController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _entranceController,
        _selectionController,
        _exitController,
      ]),
      builder: (context, child) {
        final enter = _entranceController.value;
        final select = _selectionController.value;
        final exit = _exitController.value;

        final entryBaseScale = widget.isOverlay ? 0.64 : 0.82;
        final exitTargetScale = widget.isOverlay ? 0.56 : 0.76;

        final entranceScale = entryBaseScale + ((1.0 - entryBaseScale) * enter);
        final exitScale = 1.0 - ((1.0 - exitTargetScale) * exit);
        final liftAmount = widget.isOverlay ? 0.022 : 0.008;
        final selectionScale = 1.0 + (liftAmount * select);
        final combinedScale = (entranceScale * selectionScale * exitScale)
            .clamp(0.4, 1.25);

        final enterOffsetY = (1.0 - enter) * (widget.isOverlay ? 18.0 : 16.0);
        final exitOffsetY = exit * (widget.isOverlay ? 16.0 : 14.0);
        final translateY = enterOffsetY + exitOffsetY;

        final rotateOffsetDeg = widget.isOverlay
            ? ((1.0 - enter) * -5.0) + (exit * 6.0)
            : 0.0;

        final enterOpacity = enter.clamp(0.0, 1.0);
        final exitOpacity = (1.0 - (exit * 1.15)).clamp(0.0, 1.0);
        final opacity = (widget.layerOpacity * enterOpacity * exitOpacity)
            .clamp(0.0, 1.0);

        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, translateY),
            child: Transform.rotate(
              angle: rotateOffsetDeg * math.pi / 180.0,
              child: Transform.scale(scale: combinedScale, child: child),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _BackgroundRenderer extends StatelessWidget {
  const _BackgroundRenderer({required this.layer});
  final BackgroundLayer layer;

  @override
  Widget build(BuildContext context) {
    return switch (layer.kind) {
      BackgroundKind.solid => ColoredBox(color: layer.color),
      BackgroundKind.gradient => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            transform: GradientRotation(layer.gradientAngle * math.pi / 180.0),
            colors: [layer.gradientStart, layer.gradientEnd],
          ),
        ),
      ),
      BackgroundKind.pattern => CustomPaint(
        painter: _PatternPainter(
          kind: layer.patternKind,
          bgColor: layer.patternBgColor,
          fgColor: layer.patternColor,
        ),
      ),
      BackgroundKind.image =>
        layer.imageBytes != null
            ? Image.memory(
                layer.imageBytes!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(color: layer.color),
              )
            : (layer.imagePath != null
                  ? Image.file(
                      LocalPhotoStorage.resolveExistingFileSync(
                            layer.imagePath,
                          ) ??
                          File(layer.imagePath!),
                      fit: BoxFit.cover,
                      cacheWidth: 1440,
                      errorBuilder: (_, _, _) => ColoredBox(color: layer.color),
                    )
                  : ColoredBox(color: layer.color)),
    };
  }
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter({
    required this.kind,
    required this.bgColor,
    required this.fgColor,
  });

  final PatternKind kind;
  final Color bgColor;
  final Color fgColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bgColor);
    final paint = Paint()
      ..color = fgColor
      ..strokeWidth = 1.2;

    const step = 22.0;
    if (kind == PatternKind.dots) {
      for (double y = step / 2; y < size.height; y += step) {
        for (double x = step / 2; x < size.width; x += step) {
          canvas.drawCircle(Offset(x, y), 2.2, paint);
        }
      }
    } else if (kind == PatternKind.terrazzo) {
      var idx = 0;
      for (double y = 10; y < size.height; y += 28) {
        for (double x = 10; x < size.width; x += 28) {
          final dx = ((idx * 7) % 11).toDouble() - 5;
          final dy = ((idx * 13) % 9).toDouble() - 4;
          final chip = RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x + dx, y + dy),
              width: 6,
              height: 4,
            ),
            const Radius.circular(1.5),
          );
          canvas.drawRRect(chip, paint);
          idx++;
        }
      }
    } else if (kind == PatternKind.grid || kind == PatternKind.linen) {
      for (double x = 0; x < size.width; x += step) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      }
      for (double y = 0; y < size.height; y += step) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    } else {
      for (double i = -size.height; i < size.width; i += step) {
        canvas.drawLine(
          Offset(i, 0),
          Offset(i + size.height, size.height),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.bgColor != bgColor ||
      oldDelegate.fgColor != fgColor;
}

/// Native Flutter blend mode compositing wrapper using `canvas.saveLayer`
/// so Multiply, Screen, Overlay, and Soft Light blend with underlying photos
/// identically in live preview and high-resolution RepaintBoundary exports.
class _BlendModeLayer extends SingleChildRenderObjectWidget {
  const _BlendModeLayer({required this.blendMode, super.child});

  final BlendMode blendMode;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderBlendModeLayer(blendMode);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderBlendModeLayer renderObject,
  ) {
    renderObject.blendMode = blendMode;
  }
}

class _RenderBlendModeLayer extends RenderProxyBox {
  _RenderBlendModeLayer(this._blendMode);

  BlendMode _blendMode;

  set blendMode(BlendMode value) {
    if (_blendMode == value) return;
    _blendMode = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    context.canvas.saveLayer(offset & size, Paint()..blendMode = _blendMode);
    context.paintChild(child!, offset);
    context.canvas.restore();
  }
}
