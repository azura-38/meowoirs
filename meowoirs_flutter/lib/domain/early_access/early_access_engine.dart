import '../../services/ads/ad_entitlement_state.dart';
import 'feature_access_metadata.dart';

/// UTC clock provider function type for deterministic domain evaluation tests.
typedef UtcClock = DateTime Function();

/// Pure domain engine evaluating 90-day Premium early-access status for
/// Meowoirs features using UTC calendar arithmetic and fail-closed
/// [PremiumEntitlementState] rules.
class EarlyAccessEngine {
  const EarlyAccessEngine({UtcClock? clock}) : _clock = clock;

  final UtcClock? _clock;

  /// Returns the current timestamp normalized to UTC.
  DateTime nowUtc() {
    final raw = _clock != null ? _clock() : DateTime.now();
    return raw.toUtc();
  }

  /// Evaluates [feature] against [entitlementState] at [atTime] (or [nowUtc]).
  ///
  /// Fails closed for `unknown`, `loading`, and `error` inside the 90-day
  /// window (returning [FeatureAvailabilityStatus.entitlementUnknown]) while
  /// always preserving access to previously saved items via
  /// [SavedArchiveAccessMode.readOnlyPreserved].
  FeatureAccessEvaluation evaluate({
    required EarlyAccessFeatureMetadata feature,
    required PremiumEntitlementState entitlementState,
    DateTime? atTime,
  }) {
    final evaluatedAtUtc = (atTime ?? nowUtc()).toUtc();
    final normalizedLaunch = feature.normalizedLaunchDateUtc;
    final unlockDateUtc = feature.freeUnlockDateUtc;

    // Rule 1: Unactivated roadmap feature or unscheduled UTC launch date.
    if (!feature.isActivatedInRelease ||
        normalizedLaunch == null ||
        unlockDateUtc == null) {
      return FeatureAccessEvaluation(
        feature: feature,
        availabilityStatus: FeatureAvailabilityStatus.comingSoon,
        visibilityStatus:
            feature.visibilityStatus == FeatureVisibilityStatus.hidden
            ? FeatureVisibilityStatus.hidden
            : FeatureVisibilityStatus.comingSoonRoadmap,
        entitlementState: entitlementState,
        entitlementUiResolution: EntitlementUiResolution.resolved,
        savedArchiveAccessMode: SavedArchiveAccessMode.none,
        isUnlocked: false,
        isLockedForFreeUser: false,
        isEarlyAccessPeriodActive: false,
        hasEarlyAccessExpired: false,
        showCountdown: false,
        showPaywallCta: false,
        showAdsInsideFeature: false,
        remainingDays: 0,
        remainingHours: 0,
        isLessThan24HoursRemaining: false,
        freeUnlockDateUtc: unlockDateUtc,
        evaluatedAtUtc: evaluatedAtUtc,
      );
    }

    // Clamp pre-launch timestamps so remaining countdown does not exceed
    // `earlyAccessDurationDays`.
    final effectiveNowUtc = evaluatedAtUtc.isBefore(normalizedLaunch)
        ? normalizedLaunch
        : evaluatedAtUtc;

    final diff = unlockDateUtc.difference(effectiveNowUtc);
    final totalSecondsRemaining = diff.inSeconds;

    final effectiveVisibility =
        feature.visibilityStatus == FeatureVisibilityStatus.hidden
        ? FeatureVisibilityStatus.hidden
        : FeatureVisibilityStatus.visible;

    // Rule 2: 90-day early-access period expired or early-access disabled ->
    // permanently free and unlocked for everyone regardless of entitlement.
    if (!feature.premiumEarlyAccessEnabled || totalSecondsRemaining <= 0) {
      return FeatureAccessEvaluation(
        feature: feature,
        availabilityStatus: FeatureAvailabilityStatus.availableToEveryone,
        visibilityStatus: effectiveVisibility,
        entitlementState: entitlementState,
        entitlementUiResolution: EntitlementUiResolution.resolved,
        savedArchiveAccessMode: SavedArchiveAccessMode.fullAccess,
        isUnlocked: true,
        isLockedForFreeUser: false,
        isEarlyAccessPeriodActive: false,
        hasEarlyAccessExpired: true,
        showCountdown: false,
        showPaywallCta: false,
        showAdsInsideFeature: false,
        remainingDays: 0,
        remainingHours: 0,
        isLessThan24HoursRemaining: false,
        freeUnlockDateUtc: unlockDateUtc,
        evaluatedAtUtc: evaluatedAtUtc,
      );
    }

    // Rule 3: Inside the 90-day early-access window (totalSecondsRemaining > 0).
    final isLessThan24h = totalSecondsRemaining < 86400;
    final remainingDays = (totalSecondsRemaining / 86400.0).ceil().clamp(
      1,
      feature.earlyAccessDurationDays,
    );
    final remainingHours = (totalSecondsRemaining / 3600.0).ceil().clamp(
      1,
      feature.earlyAccessDurationDays * 24,
    );

    switch (entitlementState) {
      case PremiumEntitlementState.premium:
        return FeatureAccessEvaluation(
          feature: feature,
          availabilityStatus:
              FeatureAvailabilityStatus.availableViaPremiumEarlyAccess,
          visibilityStatus: effectiveVisibility,
          entitlementState: entitlementState,
          entitlementUiResolution: EntitlementUiResolution.resolved,
          savedArchiveAccessMode: SavedArchiveAccessMode.fullAccess,
          isUnlocked: true,
          isLockedForFreeUser: false,
          isEarlyAccessPeriodActive: true,
          hasEarlyAccessExpired: false,
          showCountdown: false,
          showPaywallCta: false,
          showAdsInsideFeature: false,
          remainingDays: remainingDays,
          remainingHours: remainingHours,
          isLessThan24HoursRemaining: isLessThan24h,
          freeUnlockDateUtc: unlockDateUtc,
          evaluatedAtUtc: evaluatedAtUtc,
        );

      case PremiumEntitlementState.free:
        return FeatureAccessEvaluation(
          feature: feature,
          availabilityStatus:
              FeatureAvailabilityStatus.premiumEarlyAccessLocked,
          visibilityStatus: effectiveVisibility,
          entitlementState: entitlementState,
          entitlementUiResolution: EntitlementUiResolution.resolved,
          savedArchiveAccessMode: SavedArchiveAccessMode.readOnlyPreserved,
          isUnlocked: false,
          isLockedForFreeUser: true,
          isEarlyAccessPeriodActive: true,
          hasEarlyAccessExpired: false,
          showCountdown: true,
          showPaywallCta: true,
          showAdsInsideFeature: false,
          remainingDays: remainingDays,
          remainingHours: remainingHours,
          isLessThan24HoursRemaining: isLessThan24h,
          freeUnlockDateUtc: unlockDateUtc,
          evaluatedAtUtc: evaluatedAtUtc,
        );

      case PremiumEntitlementState.unknown:
      case PremiumEntitlementState.loading:
        return FeatureAccessEvaluation(
          feature: feature,
          availabilityStatus: FeatureAvailabilityStatus.entitlementUnknown,
          visibilityStatus: effectiveVisibility,
          entitlementState: entitlementState,
          entitlementUiResolution: EntitlementUiResolution.loading,
          savedArchiveAccessMode: SavedArchiveAccessMode.readOnlyPreserved,
          isUnlocked: false,
          isLockedForFreeUser: false,
          isEarlyAccessPeriodActive: true,
          hasEarlyAccessExpired: false,
          showCountdown: false,
          showPaywallCta: false,
          showAdsInsideFeature: false,
          remainingDays: remainingDays,
          remainingHours: remainingHours,
          isLessThan24HoursRemaining: isLessThan24h,
          freeUnlockDateUtc: unlockDateUtc,
          evaluatedAtUtc: evaluatedAtUtc,
        );

      case PremiumEntitlementState.error:
        return FeatureAccessEvaluation(
          feature: feature,
          availabilityStatus: FeatureAvailabilityStatus.entitlementUnknown,
          visibilityStatus: effectiveVisibility,
          entitlementState: entitlementState,
          entitlementUiResolution: EntitlementUiResolution.error,
          savedArchiveAccessMode: SavedArchiveAccessMode.readOnlyPreserved,
          isUnlocked: false,
          isLockedForFreeUser: false,
          isEarlyAccessPeriodActive: true,
          hasEarlyAccessExpired: false,
          showCountdown: false,
          showPaywallCta: false,
          showAdsInsideFeature: false,
          remainingDays: remainingDays,
          remainingHours: remainingHours,
          isLessThan24HoursRemaining: isLessThan24h,
          freeUnlockDateUtc: unlockDateUtc,
          evaluatedAtUtc: evaluatedAtUtc,
        );
    }
  }
}
