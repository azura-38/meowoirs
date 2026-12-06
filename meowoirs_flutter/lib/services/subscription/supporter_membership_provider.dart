import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/early_access/early_access_engine.dart';
import '../../domain/early_access/feature_access_metadata.dart';
import '../../domain/early_access/feature_registry.dart';
import 'supporter_membership_models.dart';
import 'supporter_membership_service.dart';

/// Provider for the centralized [EarlyAccessEngine].
/// Can be overridden in tests with a deterministic clock.
final earlyAccessEngineProvider = Provider<EarlyAccessEngine>((ref) {
  return const EarlyAccessEngine();
});

/// Provider for [SupporterMembershipService] singleton or test override.
final supporterMembershipServiceProvider =
    ChangeNotifierProvider<SupporterMembershipService>((ref) {
  return SupporterMembershipService.instance;
});

/// Reactive provider exposing the current [SupporterMembershipState].
final supporterMembershipStateProvider =
    Provider<SupporterMembershipState>((ref) {
  final service = ref.watch(supporterMembershipServiceProvider);
  return service.state;
});

/// Reactive boolean provider indicating whether the user holds an active
/// Supporter Pack (`premium`) entitlement.
final isActiveSupporterProvider = Provider<bool>((ref) {
  final state = ref.watch(supporterMembershipStateProvider);
  return state.isActiveSupporter;
});

/// Centralized reactive provider evaluating Collage access via the 90-day
/// early-access engine.
final collageAccessEvaluationProvider =
    Provider<FeatureAccessEvaluation>((ref) {
  final engine = ref.watch(earlyAccessEngineProvider);
  final isSupporter = ref.watch(isActiveSupporterProvider);
  return engine.evaluate(
    feature: MeowoirsFeatureRegistry.collage,
    hasActiveSupporterEntitlement: isSupporter,
  );
});
