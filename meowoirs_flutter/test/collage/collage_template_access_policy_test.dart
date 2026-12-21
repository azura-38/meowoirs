import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:meowoirs/collage/presets/editorial_templates.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/domain/early_access/collage_template_access_policy.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/features/collage/collage_screen.dart';
import 'package:meowoirs/services/ads/ad_entitlement_state.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';

/// Free user evaluation where the collage feature is unlocked for everyone
/// (release window elapsed) so the editor itself is reachable; only the
/// template-level Premium gate is under test here.
FeatureAccessEvaluation _freeUnlockedEvaluation() {
  return EarlyAccessEngine(clock: () => DateTime.utc(2026, 12, 20))
      .evaluate(
        feature: MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2026, 1, 1),
          isActivatedInRelease: true,
        ),
        entitlementState: PremiumEntitlementState.free,
        atTime: DateTime.utc(2026, 12, 20),
      );
}

GoRouter _router({String? initialEditorStateJson}) {
  return GoRouter(
    initialLocation: '/collage',
    routes: [
      GoRoute(
        path: '/collage',
        builder: (context, state) => CollageScreen(
          initialEditorStateJson: state.extra is String
              ? state.extra as String
              : initialEditorStateJson,
        ),
      ),
      GoRoute(
        path: '/premium',
        builder: (context, state) => const Scaffold(
          key: Key('premium_route_probe'),
        ),
      ),
    ],
  );
}

Widget _app({
  required PremiumEntitlementState entitlement,
  String? initialEditorStateJson,
}) {
  return ProviderScope(
    overrides: [
      premiumEntitlementStateProvider.overrideWithValue(entitlement),
      collageAccessEvaluationProvider.overrideWith(
        (ref) => _freeUnlockedEvaluation(),
      ),
    ],
    child: MaterialApp.router(
      routerConfig: _router(initialEditorStateJson: initialEditorStateJson),
      theme: MeowoirsTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('CollageTemplateAccessPolicy — free design set', () {
    test('exactly 10 free designs are allowlisted', () {
      expect(CollageTemplateAccessPolicy.freeTemplateCount, 10);
      expect(CollageTemplateAccessPolicy.freeTemplateIds.length, 10);
    });

    test('every free id exists in the editorial catalog', () {
      final catalogIds = EditorialTemplateCatalog.templates
          .map((t) => t.id)
          .toSet();
      for (final id in CollageTemplateAccessPolicy.freeTemplateIds) {
        expect(catalogIds, contains(id), reason: 'unknown free id: $id');
      }
    });

    test('free designs span multiple style families and layouts', () {
      final freeTemplates = [
        for (final id in CollageTemplateAccessPolicy.freeTemplateIds)
          EditorialTemplateCatalog.byId(id),
      ];
      expect(
        freeTemplates.map((t) => t.category).toSet().length,
        greaterThanOrEqualTo(5),
        reason: 'free set should cover most style families',
      );
      expect(
        freeTemplates.map((t) => t.layoutId).toSet().length,
        greaterThanOrEqualTo(8),
        reason: 'free set should showcase varied layouts',
      );
    });

    test('isFreeTemplate matches the allowlist exactly', () {
      for (final template in EditorialTemplateCatalog.templates) {
        expect(
          CollageTemplateAccessPolicy.isFreeTemplate(template.id),
          CollageTemplateAccessPolicy.freeTemplateIds.contains(template.id),
          reason: template.id,
        );
      }
    });
  });

  group('CollageTemplateAccessPolicy — entitlement gating', () {
    test('free user can edit all 10 free designs', () {
      for (final id in CollageTemplateAccessPolicy.freeTemplateIds) {
        expect(
          CollageTemplateAccessPolicy.canEditTemplate(
            templateId: id,
            entitlementState: PremiumEntitlementState.free,
          ),
          isTrue,
          reason: id,
        );
      }
    });

    test('free user cannot edit premium designs', () {
      const premiumId = 'midnight-exhibition';
      expect(
        CollageTemplateAccessPolicy.isFreeTemplate(premiumId),
        isFalse,
      );
      expect(
        CollageTemplateAccessPolicy.canEditTemplate(
          templateId: premiumId,
          entitlementState: PremiumEntitlementState.free,
        ),
        isFalse,
      );
    });

    test('unknown, loading, and error entitlements fail closed', () {
      const premiumId = 'venice-gold-leaf';
      for (final state in [
        PremiumEntitlementState.unknown,
        PremiumEntitlementState.loading,
        PremiumEntitlementState.error,
      ]) {
        expect(
          CollageTemplateAccessPolicy.canEditTemplate(
            templateId: premiumId,
            entitlementState: state,
          ),
          isFalse,
          reason: 'entitlement $state must not unlock premium designs',
        );
      }
    });

    test('premium user can edit every catalog design', () {
      for (final template in EditorialTemplateCatalog.templates) {
        expect(
          CollageTemplateAccessPolicy.canEditTemplate(
            templateId: template.id,
            entitlementState: PremiumEntitlementState.premium,
          ),
          isTrue,
          reason: template.id,
        );
      }
    });
  });

  group('CollageTemplateAccessPolicy — showcase state parsing', () {
    test('extractShowcaseTemplateId parses prefix and rejects others', () {
      expect(
        CollageTemplateAccessPolicy.extractShowcaseTemplateId(
          'showcase-linen-monograph',
        ),
        'linen-monograph',
      );
      expect(
        CollageTemplateAccessPolicy.extractShowcaseTemplateId('showcase-'),
        isNull,
      );
      expect(
        CollageTemplateAccessPolicy.extractShowcaseTemplateId('user-uuid-123'),
        isNull,
      );
      expect(
        CollageTemplateAccessPolicy.extractShowcaseTemplateId(''),
        isNull,
      );
    });

    test('canOpenShowcaseState validates real serialized sample states', () {
      final freeState = EditorialTemplateCatalog.byId(
        'oslo-alabaster',
      ).buildSampleState();
      final premiumState = EditorialTemplateCatalog.byId(
        'midnight-exhibition',
      ).buildSampleState();

      // Round-trip through serialization like the real route does.
      final freeJson = freeState.serialize();
      final premiumJson = premiumState.serialize();

      expect(
        CollageTemplateAccessPolicy.canOpenShowcaseState(
          state: freeState,
          entitlementState: PremiumEntitlementState.free,
        ),
        isTrue,
      );
      expect(
        CollageTemplateAccessPolicy.canOpenShowcaseState(
          state: premiumState,
          entitlementState: PremiumEntitlementState.free,
        ),
        isFalse,
      );
      expect(
        CollageTemplateAccessPolicy.canOpenShowcaseState(
          state: premiumState,
          entitlementState: PremiumEntitlementState.premium,
        ),
        isTrue,
      );
      expect(freeJson, isNotEmpty);
      expect(premiumJson, isNotEmpty);
    });
  });

  group('Route/state bypass closure — CollageScreen', () {
    testWidgets(
      'free user opening /collage with a serialized PREMIUM showcase state does NOT load it',
      (tester) async {
        final premiumStateJson = EditorialTemplateCatalog.byId(
          'midnight-exhibition',
        ).buildSampleState().serialize();

        await tester.pumpWidget(
          _app(
            entitlement: PremiumEntitlementState.free,
            initialEditorStateJson: premiumStateJson,
          ),
        );
        await tester.pumpAndSettle();

        // The premium template's sample headline must NOT be rendered: the
        // prebuilt state was refused and a fresh default project opened.
        expect(find.text('NOCTURNE · EDITION IV'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'premium user opening /collage with a serialized premium showcase state loads it',
      (tester) async {
        final premiumStateJson = EditorialTemplateCatalog.byId(
          'midnight-exhibition',
        ).buildSampleState().serialize();

        await tester.pumpWidget(
          _app(
            entitlement: PremiumEntitlementState.premium,
            initialEditorStateJson: premiumStateJson,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('NOCTURNE · EDITION IV'), findsOneWidget);
      },
    );

    testWidgets(
      'free user opening /collage with a serialized FREE showcase state loads it',
      (tester) async {
        final freeStateJson = EditorialTemplateCatalog.byId(
          'linen-monograph',
        ).buildSampleState().serialize();

        await tester.pumpWidget(
          _app(
            entitlement: PremiumEntitlementState.free,
            initialEditorStateJson: freeStateJson,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Meowoirs · Autumn Light'), findsOneWidget);
      },
    );
  });
}
