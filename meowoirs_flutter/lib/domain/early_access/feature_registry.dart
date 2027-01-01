import 'collage_release_config.dart';
import 'feature_access_metadata.dart';

/// Single centralized configuration & registry for Meowoirs features governed
/// by the official release-based access domain.
///
/// For Memory Collage, [CollageReleaseConfig.collageReleaseTimestampUtc] remains
/// `null` until explicit project-owner approval so the 90-day + 12-hour public
/// unlock countdown remains inactive during development and testing.
class MeowoirsFeatureRegistry {
  MeowoirsFeatureRegistry._();

  /// Canonical paywall route pointing to existing `PremiumPaywallScreen`.
  static const String premiumPaywallRoutePath = '/premium';

  /// Canonical Memory Collage feature identifier aligned with Coming Soon UI.
  static const String collageFeatureId = 'memory_collage';

  /// Route path for the Memory Collage feature.
  static const String collageRoutePath = '/collage';

  /// Legacy whole-day default kept for roadmap items.
  static const int defaultEarlyAccessDurationDays = 90;

  /// Canonical Memory Collage countdown duration (`90 days + 12 hours`).
  static const Duration defaultCollageAccessDuration =
      CollageReleaseConfig.collageAccessDuration;

  /// Single source of truth for the official Memory Collage release timestamp
  /// (UTC). Remains `null` until explicit project-owner release approval.
  static DateTime? get collageLaunchDateUtc =>
      CollageReleaseConfig.collageReleaseTimestampUtc;

  /// Whether the official Memory Collage release countdown is activated.
  static bool get isCollageActivatedInRelease =>
      CollageReleaseConfig.isCountdownActivated;

  /// Builds the canonical [EarlyAccessFeatureMetadata] for Memory Collage,
  /// allowing deterministic overrides in tests or future release activation.
  static EarlyAccessFeatureMetadata collageFeature({
    DateTime? launchDateUtc,
    bool? isActivatedInRelease,
    int earlyAccessDurationDays = defaultEarlyAccessDurationDays,
    Duration? earlyAccessDuration,
    bool premiumEarlyAccessEnabled = true,
    bool allowPremiumBeforeReleaseCountdown = true,
  }) {
    final effectiveLaunchDate = launchDateUtc ?? collageLaunchDateUtc;
    final effectiveActivated =
        isActivatedInRelease ??
        (launchDateUtc != null ? false : isCollageActivatedInRelease);
    final resolvedDuration =
        earlyAccessDuration ??
        (earlyAccessDurationDays != defaultEarlyAccessDurationDays
            ? Duration(days: earlyAccessDurationDays)
            : defaultCollageAccessDuration);

    return EarlyAccessFeatureMetadata(
      featureId: collageFeatureId,
      launchDateUtc: effectiveLaunchDate,
      earlyAccessDurationDays: earlyAccessDurationDays,
      earlyAccessDuration: resolvedDuration,
      premiumEarlyAccessEnabled: premiumEarlyAccessEnabled,
      isActivatedInRelease: effectiveActivated,
      allowPremiumBeforeReleaseCountdown: allowPremiumBeforeReleaseCountdown,
      visibilityStatus: FeatureVisibilityStatus.visible,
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
