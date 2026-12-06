import 'feature_access_metadata.dart';

/// Centralized 90-day early-access evaluation engine for Meowoirs.
///
/// ### Launch-Date Timezone & Offline Clock Policy
/// - Canonical launch dates (`launchDateUtc`) and calculated unlock dates
///   (`freeUnlockDateUtc = launchDateUtc + 90 calendar days`) are anchored in UTC
///   midnight (`00:00:00Z`).
/// - Incoming evaluation timestamps are converted to UTC via `.toUtc()` so that
///   device timezone changes, Daylight Saving Time transitions, month boundaries,
///   year boundaries, and leap years never produce inconsistent unlock dates or
///   off-by-one errors across screens.
/// - Because Meowoirs is strictly offline-first with no cloud backend or remote
///   time server, evaluation uses the device clock via [clock] (recalculated on
///   app startup, app resume, entitlement change, and screen activation rather
///   than relying on a background timer). A user who manually alters their
///   system clock offline affects only their local device state.
class EarlyAccessEngine {
  const EarlyAccessEngine({
    DateTime Function()? clock,
  }) : _clock = clock;

  final DateTime Function()? _clock;

  /// Returns the current UTC timestamp from the injected clock or system clock.
  DateTime nowUtc() {
    final raw = _clock != null ? _clock() : DateTime.now();
    return raw.toUtc();
  }

  /// Evaluates access and countdown state for [feature] given
  /// [hasActiveSupporterEntitlement] and an optional [atTime] override.
  FeatureAccessEvaluation evaluate({
    required EarlyAccessFeatureMetadata feature,
    required bool hasActiveSupporterEntitlement,
    DateTime? atTime,
  }) {
    final evaluatedAtUtc = (atTime ?? nowUtc()).toUtc();
    final unlockDateUtc = feature.freeUnlockDateUtc;

    // 1. Unactivated roadmap features remain in `comingSoon` status.
    if (!feature.isActivatedInRelease) {
      return FeatureAccessEvaluation(
        feature: feature,
        availabilityStatus: FeatureAvailabilityStatus.comingSoon,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        isUnlocked: false,
        isLockedForFreeUser: false,
        isEarlyAccessPeriodActive: false,
        hasEarlyAccessExpired: false,
        showCountdown: false,
        showAdsInsideFeature: false,
        remainingDays: 0,
        remainingHours: 0,
        isLessThan24HoursRemaining: false,
        freeUnlockDateUtc: unlockDateUtc,
        evaluatedAtUtc: evaluatedAtUtc,
      );
    }

    // 2. Calculate exact time remaining until `freeUnlockDateUtc`.
    // Prior to launchDateUtc, remaining duration is capped at the full earlyAccessDurationDays
    // relative to launch, or measured directly to unlockDateUtc.
    final effectiveNowUtc = evaluatedAtUtc.isBefore(feature.launchDateUtc)
        ? feature.launchDateUtc
        : evaluatedAtUtc;

    final diff = unlockDateUtc.difference(effectiveNowUtc);
    final totalSecondsRemaining = diff.inSeconds;

    // RULE C & D (post-90 days): At zero remaining time or after unlockDateUtc,
    // the feature is permanently free and unlocked for everyone.
    if (!feature.supporterEarlyAccessEnabled || totalSecondsRemaining <= 0) {
      return FeatureAccessEvaluation(
        feature: feature,
        availabilityStatus: FeatureAvailabilityStatus.availableToEveryone,
        visibilityStatus: FeatureVisibilityStatus.visible,
        isUnlocked: true,
        isLockedForFreeUser: false,
        isEarlyAccessPeriodActive: false,
        hasEarlyAccessExpired: true,
        showCountdown: false,
        showAdsInsideFeature: false,
        remainingDays: 0,
        remainingHours: 0,
        isLessThan24HoursRemaining: false,
        freeUnlockDateUtc: unlockDateUtc,
        evaluatedAtUtc: evaluatedAtUtc,
      );
    }

    // Inside the 90-day early-access window (totalSecondsRemaining > 0)
    final isLessThan24h = totalSecondsRemaining < 86400;
    final remainingDays = (totalSecondsRemaining / 86400.0).ceil().clamp(
          1,
          feature.earlyAccessDurationDays,
        );
    final remainingHours = (totalSecondsRemaining / 3600.0).ceil().clamp(
          1,
          feature.earlyAccessDurationDays * 24,
        );

    // RULE A — Active Supporter during the first 90 days:
    // Immediate access, no countdown, no ads.
    if (hasActiveSupporterEntitlement) {
      return FeatureAccessEvaluation(
        feature: feature,
        availabilityStatus:
            FeatureAvailabilityStatus.availableViaSupporterEarlyAccess,
        visibilityStatus: FeatureVisibilityStatus.visible,
        isUnlocked: true,
        isLockedForFreeUser: false,
        isEarlyAccessPeriodActive: true,
        hasEarlyAccessExpired: false,
        showCountdown: false,
        showAdsInsideFeature: false,
        remainingDays: remainingDays,
        remainingHours: remainingHours,
        isLessThan24HoursRemaining: isLessThan24h,
        freeUnlockDateUtc: unlockDateUtc,
        evaluatedAtUtc: evaluatedAtUtc,
      );
    }

    // RULE B & RULE D (Expired Supporter inside 90-day window):
    // Feature is visible, shows early-access lock, exact remaining time,
    // free unlock date, and routes to Supporter Pack paywall.
    return FeatureAccessEvaluation(
      feature: feature,
      availabilityStatus: FeatureAvailabilityStatus.supporterEarlyAccessLocked,
      visibilityStatus: FeatureVisibilityStatus.visible,
      isUnlocked: false,
      isLockedForFreeUser: true,
      isEarlyAccessPeriodActive: true,
      hasEarlyAccessExpired: false,
      showCountdown: true,
      showAdsInsideFeature: false,
      remainingDays: remainingDays,
      remainingHours: remainingHours,
      isLessThan24HoursRemaining: isLessThan24h,
      freeUnlockDateUtc: unlockDateUtc,
      evaluatedAtUtc: evaluatedAtUtc,
    );
  }

  /// Formats a canonical UTC date (`YYYY-MM-DD`) for deterministic display.
  static String formatIsoDate(DateTime dateUtc) {
    final utc = dateUtc.toUtc();
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
