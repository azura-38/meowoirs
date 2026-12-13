import 'package:flutter/foundation.dart';

import '../../services/ads/ad_entitlement_state.dart';

/// Lifecycle availability states for a feature managed by the Meowoirs 90-day
/// Premium early-access domain engine.
enum FeatureAvailabilityStatus {
  /// Feature is not activated in this release build or its UTC launch date
  /// has not yet been finalized.
  comingSoon,

  /// 90-day early-access period has completed (or early access is disabled),
  /// making the feature permanently free and unlocked for everyone.
  availableToEveryone,

  /// Feature is inside its 90-day early-access window and RevenueCat confirms
  /// an active `premium` entitlement.
  availableViaPremiumEarlyAccess,

  /// Feature is inside its 90-day early-access window and RevenueCat confirms
  /// definite `free` status (including expired Premium subscriptions).
  premiumEarlyAccessLocked,

  /// Feature is inside its 90-day early-access window, but entitlement state is
  /// `unknown`, `loading`, or `error`. Fails closed without granting Premium
  /// access while preserving accurate loading/error UI state.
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

/// Canonical immutable metadata for a feature managed by the Meowoirs 90-day
/// Premium early-access domain.
@immutable
class EarlyAccessFeatureMetadata {
  const EarlyAccessFeatureMetadata({
    required this.featureId,
    this.launchDateUtc,
    this.earlyAccessDurationDays = 90,
    this.premiumEarlyAccessEnabled = true,
    this.isActivatedInRelease = false,
    this.visibilityStatus = FeatureVisibilityStatus.comingSoonRoadmap,
    this.routePath,
    this.paywallRoutePath = '/premium',
  });

  /// Stable feature identifier (e.g. `'memory_collage'`).
  final String featureId;

  /// Canonical UTC launch date, or `null` when not yet finalized.
  final DateTime? launchDateUtc;

  /// Duration of the Premium early-access window in UTC calendar days.
  final int earlyAccessDurationDays;

  /// Whether active `premium` subscribers get immediate access during the window.
  final bool premiumEarlyAccessEnabled;

  /// Whether this feature is activated in the current release build.
  final bool isActivatedInRelease;

  /// Configured visibility surface policy.
  final FeatureVisibilityStatus visibilityStatus;

  /// In-app route path when the feature is open.
  final String? routePath;

  /// Route path of the canonical paywall screen (`'/premium'`).
  final String paywallRoutePath;

  /// Returns [launchDateUtc] normalized to `00:00:00Z` UTC midnight, or `null`
  /// if no launch date has been scheduled.
  DateTime? get normalizedLaunchDateUtc {
    final raw = launchDateUtc;
    if (raw == null) return null;
    final utc = raw.toUtc();
    return DateTime.utc(utc.year, utc.month, utc.day);
  }

  /// Deterministically derives `normalizedLaunchDateUtc + earlyAccessDurationDays`
  /// using UTC calendar arithmetic, or `null` if [launchDateUtc] is not set.
  DateTime? get freeUnlockDateUtc {
    final normalizedLaunch = normalizedLaunchDateUtc;
    if (normalizedLaunch == null) return null;
    if (!premiumEarlyAccessEnabled || earlyAccessDurationDays <= 0) {
      return normalizedLaunch;
    }
    return DateTime.utc(
      normalizedLaunch.year,
      normalizedLaunch.month,
      normalizedLaunch.day + earlyAccessDurationDays,
    );
  }

  /// Creates an updated copy while keeping unspecified fields unchanged.
  EarlyAccessFeatureMetadata copyWith({
    String? featureId,
    DateTime? launchDateUtc,
    bool clearLaunchDate = false,
    int? earlyAccessDurationDays,
    bool? premiumEarlyAccessEnabled,
    bool? isActivatedInRelease,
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
      premiumEarlyAccessEnabled:
          premiumEarlyAccessEnabled ?? this.premiumEarlyAccessEnabled,
      isActivatedInRelease: isActivatedInRelease ?? this.isActivatedInRelease,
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
          premiumEarlyAccessEnabled == other.premiumEarlyAccessEnabled &&
          isActivatedInRelease == other.isActivatedInRelease &&
          visibilityStatus == other.visibilityStatus &&
          routePath == other.routePath &&
          paywallRoutePath == other.paywallRoutePath;

  @override
  int get hashCode => Object.hash(
    featureId,
    launchDateUtc,
    earlyAccessDurationDays,
    premiumEarlyAccessEnabled,
    isActivatedInRelease,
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

  /// True when entitlement state is `unknown` or `loading` during early access.
  bool get isEntitlementLoading =>
      entitlementUiResolution == EntitlementUiResolution.loading;

  /// True when entitlement resolution ended in `error` during early access.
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
          evaluatedAtUtc == other.evaluatedAtUtc;

  @override
  int get hashCode => Object.hash(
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
  );
}
