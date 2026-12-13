import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/meowoirs_theme.dart';
import '../../../domain/early_access/early_access_engine.dart';
import '../../../domain/early_access/early_access_providers.dart';
import '../../../domain/early_access/feature_access_metadata.dart';
import '../../../services/ads/ad_entitlement_state.dart';
import '../../../services/purchases/revenuecat_providers.dart';
import '../../../widgets/meowoirs_card.dart';

/// Lifecycle phase for the Profile Screen Memory Collage 90-day early-access
/// countdown display.
enum CollageCountdownPhase { pendingLaunchDate, activeCountdown, completed }

/// Immutable snapshot of the remaining UTC countdown for Memory Collage early
/// access, computed cleanly outside UI widgets for deterministic unit testing.
@immutable
class CollageCountdownSnapshot {
  const CollageCountdownSnapshot({
    required this.phase,
    this.days = 0,
    this.hours = 0,
    this.minutes = 0,
    this.freeUnlockDateUtc,
  });

  final CollageCountdownPhase phase;
  final int days;
  final int hours;
  final int minutes;
  final DateTime? freeUnlockDateUtc;

  /// Computes the global UTC countdown purely from [feature.normalizedLaunchDateUtc]
  /// and [nowUtc] (converted strictly to UTC so local device timezones never
  /// skew the calculation).
  static CollageCountdownSnapshot compute({
    required EarlyAccessFeatureMetadata feature,
    required DateTime nowUtc,
  }) {
    final normalizedLaunch = feature.normalizedLaunchDateUtc;
    final unlockUtc = feature.freeUnlockDateUtc;
    if (normalizedLaunch == null || unlockUtc == null) {
      return const CollageCountdownSnapshot(
        phase: CollageCountdownPhase.pendingLaunchDate,
      );
    }

    final utcNow = nowUtc.toUtc();
    final effectiveNow = utcNow.isBefore(normalizedLaunch)
        ? normalizedLaunch
        : utcNow;
    final diff = unlockUtc.difference(effectiveNow);

    if (!feature.premiumEarlyAccessEnabled || diff.inSeconds <= 0) {
      return CollageCountdownSnapshot(
        phase: CollageCountdownPhase.completed,
        freeUnlockDateUtc: unlockUtc,
      );
    }

    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final rawMinutes = diff.inMinutes % 60;
    // Clamp sub-minute final ticks (< 60s remaining) to 1m instead of 0d 0h 0m.
    final minutes = (days == 0 && hours == 0 && rawMinutes == 0)
        ? 1
        : rawMinutes;

    return CollageCountdownSnapshot(
      phase: CollageCountdownPhase.activeCountdown,
      days: days,
      hours: hours,
      minutes: minutes,
      freeUnlockDateUtc: unlockUtc,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CollageCountdownSnapshot &&
          runtimeType == other.runtimeType &&
          phase == other.phase &&
          days == other.days &&
          hours == other.hours &&
          minutes == other.minutes &&
          freeUnlockDateUtc == other.freeUnlockDateUtc;

  @override
  int get hashCode =>
      Object.hash(phase, days, hours, minutes, freeUnlockDateUtc);
}

/// Entitlement-aware Profile Screen section governing visibility of the Memory
/// Collage entry card strictly via [premiumEntitlementStateProvider]:
///
/// - `free`: renders [ProfileCollageCard] with global 90-day countdown notice.
/// - `premium`: hidden (no card, no countdown).
/// - `loading`: renders a compact, non-interactive loading card without
///   assuming either Free or Premium.
/// - `unknown` / `error`: fails closed and stays hidden.
class ProfileCollageEntrySection extends ConsumerWidget {
  const ProfileCollageEntrySection({
    super.key,
    required this.onTap,
    this.bottomSpacing = 16,
  });

  final VoidCallback onTap;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entitlementState = ref.watch(premiumEntitlementStateProvider);
    final feature = ref.watch(collageFeatureMetadataProvider);
    final clock = ref.watch(earlyAccessClockProvider);

    switch (entitlementState) {
      case PremiumEntitlementState.free:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfileCollageCard(
              key: const Key('profile_collage_entry_card'),
              feature: feature,
              clock: clock,
              onTap: onTap,
            ),
            SizedBox(height: bottomSpacing),
          ],
        );
      case PremiumEntitlementState.loading:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ProfileCollageLoadingCard(
              key: const Key('profile_collage_entitlement_loading'),
            ),
            SizedBox(height: bottomSpacing),
          ],
        );
      case PremiumEntitlementState.premium:
      case PremiumEntitlementState.unknown:
      case PremiumEntitlementState.error:
        return const SizedBox.shrink();
    }
  }
}

class _ProfileCollageLoadingCard extends StatelessWidget {
  const _ProfileCollageLoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);

    return MeowoirsCard(
      shape: shapes.largeShape,
      backgroundColor: colors.cardBackground,
      padding: EdgeInsets.symmetric(
        horizontal: spacing.medium,
        vertical: spacing.mediumSmall,
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: spacing.medium),
          Expanded(
            child: Text(
              l10n.collageEntitlementLoading,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive Memory Collage entry card rendered on the Profile Screen for
/// confirmed `free` users, including the testable UTC 90-day countdown footer.
class ProfileCollageCard extends StatefulWidget {
  const ProfileCollageCard({
    super.key,
    required this.feature,
    required this.clock,
    required this.onTap,
  });

  final EarlyAccessFeatureMetadata feature;
  final UtcClock clock;
  final VoidCallback onTap;

  @override
  State<ProfileCollageCard> createState() => _ProfileCollageCardState();
}

class _ProfileCollageCardState extends State<ProfileCollageCard> {
  Timer? _timer;
  late CollageCountdownSnapshot _snapshot;

  @override
  void initState() {
    super.initState();
    _syncSnapshotAndTimer();
  }

  @override
  void didUpdateWidget(covariant ProfileCollageCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feature != widget.feature ||
        oldWidget.clock != widget.clock) {
      _syncSnapshotAndTimer();
    }
  }

  void _syncSnapshotAndTimer() {
    _timer?.cancel();
    _timer = null;
    _snapshot = CollageCountdownSnapshot.compute(
      feature: widget.feature,
      nowUtc: widget.clock(),
    );
    if (_snapshot.phase == CollageCountdownPhase.activeCountdown) {
      _timer = Timer.periodic(const Duration(minutes: 1), (_) {
        if (!mounted) return;
        final next = CollageCountdownSnapshot.compute(
          feature: widget.feature,
          nowUtc: widget.clock(),
        );
        if (next != _snapshot) {
          setState(() {
            _snapshot = next;
          });
          if (next.phase != CollageCountdownPhase.activeCountdown) {
            _timer?.cancel();
            _timer = null;
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);

    final footer = switch (_snapshot.phase) {
      CollageCountdownPhase.pendingLaunchDate => _CountdownBanner(
        key: const Key('profile_collage_launch_pending_banner'),
        icon: Icons.schedule_rounded,
        text: l10n.profileCollageLaunchPending,
        backgroundColor: colors.accentLavenderContainer.withValues(alpha: 0.65),
        foregroundColor: colors.textSecondary,
      ),
      CollageCountdownPhase.activeCountdown => _CountdownBanner(
        key: const Key('profile_collage_countdown_banner'),
        icon: Icons.timer_outlined,
        text: l10n.profileCollageCountdown(
          _snapshot.days,
          _snapshot.hours,
          _snapshot.minutes,
        ),
        backgroundColor: colors.accentOrangeContainer.withValues(alpha: 0.55),
        foregroundColor: colors.orange,
      ),
      CollageCountdownPhase.completed => null,
    };

    return Semantics(
      button: true,
      label: '${l10n.profileCollageTitle}. ${l10n.profileCollageSubtitle}',
      child: MeowoirsCard(
        shape: shapes.largeShape,
        backgroundColor: colors.cardBackground,
        borderColor: colors.orange.withValues(alpha: 0.28),
        padding: EdgeInsets.symmetric(
          horizontal: spacing.medium,
          vertical: spacing.small,
        ),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: shapes.largeRadius,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: spacing.small),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.accentOrangeContainer,
                        borderRadius: shapes.mediumRadius,
                      ),
                      child: Icon(
                        Icons.auto_awesome_mosaic_rounded,
                        size: 24,
                        color: colors.orange,
                      ),
                    ),
                    SizedBox(width: spacing.medium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.profileCollageTitle,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.profileCollageSubtitle,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: spacing.small),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: colors.orange,
                    ),
                  ],
                ),
                if (footer != null) ...[
                  SizedBox(height: spacing.small),
                  footer,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountdownBanner extends StatelessWidget {
  const _CountdownBanner({
    super.key,
    required this.icon,
    required this.text,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String text;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final shapes = context.meowoirsShapes;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: shapes.smallRadius,
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: foregroundColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
