import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/ads/ad_entitlement_state.dart';
import '../../services/purchases/revenuecat_providers.dart';
import 'collage_access_policy.dart';
import 'early_access_engine.dart';
import 'feature_access_metadata.dart';
import 'feature_registry.dart';

/// Injectable UTC clock provider for deterministic early-access evaluation.
final earlyAccessClockProvider = Provider<UtcClock>((ref) {
  return () => DateTime.now().toUtc();
});

/// Pure domain engine provider backed by [earlyAccessClockProvider].
final earlyAccessEngineProvider = Provider<EarlyAccessEngine>((ref) {
  final clock = ref.watch(earlyAccessClockProvider);
  return EarlyAccessEngine(clock: clock);
});

/// Canonical metadata provider for the Memory Collage feature.
final collageFeatureMetadataProvider = Provider<EarlyAccessFeatureMetadata>((
  ref,
) {
  return MeowoirsFeatureRegistry.collageFeature();
});

/// Evaluates any registered [EarlyAccessFeatureMetadata] strictly against
/// [premiumEntitlementStateProvider] (fail-closed five-state resolution) rather
/// than the boolean `isPremiumProvider`.
final featureAccessEvaluationProvider =
    Provider.family<FeatureAccessEvaluation, EarlyAccessFeatureMetadata>((
      ref,
      feature,
    ) {
      final engine = ref.watch(earlyAccessEngineProvider);
      final entitlementState = ref.watch(premiumEntitlementStateProvider);
      return engine.evaluate(
        feature: feature,
        entitlementState: entitlementState,
      );
    });

/// Authoritative access evaluation snapshot for Memory Collage.
final collageAccessEvaluationProvider = Provider<FeatureAccessEvaluation>((
  ref,
) {
  final feature = ref.watch(collageFeatureMetadataProvider);
  return ref.watch(featureAccessEvaluationProvider(feature));
});

/// Canonical paywall route (`'/premium'`) when Memory Collage should direct a
/// definite free user to [PremiumPaywallScreen], or `null` otherwise.
final collagePaywallRouteProvider = Provider<String?>((ref) {
  return ref.watch(collageAccessEvaluationProvider).paywallRoutePath;
});

/// Centralized Free/Premium access policy for Collage Studio & Collage Editor.
///
/// Driven by RevenueCat's `premium` entitlement ([premiumEntitlementStateProvider])
/// and synchronized with [collageAccessEvaluationProvider]. Automatically
/// reacts whenever RevenueCat entitlement transitions (e.g., purchase, restore,
/// or subscription expiration).
final collageEditorAccessProvider = Provider<CollageEditorAccess>((ref) {
  final accessEval = ref.watch(collageAccessEvaluationProvider);
  final directEntitlement = ref.watch(premiumEntitlementStateProvider);
  final effectiveEntitlement =
      directEntitlement != PremiumEntitlementState.unknown
          ? directEntitlement
          : accessEval.entitlementState;
  return CollageEditorAccess.fromEvaluation(
    entitlementState: effectiveEntitlement,
    accessEvaluation: accessEval,
  );
});
