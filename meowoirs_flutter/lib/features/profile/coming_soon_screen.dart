import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/meowoirs_theme.dart';
import '../../domain/early_access/early_access_engine.dart';
import '../../domain/early_access/feature_access_metadata.dart';
import '../../domain/early_access/feature_registry.dart';
import '../../services/subscription/supporter_membership_models.dart';
import '../../services/subscription/supporter_membership_service.dart';
import '../../widgets/meowoirs_card.dart';
import '../../widgets/subtle_motion.dart';
import '../collage/collage_screen.dart';
import '../supporter/supporter_paywall_screen.dart';

/// Represents a single upcoming or early-access feature card on [ComingSoonScreen].
///
/// Intentionally excludes version numbers (`v0.2`–`v0.9`) from titles/descriptions.
@immutable
class ComingSoonFeatureItem {
  const ComingSoonFeatureItem({
    required this.index,
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.accentTone,
    required this.metadata,
  });

  final int index;
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final ComingSoonAccentTone accentTone;
  final EarlyAccessFeatureMetadata metadata;
}

enum ComingSoonAccentTone {
  orange,
  lavender,
  sage,
}

/// Dedicated "Coming Soon & Early Access" screen displaying Meowoirs'
/// Collage feature (with centralized 90-day early-access state & countdown)
/// and future roadmap features.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    this.onBack,
    this.onNavigateToCollage,
    this.onNavigateToSupporterPack,
    this.isSupporterActiveOverride,
    this.nowUtcOverride,
  });

  final VoidCallback? onBack;
  final VoidCallback? onNavigateToCollage;
  final VoidCallback? onNavigateToSupporterPack;
  final bool? isSupporterActiveOverride;
  final DateTime? nowUtcOverride;

  static const String headerCatAsset = 'assets/images/avatars/01_cat_happy.png';
  static const EarlyAccessEngine _engine = EarlyAccessEngine();

  /// Returns the 8 features in their required product order.
  static List<ComingSoonFeatureItem> buildFeatures(AppLocalizations l10n) {
    return [
      ComingSoonFeatureItem(
        index: 1,
        id: 'memory_collage',
        title: l10n.comingSoonFeature1Title,
        description: l10n.comingSoonFeature1Desc,
        icon: Icons.collections_rounded,
        accentTone: ComingSoonAccentTone.orange,
        metadata: MeowoirsFeatureRegistry.collageFeature,
      ),
      ComingSoonFeatureItem(
        index: 2,
        id: 'cat_timeline',
        title: l10n.comingSoonFeature2Title,
        description: l10n.comingSoonFeature2Desc,
        icon: Icons.timeline_rounded,
        accentTone: ComingSoonAccentTone.lavender,
        metadata: MeowoirsFeatureRegistry.roadmapFeatures[0],
      ),
      ComingSoonFeatureItem(
        index: 3,
        id: 'on_this_day',
        title: l10n.comingSoonFeature3Title,
        description: l10n.comingSoonFeature3Desc,
        icon: Icons.today_rounded,
        accentTone: ComingSoonAccentTone.sage,
        metadata: MeowoirsFeatureRegistry.roadmapFeatures[1],
      ),
      ComingSoonFeatureItem(
        index: 4,
        id: 'our_story',
        title: l10n.comingSoonFeature4Title,
        description: l10n.comingSoonFeature4Desc,
        icon: Icons.menu_book_rounded,
        accentTone: ComingSoonAccentTone.orange,
        metadata: MeowoirsFeatureRegistry.roadmapFeatures[2],
      ),
      ComingSoonFeatureItem(
        index: 5,
        id: 'memory_reminders',
        title: l10n.comingSoonFeature5Title,
        description: l10n.comingSoonFeature5Desc,
        icon: Icons.notifications_none_rounded,
        accentTone: ComingSoonAccentTone.lavender,
        metadata: MeowoirsFeatureRegistry.roadmapFeatures[3],
      ),
      ComingSoonFeatureItem(
        index: 6,
        id: 'archive_improvements',
        title: l10n.comingSoonFeature6Title,
        description: l10n.comingSoonFeature6Desc,
        icon: Icons.manage_search_rounded,
        accentTone: ComingSoonAccentTone.sage,
        metadata: MeowoirsFeatureRegistry.roadmapFeatures[4],
      ),
      ComingSoonFeatureItem(
        index: 7,
        id: 'shareable_memory_designs',
        title: l10n.comingSoonFeature7Title,
        description: l10n.comingSoonFeature7Desc,
        icon: Icons.share_rounded,
        accentTone: ComingSoonAccentTone.orange,
        metadata: MeowoirsFeatureRegistry.roadmapFeatures[5],
      ),
      ComingSoonFeatureItem(
        index: 8,
        id: 'personal_archive_tools',
        title: l10n.comingSoonFeature8Title,
        description: l10n.comingSoonFeature8Desc,
        icon: Icons.folder_special_rounded,
        accentTone: ComingSoonAccentTone.lavender,
        metadata: MeowoirsFeatureRegistry.roadmapFeatures[6],
      ),
    ];
  }

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _openCollage(BuildContext context) {
    if (onNavigateToCollage != null) {
      onNavigateToCollage!();
      return;
    }
    try {
      GoRouter.of(context).push('/collage');
    } catch (_) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (routeContext) => CollageScreen(
            onBack: () => Navigator.of(routeContext).pop(),
          ),
        ),
      );
    }
  }

  void _openSupporterPack(BuildContext context) {
    if (onNavigateToSupporterPack != null) {
      onNavigateToSupporterPack!();
      return;
    }
    try {
      GoRouter.of(context).push('/supporter');
    } catch (_) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (routeContext) => SupporterPaywallScreen(
            onBack: () => Navigator.of(routeContext).pop(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final features = buildFeatures(l10n);

    return StreamBuilder<SupporterMembershipState>(
      stream: SupporterMembershipService.instance.stateStream,
      initialData: SupporterMembershipService.instance.state,
      builder: (context, snapshot) {
        final isSupporter = isSupporterActiveOverride ??
            (snapshot.data?.isSupporterActive ?? false);
        final effectiveNow = nowUtcOverride ?? DateTime.now().toUtc();

        return Scaffold(
          backgroundColor: colors.cream,
          appBar: AppBar(
            backgroundColor: colors.cream,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              key: const Key('coming_soon_back_button'),
              icon: Icon(Icons.arrow_back, color: colors.textPrimary),
              tooltip: l10n.actionBack,
              onPressed: () => _handleBack(context),
            ),
            title: Text(
              l10n.comingSoonPageTitle,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: colors.textPrimary,
              ),
            ),
          ),
          body: SafeArea(
            child: SubtleContentEntrance(
              child: ListView.separated(
                key: const Key('coming_soon_scroll_view'),
                padding: EdgeInsets.only(
                  left: spacing.medium,
                  right: spacing.medium,
                  top: spacing.small,
                  bottom: spacing.extraLarge,
                ),
                itemCount: features.length + 1,
                separatorBuilder: (_, index) => SizedBox(
                  height: index == 0 ? spacing.large : spacing.medium,
                ),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _ComingSoonHeaderCard(
                      key: const Key('coming_soon_header_card'),
                      title: l10n.comingSoonPageTitle,
                      introText: l10n.comingSoonHeaderIntro,
                    );
                  }
                  final feature = features[index - 1];
                  final evaluation = _engine.evaluate(
                    feature: feature.metadata,
                    hasSupporterEntitlement: isSupporter,
                    nowUtc: effectiveNow,
                  );
                  return _ComingSoonFeatureCard(
                    key: Key('coming_soon_feature_${feature.index}'),
                    feature: feature,
                    evaluation: evaluation,
                    isSupporter: isSupporter,
                    onOpenCollage: () => _openCollage(context),
                    onOpenSupporterPack: () => _openSupporterPack(context),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ComingSoonHeaderCard extends StatelessWidget {
  const _ComingSoonHeaderCard({
    super.key,
    required this.title,
    required this.introText,
  });

  final String title;
  final String introText;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;

    return MeowoirsCard(
      shape: shapes.largeShape,
      backgroundColor: colors.cardBackground,
      borderColor: colors.lavender.withValues(alpha: 0.35),
      padding: EdgeInsets.all(spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: colors.lavender,
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.pets_rounded,
                size: 16,
                color: colors.orange.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 14),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      colors.accentLavenderContainer,
                      colors.accentOrangeContainer,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: colors.lavender.withValues(alpha: 0.6),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors.lavender.withValues(alpha: 0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Image.asset(
                      ComingSoonScreen.headerCatAsset,
                      key: const Key('coming_soon_cat_illustration'),
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.pets_rounded,
                        size: 38,
                        color: colors.orange,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Icon(
                Icons.pets_rounded,
                size: 16,
                color: colors.lavender.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: colors.orange,
              ),
            ],
          ),
          SizedBox(height: spacing.medium),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: spacing.small),
          Text(
            introText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                  height: 1.45,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ComingSoonFeatureCard extends StatelessWidget {
  const _ComingSoonFeatureCard({
    super.key,
    required this.feature,
    required this.evaluation,
    required this.isSupporter,
    required this.onOpenCollage,
    required this.onOpenSupporterPack,
  });

  final ComingSoonFeatureItem feature;
  final FeatureAccessEvaluation evaluation;
  final bool isSupporter;
  final VoidCallback onOpenCollage;
  final VoidCallback onOpenSupporterPack;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).toLanguageTag();

    final (Color iconColor, Color containerColor) =
        switch (feature.accentTone) {
      ComingSoonAccentTone.orange => (
          colors.orange,
          colors.accentOrangeContainer,
        ),
      ComingSoonAccentTone.lavender => (
          colors.lavender,
          colors.accentLavenderContainer,
        ),
      ComingSoonAccentTone.sage => (
          colors.sage,
          colors.accentSageContainer,
        ),
    };

    final isCollage = feature.id == 'memory_collage';

    // Determine non-contradictory badge
    final String badgeText;
    final Color badgeBgColor;
    final Color badgeTextColor;
    if (evaluation.visibilityStatus == FeatureVisibilityStatus.comingSoon) {
      badgeText = l10n.badgeComingSoon;
      badgeBgColor = colors.accentLavenderContainer;
      badgeTextColor = colors.lavender;
    } else if (evaluation.visibilityStatus ==
        FeatureVisibilityStatus.supporterEarlyAccess) {
      badgeText = l10n.badgeSupporterEarlyAccess;
      badgeBgColor = colors.accentOrangeContainer;
      badgeTextColor = colors.orange;
    } else {
      badgeText = l10n.badgeAvailableNow;
      badgeBgColor = colors.accentSageContainer;
      badgeTextColor = colors.sage;
    }

    String? formattedUnlockDate;
    if (evaluation.freeUnlockDateUtc != null) {
      formattedUnlockDate = DateFormat.yMMMd(localeName)
          .format(evaluation.freeUnlockDateUtc!.toLocal());
    }

    return MeowoirsCard(
      shape: shapes.largeShape,
      backgroundColor: colors.cardBackground,
      padding: EdgeInsets.all(spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: shapes.mediumRadius,
                ),
                child: Icon(
                  feature.icon,
                  size: 24,
                  color: iconColor,
                ),
              ),
              SizedBox(width: spacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          key: Key('coming_soon_badge_${feature.id}'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBgColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                              color: badgeTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            feature.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colors.textPrimary,
                                ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.pets_rounded,
                          size: 13,
                          color: iconColor.withValues(alpha: 0.55),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      feature.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colors.textSecondary,
                            height: 1.4,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Collage 90-day early access status & action block (Phase 4.2)
          if (isCollage) ...[
            SizedBox(height: spacing.medium),
            if (evaluation.showFreeUnlockCountdown) ...[
              Container(
                key: const Key('coming_soon_collage_countdown_box'),
                width: double.infinity,
                padding: EdgeInsets.all(spacing.small),
                decoration: BoxDecoration(
                  color: colors.accentOrangeContainer.withValues(alpha: 0.45),
                  borderRadius: shapes.mediumRadius,
                  border: Border.all(
                    color: colors.orange.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      evaluation.isUnder24HoursRemaining
                          ? l10n.earlyAccessCountdownHours(
                              evaluation.remainingHours,
                            )
                          : l10n.earlyAccessCountdownDays(
                              evaluation.remainingDays,
                            ),
                      key: const Key('coming_soon_collage_countdown_text'),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: colors.orange,
                      ),
                    ),
                    if (formattedUnlockDate != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.earlyAccessFreeUnlockDate(formattedUnlockDate),
                        key: const Key('coming_soon_collage_unlock_date_text'),
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: spacing.small),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  key: const Key('coming_soon_collage_unlock_cta'),
                  onPressed: onOpenSupporterPack,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: shapes.mediumRadius,
                    ),
                  ),
                  icon: const Icon(Icons.workspace_premium_rounded, size: 18),
                  label: Text(
                    l10n.earlyAccessUnlockWithSupporter,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ] else if (evaluation.isAccessible) ...[
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  key: const Key('coming_soon_collage_create_cta'),
                  onPressed: onOpenCollage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.sage,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: shapes.mediumRadius,
                    ),
                  ),
                  icon: const Icon(Icons.auto_awesome_mosaic_rounded, size: 18),
                  label: Text(
                    l10n.collageCreateCta,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ] else ...[
            // Future roadmap item note (Phase 4.3: no fake countdown)
            SizedBox(height: spacing.small),
            Row(
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  size: 14,
                  color: colors.textTertiary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.supporterEarlyAccessTagline,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: colors.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
