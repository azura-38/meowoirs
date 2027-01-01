import 'package:flutter/foundation.dart';

import '../../collage/models/collage_state.dart';
import '../../services/ads/ad_entitlement_state.dart';
import '../../services/collage/collage_branding_renderer.dart';
import 'collage_template_access_policy.dart';
import 'feature_access_metadata.dart';

/// Every discrete capability in the MEOWOIRS Collage Studio & Editor.
///
/// Used as the single source of truth across UI controls, canvas gestures,
/// [CollageController], [CollageRepository], and [CollageExportService] so
/// Free vs Premium enforcement never relies on hiding buttons alone.
enum CollageEditorFeature {
  // ── Free-allowed operations (the ONLY 2 edits permitted in Free mode) ──
  replacePhoto,
  removeText,

  // ── Premium-only operations (locked with lock icon -> /premium paywall) ─
  switchLayout,
  addLayout,
  changeTemplate,
  addText,
  editText,
  textFont,
  textSize,
  textStyle,
  photoFilters,
  photoEffects,
  photoTransform,
  photoCrop,
  photoDelete,
  addFreeformPhoto,
  backgroundControls,
  framesAndBorders,
  stickersAndDecorations,
  layerManagement,
  canvasAspectRatio,
  advancedExportOptions,
  brandingControl,
}

/// High-level editor permission tier resolved from RevenueCat's `premium`
/// entitlement.
enum CollageEditorAccessMode {
  /// Confirmed RevenueCat `premium` entitlement: full Collage Editor access
  /// with zero locked tools and optional branding toggle.
  premiumFull,

  /// Non-premium (definite `free` or fail-closed `unknown`/`loading`/`error`):
  /// ONLY `replacePhoto` and `removeText` are permitted; all other tools are
  /// locked and route to `/premium`, and MEOWOIRS branding is mandatory.
  freeLimited,
}

/// Immutable, centralized access policy for Collage Studio & Collage Editor.
///
/// Security invariants:
/// - Fail-closed: `unknown`, `loading`, and `error` entitlement states ALWAYS
///   resolve to [CollageEditorAccessMode.freeLimited] — never Premium.
/// - Free users may ONLY replace photos in existing photo slots and remove
///   existing sample text layers (cannot add or edit text).
/// - Free users can NEVER disable, remove, or bypass MEOWOIRS branding.
/// - Confirmed Premium users have unrestricted access to every editor tool
///   and may toggle MEOWOIRS branding on or off.
@immutable
class CollageEditorAccess {
  const CollageEditorAccess._({
    required this.entitlementState,
    required this.mode,
    this.accessEvaluation,
  });

  /// Constructs the authoritative policy from the live RevenueCat entitlement
  /// state and optional [FeatureAccessEvaluation].
  factory CollageEditorAccess.fromEvaluation({
    required PremiumEntitlementState entitlementState,
    FeatureAccessEvaluation? accessEvaluation,
  }) {
    final isConfirmedPremium =
        entitlementState == PremiumEntitlementState.premium;
    return CollageEditorAccess._(
      entitlementState: entitlementState,
      mode: isConfirmedPremium
          ? CollageEditorAccessMode.premiumFull
          : CollageEditorAccessMode.freeLimited,
      accessEvaluation: accessEvaluation,
    );
  }

  /// Convenience factory for confirmed Premium full-editor access.
  const CollageEditorAccess.full({this.accessEvaluation})
    : entitlementState = PremiumEntitlementState.premium,
      mode = CollageEditorAccessMode.premiumFull;

  /// Convenience factory for Free Limited Editor access (fail-closed default
  /// for non-premium states).
  const CollageEditorAccess.freeLimited({
    this.entitlementState = PremiumEntitlementState.free,
    this.accessEvaluation,
  }) : mode = CollageEditorAccessMode.freeLimited;

  /// Canonical RevenueCat entitlement state driving this policy.
  final PremiumEntitlementState entitlementState;

  /// Resolved editor permission mode.
  final CollageEditorAccessMode mode;

  /// Underlying 90d+12h UTC early-access evaluation (preserved for countdown
  /// and archive metadata).
  final FeatureAccessEvaluation? accessEvaluation;

  /// Features explicitly permitted in [CollageEditorAccessMode.freeLimited].
  static const Set<CollageEditorFeature> freeAllowedFeatures =
      <CollageEditorFeature>{
        CollageEditorFeature.replacePhoto,
        CollageEditorFeature.removeText,
      };

  /// Canonical route to the MEOWOIRS Premium Paywall screen.
  static const String premiumPaywallRoute = '/premium';

  bool get isPremium => mode == CollageEditorAccessMode.premiumFull;

  bool get isFreeLimited => mode == CollageEditorAccessMode.freeLimited;

  /// Whether [feature] is permitted under this policy.
  bool canUseFeature(CollageEditorFeature feature) {
    if (isPremium) return true;
    return freeAllowedFeatures.contains(feature);
  }

  /// Convenience inverse of [canUseFeature].
  bool isFeatureLocked(CollageEditorFeature feature) => !canUseFeature(feature);

  /// Whether the user may open/edit the showcase design [templateId].
  /// Preserves the 10-template Free allowlist in [CollageTemplateAccessPolicy].
  bool canOpenTemplate(String templateId) {
    return CollageTemplateAccessPolicy.canEditTemplate(
      templateId: templateId,
      entitlementState: entitlementState,
    );
  }

  /// Validates a deserialized [CollageState] before loading or saving so a
  /// Free user cannot smuggle a locked Premium showcase design by route/state.
  bool canOpenShowcaseState(CollageState state) {
    return CollageTemplateAccessPolicy.canOpenShowcaseState(
      state: state,
      entitlementState: entitlementState,
    );
  }

  /// Validates serialized `editorStateJson` at repository / export boundaries.
  /// Non-showcase user projects and allowlisted free templates pass; locked
  /// Premium showcase templates are rejected for non-premium users.
  bool canPersistOrExportStateJson(String? rawEditorStateJson) {
    if (isPremium) return true;
    final trimmed = rawEditorStateJson?.trim();
    if (trimmed == null || trimmed.isEmpty) return true;
    final loaded = CollageState.tryDeserialize(trimmed);
    if (loaded.state == null) return true;
    return canOpenShowcaseState(loaded.state!);
  }

  /// Only confirmed Premium users may toggle MEOWOIRS branding.
  bool get canModifyBranding => isPremium;

  /// Non-premium users MUST ALWAYS include MEOWOIRS branding on export.
  bool get mustIncludeBranding => !isPremium;

  /// Single authoritative branding resolution backed by [CollageBrandingPolicy].
  bool shouldIncludeBranding({required bool premiumShowBrandingPreference}) {
    return CollageBrandingPolicy.shouldIncludeBranding(
      entitlementState: entitlementState,
      premiumShowBrandingPreference: premiumShowBrandingPreference,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CollageEditorAccess &&
          runtimeType == other.runtimeType &&
          entitlementState == other.entitlementState &&
          mode == other.mode &&
          accessEvaluation == other.accessEvaluation;

  @override
  int get hashCode => Object.hash(entitlementState, mode, accessEvaluation);
}
