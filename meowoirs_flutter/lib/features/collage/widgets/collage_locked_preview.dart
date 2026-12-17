import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/meowoirs_theme.dart';
import '../../../data/models/collage_project.dart';
import '../../../data/models/collage_template.dart';
import '../../../domain/early_access/early_access.dart';
import '../../../services/ads/ad_entitlement_state.dart';
import '../../../services/collage/collage_branding_renderer.dart';
import '../../../widgets/meowoirs_card.dart';
import 'collage_canvas_preview.dart';
import 'profile_collage_card.dart';

/// Read-only preview mode displayed inside [CollageScreen] whenever the user
/// does not yet have Collage creation/export access (e.g. Free user before the
/// official release countdown unlocks, unset countdown, or loading/error
/// entitlement states).
///
/// Strictly omits photo picking, saving, PNG export, sharing, and gallery
/// download controls while letting Free users explore all 9 templates with
/// curated example artwork and view the live UTC-to-local unlock countdown.
class CollageLockedPreview extends ConsumerStatefulWidget {
  const CollageLockedPreview({
    super.key,
    required this.access,
    required this.selectedTemplate,
    required this.onSelectTemplate,
    required this.templateNameBuilder,
    this.onTapUpgrade,
    this.onRetryEntitlement,
  });

  final FeatureAccessEvaluation access;
  final CollageTemplateId selectedTemplate;
  final ValueChanged<CollageTemplateId> onSelectTemplate;
  final String Function(AppLocalizations l10n, CollageTemplateId id)
  templateNameBuilder;
  final VoidCallback? onTapUpgrade;
  final VoidCallback? onRetryEntitlement;

  static const List<String> sampleAssetPaths = <String>[
    'assets/images/avatars/01_cat_happy.png',
    'assets/images/avatars/02_cat_play.png',
    'assets/images/avatars/03_cat_sleep.png',
    'assets/images/avatars/07_cat_love.png',
    'assets/images/avatars/09_cat_sun.png',
    'assets/images/avatars/10_cat_home.png',
  ];

  @override
  ConsumerState<CollageLockedPreview> createState() =>
      _CollageLockedPreviewState();
}

class _CollageLockedPreviewState extends ConsumerState<CollageLockedPreview> {
  Timer? _countdownTimer;
  late CollageCountdownSnapshot _snapshot;

  @override
  void initState() {
    super.initState();
    _syncCountdown();
  }

  @override
  void didUpdateWidget(covariant CollageLockedPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.access != widget.access) {
      _syncCountdown();
    }
  }

  void _syncCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    final access = widget.access;
    if (!access.showCountdown || !access.isCountdownActive) {
      _snapshot = CollageCountdownSnapshot(
        phase: access.hasEarlyAccessExpired
            ? CollageCountdownPhase.completed
            : CollageCountdownPhase.pendingLaunchDate,
        freeUnlockDateUtc: access.freeUnlockDateUtc,
      );
      return;
    }

    _snapshot = CollageCountdownSnapshot(
      phase: CollageCountdownPhase.activeCountdown,
      days: access.countdownDays,
      hours: access.countdownHours,
      minutes: access.countdownMinutes,
      freeUnlockDateUtc: access.freeUnlockDateUtc,
    );

    _countdownTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      final clock = ref.read(earlyAccessClockProvider);
      final next = CollageCountdownSnapshot.compute(
        feature: access.feature,
        nowUtc: clock(),
      );
      if (next != _snapshot) {
        setState(() => _snapshot = next);
        if (next.phase != CollageCountdownPhase.activeCountdown) {
          _countdownTimer?.cancel();
          _countdownTimer = null;
          ref.invalidate(collageAccessEvaluationProvider);
        }
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    super.dispose();
  }

  String _formatLocalUnlockTimestamp(
    BuildContext context,
    DateTime unlockUtc,
  ) {
    final local = unlockUtc.toLocal();
    final materialLoc = MaterialLocalizations.of(context);
    final datePart = materialLoc.formatMediumDate(local);
    final timePart = materialLoc.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return '$datePart • $timePart';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final access = widget.access;
    final templateDef = CollageTemplateDefinition.byId(widget.selectedTemplate);
    final samplePhotos = CollageLockedPreview.sampleAssetPaths
        .take(templateDef.maxPhotos)
        .toList(growable: false);

    final previewProject = CollageProject(
      id: 'preview_example',
      templateId: widget.selectedTemplate,
      sourcePhotoUris: samplePhotos,
      createdAt: 0,
      updatedAt: 0,
      includeAppBranding: true,
    );

    return ListView(
      padding: EdgeInsets.all(spacing.medium),
      children: [
        _buildStatusCard(context, l10n, colors, spacing, shapes, access),
        SizedBox(height: spacing.large),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.collagePreviewExamplesTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.accentOrangeContainer,
                borderRadius: shapes.fullRadius,
              ),
              child: Text(
                l10n.collagePreviewModeBadge,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.orange,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: spacing.extraSmall),
        Text(
          l10n.collagePreviewExamplesSubtitle,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        ),
        SizedBox(height: spacing.medium),
        SizedBox(
          height: 118,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final template in CollageTemplateDefinition.all)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Semantics(
                      selected: widget.selectedTemplate == template.id,
                      child: InkWell(
                        key: Key('collage_template_${template.id.storageKey}'),
                        borderRadius: shapes.mediumRadius,
                        onTap: () => widget.onSelectTemplate(template.id),
                        child: Container(
                          width: 108,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: widget.selectedTemplate == template.id
                                ? colors.accentOrangeContainer
                                : colors.cardBackground,
                            borderRadius: shapes.mediumRadius,
                            border: Border.all(
                              color: widget.selectedTemplate == template.id
                                  ? colors.orange
                                  : colors.cardBorder,
                              width: widget.selectedTemplate == template.id
                                  ? 2
                                  : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: _PreviewTemplateMiniature(
                                  definition: template,
                                  accentColor: colors.orange,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.templateNameBuilder(l10n, template.id),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight:
                                          widget.selectedTemplate == template.id
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: spacing.medium),
        Container(
          key: const Key('collage_preview_examples_section'),
          child: CollageCanvasPreview(
            project: previewProject,
            brandingCorner: CollageBrandingCorner.bottomRight,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard(
    BuildContext context,
    AppLocalizations l10n,
    MeowoirsColors colors,
    MeowoirsSpacing spacing,
    MeowoirsShapes shapes,
    FeatureAccessEvaluation access,
  ) {
    if (access.isEntitlementLoading) {
      return MeowoirsCard(
        key: const Key('collage_entitlement_loading_card'),
        shape: shapes.largeShape,
        padding: EdgeInsets.all(spacing.medium),
        child: Row(
          children: [
            Icon(
              Icons.hourglass_top_rounded,
              color: colors.orange,
              size: 22,
            ),
            SizedBox(width: spacing.medium),
            Expanded(
              child: Text(
                l10n.collageEntitlementLoading,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
      );
    }

    if (access.isEntitlementError) {
      return MeowoirsCard(
        key: const Key('collage_entitlement_error_card'),
        shape: shapes.largeShape,
        padding: EdgeInsets.all(spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: colors.error),
                SizedBox(width: spacing.small),
                Expanded(
                  child: Text(
                    l10n.collageEntitlementError,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
                  ),
                ),
              ],
            ),
            if (widget.onRetryEntitlement != null) ...[
              SizedBox(height: spacing.small),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const Key('collage_entitlement_retry_button'),
                  onPressed: widget.onRetryEntitlement,
                  child: Text(
                    l10n.collageRetry,
                    style: TextStyle(
                      color: colors.orange,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    if (access.availabilityStatus ==
        FeatureAvailabilityStatus.premiumEarlyAccessLocked) {
      final unlockUtc = _snapshot.freeUnlockDateUtc;
      return MeowoirsCard(
        key: const Key('collage_early_access_lock_card'),
        shape: shapes.largeShape,
        borderColor: colors.orange.withValues(alpha: 0.4),
        padding: EdgeInsets.all(spacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.accentOrangeContainer,
                    borderRadius: shapes.mediumRadius,
                  ),
                  child: Icon(
                    Icons.timer_outlined,
                    color: colors.orange,
                    size: 22,
                  ),
                ),
                SizedBox(width: spacing.small + 4),
                Expanded(
                  child: Text(
                    l10n.collageUnlocksInTitle,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.orange,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: spacing.medium),
            Row(
              key: const Key('collage_large_countdown_display'),
              children: [
                Expanded(
                  child: _CountdownMetricTile(
                    value: '${_snapshot.days}',
                    label: l10n.collageCountdownDaysLabel,
                  ),
                ),
                SizedBox(width: spacing.small),
                Expanded(
                  child: _CountdownMetricTile(
                    value: '${_snapshot.hours}',
                    label: l10n.collageCountdownHoursLabel,
                  ),
                ),
                SizedBox(width: spacing.small),
                Expanded(
                  child: _CountdownMetricTile(
                    value: '${_snapshot.minutes}',
                    label: l10n.collageCountdownMinutesLabel,
                  ),
                ),
              ],
            ),
            if (unlockUtc != null) ...[
              SizedBox(height: spacing.small + 2),
              Text(
                l10n.collageLocalUnlockDateLabel(
                  _formatLocalUnlockTimestamp(context, unlockUtc),
                ),
                key: const Key('collage_local_unlock_timestamp'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            SizedBox(height: spacing.small + 2),
            Text(
              l10n.collageEarlyAccessDescription,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
            SizedBox(height: spacing.medium),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                key: const Key('collage_unlock_premium_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: shapes.mediumRadius,
                  ),
                ),
                onPressed: widget.onTapUpgrade,
                icon: const Icon(Icons.workspace_premium_outlined),
                label: Text(
                  l10n.collageUnlockWithPremium,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Default: Coming soon / official release timestamp unset or inactive.
    final canUpgradeToUnlock =
        access.entitlementState == PremiumEntitlementState.free &&
        access.paywallRoutePath != null;

    return MeowoirsCard(
      key: const Key('collage_coming_soon_card'),
      shape: shapes.largeShape,
      borderColor: colors.orange.withValues(alpha: 0.3),
      padding: EdgeInsets.all(spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.accentOrangeContainer,
                  borderRadius: shapes.mediumRadius,
                ),
                child: Icon(
                  Icons.lock_clock_outlined,
                  color: colors.orange,
                  size: 22,
                ),
              ),
              SizedBox(width: spacing.small + 4),
              Expanded(
                child: Text(
                  l10n.collageComingSoon,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: spacing.small + 2),
          Text(
            l10n.collageCountdownInactiveNotice,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
              height: 1.45,
            ),
          ),
          if (canUpgradeToUnlock) ...[
            SizedBox(height: spacing.medium),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                key: const Key('collage_unlock_premium_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: shapes.mediumRadius,
                  ),
                ),
                onPressed: widget.onTapUpgrade,
                icon: const Icon(Icons.workspace_premium_outlined),
                label: Text(
                  l10n.collageUnlockWithPremium,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CountdownMetricTile extends StatelessWidget {
  const _CountdownMetricTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final shapes = context.meowoirsShapes;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: colors.accentOrangeContainer,
        borderRadius: shapes.mediumRadius,
        border: Border.all(color: colors.orange.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: colors.orange,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewTemplateMiniature extends StatelessWidget {
  const _PreviewTemplateMiniature({
    required this.definition,
    required this.accentColor,
  });

  final CollageTemplateDefinition definition;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final slots = definition.computeSlots(definition.minPhotos);
    return AspectRatio(
      aspectRatio: 1.2,
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          children: [
            for (final slot in slots)
              Positioned(
                left: slot.left * c.maxWidth,
                top: slot.top * c.maxHeight,
                width: slot.width * c.maxWidth,
                height: slot.height * c.maxHeight,
                child: Padding(
                  padding: const EdgeInsets.all(1.5),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.24),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
