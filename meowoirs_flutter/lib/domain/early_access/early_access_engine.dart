import '../../services/ads/ad_entitlement_state.dart';
import 'feature_access_metadata.dart';

/// UTC clock provider function type for deterministic domain evaluation tests.
typedef UtcClock = DateTime Function();

/// Pure domain engine evaluating release-based access status for Meowoirs
/// features using UTC arithmetic and fail-closed [PremiumEntitlementState]
/// rules.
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
  /// - When the official release timestamp is unset/inactive:
  ///   - Features with `allowPremiumBeforeReleaseCountdown == true` (such as
  ///     implemented Memory Collage) unlock immediately for confirmed `premium`
  ///     users while keeping the public countdown INACTIVE and failing closed
  ///     for `free`, `unknown`, `loading`, and `error` users.
  ///   - Unbuilt roadmap features stay in `comingSoon` for all states.
  /// - Inside the official release window (`release + duration`):
  ///   - `premium` -> unlocked immediately, countdown hidden.
  ///   - `free` -> locked preview with active UTC countdown and `/premium` CTA.
  ///   - `unknown` / `loading` / `error` -> fail closed without granting Premium
  ///     access while preserving previously saved items read-only.
  /// - Once `freeUnlockDateUtc` is reached -> unlocked for everyone.
  FeatureAccessEvaluation evaluate({
    required EarlyAccessFeatureMetadata feature,
    required PremiumEntitlementState entitlementState,
    DateTime? atTime,
  }) {
    final evaluatedAtUtc = (atTime ?? nowUtc()).toUtc();
    final normalizedLaunch = feature.normalizedLaunchDateUtc;
    final unlockDateUtc = feature.freeUnlockDateUtc;

    final effectiveVisibility =
        feature.visibilityStatus == FeatureVisibilityStatus.hidden
        ? FeatureVisibilityStatus.hidden
        : FeatureVisibilityStatus.visible;

    // Rule 1: Official release countdown is not yet activated or timestamp is unset.
    if (!feature.isActivatedInRelease ||
        normalizedLaunch == null ||
        unlockDateUtc == null) {
      if (!feature.allowPremiumBeforeReleaseCountdown) {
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
          freeUnlockDateUtc: null,
          evaluatedAtUtc: evaluatedAtUtc,
          isCountdownActive: false,
        );
      }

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
            isEarlyAccessPeriodActive: false,
            hasEarlyAccessExpired: false,
            showCountdown: false,
            showPaywallCta: false,
            showAdsInsideFeature: false,
            remainingDays: 0,
            remainingHours: 0,
            isLessThan24HoursRemaining: false,
            freeUnlockDateUtc: null,
            evaluatedAtUtc: evaluatedAtUtc,
            isCountdownActive: false,
          );

        case PremiumEntitlementState.free:
          return FeatureAccessEvaluation(
            feature: feature,
            availabilityStatus: FeatureAvailabilityStatus.comingSoon,
            visibilityStatus: effectiveVisibility,
            entitlementState: entitlementState,
            entitlementUiResolution: EntitlementUiResolution.resolved,
            savedArchiveAccessMode: SavedArchiveAccessMode.readOnlyPreserved,
            isUnlocked: false,
            isLockedForFreeUser: true,
            isEarlyAccessPeriodActive: false,
            hasEarlyAccessExpired: false,
            showCountdown: false,
            showPaywallCta: true,
            showAdsInsideFeature: false,
            remainingDays: 0,
            remainingHours: 0,
            isLessThan24HoursRemaining: false,
            freeUnlockDateUtc: null,
            evaluatedAtUtc: evaluatedAtUtc,
            isCountdownActive: false,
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
            isEarlyAccessPeriodActive: false,
            hasEarlyAccessExpired: false,
            showCountdown: false,
            showPaywallCta: false,
            showAdsInsideFeature: false,
            remainingDays: 0,
            remainingHours: 0,
            isLessThan24HoursRemaining: false,
            freeUnlockDateUtc: null,
            evaluatedAtUtc: evaluatedAtUtc,
            isCountdownActive: false,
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
            isEarlyAccessPeriodActive: false,
            hasEarlyAccessExpired: false,
            showCountdown: false,
            showPaywallCta: false,
            showAdsInsideFeature: false,
            remainingDays: 0,
            remainingHours: 0,
            isLessThan24HoursRemaining: false,
            freeUnlockDateUtc: null,
            evaluatedAtUtc: evaluatedAtUtc,
            isCountdownActive: false,
          );
      }
    }

    // Clamp pre-launch timestamps so remaining countdown does not exceed
    // the configured access duration.
    final effectiveNowUtc = evaluatedAtUtc.isBefore(normalizedLaunch)
        ? normalizedLaunch
        : evaluatedAtUtc;

    final diff = unlockDateUtc.difference(effectiveNowUtc);
    final totalSecondsRemaining = diff.inSeconds;

    // Rule 2: Official unlock duration expired (or early-access disabled) ->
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
        isCountdownActive: false,
      );
    }

    // Rule 3: Inside the release early-access window (totalSecondsRemaining > 0).
    final duration = feature.effectiveEarlyAccessDuration;
    final maxDaysCeil = (duration.inSeconds / 86400.0).ceil().clamp(1, 3650);
    final maxHoursCeil = (duration.inSeconds / 3600.0).ceil().clamp(1, 87600);
    final isLessThan24h = totalSecondsRemaining < 86400;
    final remainingDays = (totalSecondsRemaining / 86400.0).ceil().clamp(
      1,
      maxDaysCeil,
    );
    final remainingHours = (totalSecondsRemaining / 3600.0).ceil().clamp(
      1,
      maxHoursCeil,
    );

    final countdownDays = diff.inDays;
    final countdownHours = diff.inHours % 24;
    final rawMinutes = diff.inMinutes % 60;
    final countdownMinutes =
        (countdownDays == 0 && countdownHours == 0 && rawMinutes == 0)
        ? 1
        : rawMinutes;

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
          countdownDays: countdownDays,
          countdownHours: countdownHours,
          countdownMinutes: countdownMinutes,
          isCountdownActive: true,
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
          countdownDays: countdownDays,
          countdownHours: countdownHours,
          countdownMinutes: countdownMinutes,
          isCountdownActive: true,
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
          countdownDays: countdownDays,
          countdownHours: countdownHours,
          countdownMinutes: countdownMinutes,
          isCountdownActive: true,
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
          countdownDays: countdownDays,
          countdownHours: countdownHours,
          countdownMinutes: countdownMinutes,
          isCountdownActive: true,
        );
    }
  }
}
