import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/meowoirs_theme.dart';
import '../models/collage_project.dart';
import '../models/collage_template.dart';

/// Renders a live, high-resolution preview of a [CollageProject] inside a
/// [RepaintBoundary] so the exact visual composition can be captured to PNG.
class CollageCanvasPreview extends StatelessWidget {
  const CollageCanvasPreview({
    super.key,
    required this.project,
    this.repaintBoundaryKey,
    this.onTapSlot,
  });

  final CollageProject project;
  final GlobalKey? repaintBoundaryKey;
  final void Function(int slotIndex)? onTapSlot;

  String _resolvePresetQuoteText(
    CollagePresetQuote quote,
    AppLocalizations l10n,
  ) {
    return switch (quote) {
      CollagePresetQuote.none => '',
      CollagePresetQuote.favoriteMoments => l10n.collageQuoteFavoriteMoments,
      CollagePresetQuote.littlePaws => l10n.collageQuoteLittlePaws,
      CollagePresetQuote.storyWorthKeeping => l10n.collageQuoteStoryWorthKeeping,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;
    final template = project.template;
    final photos = project.sourcePhotoUris;
    final slots = template.computeSlots(photos.length);

    final quoteText = _resolvePresetQuoteText(project.presetQuote, l10n);
    final headlineText = project.customCaption.trim().isNotEmpty
        ? project.customCaption.trim()
        : quoteText;

    final hasMetadataLine = (project.catName != null &&
            project.catName!.trim().isNotEmpty) ||
        (project.memoryDateIso != null &&
            project.memoryDateIso!.trim().isNotEmpty);

    final metadataParts = <String>[
      if (project.catName != null && project.catName!.trim().isNotEmpty)
        project.catName!.trim(),
      if (project.memoryDateIso != null &&
          project.memoryDateIso!.trim().isNotEmpty)
        project.memoryDateIso!.trim(),
    ];

    final canvasContent = AspectRatio(
      aspectRatio: template.aspectRatio,
      child: Container(
        key: const Key('collage_canvas_surface'),
        padding: EdgeInsets.all(template.outerPadding),
        decoration: BoxDecoration(
          color: template.isPolaroidStyle
              ? const Color(0xFFFFFDF9)
              : const Color(0xFFFDF8F2),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colors.cardBorder,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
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
                          left: slots[i].left * totalW +
                              (template.cellSpacing / 2),
                          top: slots[i].top * totalH +
                              (template.cellSpacing / 2),
                          width: (slots[i].width * totalW -
                                  template.cellSpacing)
                              .clamp(10.0, totalW),
                          height: (slots[i].height * totalH -
                                  template.cellSpacing)
                              .clamp(10.0, totalH),
                          child: GestureDetector(
                            key: Key('collage_slot_$i'),
                            onTap: onTapSlot != null ? () => onTapSlot!(i) : null,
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

            // Optional emotional text overlay (ONLY rendered when user enables includeTextOverlay)
            if (project.includeTextOverlay &&
                (headlineText.isNotEmpty || hasMetadataLine)) ...[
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
                        key: const Key('collage_overlay_headline_text'),
                        style: const TextStyle(
                          color: Color(0xFF4A3B32),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (metadataParts.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        metadataParts.join(' • '),
                        key: const Key('collage_overlay_metadata_text'),
                        style: const TextStyle(
                          color: Color(0xFF86756D),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],

            // Optional app branding (ONLY rendered when explicitly enabled by user)
            if (project.includeAppBranding) ...[
              const SizedBox(height: 4),
              Row(
                key: const Key('collage_branding_watermark'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.pets_rounded,
                    size: 11,
                    color: colors.orange.withValues(alpha: 0.75),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'MEOWOIRS',
                    style: TextStyle(
                      color: Color(0xFF9E8E85),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );

    if (repaintBoundaryKey != null) {
      return RepaintBoundary(
        key: repaintBoundaryKey,
        child: canvasContent,
      );
    }
    return canvasContent;
  }

  Widget _buildPhotoSlot(String uri, int index, MeowoirsColors colors) {
    if (uri.startsWith('assets/')) {
      return Image.asset(
        uri,
        key: Key('collage_slot_image_$index'),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildFallbackPhotoTile(uri, index, colors),
      );
    }
    try {
      final file = File(uri);
      if (file.existsSync()) {
        return Image.file(
          file,
          key: Key('collage_slot_image_$index'),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              _buildFallbackPhotoTile(uri, index, colors),
        );
      }
    } catch (_) {}

    return _buildFallbackPhotoTile(uri, index, colors);
  }

  Widget _buildFallbackPhotoTile(String uri, int index, MeowoirsColors colors) {
    final palette = [
      const Color(0xFFF6E2D3),
      const Color(0xFFE5EFE8),
      const Color(0xFFECE7F6),
      const Color(0xFFF9EDD8),
      const Color(0xFFE3ECF2),
      const Color(0xFFF4E1E6),
    ];
    final bg = palette[index % palette.length];

    return Container(
      key: Key('collage_slot_image_$index'),
      color: bg,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.pets_rounded,
            color: colors.orange.withValues(alpha: 0.8),
            size: 26,
          ),
          const SizedBox(height: 4),
          Text(
            '#${index + 1}',
            style: const TextStyle(
              color: Color(0xFF594A42),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
