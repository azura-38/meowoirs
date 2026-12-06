import 'package:flutter/material.dart';

/// Distinct lifecycle availability states for a feature governed by the
/// 90-day early-access engine.
enum FeatureAvailabilityStatus {
  /// Feature is on the roadmap and not yet launched in the current build.
  comingSoon,

  /// Feature is launched and inside its 90-day early-access window,
  /// currently locked for a free user.
  supporterEarlyAccessLocked,

  /// Feature is inside its 90-day early-access window and unlocked
  /// because the user holds an active Supporter Pack (`premium`) entitlement.
  availableViaSupporterEarlyAccess,

  /// Feature's 90-day early-access period has completed (or early access
  /// was disabled), making it permanently free and unlocked for everyone.
  availableToEveryone,
}

/// Visibility state of a feature in discovery and roadmap surfaces.
enum FeatureVisibilityStatus {
  /// Feature is visible and active in the application.
  visible,

  /// Feature is visible as an upcoming roadmap entry in Coming Soon.
  comingSoonRoadmap,

  /// Feature is hidden from user-facing surfaces.
  hidden,
}

/// Canonical metadata for a feature managed by the Meowoirs 90-day
/// early-access system.
///
/// The [freeUnlockDateUtc] is always derived deterministically as
/// `launchDateUtc + earlyAccessDurationDays` so two dates never drift apart.
@immutable
class EarlyAccessFeatureMetadata {
  const EarlyAccessFeatureMetadata({
    required this.featureId,
    required this.displayName,
    required this.description,
    required this.launchDateUtc,
    this.earlyAccessDurationDays = 90,
    this.supporterEarlyAccessEnabled = true,
    this.isActivatedInRelease = false,
    this.visibilityStatus = FeatureVisibilityStatus.visible,
    this.comingSoonDateUtc,
    this.icon = Icons.auto_awesome_rounded,
    this.routePath,
  });

  /// Stable identifier (e.g., `'collage'`).
  final String featureId;

  /// Default or localized display name.
  final String displayName;

  /// Default or localized description.
  final String description;

  /// Canonical launch date in UTC (normalized to 00:00:00Z).
  final DateTime launchDateUtc;

  /// Duration of the Supporter early-access window in calendar days (default 90).
  final int earlyAccessDurationDays;

  /// Whether Supporter Pack members receive immediate access during the window.
  final bool supporterEarlyAccessEnabled;

  /// Whether the feature implementation is active in this release build.
  /// Only activated features can be opened; non-activated roadmap items remain
  /// in `comingSoon` status.
  final bool isActivatedInRelease;

  /// Visibility configuration for UI surfaces.
  final FeatureVisibilityStatus visibilityStatus;

  /// Optional target launch date for unactivated roadmap items.
  final DateTime? comingSoonDateUtc;

  /// Visual icon representing the feature.
  final IconData icon;

  /// Optional in-app route when the feature is unlocked.
  final String? routePath;

  /// Canonical UTC date when the feature becomes free for all users:
  /// strictly calculated as `launchDateUtc + earlyAccessDurationDays`
  /// using UTC calendar arithmetic (handles month, year, and leap-year boundaries).
  DateTime get freeUnlockDateUtc {
    final normalizedLaunch = DateTime.utc(
      launchDateUtc.year,
      launchDateUtc.month,
      launchDateUtc.day,
    );
    if (!supporterEarlyAccessEnabled || earlyAccessDurationDays <= 0) {
      return normalizedLaunch;
    }
    return DateTime.utc(
      normalizedLaunch.year,
      normalizedLaunch.month,
      normalizedLaunch.day + earlyAccessDurationDays,
    );
  }
}

/// Immutable evaluation snapshot for an [EarlyAccessFeatureMetadata] at a
/// specific point in time and membership state.
@immutable
class FeatureAccessEvaluation {
  const FeatureAccessEvaluation({
    required this.feature,
    required this.availabilityStatus,
    required this.visibilityStatus,
    required this.isUnlocked,
    required this.isLockedForFreeUser,
    required this.isEarlyAccessPeriodActive,
    required this.hasEarlyAccessExpired,
    required this.showCountdown,
    required this.showAdsInsideFeature,
    required this.remainingDays,
    required this.remainingHours,
    required this.isLessThan24HoursRemaining,
    required this.freeUnlockDateUtc,
    required this.evaluatedAtUtc,
  });

  final EarlyAccessFeatureMetadata feature;
  final FeatureAvailabilityStatus availabilityStatus;
  final FeatureVisibilityStatus visibilityStatus;

  /// True if the current user can open and use the feature right now.
  final bool isUnlocked;

  /// True if the feature is launched, inside its 90-day window, and locked
  /// because the user does not have an active Supporter entitlement.
  final bool isLockedForFreeUser;

  /// True if the current timestamp is before [freeUnlockDateUtc].
  final bool isEarlyAccessPeriodActive;

  /// True if the current timestamp is on or after [freeUnlockDateUtc].
  final bool hasEarlyAccessExpired;

  /// True only when a countdown should be shown to the user
  /// (never shown to active Supporters or after the 90-day period ends).
  final bool showCountdown;

  /// True if ads are permitted inside the feature experience.
  /// Active Supporters never see ads; Collage creation never shows ads.
  final bool showAdsInsideFeature;

  /// Remaining calendar days until [freeUnlockDateUtc], clamped to `>= 0`.
  final int remainingDays;

  /// Remaining hours until [freeUnlockDateUtc], clamped to `>= 0`.
  final int remainingHours;

  /// True when more than 0 seconds but less than 24 hours remain until unlock.
  final bool isLessThan24HoursRemaining;

  /// Calculated free unlock date (`launchDateUtc + 90 days`).
  final DateTime freeUnlockDateUtc;

  /// UTC timestamp when this evaluation was computed.
  final DateTime evaluatedAtUtc;
}
