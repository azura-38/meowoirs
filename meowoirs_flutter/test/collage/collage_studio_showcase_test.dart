import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/collage/models/collage_layer.dart';
import 'package:meowoirs/collage/models/collage_state.dart';
import 'package:meowoirs/collage/presets/editorial_templates.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/features/collage/collage_screen.dart';
import 'package:meowoirs/features/collage/showcase/collage_studio_showcase_screen.dart';
import 'package:meowoirs/services/ads/ad_entitlement_state.dart';

FeatureAccessEvaluation _evaluation(
  PremiumEntitlementState state, {
  DateTime? launchDate,
}) {
  final launch = launchDate ?? DateTime.utc(2026, 1, 1);
  return EarlyAccessEngine(clock: () => DateTime.utc(2026, 1, 15))
      .evaluate(
        feature: MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: launch,
          isActivatedInRelease: true,
        ),
        entitlementState: state,
        atTime: DateTime.utc(2026, 1, 15),
      );
}

GoRouter _router({String initialLocation = '/collage/studio'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/collage',
        builder: (context, state) => CollageScreen(
          initialEditorStateJson: state.extra is String
              ? state.extra as String
              : null,
        ),
        routes: [
          GoRoute(
            path: 'studio',
            builder: (context, state) =>
                const CollageStudioShowcaseScreen(),
          ),
        ],
      ),
    ],
  );
}

Widget _app({
  required FeatureAccessEvaluation evaluation,
  String initialLocation = '/collage/studio',
}) {
  return ProviderScope(
    overrides: [
      collageAccessEvaluationProvider.overrideWith((ref) => evaluation),
    ],
    child: MaterialApp.router(
      routerConfig: _router(initialLocation: initialLocation),
      theme: MeowoirsTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}


Future<void> _scrollPastHero(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.byKey(const Key('collage_studio_category_all')),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('showcase renders hero, categories and featured templates', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(evaluation: _evaluation(PremiumEntitlementState.premium)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('collage_studio_title')), findsOneWidget);
    expect(find.byKey(const Key('collage_studio_hero_title')), findsOneWidget);
    expect(find.byKey(const Key('collage_studio_create_button')),
        findsOneWidget);

    await _scrollPastHero(tester);

    // All 7 category chips are present.
    for (final key in [
      'collage_studio_category_all',
      'collage_studio_category_editorial',
      'collage_studio_category_luxury',
      'collage_studio_category_story',
      'collage_studio_category_film',
      'collage_studio_category_minimal',
      'collage_studio_category_travel',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget);
    }

    // Featured template cards render (grid is lazy; hero card is visible).
    expect(
      find.byKey(const Key('collage_studio_template_linen-monograph')),
      findsWidgets,
    );

    // Studio tools discovery section is present (below the grid).
    await tester.scrollUntilVisible(
      find.byKey(const Key('collage_studio_tools_header')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('collage_studio_tools_header')),
      findsOneWidget,
    );
  });

  testWidgets('category filter narrows the featured grid', (tester) async {
    await tester.pumpWidget(
      _app(evaluation: _evaluation(PremiumEntitlementState.premium)),
    );
    await tester.pumpAndSettle();
    await _scrollPastHero(tester);

    await tester.tap(find.byKey(const Key('collage_studio_category_film')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('collage_studio_template_contact-sheet-mono')),
      findsWidgets,
    );
    expect(
      find.byKey(const Key('collage_studio_template_linen-monograph')),
      findsNothing,
    );
  });

  testWidgets('template detail sheet shows name, layout and edit action', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(evaluation: _evaluation(PremiumEntitlementState.premium)),
    );
    await tester.pumpAndSettle();
    await _scrollPastHero(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('collage_studio_template_linen-monograph')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('collage_studio_template_linen-monograph')).first,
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
    expect(find.text('Linen Monograph'), findsOneWidget);
  });

  testWidgets('Edit This Design opens the editor with the sample state', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(evaluation: _evaluation(PremiumEntitlementState.premium)),
    );
    await tester.pumpAndSettle();
    await _scrollPastHero(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('collage_studio_template_linen-monograph')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('collage_studio_template_linen-monograph')).first,
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('collage_studio_edit_design_button')),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('collage_studio_edit_design_button')),
    );
    await tester.pumpAndSettle();

    // The advanced editor opened with the prebuilt showcase state: the
    // sample headline text layer from the template is rendered on canvas.
    expect(find.text('Meowoirs · Autumn Light'), findsOneWidget);
  });

  testWidgets('showcase stays visible for locked free users', (tester) async {
    // Free user inside the 90-day early-access window: cannot create, but
    // the studio showcase itself must remain browsable.
    await tester.pumpWidget(
      _app(evaluation: _evaluation(PremiumEntitlementState.free)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('collage_studio_title')), findsOneWidget);
    expect(find.byKey(const Key('collage_studio_hero_title')), findsOneWidget);
  });

  test('showcase sample state serializes and restores losslessly', () {
    for (final template in EditorialTemplateCatalog.featured) {
      final state = template.buildSampleState();
      expect(state.id, startsWith('showcase-'),
          reason: 'Sample states must never reuse user project ids');

      final restored = CollageState.deserialize(state.serialize());
      expect(restored.title, state.title);
      expect(restored.layoutId, state.layoutId);
      expect(restored.aspectRatio, state.aspectRatio);
      expect(restored.layers.length, state.layers.length);

      final restoredPhotos =
          restored.layers.whereType<PhotoLayer>().toList();
      final sourcePhotos = state.layers.whereType<PhotoLayer>().toList();
      expect(restoredPhotos.length, sourcePhotos.length);
      for (var i = 0; i < restoredPhotos.length; i++) {
        final restoredPhoto = restoredPhotos[i];
        final sourcePhoto = sourcePhotos[i];
        expect(restoredPhoto.imageUri, sourcePhoto.imageUri,
            reason: 'Sample illustration reference must survive roundtrip');
        expect(restoredPhoto.adjustments.saturation,
            sourcePhoto.adjustments.saturation,
            reason: 'Film preset grade must survive roundtrip');
      }
    }
  });

  test('featured catalog exposes six-plus distinct styles across categories', () {
    final featured = EditorialTemplateCatalog.featured;
    expect(featured.length, greaterThanOrEqualTo(6));
    expect(
      featured.map((t) => t.category).toSet().length,
      greaterThanOrEqualTo(5),
      reason: 'Featured styles should span multiple style families',
    );
    expect(
      featured.map((t) => t.layoutId).toSet().length,
      greaterThanOrEqualTo(6),
      reason: 'Featured styles should showcase varied layouts',
    );
  });

  test('catalog contains no trademarked or brand terms', () {
    const bannedTerms = [
      'polaroid', 'kodak', 'portra', 'ilford', 'cinestill', 'fuji',
      'vogue', 'kinfolk', 'bauhaus', 'super 8',
    ];
    for (final template in EditorialTemplateCatalog.templates) {
      final haystack =
          '${template.id} ${template.name} ${template.description} '
          '${template.sampleTitle} ${template.filmPresetId}'
              .toLowerCase();
      for (final term in bannedTerms) {
        expect(haystack.contains(term), isFalse,
            reason:
                'Template "${template.name}" contains banned term "$term"');
      }
    }
  });
}
