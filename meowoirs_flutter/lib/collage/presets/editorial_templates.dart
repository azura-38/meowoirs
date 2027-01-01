import 'package:flutter/material.dart';

import '../core/collage_types.dart';
import '../layouts/layout_model.dart';
import '../models/collage_layer.dart';
import '../models/collage_state.dart';

/// Curated editorial collage template categories.
enum EditorialCategory {
  editorial('editorial'),
  luxury('luxury'),
  story('story'),
  film('film'),
  minimal('minimal'),
  travel('travel');

  const EditorialCategory(this.key);
  final String key;
}

/// Named film grading presets mapped to concrete [PhotoAdjustments].
///
/// All preset identifiers are original, trademark-free descriptors; no
/// film-stock brand names are used anywhere in this catalog.
class FilmPresetCatalog {
  FilmPresetCatalog._();

  static const String original = 'original';
  static const String warmClassic = 'warm-classic';
  static const String goldenHour = 'golden-hour';
  static const String silverMono = 'silver-mono';
  static const String twilightHalation = 'twilight-halation';
  static const String sageFilm = 'sage-film';
  static const String velvetNoir = 'velvet-noir';
  static const String editorialMatte = 'editorial-matte';

  static const Map<String, PhotoAdjustments> _presets = {
    original: PhotoAdjustments(),
    warmClassic: PhotoAdjustments(
      brightness: 1.05,
      contrast: 1.05,
      saturation: 1.1,
      warmth: 0.25,
      vignette: 0.08,
    ),
    goldenHour: PhotoAdjustments(
      brightness: 1.08,
      contrast: 1.02,
      saturation: 1.18,
      warmth: 0.4,
      vignette: 0.1,
    ),
    silverMono: PhotoAdjustments(
      brightness: 1.02,
      contrast: 1.15,
      saturation: 0.0,
      vignette: 0.15,
    ),
    twilightHalation: PhotoAdjustments(
      brightness: 0.95,
      contrast: 1.1,
      saturation: 1.05,
      warmth: -0.15,
      vignette: 0.2,
    ),
    sageFilm: PhotoAdjustments(
      contrast: 1.05,
      saturation: 0.9,
      warmth: 0.1,
      vignette: 0.1,
    ),
    velvetNoir: PhotoAdjustments(
      brightness: 0.92,
      contrast: 1.2,
      saturation: 0.95,
      vignette: 0.3,
    ),
    editorialMatte: PhotoAdjustments(
      brightness: 1.03,
      contrast: 0.95,
      saturation: 0.9,
      vignette: 0.05,
    ),
  };

  static PhotoAdjustments adjustmentsFor(String presetId) {
    return _presets[presetId] ?? const PhotoAdjustments();
  }
}

/// Sample photo rotation used by showcase templates.
///
/// All assets are original cat photographs bundled with the app under
/// `assets/images/showcase_cats/` (resized to a 1200px long edge; originals
/// are never modified). They are used ONLY for gallery previews and template
/// sample states — never mixed with the user's real collage photos, which
/// live in app-private storage.
const List<String> _showcaseSamplePhotos = [
  'assets/images/showcase_cats/sample_cat_01.jpg',
  'assets/images/showcase_cats/sample_cat_02.jpg',
  'assets/images/showcase_cats/sample_cat_03.jpg',
  'assets/images/showcase_cats/sample_cat_04.jpg',
  'assets/images/showcase_cats/sample_cat_05.jpg',
  'assets/images/showcase_cats/sample_cat_06.jpg',
  'assets/images/showcase_cats/sample_cat_07.jpg',
  'assets/images/showcase_cats/sample_cat_08.jpg',
  'assets/images/showcase_cats/sample_cat_09.jpg',
  'assets/images/showcase_cats/sample_cat_10.jpg',
];

/// A curated editorial collage preset: layout + aspect ratio + background +
/// border + film grade + headline typography, ready to render as a showcase
/// sample or to open as a fresh, editable [CollageState].
@immutable
class EditorialTemplate {
  const EditorialTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.layoutId,
    required this.aspectRatio,
    required this.backgroundKind,
    required this.backgroundColor,
    required this.gradientStart,
    required this.gradientEnd,
    required this.border,
    required this.filmPresetId,
    required this.headlineFontFamily,
    required this.headlineColor,
    required this.sampleTitle,
    this.sampleSeed = 0,
    this.sampleTitleFontSize = 40,
  });

  final String id;
  final String name;
  final EditorialCategory category;
  final String description;
  final String layoutId;
  final CollageAspectRatio aspectRatio;
  final BackgroundKind backgroundKind;
  final Color backgroundColor;
  final Color gradientStart;
  final Color gradientEnd;
  final BorderConfig border;
  final String filmPresetId;
  final String headlineFontFamily;
  final Color headlineColor;
  final String sampleTitle;

  /// Rotates the bundled sample illustrations so each template shows a
  /// distinct, deterministic composition.
  final int sampleSeed;
  final double sampleTitleFontSize;

  PhotoAdjustments get filmAdjustments =>
      FilmPresetCatalog.adjustmentsFor(filmPresetId);

  List<String> samplePhotosFor(int count) {
    return List<String>.generate(
      count,
      (i) => _showcaseSamplePhotos[
          (sampleSeed + i) % _showcaseSamplePhotos.length],
      growable: false,
    );
  }

  /// Builds a fresh, editable [CollageState] from this template.
  ///
  /// The returned state is brand new (unique id) so saving it never
  /// overwrites a user project. Sample photos reference bundled,
  /// project-owned sample cat photograph assets only.
  CollageState buildSampleState() {
    final layout = LayoutEngine.byId(layoutId);
    final adjustments = filmAdjustments;
    final samplePhotos = samplePhotosFor(layout.slots.length);

    final layers = <CollageLayer>[
      BackgroundLayer(
        id: 'layer-bg',
        kind: backgroundKind,
        color: backgroundColor,
        gradientStart: gradientStart,
        gradientEnd: gradientEnd,
      ),
      for (var i = 0; i < layout.slots.length; i++)
        PhotoLayer(
          id: 'photo-${id}-$i',
          name: 'Sample ${i + 1}',
          slotId: layout.slots[i].id,
          x: layout.slots[i].x,
          y: layout.slots[i].y,
          width: layout.slots[i].width,
          height: layout.slots[i].height,
          rotation: layout.slots[i].rotation,
          imageUri: samplePhotos[i],
          fitMode: ImageFitMode.cover,
          adjustments: adjustments,
          borderColor: border.photoBorderColor,
          borderThickness: border.photoBorderThickness,
          cornerRadii: border.cornerRadii,
        ),
      TextLayer(
        id: 'text-${id}-headline',
        text: sampleTitle,
        fontFamily: headlineFontFamily,
        fontSize: sampleTitleFontSize,
        color: headlineColor,
        y: 0.82,
        height: 0.12,
      ),
    ];

    return CollageState(
      id: 'showcase-$id',
      title: name,
      aspectRatio: aspectRatio,
      layoutId: layout.id,
      border: border,
      layers: layers,
      selectedLayerId: null,
    );
  }
}

/// 42 curated editorial collage templates (7 per category across 6
/// collections), ported from the MEOWOIRS collage editor source module with
/// every brand name and trademarked term replaced by an original,
/// license-safe alternative and every font mapped to a family bundled with
/// the app (Fraunces, EB Garamond, Plus Jakarta Sans, or a generic fallback).
class EditorialTemplateCatalog {
  EditorialTemplateCatalog._();

  static const List<EditorialTemplate> templates = [
    // ── EDITORIAL (7) ─────────────────────────────────────────────────────
    EditorialTemplate(
      id: 'linen-monograph',
      name: 'Linen Monograph',
      category: EditorialCategory.editorial,
      description: 'Asymmetrical 4-photo monograph on warm archival paper',
      layoutId: '4-magazine-asym',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.solid,
      backgroundColor: Color(0xFFF5F2EB),
      gradientStart: Color(0xFFFAF7F0),
      gradientEnd: Color(0xFFE8DFCF),
      border: BorderConfig(
        canvasBorderThickness: 34,
        canvasBorderColor: Color(0xFFF5F2EB),
        photoSpacing: 18,
      ),
      filmPresetId: FilmPresetCatalog.warmClassic,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF171717),
      sampleTitle: 'Meowoirs · Autumn Light',
      sampleSeed: 0,
    ),
    EditorialTemplate(
      id: 'parisian-editorial',
      name: 'Parisian Editorial',
      category: EditorialCategory.editorial,
      description: 'Bold 65/35 editorial split on warm ivory',
      layoutId: '2-asym-feature',
      aspectRatio: CollageAspectRatio.portrait34,
      backgroundKind: BackgroundKind.solid,
      backgroundColor: Color(0xFFFAF8F5),
      gradientStart: Color(0xFFFAF8F5),
      gradientEnd: Color(0xFFEFE7DA),
      border: BorderConfig(
        canvasBorderThickness: 36,
        canvasBorderColor: Color(0xFFFAF8F5),
        photoSpacing: 14,
      ),
      filmPresetId: FilmPresetCatalog.editorialMatte,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF18181B),
      sampleTitle: "L'ÉTÉ À PARIS · 2026",
      sampleSeed: 1,
    ),
    EditorialTemplate(
      id: 'milan-lookbook',
      name: 'Milan Lookbook',
      category: EditorialCategory.editorial,
      description: '6-photo bento fashion index on crisp alabaster',
      layoutId: '6-bento-editorial',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.solid,
      backgroundColor: Color(0xFFF7F5F0),
      gradientStart: Color(0xFFF7F5F0),
      gradientEnd: Color(0xFFEBE6DC),
      border: BorderConfig(
        canvasBorderThickness: 32,
        canvasBorderColor: Color(0xFFF7F5F0),
        photoSpacing: 12,
      ),
      filmPresetId: FilmPresetCatalog.warmClassic,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF18181B),
      sampleTitle: 'MILANO · AUTUNNO',
      sampleSeed: 2,
    ),
    EditorialTemplate(
      id: 'new-york-monograph',
      name: 'New York Monograph',
      category: EditorialCategory.editorial,
      description: 'Architectural 3-column gallery essay on museum chalk paper',
      layoutId: '3-triptych-v',
      aspectRatio: CollageAspectRatio.landscape169,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFFF2F1ED),
      gradientStart: Color(0xFFF7F6F2),
      gradientEnd: Color(0xFFE5E2DA),
      border: BorderConfig(
        canvasBorderThickness: 40,
        canvasBorderColor: Color(0xFFF2F1ED),
        photoSpacing: 16,
      ),
      filmPresetId: FilmPresetCatalog.silverMono,
      headlineFontFamily: 'EB Garamond',
      headlineColor: Color(0xFF141518),
      sampleTitle: 'SOHO GALLERY · VOL. IX',
      sampleSeed: 3,
    ),
    EditorialTemplate(
      id: 'vienna-broadsheet',
      name: 'Vienna Broadsheet',
      category: EditorialCategory.editorial,
      description: 'Classic newspaper masthead with asymmetric hero sidebar',
      layoutId: '4-hero-sidebar',
      aspectRatio: CollageAspectRatio.portrait34,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFFEFEBE2),
      gradientStart: Color(0xFFF4F0E7),
      gradientEnd: Color(0xFFE3DACB),
      border: BorderConfig(
        canvasBorderThickness: 38,
        canvasBorderColor: Color(0xFFEFEBE2),
        photoSpacing: 14,
        photoBorderThickness: 2,
        photoBorderColor: Color(0xFF26231F),
      ),
      filmPresetId: FilmPresetCatalog.editorialMatte,
      headlineFontFamily: 'EB Garamond',
      headlineColor: Color(0xFF1E1B18),
      sampleTitle: 'WIEN GAZETTE · NO. 12',
      sampleSeed: 4,
    ),
    EditorialTemplate(
      id: 'berlin-modernist',
      name: 'Berlin Modernist',
      category: EditorialCategory.editorial,
      description:
          'High-contrast 9-frame modernist mosaic with stark geometric framing',
      layoutId: '9-mosaic',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.solid,
      backgroundColor: Color(0xFFF5F4F0),
      gradientStart: Color(0xFFF5F4F0),
      gradientEnd: Color(0xFFE8E5DC),
      border: BorderConfig(
        canvasBorderThickness: 30,
        canvasBorderColor: Color(0xFFF5F4F0),
        photoSpacing: 10,
        photoBorderThickness: 2,
        photoBorderColor: Color(0xFF141518),
      ),
      filmPresetId: FilmPresetCatalog.original,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFFF5F4F0),
      sampleTitle: 'MODERNIST ARCHIV',
      sampleSeed: 5,
    ),
    EditorialTemplate(
      id: 'london-supplement',
      name: 'London Supplement',
      category: EditorialCategory.editorial,
      description:
          'Refined header-led weekend magazine feature on warm newsprint',
      layoutId: '3-hero-top',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFFEAE4D8),
      gradientStart: Color(0xFFF2EDE3),
      gradientEnd: Color(0xFFDFD7C7),
      border: BorderConfig(
        canvasBorderThickness: 40,
        canvasBorderColor: Color(0xFFEAE4D8),
        photoSpacing: 18,
      ),
      filmPresetId: FilmPresetCatalog.warmClassic,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF25211C),
      sampleTitle: 'The Sunday Monograph',
      sampleSeed: 6,
    ),

    // ── LUXURY (7) ───────────────────────────────────────────────────────
    EditorialTemplate(
      id: 'midnight-exhibition',
      name: 'Midnight Exhibition',
      category: EditorialCategory.luxury,
      description: 'Deep obsidian museum mat with crisp gold-trimmed framing',
      layoutId: '3-hero-left',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFF141518),
      gradientStart: Color(0xFF1C1E24),
      gradientEnd: Color(0xFF0D0E11),
      border: BorderConfig(
        canvasBorderThickness: 44,
        canvasBorderColor: Color(0xFF141518),
        photoSpacing: 16,
        photoBorderThickness: 3,
        photoBorderColor: Color(0xFFE5A93C),
      ),
      filmPresetId: FilmPresetCatalog.velvetNoir,
      headlineFontFamily: 'EB Garamond',
      headlineColor: Color(0xFFF5F4F0),
      sampleTitle: 'NOCTURNE · EDITION IV',
      sampleSeed: 7,
    ),
    EditorialTemplate(
      id: 'venice-gold-leaf',
      name: 'Venice Gold Leaf',
      category: EditorialCategory.luxury,
      description:
          'Deep espresso gallery square framed with gilded champagne trim',
      layoutId: '4-grid-sym',
      aspectRatio: CollageAspectRatio.square,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFF221814),
      gradientStart: Color(0xFF36261E),
      gradientEnd: Color(0xFF150F0C),
      border: BorderConfig(
        canvasBorderThickness: 46,
        canvasBorderColor: Color(0xFF221814),
        photoSpacing: 20,
        photoBorderThickness: 4,
        photoBorderColor: Color(0xFFE5A93C),
        cornerRadii: CornerRadii(
          topLeft: 24,
          topRight: 24,
          bottomRight: 4,
          bottomLeft: 4,
          linked: false,
        ),
      ),
      filmPresetId: FilmPresetCatalog.velvetNoir,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFFE5A93C),
      sampleTitle: 'VENEZIA D’ORO',
      sampleSeed: 8,
    ),
    EditorialTemplate(
      id: 'bordeaux-velvet',
      name: 'Bordeaux Velvet',
      category: EditorialCategory.luxury,
      description:
          'Rich burgundy salon diptych accented with warm champagne ink',
      layoutId: '2-asym-feature',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFF321620),
      gradientStart: Color(0xFF4A2433),
      gradientEnd: Color(0xFF190E14),
      border: BorderConfig(
        canvasBorderThickness: 44,
        canvasBorderColor: Color(0xFF2A131B),
        photoSpacing: 18,
        photoBorderThickness: 3,
        photoBorderColor: Color(0xFFE7CFA1),
        cornerRadii: CornerRadii(
          topLeft: 18,
          topRight: 18,
          bottomRight: 2,
          bottomLeft: 2,
          linked: false,
        ),
      ),
      filmPresetId: FilmPresetCatalog.velvetNoir,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFFF2E2C4),
      sampleTitle: 'MAISON BORDEAUX',
      sampleSeed: 9,
    ),
    EditorialTemplate(
      id: 'emerald-salon',
      name: 'Emerald Salon',
      category: EditorialCategory.luxury,
      description:
          'Deep hunter green private collection framed in antique brass',
      layoutId: '4-magazine-asym',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFF182620),
      gradientStart: Color(0xFF243A31),
      gradientEnd: Color(0xFF0E1713),
      border: BorderConfig(
        canvasBorderThickness: 42,
        canvasBorderColor: Color(0xFF16231E),
        photoSpacing: 16,
        photoBorderThickness: 3,
        photoBorderColor: Color(0xFFD9B464),
      ),
      filmPresetId: FilmPresetCatalog.sageFilm,
      headlineFontFamily: 'EB Garamond',
      headlineColor: Color(0xFFEBD39D),
      sampleTitle: 'Jardin d’Hiver · Privé',
      sampleSeed: 10,
    ),
    EditorialTemplate(
      id: 'monaco-champagne',
      name: 'Monaco Champagne',
      category: EditorialCategory.luxury,
      description:
          'Luminous champagne-silk 6-frame showcase for high-fashion reels',
      layoutId: '6-grid-2x3',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFFEFE6D5),
      gradientStart: Color(0xFFF8F2E7),
      gradientEnd: Color(0xFFDFCFAF),
      border: BorderConfig(
        canvasBorderThickness: 44,
        canvasBorderColor: Color(0xFFEFE6D5),
        photoSpacing: 14,
        photoBorderThickness: 3,
        photoBorderColor: Color(0xFFFFFFFF),
      ),
      filmPresetId: FilmPresetCatalog.warmClassic,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF2B2219),
      sampleTitle: 'MONTE CARLO · SUITE',
      sampleSeed: 11,
    ),
    EditorialTemplate(
      id: 'obsidian-couture',
      name: 'Obsidian Couture',
      category: EditorialCategory.luxury,
      description:
          'Sculptural vertical twin arches over matte charcoal lacquer',
      layoutId: '2-split-vertical',
      aspectRatio: CollageAspectRatio.portrait34,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFF141518),
      gradientStart: Color(0xFF1D1F25),
      gradientEnd: Color(0xFF0D0E10),
      border: BorderConfig(
        canvasBorderThickness: 50,
        canvasBorderColor: Color(0xFF141518),
        photoSpacing: 22,
        photoBorderThickness: 2,
        photoBorderColor: Color(0xFFD4CFC4),
        cornerRadii: CornerRadii(
          topLeft: 96,
          topRight: 96,
          bottomRight: 4,
          bottomLeft: 4,
          linked: false,
        ),
      ),
      filmPresetId: FilmPresetCatalog.silverMono,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFFF5F4F0),
      sampleTitle: 'ATELIER NOIR',
      sampleSeed: 12,
    ),
    EditorialTemplate(
      id: 'geneva-horology',
      name: 'Geneva Horology',
      category: EditorialCategory.luxury,
      description:
          'Precision navy-and-brass exhibition triptych for craft details',
      layoutId: '3-hero-top',
      aspectRatio: CollageAspectRatio.square,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFF141D2B),
      gradientStart: Color(0xFF1F2D42),
      gradientEnd: Color(0xFF0D131D),
      border: BorderConfig(
        canvasBorderThickness: 44,
        canvasBorderColor: Color(0xFF141D2B),
        photoSpacing: 16,
        photoBorderThickness: 2,
        photoBorderColor: Color(0xFFE5A93C),
      ),
      filmPresetId: FilmPresetCatalog.twilightHalation,
      headlineFontFamily: 'EB Garamond',
      headlineColor: Color(0xFFF5F2EB),
      sampleTitle: 'GENÈVE · CALIBRE 01',
      sampleSeed: 13,
    ),

    // ── STORY (7) ────────────────────────────────────────────────────────
    EditorialTemplate(
      id: 'kyoto-instant-prints',
      name: 'Kyoto Instant Prints',
      category: EditorialCategory.story,
      description: 'Tilted analog instant prints over woven linen texture',
      layoutId: 'freeform-scrapbook',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFFF4F0E6),
      gradientStart: Color(0xFFF4F0E6),
      gradientEnd: Color(0xFFE8DFCF),
      border: BorderConfig(
        canvasBorderThickness: 28,
        canvasBorderColor: Color(0xFFF5F1E8),
        photoSpacing: 14,
        photoBorderThickness: 12,
        photoBorderColor: Color(0xFFFFFFFF),
      ),
      filmPresetId: FilmPresetCatalog.goldenHour,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF2B2118),
      sampleTitle: '午後のひだまり · Memories',
      sampleSeed: 0,
    ),
    EditorialTemplate(
      id: 'sunlit-terrazzo',
      name: 'Sunlit Terrazzo',
      category: EditorialCategory.story,
      description: 'Playful 2x2 classic grid over warm Mediterranean terrazzo',
      layoutId: '4-grid-sym',
      aspectRatio: CollageAspectRatio.square,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFFF5EFE6),
      gradientStart: Color(0xFFF5EFE6),
      gradientEnd: Color(0xFFE5D6C3),
      border: BorderConfig(
        canvasBorderThickness: 42,
        canvasBorderColor: Color(0xFFF5EFE6),
        photoSpacing: 20,
        photoBorderThickness: 6,
        photoBorderColor: Color(0xFFFFFFFF),
        cornerRadii: CornerRadii(topLeft: 16, topRight: 16, bottomRight: 16, bottomLeft: 16),
      ),
      filmPresetId: FilmPresetCatalog.warmClassic,
      headlineFontFamily: 'Plus Jakarta Sans',
      headlineColor: Color(0xFF3A2C21),
      sampleTitle: 'SUNLIT STUDIO',
      sampleSeed: 1,
    ),
    EditorialTemplate(
      id: 'rosewater-diary',
      name: 'Rosewater Diary',
      category: EditorialCategory.story,
      description:
          'Warm blush terracotta story collage with handwritten-style notes',
      layoutId: '3-hero-left',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFFF6EAE4),
      gradientStart: Color(0xFFFAF0EB),
      gradientEnd: Color(0xFFE4C6B8),
      border: BorderConfig(
        canvasBorderThickness: 38,
        canvasBorderColor: Color(0xFFF6EAE4),
        photoSpacing: 18,
        photoBorderThickness: 6,
        photoBorderColor: Color(0xFFFFFDFB),
        cornerRadii: CornerRadii(topLeft: 20, topRight: 20, bottomRight: 20, bottomLeft: 20),
      ),
      filmPresetId: FilmPresetCatalog.warmClassic,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF4D2C26),
      sampleTitle: 'Sunday afternoon notes',
      sampleSeed: 2,
    ),
    EditorialTemplate(
      id: 'sunday-brunch-story',
      name: 'Sunday Brunch Story',
      category: EditorialCategory.story,
      description: 'Tall 9:16 vertical stack over warm honey gingham paper',
      layoutId: '3-triptych-h',
      aspectRatio: CollageAspectRatio.story916,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFFFAF3E3),
      gradientStart: Color(0xFFFCF6E8),
      gradientEnd: Color(0xFFECD8A8),
      border: BorderConfig(
        canvasBorderThickness: 34,
        canvasBorderColor: Color(0xFFFAF3E3),
        photoSpacing: 16,
        photoBorderThickness: 8,
        photoBorderColor: Color(0xFFFFFFFF),
        cornerRadii: CornerRadii(topLeft: 14, topRight: 14, bottomRight: 14, bottomLeft: 14),
      ),
      filmPresetId: FilmPresetCatalog.goldenHour,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF422F1B),
      sampleTitle: 'Croissants & Sunlight',
      sampleSeed: 3,
    ),
    EditorialTemplate(
      id: 'lavender-keepsake',
      name: 'Lavender Keepsake',
      category: EditorialCategory.story,
      description: 'Soft dusk-lilac vertical story with rounded archival frames',
      layoutId: '4-magazine-asym',
      aspectRatio: CollageAspectRatio.story916,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFFEFEBF5),
      gradientStart: Color(0xFFF6F3FA),
      gradientEnd: Color(0xFFD8CEE8),
      border: BorderConfig(
        canvasBorderThickness: 34,
        canvasBorderColor: Color(0xFFEFEBF5),
        photoSpacing: 14,
        photoBorderThickness: 6,
        photoBorderColor: Color(0xFFFFFFFF),
        cornerRadii: CornerRadii(topLeft: 22, topRight: 22, bottomRight: 22, bottomLeft: 22),
      ),
      filmPresetId: FilmPresetCatalog.editorialMatte,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF2F2440),
      sampleTitle: 'Little Moments Kept',
      sampleSeed: 4,
    ),
    EditorialTemplate(
      id: 'autumn-scrapbook',
      name: 'Autumn Scrapbook',
      category: EditorialCategory.story,
      description:
          'Cozy burnt-amber herringbone story board with white photo mounts',
      layoutId: '2-split-horizontal',
      aspectRatio: CollageAspectRatio.story916,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFFF3E7DC),
      gradientStart: Color(0xFFF6ECE3),
      gradientEnd: Color(0xFFDFC1A7),
      border: BorderConfig(
        canvasBorderThickness: 38,
        canvasBorderColor: Color(0xFFF3E7DC),
        photoSpacing: 18,
        photoBorderThickness: 10,
        photoBorderColor: Color(0xFFFFFDF9),
        cornerRadii: CornerRadii(topLeft: 10, topRight: 10, bottomRight: 10, bottomLeft: 10),
      ),
      filmPresetId: FilmPresetCatalog.goldenHour,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF4F2D1E),
      sampleTitle: 'October afternoon tea',
      sampleSeed: 5,
    ),
    EditorialTemplate(
      id: 'meadow-story-strip',
      name: 'Meadow Story Strip',
      category: EditorialCategory.story,
      description:
          'Four-frame vertical story reel on sunlit sage botanical paper',
      layoutId: '4-filmstrip-v',
      aspectRatio: CollageAspectRatio.story916,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFFEEF3EA),
      gradientStart: Color(0xFFF4F8F1),
      gradientEnd: Color(0xFFD0DEC7),
      border: BorderConfig(
        canvasBorderThickness: 30,
        canvasBorderColor: Color(0xFFEEF3EA),
        photoSpacing: 12,
        photoBorderThickness: 6,
        photoBorderColor: Color(0xFFFFFFFF),
        cornerRadii: CornerRadii(topLeft: 14, topRight: 14, bottomRight: 14, bottomLeft: 14),
      ),
      filmPresetId: FilmPresetCatalog.sageFilm,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF243626),
      sampleTitle: 'Garden Notes · May',
      sampleSeed: 6,
    ),

    // ── FILM (7) ─────────────────────────────────────────────────────────
    EditorialTemplate(
      id: 'contact-sheet-mono',
      name: 'Contact Sheet Mono',
      category: EditorialCategory.film,
      description: 'Classic high-contrast monochrome darkroom strip',
      layoutId: '3-triptych-h',
      aspectRatio: CollageAspectRatio.story916,
      backgroundKind: BackgroundKind.solid,
      backgroundColor: Color(0xFF111214),
      gradientStart: Color(0xFF181A1E),
      gradientEnd: Color(0xFF0D0E11),
      border: BorderConfig(
        canvasBorderThickness: 48,
        canvasBorderColor: Color(0xFF111214),
        photoSpacing: 22,
        photoBorderThickness: 2,
        photoBorderColor: Color(0xFF3F424A),
      ),
      filmPresetId: FilmPresetCatalog.silverMono,
      headlineFontFamily: 'monospace',
      headlineColor: Color(0xFFE5A93C),
      sampleTitle: 'ROLL 04 · MONO 400',
      sampleSeed: 7,
    ),
    EditorialTemplate(
      id: 'tokyo-nocturne',
      name: 'Tokyo Nocturne',
      category: EditorialCategory.film,
      description:
          'Vertical 4-frame cinema story strip graded in twilight tungsten',
      layoutId: '4-filmstrip-v',
      aspectRatio: CollageAspectRatio.story916,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFF101521),
      gradientStart: Color(0xFF1C2740),
      gradientEnd: Color(0xFF0B0E17),
      border: BorderConfig(
        canvasBorderThickness: 40,
        canvasBorderColor: Color(0xFF101521),
        photoSpacing: 16,
        photoBorderThickness: 2,
        photoBorderColor: Color(0xFF3A4A68),
      ),
      filmPresetId: FilmPresetCatalog.twilightHalation,
      headlineFontFamily: 'monospace',
      headlineColor: Color(0xFFF5F4F0),
      sampleTitle: 'SHIBUYA · NIGHT REEL',
      sampleSeed: 8,
    ),
    EditorialTemplate(
      id: 'darkroom-proof-9',
      name: 'Darkroom 3x3 Proof',
      category: EditorialCategory.film,
      description: '9-frame archival silver gelatin proof sheet for photo series',
      layoutId: '9-grid-3x3',
      aspectRatio: CollageAspectRatio.square,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFF15161A),
      gradientStart: Color(0xFF1C1E24),
      gradientEnd: Color(0xFF0F1013),
      border: BorderConfig(
        canvasBorderThickness: 36,
        canvasBorderColor: Color(0xFF15161A),
        photoSpacing: 10,
        photoBorderThickness: 1,
        photoBorderColor: Color(0xFF4B505C),
      ),
      filmPresetId: FilmPresetCatalog.silverMono,
      headlineFontFamily: 'monospace',
      headlineColor: Color(0xFFF5F4F0),
      sampleTitle: 'PROOF SHEET · NO. 09',
      sampleSeed: 9,
    ),
    EditorialTemplate(
      id: 'medium-format-warm',
      name: 'Medium Format Warm',
      category: EditorialCategory.film,
      description:
          'Medium-format 2x3 warm analog proof sheet with amber index stamp',
      layoutId: '6-grid-2x3',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFF1B1917),
      gradientStart: Color(0xFF24201C),
      gradientEnd: Color(0xFF12100E),
      border: BorderConfig(
        canvasBorderThickness: 38,
        canvasBorderColor: Color(0xFF1B1917),
        photoSpacing: 14,
        photoBorderThickness: 2,
        photoBorderColor: Color(0xFF4A4239),
      ),
      filmPresetId: FilmPresetCatalog.warmClassic,
      headlineFontFamily: 'monospace',
      headlineColor: Color(0xFFE5A93C),
      sampleTitle: 'ANALOG 400 · 120MM',
      sampleSeed: 10,
    ),
    EditorialTemplate(
      id: 'cine-reel-cinema',
      name: 'Cine Reel Cinema',
      category: EditorialCategory.film,
      description:
          'Widescreen 16:9 dual-frame cinema storyboard with warm grain',
      layoutId: '2-split-vertical',
      aspectRatio: CollageAspectRatio.landscape169,
      backgroundKind: BackgroundKind.solid,
      backgroundColor: Color(0xFF141210),
      gradientStart: Color(0xFF1F1B17),
      gradientEnd: Color(0xFF0D0B0A),
      border: BorderConfig(
        canvasBorderThickness: 46,
        canvasBorderColor: Color(0xFF141210),
        photoSpacing: 18,
        photoBorderThickness: 2,
        photoBorderColor: Color(0xFF52463A),
      ),
      filmPresetId: FilmPresetCatalog.goldenHour,
      headlineFontFamily: 'monospace',
      headlineColor: Color(0xFFF0B95B),
      sampleTitle: 'CINE REEL · 24FPS',
      sampleSeed: 11,
    ),
    EditorialTemplate(
      id: 'seoul-quad-strip',
      name: 'Seoul 4-Cut Booth',
      category: EditorialCategory.film,
      description: 'Four vertical photo-booth columns in crisp silver monochrome',
      layoutId: '4-vertical-strips',
      aspectRatio: CollageAspectRatio.landscape169,
      backgroundKind: BackgroundKind.solid,
      backgroundColor: Color(0xFF191B20),
      gradientStart: Color(0xFF23262E),
      gradientEnd: Color(0xFF111317),
      border: BorderConfig(
        canvasBorderThickness: 36,
        canvasBorderColor: Color(0xFF191B20),
        photoSpacing: 12,
        photoBorderThickness: 3,
        photoBorderColor: Color(0xFFF5F4F0),
      ),
      filmPresetId: FilmPresetCatalog.silverMono,
      headlineFontFamily: 'monospace',
      headlineColor: Color(0xFFF5F4F0),
      sampleTitle: 'SEOUL · FOUR CUT',
      sampleSeed: 12,
    ),
    EditorialTemplate(
      id: 'cyanotype-plate',
      name: 'Darkroom Cyanotype',
      category: EditorialCategory.film,
      description:
          'Prussian-blue 3x2 contact plate with architectural studio tones',
      layoutId: '6-grid-3x2',
      aspectRatio: CollageAspectRatio.landscape169,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFF162436),
      gradientStart: Color(0xFF213752),
      gradientEnd: Color(0xFF0E1824),
      border: BorderConfig(
        canvasBorderThickness: 36,
        canvasBorderColor: Color(0xFF162436),
        photoSpacing: 14,
        photoBorderThickness: 2,
        photoBorderColor: Color(0xFF7EA3C2),
      ),
      filmPresetId: FilmPresetCatalog.twilightHalation,
      headlineFontFamily: 'monospace',
      headlineColor: Color(0xFFE6EEF8),
      sampleTitle: 'CYANOTYPE · PLATE 06',
      sampleSeed: 13,
    ),

    // ── MINIMAL (7) ──────────────────────────────────────────────────────
    EditorialTemplate(
      id: 'botanical-sage',
      name: 'Botanical Sage',
      category: EditorialCategory.minimal,
      description: 'Soft sage mist gradient with sculptural arched corners',
      layoutId: '4-hero-sidebar',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFFDCE3D5),
      gradientStart: Color(0xFFE6ECE0),
      gradientEnd: Color(0xFFB8C7B2),
      border: BorderConfig(
        canvasBorderThickness: 38,
        canvasBorderColor: Color(0xFFDCE3D5),
        photoSpacing: 16,
        photoBorderThickness: 4,
        photoBorderColor: Color(0xFFFAF8F5),
        cornerRadii: CornerRadii(
          topLeft: 32,
          topRight: 32,
          bottomRight: 8,
          bottomLeft: 8,
          linked: false,
        ),
      ),
      filmPresetId: FilmPresetCatalog.sageFilm,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF1F3026),
      sampleTitle: 'Botanical Courtyard',
      sampleSeed: 0,
    ),
    EditorialTemplate(
      id: 'copenhagen-minimal',
      name: 'Copenhagen Minimal',
      category: EditorialCategory.minimal,
      description:
          'Scandinavian architectural diptych over cool travertine stone',
      layoutId: '2-split-vertical',
      aspectRatio: CollageAspectRatio.square,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFFE9E8E3),
      gradientStart: Color(0xFFEFEEE9),
      gradientEnd: Color(0xFFDCDBD4),
      border: BorderConfig(
        canvasBorderThickness: 54,
        canvasBorderColor: Color(0xFFECEBE6),
        photoSpacing: 24,
      ),
      filmPresetId: FilmPresetCatalog.editorialMatte,
      headlineFontFamily: 'Plus Jakarta Sans',
      headlineColor: Color(0xFF1E2024),
      sampleTitle: 'NORDIC FORM',
      sampleSeed: 1,
    ),
    EditorialTemplate(
      id: 'matcha-tea-journal',
      name: 'Matcha Tea Journal',
      category: EditorialCategory.minimal,
      description:
          '6-slot serene botanical index over soft checkered matcha paper',
      layoutId: '6-grid-2x3',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFFE7ECE2),
      gradientStart: Color(0xFFEDF2E8),
      gradientEnd: Color(0xFFCEDCC4),
      border: BorderConfig(
        canvasBorderThickness: 36,
        canvasBorderColor: Color(0xFFE9EFE4),
        photoSpacing: 14,
        photoBorderThickness: 4,
        photoBorderColor: Color(0xFFFAFBF8),
        cornerRadii: CornerRadii(topLeft: 12, topRight: 12, bottomRight: 12, bottomLeft: 12),
      ),
      filmPresetId: FilmPresetCatalog.sageFilm,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF243526),
      sampleTitle: 'Quiet Morning Rituals',
      sampleSeed: 2,
    ),
    EditorialTemplate(
      id: 'oslo-alabaster',
      name: 'Oslo Alabaster',
      category: EditorialCategory.minimal,
      description:
          'Generous museum white-space around a crisp 2x2 architectural grid',
      layoutId: '4-grid-sym',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.solid,
      backgroundColor: Color(0xFFFAF9F6),
      gradientStart: Color(0xFFFDFCFA),
      gradientEnd: Color(0xFFF0EEE8),
      border: BorderConfig(
        canvasBorderThickness: 58,
        canvasBorderColor: Color(0xFFFAF9F6),
        photoSpacing: 22,
      ),
      filmPresetId: FilmPresetCatalog.editorialMatte,
      headlineFontFamily: 'Plus Jakarta Sans',
      headlineColor: Color(0xFF222222),
      sampleTitle: 'STILLNESS · 04',
      sampleSeed: 3,
    ),
    EditorialTemplate(
      id: 'zurich-swiss-grid',
      name: 'Zurich Swiss Grid',
      category: EditorialCategory.minimal,
      description:
          'Ultra-clean 3x3 typographic discipline with razor-sharp gutters',
      layoutId: '9-grid-3x3',
      aspectRatio: CollageAspectRatio.square,
      backgroundKind: BackgroundKind.solid,
      backgroundColor: Color(0xFFF3F4F6),
      gradientStart: Color(0xFFF9FAFB),
      gradientEnd: Color(0xFFE5E7EB),
      border: BorderConfig(
        canvasBorderThickness: 44,
        canvasBorderColor: Color(0xFFF3F4F6),
        photoSpacing: 12,
      ),
      filmPresetId: FilmPresetCatalog.original,
      headlineFontFamily: 'Plus Jakarta Sans',
      headlineColor: Color(0xFF111827),
      sampleTitle: 'ZÜRICH · INDEX 09',
      sampleSeed: 4,
    ),
    EditorialTemplate(
      id: 'wabi-sabi-clay',
      name: 'Wabi-Sabi Clay',
      category: EditorialCategory.minimal,
      description:
          'Warm unfired ceramic sand tones with calm asymmetrical balance',
      layoutId: '3-hero-left',
      aspectRatio: CollageAspectRatio.portrait34,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFFE6DDD1),
      gradientStart: Color(0xFFEFE8DF),
      gradientEnd: Color(0xFFD3C4B1),
      border: BorderConfig(
        canvasBorderThickness: 48,
        canvasBorderColor: Color(0xFFE6DDD1),
        photoSpacing: 18,
        cornerRadii: CornerRadii(topLeft: 12, topRight: 12, bottomRight: 12, bottomLeft: 12),
      ),
      filmPresetId: FilmPresetCatalog.editorialMatte,
      headlineFontFamily: 'EB Garamond',
      headlineColor: Color(0xFF342B22),
      sampleTitle: 'Wabi-Sabi · Quiet Clay',
      sampleSeed: 5,
    ),
    EditorialTemplate(
      id: 'antwerp-linen-duo',
      name: 'Antwerp Linen Duo',
      category: EditorialCategory.minimal,
      description:
          'Calm horizontal diptych mounted on raw Belgian flax weave',
      layoutId: '2-split-horizontal',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFFEDE8DE),
      gradientStart: Color(0xFFF2EEE6),
      gradientEnd: Color(0xFFDED6C8),
      border: BorderConfig(
        canvasBorderThickness: 52,
        canvasBorderColor: Color(0xFFEDE8DE),
        photoSpacing: 20,
      ),
      filmPresetId: FilmPresetCatalog.warmClassic,
      headlineFontFamily: 'Plus Jakarta Sans',
      headlineColor: Color(0xFF2B2824),
      sampleTitle: 'ATELIER ANTWERP',
      sampleSeed: 6,
    ),

    // ── TRAVEL (7) ───────────────────────────────────────────────────────
    EditorialTemplate(
      id: 'aegean-twilight',
      name: 'Aegean Twilight',
      category: EditorialCategory.travel,
      description: 'Deep Mediterranean dusk palette with cool twilight tones',
      layoutId: '3-hero-top',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFF1D2D3D),
      gradientStart: Color(0xFF2C4359),
      gradientEnd: Color(0xFF141E29),
      border: BorderConfig(
        canvasBorderThickness: 36,
        canvasBorderColor: Color(0xFF1D2D3D),
        photoSpacing: 18,
        photoBorderThickness: 2,
        photoBorderColor: Color(0xFFE8DFCF),
        cornerRadii: CornerRadii(topLeft: 14, topRight: 14, bottomRight: 14, bottomLeft: 14),
      ),
      filmPresetId: FilmPresetCatalog.twilightHalation,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFFFAF7F0),
      sampleTitle: 'Coastal Archive',
      sampleSeed: 7,
    ),
    EditorialTemplate(
      id: 'amalfi-postcard',
      name: 'Amalfi Postcard',
      category: EditorialCategory.travel,
      description:
          'Widescreen coastal postcard over sunlit lemon pinstripe paper',
      layoutId: '2-split-horizontal',
      aspectRatio: CollageAspectRatio.landscape169,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFFFAF4E1),
      gradientStart: Color(0xFFFCF6E3),
      gradientEnd: Color(0xFFEEDB9E),
      border: BorderConfig(
        canvasBorderThickness: 34,
        canvasBorderColor: Color(0xFFFAF4E1),
        photoSpacing: 16,
        photoBorderThickness: 6,
        photoBorderColor: Color(0xFFFFFFFF),
      ),
      filmPresetId: FilmPresetCatalog.goldenHour,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF1F3A4D),
      sampleTitle: 'Greetings from Amalfi',
      sampleSeed: 8,
    ),
    EditorialTemplate(
      id: 'santorini-limestone',
      name: 'Santorini Limestone',
      category: EditorialCategory.travel,
      description:
          'Whitewashed Cycladic arches paired with crisp cobalt sea borders',
      layoutId: '3-triptych-v',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFFF2F7FC),
      gradientStart: Color(0xFFFAFDFE),
      gradientEnd: Color(0xFFDCE9F5),
      border: BorderConfig(
        canvasBorderThickness: 38,
        canvasBorderColor: Color(0xFFF2F7FC),
        photoSpacing: 14,
        photoBorderThickness: 4,
        photoBorderColor: Color(0xFFFFFFFF),
        cornerRadii: CornerRadii(
          topLeft: 48,
          topRight: 48,
          bottomRight: 6,
          bottomLeft: 6,
          linked: false,
        ),
      ),
      filmPresetId: FilmPresetCatalog.warmClassic,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF1A3E63),
      sampleTitle: 'SANTORINI · SUMMER',
      sampleSeed: 9,
    ),
    EditorialTemplate(
      id: 'marrakech-riad',
      name: 'Marrakech Riad',
      category: EditorialCategory.travel,
      description:
          'Sun-baked ochre and terracotta bento collage with arched frames',
      layoutId: '6-bento-editorial',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFFEEDCD0),
      gradientStart: Color(0xFFF5E8DE),
      gradientEnd: Color(0xFFD9A78B),
      border: BorderConfig(
        canvasBorderThickness: 34,
        canvasBorderColor: Color(0xFFEEDCD0),
        photoSpacing: 14,
        photoBorderThickness: 4,
        photoBorderColor: Color(0xFFFAF3EC),
        cornerRadii: CornerRadii(
          topLeft: 20,
          topRight: 20,
          bottomRight: 4,
          bottomLeft: 4,
          linked: false,
        ),
      ),
      filmPresetId: FilmPresetCatalog.goldenHour,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF4A2114),
      sampleTitle: 'Riad Courtyard · Dusk',
      sampleSeed: 10,
    ),
    EditorialTemplate(
      id: 'lisbon-azulejo',
      name: 'Lisbon Azulejo',
      category: EditorialCategory.travel,
      description:
          'Sunlit ceramic-blue tiled collage capturing coastal tram stories',
      layoutId: '4-magazine-asym',
      aspectRatio: CollageAspectRatio.square,
      backgroundKind: BackgroundKind.pattern,
      backgroundColor: Color(0xFFEBF1F6),
      gradientStart: Color(0xFFF3F7FA),
      gradientEnd: Color(0xFFD3E1ED),
      border: BorderConfig(
        canvasBorderThickness: 36,
        canvasBorderColor: Color(0xFFEEF3F7),
        photoSpacing: 16,
        photoBorderThickness: 5,
        photoBorderColor: Color(0xFFFFFFFF),
        cornerRadii: CornerRadii(topLeft: 10, topRight: 10, bottomRight: 10, bottomLeft: 10),
      ),
      filmPresetId: FilmPresetCatalog.warmClassic,
      headlineFontFamily: 'Fraunces',
      headlineColor: Color(0xFF1C354F),
      sampleTitle: 'Lisboa · Golden Tram',
      sampleSeed: 11,
    ),
    EditorialTemplate(
      id: 'alpine-chalet',
      name: 'Alpine Chalet',
      category: EditorialCategory.travel,
      description:
          'Crisp mountain-pine and snow landscape 3x2 panoramic journal',
      layoutId: '6-grid-3x2',
      aspectRatio: CollageAspectRatio.landscape169,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFFE7ECEF),
      gradientStart: Color(0xFFF2F5F7),
      gradientEnd: Color(0xFFCCD8DF),
      border: BorderConfig(
        canvasBorderThickness: 34,
        canvasBorderColor: Color(0xFFE7ECEF),
        photoSpacing: 14,
        photoBorderThickness: 4,
        photoBorderColor: Color(0xFFFFFFFF),
      ),
      filmPresetId: FilmPresetCatalog.sageFilm,
      headlineFontFamily: 'Plus Jakarta Sans',
      headlineColor: Color(0xFF1C2B26),
      sampleTitle: 'ENGADIN · WINTER 2026',
      sampleSeed: 12,
    ),
    EditorialTemplate(
      id: 'bosphorus-sunset',
      name: 'Bosphorus Sunset',
      category: EditorialCategory.travel,
      description:
          'Warm golden-hour scrapbook montage over fine archival weave',
      layoutId: 'freeform-scrapbook',
      aspectRatio: CollageAspectRatio.portrait45,
      backgroundKind: BackgroundKind.gradient,
      backgroundColor: Color(0xFFF5E8D3),
      gradientStart: Color(0xFFFAF0DF),
      gradientEnd: Color(0xFFDFBA88),
      border: BorderConfig(
        canvasBorderThickness: 30,
        canvasBorderColor: Color(0xFFF5E8D3),
        photoSpacing: 14,
        photoBorderThickness: 10,
        photoBorderColor: Color(0xFFFFFDF8),
      ),
      filmPresetId: FilmPresetCatalog.goldenHour,
      headlineFontFamily: 'EB Garamond',
      headlineColor: Color(0xFF1F3142),
      sampleTitle: 'Bosphorus · Golden Ferry',
      sampleSeed: 13,
    ),
  ];

  static EditorialTemplate byId(String id) {
    return templates.firstWhere(
      (t) => t.id == id,
      orElse: () => templates.first,
    );
  }

  static List<EditorialTemplate> byCategory(EditorialCategory category) {
    return templates
        .where((t) => t.category == category)
        .toList(growable: false);
  }

  /// The six showcase styles featured on the Collage Studio landing:
  /// one hero-quality exemplar per editorial style family.
  static const List<String> featuredIds = [
    'linen-monograph', // Editorial spread
    'kyoto-instant-prints', // Instant-frame memories
    'bosphorus-sunset', // Memory board scrapbook
    'milan-lookbook', // Pet magazine
    'autumn-scrapbook', // Scrapbook journal
    'oslo-alabaster', // Minimal grid
    'midnight-exhibition', // Luxury gallery
    'meadow-story-strip', // Vertical story
  ];

  static List<EditorialTemplate> get featured => [
        for (final id in featuredIds) byId(id),
      ];
}
