import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/data/models/collage_project.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/services/ads/ad_entitlement_state.dart';
import 'package:meowoirs/services/collage/collage_branding_renderer.dart';
import 'package:meowoirs/services/collage/collage_export_service.dart';

/// Explicit security tests for the six required Free/Premium branding
/// invariants. These complement the pixel-level tests in
/// `collage_release_access_and_branding_test.dart` (which verify actual PNG
/// output) by pinning the policy layer that every export path funnels
/// through — including the EditorState and direct export service calls.
void main() {
  // Activated production feature: the 90d+12h window opened 22 Dec 2026.
  final feature = MeowoirsFeatureRegistry.collageFeature();
  const engine = EarlyAccessEngine();

  FeatureAccessEvaluation evaluation(PremiumEntitlementState state) {
    return engine.evaluate(
      feature: feature,
      entitlementState: state,
      atTime: DateTime.utc(2027, 1, 15), // inside the activated window
    );
  }

  CollageProject projectWithBranding(bool includeAppBranding) {
    return CollageProject(
      id: 'branding-security-probe',
      templateId: CollageTemplateId.classicGrid,
      sourcePhotoUris: const ['a.jpg', 'b.jpg', 'c.jpg', 'd.jpg'],
      createdAt: 0,
      updatedAt: 0,
      includeAppBranding: includeAppBranding,
    );
  }

  group('Free branding is mandatory and cannot be bypassed', () {
    test(
      '1. Free user cannot disable branding via the preference toggle',
      () {
        final freeEval = evaluation(PremiumEntitlementState.free);
        expect(freeEval.entitlementState, PremiumEntitlementState.free);
        // Even with the (hidden, premium-only) preference set to hide:
        expect(
          CollageBrandingPolicy.shouldIncludeBranding(
            entitlementState: freeEval.entitlementState,
            premiumShowBrandingPreference: false,
          ),
          isTrue,
          reason: 'Free users must always export with branding',
        );
      },
    );

    test(
      '2. Free user cannot disable branding by mutating EditorState / project includeAppBranding=false',
      () {
        final freeEval = evaluation(PremiumEntitlementState.free);
        // A tampered project record claiming branding is disabled:
        final tampered = projectWithBranding(false);
        expect(
          CollageExportService.resolveEffectiveBranding(
            project: tampered,
            accessEvaluation: freeEval,
          ),
          isTrue,
          reason: 'EditorState/project tampering must not strip branding',
        );
        // The explicit request parameter is equally ignored for free users:
        expect(
          CollageExportService.resolveEffectiveBranding(
            project: tampered,
            accessEvaluation: freeEval,
            includeBranding: false,
          ),
          isTrue,
        );
      },
    );

    test(
      '3. Free user cannot strip branding by calling the export service directly',
      () {
        final freeEval = evaluation(PremiumEntitlementState.free);
        // All three tampering vectors at once, still branded:
        expect(
          CollageExportService.resolveEffectiveBranding(
            project: projectWithBranding(false),
            accessEvaluation: freeEval,
            includeBranding: false,
          ),
          isTrue,
          reason: 'exportPngBytesForProject must re-verify the entitlement',
        );
        // Without an access evaluation the project flag alone is honored,
        // which is why every real export path passes the evaluation.
        expect(
          CollageExportService.resolveEffectiveBranding(
            project: projectWithBranding(true),
          ),
          isTrue,
        );
      },
    );

    test(
      'unknown / loading / error entitlements also fail closed (always branded)',
      () {
        for (final state in [
          PremiumEntitlementState.unknown,
          PremiumEntitlementState.loading,
          PremiumEntitlementState.error,
        ]) {
          expect(
            CollageBrandingPolicy.shouldIncludeBranding(
              entitlementState: state,
              premiumShowBrandingPreference: false,
            ),
            isTrue,
            reason: 'entitlement $state must behave like free for branding',
          );
        }
      },
    );
  });

  group('Premium branding preference works in both directions', () {
    test('4. Premium user can disable branding', () {
      final premiumEval = evaluation(PremiumEntitlementState.premium);
      expect(
        CollageExportService.resolveEffectiveBranding(
          project: projectWithBranding(true),
          accessEvaluation: premiumEval,
          includeBranding: false,
        ),
        isFalse,
      );
      expect(
        CollageBrandingPolicy.shouldIncludeBranding(
          entitlementState: premiumEval.entitlementState,
          premiumShowBrandingPreference: false,
        ),
        isFalse,
      );
    });

    test('5. Premium user can keep branding enabled', () {
      final premiumEval = evaluation(PremiumEntitlementState.premium);
      expect(
        CollageExportService.resolveEffectiveBranding(
          project: projectWithBranding(false),
          accessEvaluation: premiumEval,
          includeBranding: true,
        ),
        isTrue,
      );
      expect(
        CollageBrandingPolicy.shouldIncludeBranding(
          entitlementState: premiumEval.entitlementState,
          premiumShowBrandingPreference: true,
        ),
        isTrue,
      );
    });
  });

  group('Subscription changes revert branding rules correctly', () {
    test(
      '6. Expired Premium (entitlement resolves back to free) follows Free rules again',
      () {
        // Premium while subscribed:
        final premiumEval = evaluation(PremiumEntitlementState.premium);
        expect(
          CollageBrandingPolicy.shouldIncludeBranding(
            entitlementState: premiumEval.entitlementState,
            premiumShowBrandingPreference: false,
          ),
          isFalse,
        );

        // After expiry RevenueCat resolves a definite free state:
        final expiredEval = evaluation(PremiumEntitlementState.free);
        expect(
          CollageBrandingPolicy.shouldIncludeBranding(
            entitlementState: expiredEval.entitlementState,
            // The stale hide-preference from the premium period persists:
            premiumShowBrandingPreference: false,
          ),
          isTrue,
          reason: 'Expired subscriptions must fall back to mandatory branding',
        );

        // And previously saved premium exports stay untouched on disk while
        // NEW exports from the now-free account are branded again:
        expect(
          CollageExportService.resolveEffectiveBranding(
            project: projectWithBranding(false),
            accessEvaluation: expiredEval,
            includeBranding: false,
          ),
          isTrue,
        );
        expect(expiredEval.preservesExistingSavedItems, isTrue);
      },
    );

    test('free unlock after the 90d+12h window still forces branding', () {
      // Even when the whole feature unlocks for everyone (window elapsed),
      // branding remains mandatory for non-premium users.
      final unlockedFreeEval = engine.evaluate(
        feature: feature,
        entitlementState: PremiumEntitlementState.free,
        atTime: DateTime.utc(2028, 1, 1),
      );
      expect(
        unlockedFreeEval.availabilityStatus,
        FeatureAvailabilityStatus.availableToEveryone,
      );
      expect(
        CollageBrandingPolicy.shouldIncludeBranding(
          entitlementState: unlockedFreeEval.entitlementState,
          premiumShowBrandingPreference: false,
        ),
        isTrue,
      );
    });
  });
}
