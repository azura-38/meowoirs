import 'feature_access_metadata.dart';

/// Single centralized configuration & registry for Meowoirs features governed
/// by the 90-day Premium early-access domain.
///
/// Actual UTC launch dates remain `null` until release approval so unfinalized
/// launch schedules stay safely in [FeatureAvailabilityStatus.comingSoon].
class MeowoirsFeatureRegistry {
  MeowoirsFeatureRegistry._();

  /// Canonical paywall route pointing to existing `PremiumPaywallScreen`.
  static const String premiumPaywallRoutePath = '/premium';

  /// Canonical Memory Collage feature identifier aligned with Coming Soon UI.
  static const String collageFeatureId = 'memory_collage';

  /// Planned route path for the Memory Collage feature.
  static const String collageRoutePath = '/collage';

  /// Standard early-access duration in UTC calendar days.
  static const int defaultEarlyAccessDurationDays = 90;

  /// Single source of truth for the Memory Collage launch date (UTC).
  /// Intentionally `null` until Phase 3.1 release approval.
  static final DateTime? collageLaunchDateUtc = null;

  /// Whether Memory Collage is activated in the current release build.
  static const bool isCollageActivatedInRelease = false;

  /// Builds the canonical [EarlyAccessFeatureMetadata] for Memory Collage,
  /// allowing deterministic overrides in tests or future configuration steps.
  static EarlyAccessFeatureMetadata collageFeature({
    DateTime? launchDateUtc,
    bool? isActivatedInRelease,
    int earlyAccessDurationDays = defaultEarlyAccessDurationDays,
    bool premiumEarlyAccessEnabled = true,
  }) {
    final effectiveLaunchDate = launchDateUtc ?? collageLaunchDateUtc;
    final effectiveActivated =
        isActivatedInRelease ?? isCollageActivatedInRelease;
    final effectiveVisibility =
        effectiveActivated && effectiveLaunchDate != null
        ? FeatureVisibilityStatus.visible
        : FeatureVisibilityStatus.comingSoonRoadmap;

    return EarlyAccessFeatureMetadata(
      featureId: collageFeatureId,
      launchDateUtc: effectiveLaunchDate,
      earlyAccessDurationDays: earlyAccessDurationDays,
      premiumEarlyAccessEnabled: premiumEarlyAccessEnabled,
      isActivatedInRelease: effectiveActivated,
      visibilityStatus: effectiveVisibility,
      routePath: collageRoutePath,
      paywallRoutePath: premiumPaywallRoutePath,
    );
  }

  /// Returns all registered roadmap features from this single source of truth.
  static List<EarlyAccessFeatureMetadata> allFeatures({
    EarlyAccessFeatureMetadata? collageOverride,
  }) {
    return List<EarlyAccessFeatureMetadata>.unmodifiable([
      collageOverride ?? collageFeature(),
      const EarlyAccessFeatureMetadata(
        featureId: 'cat_timeline',
        launchDateUtc: null,
        earlyAccessDurationDays: defaultEarlyAccessDurationDays,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        paywallRoutePath: premiumPaywallRoutePath,
      ),
      const EarlyAccessFeatureMetadata(
        featureId: 'on_this_day',
        launchDateUtc: null,
        earlyAccessDurationDays: defaultEarlyAccessDurationDays,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        paywallRoutePath: premiumPaywallRoutePath,
      ),
      const EarlyAccessFeatureMetadata(
        featureId: 'our_story',
        launchDateUtc: null,
        earlyAccessDurationDays: defaultEarlyAccessDurationDays,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        paywallRoutePath: premiumPaywallRoutePath,
      ),
      const EarlyAccessFeatureMetadata(
        featureId: 'memory_reminders',
        launchDateUtc: null,
        earlyAccessDurationDays: defaultEarlyAccessDurationDays,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        paywallRoutePath: premiumPaywallRoutePath,
      ),
      const EarlyAccessFeatureMetadata(
        featureId: 'archive_improvements',
        launchDateUtc: null,
        earlyAccessDurationDays: defaultEarlyAccessDurationDays,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        paywallRoutePath: premiumPaywallRoutePath,
      ),
      const EarlyAccessFeatureMetadata(
        featureId: 'shareable_memory_designs',
        launchDateUtc: null,
        earlyAccessDurationDays: defaultEarlyAccessDurationDays,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        paywallRoutePath: premiumPaywallRoutePath,
      ),
      const EarlyAccessFeatureMetadata(
        featureId: 'personal_archive_tools',
        launchDateUtc: null,
        earlyAccessDurationDays: defaultEarlyAccessDurationDays,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        paywallRoutePath: premiumPaywallRoutePath,
      ),
    ]);
  }

  /// Looks up a feature by [featureId], or returns `null` if unregistered.
  static EarlyAccessFeatureMetadata? byId(
    String featureId, {
    EarlyAccessFeatureMetadata? collageOverride,
  }) {
    for (final feature in allFeatures(collageOverride: collageOverride)) {
      if (feature.featureId == featureId) {
        return feature;
      }
    }
    return null;
  }
}
