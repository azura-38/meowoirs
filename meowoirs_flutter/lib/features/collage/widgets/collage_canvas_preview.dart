import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/meowoirs_theme.dart';
import '../../../data/models/collage_project.dart';
import '../../../services/collage/collage_branding_renderer.dart';
import '../../../services/photo_picker/local_photo_storage.dart';

/// Renders a live Memory Collage canvas wrapped in a [RepaintBoundary] so the
/// exact composition can be captured to a real high-resolution PNG.
///
/// - Preserves exact normalized `[0.0..1.0]` slot geometry across all 9 templates.
/// - Preserves photo aspect ratios inside each clipped slot using `BoxFit.cover`.
/// - Renders missing or corrupt photo paths as controlled placeholder tiles.
/// - Keeps optional text overlay and `MEOWOIRS` branding OFF unless explicitly
///   enabled on [project].
/// - Supports optional [logicalWidth] to keep export layout independent of the
///   host screen size.
class CollageCanvasPreview extends StatelessWidget {
  const CollageCanvasPreview({
    super.key,
    required this.project,
    this.repaintBoundaryKey,
    this.resolvedPresetQuoteText,
    this.documentsDir,
    this.logicalWidth,
    this.decodeCacheWidth = 1080,
    this.onTapSlot,
    this.brandingCorner = CollageBrandingCorner.bottomRight,
  });

  final CollageProject project;
  final GlobalKey? repaintBoundaryKey;
  final String? resolvedPresetQuoteText;
  final Directory? documentsDir;
  final double? logicalWidth;
  final int decodeCacheWidth;
  final void Function(int slotIndex)? onTapSlot;
  final CollageBrandingCorner brandingCorner;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final template = project.template;
    final photos = project.sourcePhotoUris;
    final slots = template.computeSlots(photos.length);

    final customCaption = project.customCaption.trim();
    final quoteText = (resolvedPresetQuoteText ?? '').trim();
    final headlineText = customCaption.isNotEmpty ? customCaption : quoteText;

    final metadataParts = <String>[
      if (project.catName != null && project.catName!.trim().isNotEmpty)
        project.catName!.trim(),
      if (project.memoryDateIso != null &&
          project.memoryDateIso!.trim().isNotEmpty)
        project.memoryDateIso!.trim(),
    ];

    final hasTextContent = headlineText.isNotEmpty || metadataParts.isNotEmpty;

    Widget canvasContent = AspectRatio(
      aspectRatio: template.aspectRatio,
      child: Container(
        key: const Key('collage_canvas_surface'),
        padding: EdgeInsets.all(template.outerPadding),
        decoration: BoxDecoration(
          color: template.isPolaroidStyle
              ? const Color(0xFFFFFDF9)
              : const Color(0xFFFDF8F2),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.cardBorder, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final totalW = constraints.maxWidth;
                      final totalH = constraints.maxHeight;

                      return Stack(
                        children: [
                          for (int i = 0; i < slots.length; i++)
                            Positioned(
                              left:
                                  slots[i].left * totalW +
                                  (template.cellSpacing / 2),
                              top:
                                  slots[i].top * totalH +
                                  (template.cellSpacing / 2),
                              width:
                                  (slots[i].width * totalW -
                                          template.cellSpacing)
                                      .clamp(10.0, totalW),
                              height:
                                  (slots[i].height * totalH -
                                          template.cellSpacing)
                                      .clamp(10.0, totalH),
                              child: GestureDetector(
                                key: Key('collage_slot_$i'),
                                onTap: onTapSlot != null
                                    ? () => onTapSlot!(i)
                                    : null,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF2E9DF),
                                    borderRadius: BorderRadius.circular(
                                      template.borderRadius,
                                    ),
                                    border: template.isPolaroidStyle
                                        ? Border.all(
                                            color: const Color(0xFFE7DCD0),
                                            width: 4,
                                          )
                                        : null,
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: i < photos.length
                                      ? _buildPhotoSlot(photos[i], i, colors)
                                      : Center(
                                          key: Key('collage_slot_empty_$i'),
                                          child: Icon(
                                            Icons.add_photo_alternate_outlined,
                                            color: colors.textTertiary,
                                            size: 26,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                if (project.includeTextOverlay && hasTextContent) ...[
                  const SizedBox(height: 10),
                  Container(
                    key: const Key('collage_text_overlay_container'),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (headlineText.isNotEmpty)
                          Text(
                            headlineText,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF3E2D23),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                        if (metadataParts.isNotEmpty) ...[
                          if (headlineText.isNotEmpty) const SizedBox(height: 2),
                          Text(
                            metadataParts.join(' • '),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF7D6B5D),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
            if (project.includeAppBranding)
              Align(
                alignment: switch (brandingCorner) {
                  CollageBrandingCorner.topLeft => Alignment.topLeft,
                  CollageBrandingCorner.topRight => Alignment.topRight,
                  CollageBrandingCorner.bottomLeft => Alignment.bottomLeft,
                  CollageBrandingCorner.bottomRight => Alignment.bottomRight,
                },
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Container(
                    key: const Key('collage_branding_watermark'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xD928201C),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xCCF08B57),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.asset(
                            CollageBrandingRenderer.logoAssetPath,
                            width: 14,
                            height: 14,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.pets,
                              size: 12,
                              color: Color(0xFFDE8E70),
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          CollageBrandingRenderer.brandText,
                          style: TextStyle(
                            color: Color(0xFFFDFCF8),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (logicalWidth != null) {
      canvasContent = SizedBox(width: logicalWidth, child: canvasContent);
    }

    return RepaintBoundary(key: repaintBoundaryKey, child: canvasContent);
  }

  Widget _buildPhotoSlot(String uri, int index, MeowoirsColors colors) {
    final trimmed = uri.trim();
    if (trimmed.isEmpty) {
      return _buildMissingPhotoTile(index, colors);
    }

    if (trimmed.startsWith('assets/')) {
      return SizedBox.expand(
        child: Image.asset(
          trimmed,
          key: Key('collage_slot_image_$index'),
          fit: BoxFit.cover,
          alignment: Alignment.center,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => _buildMissingPhotoTile(index, colors),
        ),
      );
    }

    final resolvedFile = LocalPhotoStorage.resolveExistingFileSync(
      trimmed,
      documentsDir: documentsDir,
    );
    if (resolvedFile == null) {
      return _buildMissingPhotoTile(index, colors);
    }

    return SizedBox.expand(
      child: Image.file(
        resolvedFile,
        key: Key('collage_slot_image_$index'),
        cacheWidth: decodeCacheWidth,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _buildMissingPhotoTile(index, colors),
      ),
    );
  }

  Widget _buildMissingPhotoTile(int index, MeowoirsColors colors) {
    const palette = [
      Color(0xFFF6E3D4),
      Color(0xFFE7EDE4),
      Color(0xFFEAE5F3),
      Color(0xFFF8ECE2),
      Color(0xFFE5EEF0),
      Color(0xFFF3E6EB),
    ];
    final bg = palette[index % palette.length];
    return ColoredBox(
      key: Key('collage_slot_missing_$index'),
      color: bg,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          size: 26,
          color: colors.textTertiary,
        ),
      ),
    );
  }
}
