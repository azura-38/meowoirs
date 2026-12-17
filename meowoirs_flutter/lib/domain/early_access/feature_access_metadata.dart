import 'package:flutter/foundation.dart';

import '../../services/ads/ad_entitlement_state.dart';

/// Lifecycle availability states for a feature managed by the Meowoirs
/// release-based early-access domain engine.
enum FeatureAvailabilityStatus {
  /// Release countdown is not activated in this build (release timestamp unset
  /// or feature unactivated).
  comingSoon,

  /// Official release countdown duration has elapsed (or early access is
  /// disabled), making the feature permanently free and unlocked for everyone.
  availableToEveryone,

  /// RevenueCat confirms an active `premium` entitlement, granting immediate
  /// Collage access (both before countdown activation and during the window).
  availableViaPremiumEarlyAccess,

  /// Feature is inside its official release countdown window and RevenueCat
  /// confirms definite `free` status (including expired Premium subscriptions).
  premiumEarlyAccessLocked,

  /// Entitlement state is `unknown`, `loading`, or `error` while access is
  /// gated. Fails closed without granting Premium access while preserving
  /// accurate loading/error UI state.
  entitlementUnknown,
}

/// Visibility state of a feature across discovery and roadmap surfaces.
enum FeatureVisibilityStatus {
  /// Feature is active and visible in main navigation/product surfaces.
  visible,

  /// Feature is visible as an upcoming item on the Coming Soon roadmap.
  comingSoonRoadmap,

  /// Feature is hidden from user-facing surfaces.
  hidden,
}

/// Clarifies UI state when [FeatureAvailabilityStatus.entitlementUnknown] is
/// returned so callers can distinguish loading from recoverable error/retry.
enum EntitlementUiResolution {
  /// Entitlement state is definitively resolved (or feature is unlocked for all).
  resolved,

  /// Subscription state is initializing or hydrating (`unknown` / `loading`).
  loading,

  /// Subscription check failed (`error`); retry or local fallback UI applies.
  error,
}

/// Defines how existing saved items (such as saved Memory Collages) may be
/// accessed in the current availability state.
enum SavedArchiveAccessMode {
  /// Feature is unactivated; archive UI is not surfaced (existing files remain
  /// untouched on disk).
  none,

  /// User has full read/write/create access to the feature and its archive.
  fullAccess,

  /// User cannot create or edit new early-access items, but any previously
  /// saved items remain preserved and readable in read-only mode.
  readOnlyPreserved,
}

/// Canonical immutable metadata for a feature managed by the Meowoirs
/// release-based early-access domain.
@immutable
class EarlyAccessFeatureMetadata {
  const EarlyAccessFeatureMetadata({
    required this.featureId,
    this.launchDateUtc,
    this.earlyAccessDurationDays = 90,
    this.earlyAccessDuration,
    this.premiumEarlyAccessEnabled = true,
    this.isActivatedInRelease = false,
    this.allowPremiumBeforeReleaseCountdown = false,
    this.visibilityStatus = FeatureVisibilityStatus.comingSoonRoadmap,
    this.routePath,
    this.paywallRoutePath = '/premium',
  });

  /// Stable feature identifier (e.g. `'memory_collage'`).
  final String featureId;

  /// Canonical UTC release timestamp (`COLLAGE_RELEASE_TIMESTAMP_UTC`), or
  /// `null` when not yet approved by the project owner.
  final DateTime? launchDateUtc;

  /// Fallback duration in UTC days when [earlyAccessDuration] is omitted.
  final int earlyAccessDurationDays;

  /// Exact early-access duration (e.g. 90 days + 12 hours for Collage).
  final Duration? earlyAccessDuration;

  /// Whether active `premium` subscribers get immediate access during the window.
  final bool premiumEarlyAccessEnabled;

  /// Whether the countdown has been activated in the current release build.
  final bool isActivatedInRelease;

  /// Whether active `premium` subscribers may use this implemented feature even
  /// before the public release countdown timestamp is activated.
  final bool allowPremiumBeforeReleaseCountdown;

  /// Configured visibility surface policy.
  final FeatureVisibilityStatus visibilityStatus;

  /// In-app route path when the feature is open.
  final String? routePath;

  /// Route path of the canonical paywall screen (`'/premium'`).
  final String paywallRoutePath;

  /// Effective countdown duration (`earlyAccessDuration` if set, otherwise
  /// `Duration(days: earlyAccessDurationDays)`).
  Duration get effectiveEarlyAccessDuration =>
      earlyAccessDuration ?? Duration(days: earlyAccessDurationDays);

  /// Returns [launchDateUtc] normalized strictly to UTC without altering its
  /// time-of-day precision, or `null` if no release timestamp is scheduled.
  DateTime? get normalizedLaunchDateUtc => launchDateUtc?.toUtc();

  /// Deterministically computes `normalizedLaunchDateUtc + effectiveEarlyAccessDuration`
  /// in UTC (`COLLAGE_UNLOCK_TIMESTAMP_UTC`), or `null` if [launchDateUtc] is not set.
  DateTime? get freeUnlockDateUtc {
    final normalizedLaunch = normalizedLaunchDateUtc;
    if (normalizedLaunch == null) return null;
    final duration = effectiveEarlyAccessDuration;
    if (!premiumEarlyAccessEnabled || duration <= Duration.zero) {
      return normalizedLaunch;
    }
    return normalizedLaunch.add(duration);
  }

  /// Creates an updated copy while keeping unspecified fields unchanged.
  EarlyAccessFeatureMetadata copyWith({
    String? featureId,
    DateTime? launchDateUtc,
    bool clearLaunchDate = false,
    int? earlyAccessDurationDays,
    Duration? earlyAccessDuration,
    bool clearEarlyAccessDuration = false,
    bool? premiumEarlyAccessEnabled,
    bool? isActivatedInRelease,
    bool? allowPremiumBeforeReleaseCountdown,
    FeatureVisibilityStatus? visibilityStatus,
    String? routePath,
    String? paywallRoutePath,
  }) {
    return EarlyAccessFeatureMetadata(
      featureId: featureId ?? this.featureId,
      launchDateUtc: clearLaunchDate
          ? null
          : (launchDateUtc ?? this.launchDateUtc),
      earlyAccessDurationDays:
          earlyAccessDurationDays ?? this.earlyAccessDurationDays,
      earlyAccessDuration: clearEarlyAccessDuration
          ? null
          : (earlyAccessDuration ?? this.earlyAccessDuration),
      premiumEarlyAccessEnabled:
          premiumEarlyAccessEnabled ?? this.premiumEarlyAccessEnabled,
      isActivatedInRelease: isActivatedInRelease ?? this.isActivatedInRelease,
      allowPremiumBeforeReleaseCountdown:
          allowPremiumBeforeReleaseCountdown ??
          this.allowPremiumBeforeReleaseCountdown,
      visibilityStatus: visibilityStatus ?? this.visibilityStatus,
      routePath: routePath ?? this.routePath,
      paywallRoutePath: paywallRoutePath ?? this.paywallRoutePath,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EarlyAccessFeatureMetadata &&
          runtimeType == other.runtimeType &&
          featureId == other.featureId &&
          launchDateUtc == other.launchDateUtc &&
          earlyAccessDurationDays == other.earlyAccessDurationDays &&
          earlyAccessDuration == other.earlyAccessDuration &&
          premiumEarlyAccessEnabled == other.premiumEarlyAccessEnabled &&
          isActivatedInRelease == other.isActivatedInRelease &&
          allowPremiumBeforeReleaseCountdown ==
              other.allowPremiumBeforeReleaseCountdown &&
          visibilityStatus == other.visibilityStatus &&
          routePath == other.routePath &&
          paywallRoutePath == other.paywallRoutePath;

  @override
  int get hashCode => Object.hash(
    featureId,
    launchDateUtc,
    earlyAccessDurationDays,
    earlyAccessDuration,
    premiumEarlyAccessEnabled,
    isActivatedInRelease,
    allowPremiumBeforeReleaseCountdown,
    visibilityStatus,
    routePath,
    paywallRoutePath,
  );
}

/// Immutable evaluation result for an [EarlyAccessFeatureMetadata] at a given
/// UTC timestamp and [PremiumEntitlementState].
@immutable
class FeatureAccessEvaluation {
  const FeatureAccessEvaluation({
    required this.feature,
    required this.availabilityStatus,
    required this.visibilityStatus,
    required this.entitlementState,
    required this.entitlementUiResolution,
    required this.savedArchiveAccessMode,
    required this.isUnlocked,
    required this.isLockedForFreeUser,
    required this.isEarlyAccessPeriodActive,
    required this.hasEarlyAccessExpired,
    required this.showCountdown,
    required this.showPaywallCta,
    required this.showAdsInsideFeature,
    required this.remainingDays,
    required this.remainingHours,
    required this.isLessThan24HoursRemaining,
    required this.freeUnlockDateUtc,
    required this.evaluatedAtUtc,
    this.countdownDays = 0,
    this.countdownHours = 0,
    this.countdownMinutes = 0,
    this.isCountdownActive = false,
  });

  final EarlyAccessFeatureMetadata feature;
  final FeatureAvailabilityStatus availabilityStatus;
  final FeatureVisibilityStatus visibilityStatus;
  final PremiumEntitlementState entitlementState;
  final EntitlementUiResolution entitlementUiResolution;
  final SavedArchiveAccessMode savedArchiveAccessMode;
  final bool isUnlocked;
  final bool isLockedForFreeUser;
  final bool isEarlyAccessPeriodActive;
  final bool hasEarlyAccessExpired;
  final bool showCountdown;
  final bool showPaywallCta;
  final bool showAdsInsideFeature;
  final int remainingDays;
  final int remainingHours;
  final bool isLessThan24HoursRemaining;
  final DateTime? freeUnlockDateUtc;
  final DateTime evaluatedAtUtc;

  /// Decomposed remaining whole days (`diff.inDays`).
  final int countdownDays;

  /// Decomposed remaining hours (`diff.inHours % 24`, `0..23`).
  final int countdownHours;

  /// Decomposed remaining minutes (`diff.inMinutes % 60`, clamped to `1` for final `<60s`).
  final int countdownMinutes;

  /// True strictly when an official release timestamp is set/activated and
  /// unlock has not yet occurred.
  final bool isCountdownActive;

  /// Unlock timestamp converted to the user's local timezone strictly for UI display.
  DateTime? get freeUnlockDateLocal => freeUnlockDateUtc?.toLocal();

  /// Whether the user may create or edit items in this feature right now.
  bool get canCreateNew => isUnlocked;

  /// Strict invariant: previously saved collages are never deleted when a
  /// subscription expires or entitlement is unknown.
  bool get preservesExistingSavedItems => true;

  /// Whether saved archive items should be displayed to the user.
  bool get canViewSavedItems =>
      savedArchiveAccessMode != SavedArchiveAccessMode.none;

  /// Whether saved archive items are shown in read-only mode (creation locked).
  bool get isSavedArchiveReadOnly =>
      savedArchiveAccessMode == SavedArchiveAccessMode.readOnlyPreserved;

  /// True when entitlement state is `unknown` or `loading` during gated access.
  bool get isEntitlementLoading =>
      entitlementUiResolution == EntitlementUiResolution.loading;

  /// True when entitlement resolution ended in `error` during gated access.
  bool get isEntitlementError =>
      entitlementUiResolution == EntitlementUiResolution.error;

  /// Returns the canonical paywall route (`'/premium'`) when [showPaywallCta]
  /// is true, or `null` otherwise.
  String? get paywallRoutePath =>
      showPaywallCta ? feature.paywallRoutePath : null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeatureAccessEvaluation &&
          runtimeType == other.runtimeType &&
          feature == other.feature &&
          availabilityStatus == other.availabilityStatus &&
          visibilityStatus == other.visibilityStatus &&
          entitlementState == other.entitlementState &&
          entitlementUiResolution == other.entitlementUiResolution &&
          savedArchiveAccessMode == other.savedArchiveAccessMode &&
          isUnlocked == other.isUnlocked &&
          isLockedForFreeUser == other.isLockedForFreeUser &&
          isEarlyAccessPeriodActive == other.isEarlyAccessPeriodActive &&
          hasEarlyAccessExpired == other.hasEarlyAccessExpired &&
          showCountdown == other.showCountdown &&
          showPaywallCta == other.showPaywallCta &&
          showAdsInsideFeature == other.showAdsInsideFeature &&
          remainingDays == other.remainingDays &&
          remainingHours == other.remainingHours &&
          isLessThan24HoursRemaining == other.isLessThan24HoursRemaining &&
          freeUnlockDateUtc == other.freeUnlockDateUtc &&
          evaluatedAtUtc == other.evaluatedAtUtc &&
          countdownDays == other.countdownDays &&
          countdownHours == other.countdownHours &&
          countdownMinutes == other.countdownMinutes &&
          isCountdownActive == other.isCountdownActive;

  @override
  int get hashCode => Object.hashAll([
    feature,
    availabilityStatus,
    visibilityStatus,
    entitlementState,
    entitlementUiResolution,
    savedArchiveAccessMode,
    isUnlocked,
    isLockedForFreeUser,
    isEarlyAccessPeriodActive,
    hasEarlyAccessExpired,
    showCountdown,
    showPaywallCta,
    showAdsInsideFeature,
    remainingDays,
    remainingHours,
    isLessThan24HoursRemaining,
    freeUnlockDateUtc,
    evaluatedAtUtc,
    countdownDays,
    countdownHours,
    countdownMinutes,
    isCountdownActive,
  ]);
}
