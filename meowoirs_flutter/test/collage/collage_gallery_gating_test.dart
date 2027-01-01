import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:meowoirs/collage/presets/editorial_templates.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/domain/early_access/collage_template_access_policy.dart';
import 'package:meowoirs/features/collage/showcase/collage_studio_showcase_screen.dart';
import 'package:meowoirs/services/ads/ad_entitlement_state.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';

GoRouter _router() {
  return GoRouter(
    initialLocation: '/collage/studio',
    routes: [
      GoRoute(
        path: '/collage',
        builder: (context, state) => const Scaffold(
          key: Key('collage_route_probe'),
        ),
        routes: [
          GoRoute(
            path: 'studio',
            builder: (context, state) =>
                const CollageStudioShowcaseScreen(),
          ),
        ],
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

Widget _app({required PremiumEntitlementState entitlement}) {
  return ProviderScope(
    overrides: [
      premiumEntitlementStateProvider.overrideWithValue(entitlement),
    ],
    child: MaterialApp.router(
      routerConfig: _router(),
      theme: MeowoirsTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

Future<void> _scrollToCard(WidgetTester tester, String templateId) async {
  await tester.scrollUntilVisible(
    find.byKey(Key('collage_studio_template_$templateId')),
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'free user sees countdown, free badge and lock badge on premium designs',
    (tester) async {
      await tester.pumpWidget(
        _app(entitlement: PremiumEntitlementState.free),
      );
      await tester.pumpAndSettle();

      // Countdown component is part of the gallery (below the hero).
      await tester.scrollUntilVisible(
        find.byKey(const Key('collage_gallery_countdown')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('collage_gallery_countdown')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_gallery_countdown_title')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_gallery_access_hint')),
        findsOneWidget,
      );

      // First catalog design (linen-monograph) is FREE: badge, no lock.
      await _scrollToCard(tester, 'linen-monograph');
      expect(
        find.byKey(const Key('collage_studio_template_linen-monograph')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_studio_lock_badge_linen-monograph')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('collage_studio_free_badge_linen-monograph')),
        findsOneWidget,
      );

      // Second catalog design (parisian-editorial) is PREMIUM: lock badge.
      await _scrollToCard(tester, 'parisian-editorial');
      expect(
        find.byKey(const Key('collage_studio_lock_badge_parisian-editorial')),
        findsOneWidget,
      );
      // The design itself stays visible (no lock overlay covering it).
      expect(
        find.byKey(const Key('collage_studio_template_parisian-editorial')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'free user tapping a locked design opens the premium popup with correct copy',
    (tester) async {
      await tester.pumpWidget(
        _app(entitlement: PremiumEntitlementState.free),
      );
      await tester.pumpAndSettle();
      await _scrollToCard(tester, 'parisian-editorial');

      await tester.tap(
        find.byKey(const Key('collage_studio_template_parisian-editorial')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('collage_premium_unlock_dialog')),
        findsOneWidget,
      );
      expect(find.text('Unlock Your Creativity'), findsOneWidget);
      expect(
        find.byKey(const Key('collage_premium_unlock_explore_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_premium_unlock_later_button')),
        findsOneWidget,
      );

      // Feature bullets from the required popup copy.
      expect(find.text('All premium collage templates.'), findsOneWidget);
      expect(find.text('Exclusive creative layouts.'), findsOneWidget);
      expect(find.text('Ad-free experience.'), findsOneWidget);
      expect(find.text('Instant access to new features.'), findsOneWidget);
      expect(find.text('Premium branding controls.'), findsOneWidget);

      // The popup also shows the free-unlock countdown so the user can
      // wait for everyone-access instead of upgrading.
      expect(
        find.byKey(const Key('collage_premium_unlock_countdown_caption')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('collage_premium_unlock_dialog')),
          matching: find.byKey(const Key('collage_gallery_countdown')),
        ),
        findsOneWidget,
      );

      // Maybe Later dismisses the popup.
      await tester.tap(
        find.byKey(const Key('collage_premium_unlock_later_button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('collage_premium_unlock_dialog')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'Explore Premium routes to the existing RevenueCat premium screen',
    (tester) async {
      await tester.pumpWidget(
        _app(entitlement: PremiumEntitlementState.free),
      );
      await tester.pumpAndSettle();
      await _scrollToCard(tester, 'parisian-editorial');

      await tester.tap(
        find.byKey(const Key('collage_studio_template_parisian-editorial')),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('collage_premium_unlock_explore_button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('premium_route_probe')),
        findsOneWidget,
        reason: 'Explore Premium must navigate to /premium',
      );
    },
  );

  testWidgets(
    'free user tapping a FREE design opens the preview sheet with edit action',
    (tester) async {
      await tester.pumpWidget(
        _app(entitlement: PremiumEntitlementState.free),
      );
      await tester.pumpAndSettle();
      await _scrollToCard(tester, 'linen-monograph');

      await tester.tap(
        find.byKey(const Key('collage_studio_template_linen-monograph')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('collage_studio_detail_linen-monograph')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_studio_detail_name')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('collage_studio_edit_design_button')),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('collage_studio_edit_design_button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'premium user sees no locks and can open any design preview',
    (tester) async {
      await tester.pumpWidget(
        _app(entitlement: PremiumEntitlementState.premium),
      );
      await tester.pumpAndSettle();

      await _scrollToCard(tester, 'parisian-editorial');
      expect(
        find.byKey(const Key('collage_studio_lock_badge_parisian-editorial')),
        findsNothing,
        reason: 'premium users must never see lock badges',
      );

      await tester.tap(
        find.byKey(const Key('collage_studio_template_parisian-editorial')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('collage_studio_detail_parisian-editorial')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('collage_premium_unlock_dialog')),
        findsNothing,
      );
    },
  );

  test('gallery policy: every catalog design is either free or locked', () {
    // Sanity: the union of free + locked covers the entire catalog, and the
    // free set is exactly 10 designs.
    final catalogIds = EditorialTemplateCatalog.templates
        .map((t) => t.id)
        .toList(growable: false);
    expect(catalogIds.length, greaterThan(10));
    for (final id in catalogIds) {
      expect(
        CollageTemplateAccessPolicy.isFreeTemplate(id) ||
            !CollageTemplateAccessPolicy.canEditTemplate(
              templateId: id,
              entitlementState: PremiumEntitlementState.free,
            ),
        isTrue,
        reason: id,
      );
    }
    expect(
      catalogIds.where(CollageTemplateAccessPolicy.isFreeTemplate).length,
      10,
    );
  });
}
