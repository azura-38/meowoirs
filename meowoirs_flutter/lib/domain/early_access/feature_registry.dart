import 'package:flutter/material.dart';
import '../../core/localization/app_localizations.dart';
import 'early_access_engine.dart';
import 'feature_access_metadata.dart';

/// Canonical registry of all Meowoirs features governed by the 90-day
/// early-access system and product roadmap.
///
/// Only `collage` is activated in the December 9, 2026 release (`isActivatedInRelease: true`).
/// Future roadmap features are registered in the same typed registry so enabling them
/// in future releases requires only setting `isActivatedInRelease: true` and `launchDateUtc`.
class MeowoirsFeatureRegistry {
  MeowoirsFeatureRegistry._();

  /// Canonical Collage launch date: December 9, 2026 (00:00:00 UTC).
  /// Free unlock date (`launchDateUtc + 90 days`): March 9, 2027 (00:00:00 UTC).
  static final DateTime collageLaunchDateUtc = DateTime.utc(2026, 12, 9);

  static const String collageFeatureId = 'collage';

  /// Canonical Collage feature metadata.
  static final EarlyAccessFeatureMetadata collage = EarlyAccessFeatureMetadata(
    featureId: collageFeatureId,
    displayName: 'Collage',
    description: 'Create beautiful collections of your favorite moments.',
    launchDateUtc: collageLaunchDateUtc,
    earlyAccessDurationDays: 90,
    supporterEarlyAccessEnabled: true,
    isActivatedInRelease: true,
    visibilityStatus: FeatureVisibilityStatus.visible,
    icon: Icons.collections_rounded,
    routePath: '/collage',
  );

  /// Returns all registered features with localized titles and descriptions.
  static List<EarlyAccessFeatureMetadata> buildLocalizedRegistry(
    AppLocalizations l10n,
  ) {
    return [
      EarlyAccessFeatureMetadata(
        featureId: collageFeatureId,
        displayName: l10n.comingSoonFeature1Title,
        description: l10n.comingSoonFeature1Desc,
        launchDateUtc: collageLaunchDateUtc,
        earlyAccessDurationDays: 90,
        supporterEarlyAccessEnabled: true,
        isActivatedInRelease: true,
        visibilityStatus: FeatureVisibilityStatus.visible,
        icon: Icons.collections_rounded,
        routePath: '/collage',
      ),
      EarlyAccessFeatureMetadata(
        featureId: 'cat_timeline',
        displayName: l10n.comingSoonFeature2Title,
        description: l10n.comingSoonFeature2Desc,
        launchDateUtc: DateTime.utc(2027, 3, 15),
        earlyAccessDurationDays: 90,
        supporterEarlyAccessEnabled: true,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        icon: Icons.timeline_rounded,
      ),
      EarlyAccessFeatureMetadata(
        featureId: 'on_this_day',
        displayName: l10n.comingSoonFeature3Title,
        description: l10n.comingSoonFeature3Desc,
        launchDateUtc: DateTime.utc(2027, 4, 15),
        earlyAccessDurationDays: 90,
        supporterEarlyAccessEnabled: true,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        icon: Icons.today_rounded,
      ),
      EarlyAccessFeatureMetadata(
        featureId: 'our_story',
        displayName: l10n.comingSoonFeature4Title,
        description: l10n.comingSoonFeature4Desc,
        launchDateUtc: DateTime.utc(2027, 5, 15),
        earlyAccessDurationDays: 90,
        supporterEarlyAccessEnabled: true,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        icon: Icons.menu_book_rounded,
      ),
      EarlyAccessFeatureMetadata(
        featureId: 'memory_reminders',
        displayName: l10n.comingSoonFeature5Title,
        description: l10n.comingSoonFeature5Desc,
        launchDateUtc: DateTime.utc(2027, 6, 15),
        earlyAccessDurationDays: 90,
        supporterEarlyAccessEnabled: true,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        icon: Icons.notifications_none_rounded,
      ),
      EarlyAccessFeatureMetadata(
        featureId: 'archive_improvements',
        displayName: l10n.comingSoonFeature6Title,
        description: l10n.comingSoonFeature6Desc,
        launchDateUtc: DateTime.utc(2027, 7, 15),
        earlyAccessDurationDays: 90,
        supporterEarlyAccessEnabled: true,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        icon: Icons.manage_search_rounded,
      ),
      EarlyAccessFeatureMetadata(
        featureId: 'shareable_memory_designs',
        displayName: l10n.comingSoonFeature7Title,
        description: l10n.comingSoonFeature7Desc,
        launchDateUtc: DateTime.utc(2027, 8, 15),
        earlyAccessDurationDays: 90,
        supporterEarlyAccessEnabled: true,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        icon: Icons.share_rounded,
      ),
      EarlyAccessFeatureMetadata(
        featureId: 'personal_archive_tools',
        displayName: l10n.comingSoonFeature8Title,
        description: l10n.comingSoonFeature8Desc,
        launchDateUtc: DateTime.utc(2027, 9, 15),
        earlyAccessDurationDays: 90,
        supporterEarlyAccessEnabled: true,
        isActivatedInRelease: false,
        visibilityStatus: FeatureVisibilityStatus.comingSoonRoadmap,
        icon: Icons.folder_special_rounded,
      ),
    ];
  }

  /// Evaluates all registered features using a single centralized [EarlyAccessEngine].
  static List<FeatureAccessEvaluation> evaluateAll({
    required AppLocalizations l10n,
    required EarlyAccessEngine engine,
    required bool hasActiveSupporterEntitlement,
    DateTime? atTime,
  }) {
    final items = buildLocalizedRegistry(l10n);
    return items
        .map(
          (feature) => engine.evaluate(
            feature: feature,
            hasActiveSupporterEntitlement: hasActiveSupporterEntitlement,
            atTime: atTime,
          ),
        )
        .toList(growable: false);
  }
}
