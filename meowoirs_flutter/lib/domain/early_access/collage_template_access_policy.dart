import 'package:flutter/foundation.dart' show immutable;

import '../../collage/models/collage_state.dart';
import '../../services/ads/ad_entitlement_state.dart';

/// Authoritative policy deciding which Collage Studio showcase designs are
/// editable by free users.
///
/// SECURITY INVARIANTS:
/// - Exactly [freeTemplateIds] designs (10) are editable without Premium.
/// - Only a RevenueCat-confirmed `premium` entitlement unlocks the rest.
/// - `unknown`, `loading`, and `error` entitlement states fail CLOSED: they
///   are treated exactly like `free` and never grant premium-only designs.
/// - This policy is enforced OUTSIDE the UI as well: the Collage editor entry
///   point re-validates any prebuilt showcase state, so a locked design cannot
///   be opened by pushing a route with a serialized premium template state.
@immutable
class CollageTemplateAccessPolicy {
  const CollageTemplateAccessPolicy._();

  /// Prefix used by [EditorialTemplate.buildSampleState] state ids.
  static const String showcaseStateIdPrefix = 'showcase-';

  /// The exactly-ten editorial designs free users may preview, open, and edit.
  ///
  /// Chosen to span all six style families (Editorial, Luxury, Story, Film,
  /// Minimal, Travel) and the widest variety of layouts: vertical story reel,
  /// instant-print memories, memory-board scrapbook, pet-magazine bento,
  /// scrapbook journal, minimal grid, magazine asymmetry, luxury grid,
  /// photo-booth strips, and a travel postcard.
  static const Set<String> freeTemplateIds = <String>{
    'linen-monograph', // Editorial · magazine asymmetry
    'milan-lookbook', // Editorial · pet-magazine bento
    'monaco-champagne', // Luxury · 2x3 showcase grid
    'kyoto-instant-prints', // Story · instant-print memories
    'autumn-scrapbook', // Story · scrapbook journal
    'meadow-story-strip', // Story · vertical story reel
    'seoul-quad-strip', // Film · photo-booth strips
    'oslo-alabaster', // Minimal · minimal grid
    'amalfi-postcard', // Travel · postcard diptych
    'bosphorus-sunset', // Travel · memory-board scrapbook
  };

  /// Number of free interactive designs guaranteed by this policy.
  static int get freeTemplateCount => freeTemplateIds.length;

  /// Whether [templateId] is one of the always-editable free designs.
  static bool isFreeTemplate(String templateId) =>
      freeTemplateIds.contains(templateId);

  /// Whether the user may edit the design identified by [templateId].
  ///
  /// Premium users can edit every design. Every non-premium resolution
  /// (`free`, `unknown`, `loading`, `error`) is limited to the free set.
  static bool canEditTemplate({
    required String templateId,
    required PremiumEntitlementState entitlementState,
  }) {
    if (entitlementState == PremiumEntitlementState.premium) {
      return true;
    }
    return isFreeTemplate(templateId);
  }

  /// Extracts the catalog template id from a showcase state id
  /// (`'showcase-<templateId>'`), or `null` when [stateId] is not a
  /// showcase state.
  static String? extractShowcaseTemplateId(String stateId) {
    if (!stateId.startsWith(showcaseStateIdPrefix)) return null;
    final templateId = stateId.substring(showcaseStateIdPrefix.length);
    return templateId.isEmpty ? null : templateId;
  }

  /// Whether a deserialized prebuilt [state] may be opened in the editor by a
  /// user with [entitlementState].
  ///
  /// Non-showcase states (user projects, fresh defaults) are always allowed —
  /// they are governed by the release/entitlement access gates instead.
  static bool canOpenShowcaseState({
    required CollageState state,
    required PremiumEntitlementState entitlementState,
  }) {
    final templateId = extractShowcaseTemplateId(state.id);
    if (templateId == null) return true;
    return canEditTemplate(
      templateId: templateId,
      entitlementState: entitlementState,
    );
  }
}
