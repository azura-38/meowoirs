import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../collage/layouts/layout_model.dart';
import '../../../collage/presets/editorial_templates.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/astryx_motion.dart';
import '../../../core/theme/meowoirs_theme.dart';
import '../../../data/models/collage_project.dart';
import '../../../data/providers/collage_providers.dart';
import '../../../domain/early_access/collage_access_policy.dart';
import '../../../domain/early_access/early_access_providers.dart';
import '../../premium/premium_paywall_screen.dart';
import '../collage_screen.dart';
import '../countdown/collage_countdown.dart';
import '../../onboarding/widgets/onboarding_stagger.dart';
import 'showcase_template_preview.dart';

/// The MEOWOIRS Collage Studio showcase.
///
/// A creative-studio landing that presents curated editorial collage styles
/// rendered as real [CollageState] compositions using bundled, project-owned
/// sample photographs. Browsing is available to everyone; editing follows
/// the existing release-gate and entitlement rules via `/collage`.
///
/// Free users may edit exactly the ten designs allowlisted by
/// [CollageTemplateAccessPolicy]; every other design stays visible in the
/// gallery but is locked, and tapping it opens the Premium upsell dialog.
class CollageStudioShowcaseScreen extends ConsumerStatefulWidget {
  const CollageStudioShowcaseScreen({super.key});

  @override
  ConsumerState<CollageStudioShowcaseScreen> createState() =>
      _CollageStudioShowcaseScreenState();
}

class _CollageStudioShowcaseScreenState
    extends ConsumerState<CollageStudioShowcaseScreen> {
  EditorialCategory? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;
    final editorAccess = ref.watch(collageEditorAccessProvider);
    final heroTemplate = EditorialTemplateCatalog.featured.first;

    final templates = _categoryFilter == null
        ? EditorialTemplateCatalog.templates
        : EditorialTemplateCatalog.byCategory(_categoryFilter!);

    return Scaffold(
      backgroundColor: colors.cream,
      appBar: AppBar(
        key: const Key('collage_studio_app_bar'),
        backgroundColor: colors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          l10n.collageStudioTitle,
          key: const Key('collage_studio_title'),
          style: TextStyle(
            fontFamily: 'EB Garamond',
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: colors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            key: const Key('collage_studio_archive_button'),
            tooltip: l10n.collageMyCollages,
            icon: Icon(
              Icons.photo_library_outlined,
              color: colors.textPrimary,
            ),
            onPressed: _openArchive,
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            sliver: SliverToBoxAdapter(
              child: _HeroSection(
                heroTemplate: heroTemplate,
                onCreate: () => _openEditorWithTemplate(heroTemplate),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            sliver: SliverToBoxAdapter(
              child: _SavedCollagesShortcutCard(onOpen: _openArchive),
            ),
          ),
          SliverToBoxAdapter(
            child: _GalleryCountdownSection(),
          ),
          SliverToBoxAdapter(
            child: _CategoryBar(
              selected: _categoryFilter,
              onSelect: (category) =>
                  setState(() => _categoryFilter = category),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                l10n.collageStudioFeaturedTitle,
                key: const Key('collage_studio_featured_header'),
                style: TextStyle(
                  fontFamily: 'EB Garamond',
                  fontWeight: FontWeight.w600,
                  fontSize: 22,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AstryxMotion.space3,
                crossAxisSpacing: AstryxMotion.space3,
                childAspectRatio: 0.72,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final template = templates[index];
                  final isLocked = !_isEditable(template, editorAccess);
                  return _TemplateCard(
                    key: Key('collage_studio_template_${template.id}'),
                    template: template,
                    isLocked: isLocked,
                    onTap: isLocked
                        ? () => _showPremiumUnlockDialog()
                        : () => _openTemplateDetails(template),
                  );
                },
                childCount: templates.length,
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(top: 16)),
          SliverToBoxAdapter(child: _StudioToolsSection(onOpen: _openTemplateDetails)),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 32),
            sliver: SliverToBoxAdapter(
              child: _SampleNoteFooter(),
            ),
          ),
        ],
      ),
    );
  }

  bool _isEditable(
    EditorialTemplate template,
    CollageEditorAccess editorAccess,
  ) {
    return editorAccess.canOpenTemplate(template.id);
  }

  void _openEditorWithTemplate(EditorialTemplate template) {
    final currentAccess = ref.read(collageEditorAccessProvider);
    if (!currentAccess.canOpenTemplate(template.id)) {
      _showPremiumUnlockDialog();
      return;
    }
    final serialized = template.buildSampleState().serialize();
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push('/collage', extra: serialized);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CollageScreen(initialEditorStateJson: serialized),
        ),
      );
    }
  }

  void _openArchive() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push('/collage/archive');
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CollageArchiveScreen()),
      );
    }
  }

  void _openTemplateDetails(EditorialTemplate template) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (sheetContext, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(sheetContext).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AstryxMotion.radiusPage),
                ),
              ),
              child: _TemplateDetailSheet(
                template: template,
                scrollController: scrollController,
                onEdit: () {
                  Navigator.of(sheetContext).pop();
                  _openEditorWithTemplate(template);
                },
              ),
            );
          },
        );
      },
    );
  }

  /// Premium upsell dialog shown when a free user taps a locked design.
  ///
  /// Never shown to confirmed Premium users — locked cards simply do not
  /// exist for them.
  void _showPremiumUnlockDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _PremiumUnlockDialog(
        onExplorePremium: () {
          Navigator.of(dialogContext).pop();
          _openPremiumPaywall();
        },
      ),
    );
  }

  void _openPremiumPaywall() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push('/premium');
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (routeContext) => PremiumPaywallScreen(
            onBack: () => Navigator.of(routeContext).pop(),
          ),
        ),
      );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Saved Collages shortcut
// ─────────────────────────────────────────────────────────────────────────

class _SavedCollagesShortcutCard extends ConsumerWidget {
  const _SavedCollagesShortcutCard({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;
    final savedItems = _watchSavedSafely(ref);
    final previewItem = savedItems.firstOrNull;
    final previewPath =
        previewItem?.thumbnailFilePath ?? previewItem?.exportedFilePath;
    final previewFile =
        previewPath != null && previewPath.trim().isNotEmpty
            ? File(previewPath)
            : null;
    final hasThumb = previewFile != null && previewFile.existsSync();

    return Material(
      color: colors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(
          Radius.circular(AstryxMotion.radiusContainer),
        ),
        side: BorderSide(color: colors.cardBorder),
      ),
      child: InkWell(
        key: const Key('collage_studio_saved_collages_card'),
        borderRadius: const BorderRadius.all(
          Radius.circular(AstryxMotion.radiusContainer),
        ),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AstryxMotion.radiusElement),
                ),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: hasThumb
                      ? Image.file(
                          previewFile,
                          cacheWidth: 132,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _placeholderIcon(colors),
                        )
                      : _placeholderIcon(colors),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.collageMyCollages,
                      style: TextStyle(
                        fontFamily: 'EB Garamond',
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      savedItems.isEmpty
                          ? l10n.collageEmptyArchiveSubtitle
                          : '${savedItems.length} ${l10n.collageMyCollages.toLowerCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 11.5,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.textTertiary,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<CollageProject> _watchSavedSafely(WidgetRef ref) {
    try {
      return ref.watch(savedCollagesStreamProvider).value ??
          const <CollageProject>[];
    } catch (_) {
      return const <CollageProject>[];
    }
  }

  Widget _placeholderIcon(MeowoirsColors colors) {
    return ColoredBox(
      color: colors.cream,
      child: Icon(
        Icons.photo_library_outlined,
        color: colors.orange,
        size: 22,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Countdown + access hint
// ─────────────────────────────────────────────────────────────────────────

class _GalleryCountdownSection extends StatelessWidget {
  const _GalleryCountdownSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.event_available_outlined,
                size: 16,
                color: colors.orange,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.collageGalleryCountdownTitle,
                key: const Key('collage_gallery_countdown_title'),
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  letterSpacing: 1.2,
                  color: colors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const CollageCountdown(),
          const SizedBox(height: 8),
          Text(
            l10n.collageGalleryAccessHint,
            key: const Key('collage_gallery_access_hint'),
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 11.5,
              height: 16 / 11.5,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Hero
// ─────────────────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.heroTemplate, required this.onCreate});

  final EditorialTemplate heroTemplate;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;

    return OnboardingStagger(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.collageStudioHeroTitle,
          key: const Key('collage_studio_hero_title'),
          style: TextStyle(
            fontFamily: 'EB Garamond',
            fontWeight: FontWeight.w600,
            fontSize: 30,
            height: 36 / 30,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.collageStudioHeroSubtitle,
          key: const Key('collage_studio_hero_subtitle'),
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 14,
            height: 21 / 14,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(
              Radius.circular(AstryxMotion.radiusContainer),
            ),
            boxShadow: AstryxMotion.shadowMed,
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.all(
              Radius.circular(AstryxMotion.radiusContainer),
            ),
            child: AspectRatio(
              aspectRatio: 0.85,
              child: ShowcaseTemplatePreview(template: heroTemplate),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const Key('collage_studio_create_button'),
            onPressed: onCreate,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.orange,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              elevation: 0,
            ),
            child: Text(
              l10n.collageStudioCreate,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            l10n.collageStudioExplore,
            key: const Key('collage_studio_explore_hint'),
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 12,
              letterSpacing: 1.2,
              color: colors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Category filter
// ─────────────────────────────────────────────────────────────────────────

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.selected, required this.onSelect});

  final EditorialCategory? selected;
  final ValueChanged<EditorialCategory?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;

    final chips = <({EditorialCategory? category, String label})>[
      (category: null, label: l10n.collageStudioCatAll),
      (category: EditorialCategory.editorial, label: l10n.collageStudioCatEditorial),
      (category: EditorialCategory.luxury, label: l10n.collageStudioCatLuxury),
      (category: EditorialCategory.story, label: l10n.collageStudioCatStory),
      (category: EditorialCategory.film, label: l10n.collageStudioCatFilm),
      (category: EditorialCategory.minimal, label: l10n.collageStudioCatMinimal),
      (category: EditorialCategory.travel, label: l10n.collageStudioCatTravel),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final chip = chips[index];
          final isSelected = chip.category == selected;
          return AnimatedContainer(
            duration: AstryxMotion.fast,
            curve: AstryxMotion.easeMove,
            child: FilterChip(
              key: Key(
                'collage_studio_category_${chip.category?.key ?? 'all'}',
              ),
              label: Text(chip.label),
              selected: isSelected,
              onSelected: (_) => onSelect(isSelected ? null : chip.category),
              showCheckmark: false,
              backgroundColor: colors.cream,
              side: BorderSide(
                color: isSelected ? colors.orange : colors.cardBorder,
              ),
              labelStyle: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? colors.orange : colors.textSecondary,
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Template card
// ─────────────────────────────────────────────────────────────────────────

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    super.key,
    required this.template,
    required this.isLocked,
    required this.onTap,
  });

  final EditorialTemplate template;
  final bool isLocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;

    return Material(
      color: colors.cream,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(
          Radius.circular(AstryxMotion.radiusContainer),
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(
              Radius.circular(AstryxMotion.radiusContainer),
            ),
            boxShadow: AstryxMotion.shadowLow,
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.all(
              Radius.circular(AstryxMotion.radiusContainer),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AspectRatio(
                        aspectRatio: 0.8,
                        child: ShowcaseTemplatePreview(template: template),
                      ),
                      // Lock badge: compact, corner-positioned, never covers
                      // the design — it stays fully visible underneath.
                      if (isLocked)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: _LockBadge(
                            key: Key(
                              'collage_studio_lock_badge_${template.id}',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'EB Garamond',
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _categoryLabel(l10n, template.category),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontSize: 10,
                                letterSpacing: 0.4,
                                color: colors.textTertiary,
                              ),
                            ),
                          ),
                          _DesignBadge(
                            key: Key(
                              'collage_studio_free_badge_${template.id}',
                            ),
                            label: isLocked
                                ? l10n.collageGalleryPremiumDesignBadge
                                : l10n.collageGalleryFreeDesignBadge,
                            foreground: isLocked
                                ? colors.orange
                                : colors.textSecondary,
                            background: isLocked
                                ? colors.orange.withValues(alpha: 0.12)
                                : colors.cardBackground,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        template.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 10.5,
                          height: 14 / 10.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _categoryLabel(AppLocalizations l10n, EditorialCategory category) {
    return switch (category) {
      EditorialCategory.editorial => l10n.collageStudioCatEditorial,
      EditorialCategory.luxury => l10n.collageStudioCatLuxury,
      EditorialCategory.story => l10n.collageStudioCatStory,
      EditorialCategory.film => l10n.collageStudioCatFilm,
      EditorialCategory.minimal => l10n.collageStudioCatMinimal,
      EditorialCategory.travel => l10n.collageStudioCatTravel,
    };
  }
}

/// Compact corner lock badge for premium-locked designs. Small enough that
/// the design underneath remains fully inspectable.
class _LockBadge extends StatelessWidget {
  const _LockBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xE6161512),
        borderRadius: BorderRadius.circular(AstryxMotion.radiusElement),
        border: Border.all(color: colors.orange.withValues(alpha: 0.85)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Icon(
          Icons.lock_rounded,
          key: const Key('collage_studio_lock_icon'),
          size: 14,
          color: colors.orange,
        ),
      ),
    );
  }
}

class _DesignBadge extends StatelessWidget {
  const _DesignBadge({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AstryxMotion.radiusElement),
        border: Border.all(color: foreground.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Premium unlock dialog
// ─────────────────────────────────────────────────────────────────────────

/// "Unlock Your Creativity" upsell dialog shown to free users tapping a
/// locked gallery design. Routes to the existing RevenueCat Premium paywall
/// (`/premium`); no new purchase or offering system is introduced.
class _PremiumUnlockDialog extends StatelessWidget {
  const _PremiumUnlockDialog({required this.onExplorePremium});

  final VoidCallback onExplorePremium;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;

    final features = <String>[
      l10n.premiumUnlockFeatureTemplates,
      l10n.premiumUnlockFeatureLayouts,
      l10n.premiumUnlockFeatureAdFree,
      l10n.premiumUnlockFeatureEarlyAccess,
      l10n.premiumUnlockFeatureBranding,
    ];

    return AlertDialog(
      key: const Key('collage_premium_unlock_dialog'),
      backgroundColor: colors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AstryxMotion.radiusContainer),
        side: BorderSide(color: colors.cardBorder),
      ),
      title: Text(
        l10n.premiumUnlockDialogTitle,
        key: const Key('collage_premium_unlock_title'),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'EB Garamond',
          fontWeight: FontWeight.w600,
          fontSize: 24,
          color: colors.textPrimary,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.premiumUnlockDialogDescription,
              key: const Key('collage_premium_unlock_description'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 13,
                height: 19 / 13,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            for (final feature in features)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: colors.orange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        feature,
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 13,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            // Free-unlock countdown: shows how long until every design opens
            // for everyone, so the user can either go Premium now or wait.
            const SizedBox(height: 8),
            Divider(height: 1, color: colors.cardBorder),
            const SizedBox(height: 12),
            Text(
              l10n.premiumUnlockCountdownCaption,
              key: const Key('collage_premium_unlock_countdown_caption'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 12,
                height: 17 / 12,
                color: colors.textTertiary,
              ),
            ),
            const SizedBox(height: 10),
            const CollageCountdown(),
          ],
        ),
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            key: const Key('collage_premium_unlock_later_button'),
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: colors.cardBorder),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              l10n.premiumUnlockLaterButton,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const Key('collage_premium_unlock_explore_button'),
            onPressed: onExplorePremium,
            style: FilledButton.styleFrom(
              backgroundColor: colors.orange,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              l10n.premiumUnlockExploreButton,
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.w600,
                fontSize: 15,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Studio tools discovery
// ─────────────────────────────────────────────────────────────────────────

class _StudioToolsSection extends StatelessWidget {
  const _StudioToolsSection({required this.onOpen});

  final ValueChanged<EditorialTemplate> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;

    final groups = <({IconData icon, String title, List<String> items})>[
      (
        icon: Icons.photo_filter_outlined,
        title: l10n.collageStudioGroupPhoto,
        items: [
          l10n.collageUiAddPhotos,
          l10n.collageUiReplace,
          l10n.collageUiZoom,
          l10n.collageUiRotate,
          l10n.collageUiBrightness,
          l10n.collageUiWarmth,
          l10n.collageUiVignette,
        ],
      ),
      (
        icon: Icons.title,
        title: l10n.collageStudioGroupText,
        items: [
          l10n.collageUiFont,
          l10n.collageUiSize,
          l10n.collageUiBold,
          l10n.collageUiItalic,
          l10n.collageUiShadow,
          l10n.collageUiOutline,
        ],
      ),
      (
        icon: Icons.layers_outlined,
        title: l10n.collageStudioGroupLayers,
        items: [
          l10n.collageUiLayerOrder,
          l10n.collageUiDuplicate,
          l10n.collageUiDelete,
        ],
      ),
      (
        icon: Icons.palette_outlined,
        title: l10n.collageStudioGroupBackground,
        items: [
          l10n.collageUiSolid,
          l10n.collageUiGradient,
          l10n.collageUiPattern,
          l10n.collageUiImage,
        ],
      ),
      (
        icon: Icons.auto_awesome_outlined,
        title: l10n.collageStudioGroupCreative,
        items: [
          l10n.collageUiStickers,
          l10n.collageUiShapes,
          l10n.collageUiBorder,
          l10n.collageUiBlendMode,
          l10n.collageUiUndo,
          l10n.collageUiRedo,
        ],
      ),
      (
        icon: Icons.ios_share_outlined,
        title: l10n.collageStudioGroupExport,
        items: [
          l10n.collageExportPng,
          l10n.collageGallerySaveSuccess,
          l10n.collageShare,
          l10n.collageUiSave,
        ],
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: OnboardingStagger(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.collageStudioToolsTitle,
            key: const Key('collage_studio_tools_header'),
            style: TextStyle(
              fontFamily: 'EB Garamond',
              fontWeight: FontWeight.w600,
              fontSize: 22,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          for (final group in groups)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.cardBackground,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AstryxMotion.radiusContainer),
                  ),
                  border: Border.all(color: colors.cardBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(group.icon, size: 18, color: colors.orange),
                          const SizedBox(width: 8),
                          Text(
                            group.title,
                            style: TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              letterSpacing: 0.3,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final item in group.items)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.cream,
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(AstryxMotion.radiusElement),
                                ),
                                border: Border.all(color: colors.cardBorder),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                child: Text(
                                  item,
                                  style: TextStyle(
                                    fontFamily: 'Plus Jakarta Sans',
                                    fontSize: 11,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                        ],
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
}

class _SampleNoteFooter extends StatelessWidget {
  const _SampleNoteFooter();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;
    return Row(
      children: [
        Icon(Icons.info_outline, size: 14, color: colors.textTertiary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            l10n.collageStudioSampleNote,
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 11,
              height: 16 / 11,
              color: colors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Template detail sheet
// ─────────────────────────────────────────────────────────────────────────

class _TemplateDetailSheet extends StatelessWidget {
  const _TemplateDetailSheet({
    required this.template,
    required this.scrollController,
    required this.onEdit,
  });

  final EditorialTemplate template;
  final ScrollController scrollController;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;
    final layoutName = LayoutEngine.byId(template.layoutId).name;

    return ListView(
      key: Key('collage_studio_detail_${template.id}'),
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colors.cardBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            template.name,
            key: const Key('collage_studio_detail_name'),
            style: TextStyle(
              fontFamily: 'EB Garamond',
              fontWeight: FontWeight.w600,
              fontSize: 24,
              color: colors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 14),
        DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(
              Radius.circular(AstryxMotion.radiusContainer),
            ),
            boxShadow: AstryxMotion.shadowHigh,
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.all(
              Radius.circular(AstryxMotion.radiusContainer),
            ),
            child: AspectRatio(
              aspectRatio: 0.85,
              child: ShowcaseTemplatePreview(template: template),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _DetailRow(
          label: l10n.collageStudioDetailStyle,
          value: _categoryLabel(l10n, template.category),
        ),
        _DetailRow(
          label: l10n.collageStudioDetailLayout,
          value: layoutName,
        ),
        const SizedBox(height: 12),
        Text(
          l10n.collageStudioDetailAbout,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.w600,
            fontSize: 12,
            letterSpacing: 1,
            color: colors.textTertiary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          template.description,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 14,
            height: 21 / 14,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.collageStudioDetailTechniques,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.w600,
            fontSize: 12,
            letterSpacing: 1,
            color: colors.textTertiary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final technique in _techniqueLabels(l10n))
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.cardBackground,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AstryxMotion.radiusElement),
                  ),
                  border: Border.all(color: colors.cardBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Text(
                    technique,
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 11,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const Key('collage_studio_edit_design_button'),
            onPressed: onEdit,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.orange,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              elevation: 0,
            ),
            child: Text(
              l10n.collageStudioEditDesign,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _categoryLabel(AppLocalizations l10n, EditorialCategory category) {
    return switch (category) {
      EditorialCategory.editorial => l10n.collageStudioCatEditorial,
      EditorialCategory.luxury => l10n.collageStudioCatLuxury,
      EditorialCategory.story => l10n.collageStudioCatStory,
      EditorialCategory.film => l10n.collageStudioCatFilm,
      EditorialCategory.minimal => l10n.collageStudioCatMinimal,
      EditorialCategory.travel => l10n.collageStudioCatTravel,
    };
  }

  List<String> _techniqueLabels(AppLocalizations l10n) {
    return [
      l10n.collageUiGradient,
      l10n.collageUiBorder,
      l10n.collageUiBlendMode,
      l10n.collageUiUndo,
    ];
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.w600,
                fontSize: 12,
                letterSpacing: 0.5,
                color: colors.textTertiary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 13,
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
