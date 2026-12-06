import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';

///Normalized rectangular slot `[left, top, width, height]` within `[0.0, 1.0]`
///for deterministic collage layout rendering and hit-testing.
@immutable
class CollageSlotRect {
  const CollageSlotRect({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final double left;
  final double top;
  final double width;
  final double height;
}

/// Canonical identifiers for the 9 required Meowoirs Collage templates.
enum CollageTemplateId {
  classicGrid('classic_grid'),
  twoPhoto('two_photo'),
  threePhoto('three_photo'),
  fourPhotoGrid('four_photo_grid'),
  fivePhoto('five_photo'),
  sixPhoto('six_photo'),
  verticalStory('vertical_story'),
  polaroidInspired('polaroid_inspired'),
  memoryBoard('memory_board');

  const CollageTemplateId(this.storageKey);
  final String storageKey;

  static CollageTemplateId fromStorageKey(String? key) {
    for (final value in CollageTemplateId.values) {
      if (value.storageKey == key) return value;
    }
    return CollageTemplateId.classicGrid;
  }
}

/// Defines a photo collage layout template, enforcing exact minimum and maximum
/// photo counts, aspect ratio, spacing, and slot geometry.
@immutable
class CollageTemplateDefinition {
  const CollageTemplateDefinition({
    required this.id,
    required this.minPhotos,
    required this.maxPhotos,
    required this.aspectRatio,
    required this.icon,
    this.isPolaroidStyle = false,
    this.cellSpacing = 8.0,
    this.outerPadding = 14.0,
    this.borderRadius = 12.0,
  });

  final CollageTemplateId id;
  final int minPhotos;
  final int maxPhotos;
  final double aspectRatio;
  final IconData icon;
  final bool isPolaroidStyle;
  final double cellSpacing;
  final double outerPadding;
  final double borderRadius;

  /// Returns true if [photoCount] satisfies this template's photo requirements.
  bool isValidPhotoCount(int photoCount) {
    return photoCount >= minPhotos && photoCount <= maxPhotos;
  }

  /// Localized display name for this template.
  String localizedName(AppLocalizations l10n) {
    return switch (id) {
      CollageTemplateId.classicGrid => l10n.collageTemplateClassicGrid,
      CollageTemplateId.twoPhoto => l10n.collageTemplateTwoPhoto,
      CollageTemplateId.threePhoto => l10n.collageTemplateThreePhoto,
      CollageTemplateId.fourPhotoGrid => l10n.collageTemplateFourPhotoGrid,
      CollageTemplateId.fivePhoto => l10n.collageTemplateFivePhoto,
      CollageTemplateId.sixPhoto => l10n.collageTemplateSixPhoto,
      CollageTemplateId.verticalStory => l10n.collageTemplateVerticalStory,
      CollageTemplateId.polaroidInspired => l10n.collageTemplatePolaroid,
      CollageTemplateId.memoryBoard => l10n.collageTemplateMemoryBoard,
    };
  }

  /// Computes normalized slot rectangles `[0.0..1.0]` for the given [photoCount].
  List<CollageSlotRect> computeSlots(int photoCount) {
    final effectiveCount = photoCount.clamp(minPhotos, maxPhotos);
    switch (id) {
      case CollageTemplateId.twoPhoto:
        return const [
          CollageSlotRect(left: 0.0, top: 0.0, width: 0.5, height: 1.0),
          CollageSlotRect(left: 0.5, top: 0.0, width: 0.5, height: 1.0),
        ];

      case CollageTemplateId.threePhoto:
        return const [
          CollageSlotRect(left: 0.0, top: 0.0, width: 1.0, height: 0.55),
          CollageSlotRect(left: 0.0, top: 0.55, width: 0.5, height: 0.45),
          CollageSlotRect(left: 0.5, top: 0.55, width: 0.5, height: 0.45),
        ];

      case CollageTemplateId.fourPhotoGrid:
        return const [
          CollageSlotRect(left: 0.0, top: 0.0, width: 0.5, height: 0.5),
          CollageSlotRect(left: 0.5, top: 0.0, width: 0.5, height: 0.5),
          CollageSlotRect(left: 0.0, top: 0.5, width: 0.5, height: 0.5),
          CollageSlotRect(left: 0.5, top: 0.5, width: 0.5, height: 0.5),
        ];

      case CollageTemplateId.fivePhoto:
        return const [
          CollageSlotRect(left: 0.0, top: 0.0, width: 0.5, height: 0.52),
          CollageSlotRect(left: 0.5, top: 0.0, width: 0.5, height: 0.52),
          CollageSlotRect(left: 0.0, top: 0.52, width: 0.3333, height: 0.48),
          CollageSlotRect(left: 0.3333, top: 0.52, width: 0.3333, height: 0.48),
          CollageSlotRect(left: 0.6666, top: 0.52, width: 0.3334, height: 0.48),
        ];

      case CollageTemplateId.sixPhoto:
        return const [
          CollageSlotRect(left: 0.0, top: 0.0, width: 0.5, height: 0.3333),
          CollageSlotRect(left: 0.5, top: 0.0, width: 0.5, height: 0.3333),
          CollageSlotRect(left: 0.0, top: 0.3333, width: 0.5, height: 0.3333),
          CollageSlotRect(left: 0.5, top: 0.3333, width: 0.5, height: 0.3333),
          CollageSlotRect(left: 0.0, top: 0.6666, width: 0.5, height: 0.3334),
          CollageSlotRect(left: 0.5, top: 0.6666, width: 0.5, height: 0.3334),
        ];

      case CollageTemplateId.verticalStory:
        final step = 1.0 / effectiveCount;
        return List.generate(
          effectiveCount,
          (i) => CollageSlotRect(
            left: 0.0,
            top: i * step,
            width: 1.0,
            height: step,
          ),
        );

      case CollageTemplateId.polaroidInspired:
        if (effectiveCount == 1) {
          return const [
            CollageSlotRect(left: 0.06, top: 0.05, width: 0.88, height: 0.78),
          ];
        } else if (effectiveCount == 2) {
          return const [
            CollageSlotRect(left: 0.04, top: 0.06, width: 0.44, height: 0.76),
            CollageSlotRect(left: 0.52, top: 0.06, width: 0.44, height: 0.76),
          ];
        } else {
          return const [
            CollageSlotRect(left: 0.04, top: 0.04, width: 0.92, height: 0.44),
            CollageSlotRect(left: 0.04, top: 0.51, width: 0.44, height: 0.36),
            CollageSlotRect(left: 0.52, top: 0.51, width: 0.44, height: 0.36),
          ];
        }

      case CollageTemplateId.memoryBoard:
        if (effectiveCount == 3) {
          return const [
            CollageSlotRect(left: 0.0, top: 0.0, width: 0.6, height: 1.0),
            CollageSlotRect(left: 0.6, top: 0.0, width: 0.4, height: 0.5),
            CollageSlotRect(left: 0.6, top: 0.5, width: 0.4, height: 0.5),
          ];
        } else if (effectiveCount == 4) {
          return const [
            CollageSlotRect(left: 0.0, top: 0.0, width: 0.62, height: 0.62),
            CollageSlotRect(left: 0.62, top: 0.0, width: 0.38, height: 0.62),
            CollageSlotRect(left: 0.0, top: 0.62, width: 0.38, height: 0.38),
            CollageSlotRect(left: 0.38, top: 0.62, width: 0.62, height: 0.38),
          ];
        } else if (effectiveCount == 5) {
          return const [
            CollageSlotRect(left: 0.0, top: 0.0, width: 0.6, height: 0.6),
            CollageSlotRect(left: 0.6, top: 0.0, width: 0.4, height: 0.3),
            CollageSlotRect(left: 0.6, top: 0.3, width: 0.4, height: 0.3),
            CollageSlotRect(left: 0.0, top: 0.6, width: 0.5, height: 0.4),
            CollageSlotRect(left: 0.5, top: 0.6, width: 0.5, height: 0.4),
          ];
        } else {
          return const [
            CollageSlotRect(left: 0.0, top: 0.0, width: 0.6, height: 0.5),
            CollageSlotRect(left: 0.6, top: 0.0, width: 0.4, height: 0.5),
            CollageSlotRect(left: 0.0, top: 0.5, width: 0.3333, height: 0.25),
            CollageSlotRect(
                left: 0.3333, top: 0.5, width: 0.3333, height: 0.25),
            CollageSlotRect(
                left: 0.6666, top: 0.5, width: 0.3334, height: 0.25),
            CollageSlotRect(left: 0.0, top: 0.75, width: 1.0, height: 0.25),
          ];
        }

      case CollageTemplateId.classicGrid:
        if (effectiveCount == 2) {
          return const [
            CollageSlotRect(left: 0.0, top: 0.0, width: 0.5, height: 1.0),
            CollageSlotRect(left: 0.5, top: 0.0, width: 0.5, height: 1.0),
          ];
        } else if (effectiveCount == 3) {
          return const [
            CollageSlotRect(left: 0.0, top: 0.0, width: 0.5, height: 1.0),
            CollageSlotRect(left: 0.5, top: 0.0, width: 0.5, height: 0.5),
            CollageSlotRect(left: 0.5, top: 0.5, width: 0.5, height: 0.5),
          ];
        } else {
          return const [
            CollageSlotRect(left: 0.0, top: 0.0, width: 0.5, height: 0.5),
            CollageSlotRect(left: 0.5, top: 0.0, width: 0.5, height: 0.5),
            CollageSlotRect(left: 0.0, top: 0.5, width: 0.5, height: 0.5),
            CollageSlotRect(left: 0.5, top: 0.5, width: 0.5, height: 0.5),
          ];
        }
    }
  }

  /// Complete collection of the 9 required Meowoirs Collage templates.
  static const List<CollageTemplateDefinition> all = [
    CollageTemplateDefinition(
      id: CollageTemplateId.classicGrid,
      minPhotos: 2,
      maxPhotos: 4,
      aspectRatio: 1.0,
      icon: Icons.grid_view_rounded,
    ),
    CollageTemplateDefinition(
      id: CollageTemplateId.twoPhoto,
      minPhotos: 2,
      maxPhotos: 2,
      aspectRatio: 4 / 3,
      icon: Icons.view_column_rounded,
    ),
    CollageTemplateDefinition(
      id: CollageTemplateId.threePhoto,
      minPhotos: 3,
      maxPhotos: 3,
      aspectRatio: 1.0,
      icon: Icons.space_dashboard_rounded,
    ),
    CollageTemplateDefinition(
      id: CollageTemplateId.fourPhotoGrid,
      minPhotos: 4,
      maxPhotos: 4,
      aspectRatio: 1.0,
      icon: Icons.Window_rounded,
    ),
    CollageTemplateDefinition(
      id: CollageTemplateId.fivePhoto,
      minPhotos: 5,
      maxPhotos: 5,
      aspectRatio: 4 / 5,
      icon: Icons.dashboard_customize_rounded,
    ),
    CollageTemplateDefinition(
      id: CollageTemplateId.sixPhoto,
      minPhotos: 6,
      maxPhotos: 6,
      aspectRatio: 3 / 4,
      icon: Icons.apps_rounded,
    ),
    CollageTemplateDefinition(
      id: CollageTemplateId.verticalStory,
      minPhotos: 2,
      maxPhotos: 4,
      aspectRatio: 9 / 16,
      icon: Icons.stay_current_portrait_rounded,
    ),
    CollageTemplateDefinition(
      id: CollageTemplateId.polaroidInspired,
      minPhotos: 1,
      maxPhotos: 3,
      aspectRatio: 4 / 5,
      icon: Icons.photo_album_rounded,
      isPolaroidStyle: true,
      outerPadding: 18.0,
    ),
    CollageTemplateDefinition(
      id: CollageTemplateId.memoryBoard,
      minPhotos: 3,
      maxPhotos: 6,
      aspectRatio: 1.0,
      icon: Icons.auto_awesome_mosaic_rounded,
    ),
  ];

  static CollageTemplateDefinition byId(CollageTemplateId id) {
    for (final template in all) {
      if (template.id == id) return template;
    }
    return all.first;
  }
}
