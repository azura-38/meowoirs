import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/config/preview_screenshot_config.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/features/premium/premium_paywall_screen.dart';
import 'package:meowoirs/services/purchases/revenuecat_config.dart';
import 'package:meowoirs/services/purchases/revenuecat_models.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:meowoirs/services/purchases/storekit_preview_catalog.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// IAP review screenshot capture mode tests: the internal-test-only paywall
/// entry (preselected plan + initial scroll offset). Production behavior
/// (inactive config, no preselection, no scroll jump) is asserted too.
void main() {
  test('PreviewScreenshotConfig is inert in non-internal-test environments', () {
    // Tests run without the MEOWOIRS_INTERNAL_TEST dart-define and without the
    // SIMCTL_CHILD_ launch env, matching production behavior.
    expect(PreviewScreenshotConfig.internalTestBuild, isFalse);
    expect(PreviewScreenshotConfig.isPaywallCaptureMode, isFalse);
    expect(PreviewScreenshotConfig.initialSelectedPackageId, isNull);
  });

  Future<void> pumpPaywall(
    WidgetTester tester, {
    String? initialSelectedPackageId,
    double? initialScrollOffset,
    bool captureMode = false,
  }) async {
    tester.view.physicalSize = const Size(1206, 2622); // 402x874 @3x
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = RevenueCatService(
      client: _EmptyStoreClient(),
      platformResolver: () => RevenueCatPlatform.ios,
      iosApiKeyOverride: 'appl_preview_test_key_0000000000',
    );
    addTearDown(service.dispose);
    await service.initialize();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          revenueCatServiceProvider.overrideWithValue(service),
          storekitPreviewModeProvider.overrideWithValue(true),
        ],
        child: MaterialApp(
          theme: MeowoirsTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PremiumPaywallScreen(
            initialSelectedPackageId: initialSelectedPackageId,
            initialScrollOffset: initialScrollOffset,
            captureMode: captureMode,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('initialSelectedPackageId preselects the plan', () {
    testWidgets('3 months: CTA shows \$13.50 and no trial is displayed', (tester) async {
      await pumpPaywall(
        tester,
        initialSelectedPackageId: RevenueCatConfig.threeMonthPackageId,
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('premium_purchase_cta_button')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      final cta = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('premium_purchase_cta_button')),
          matching: find.byType(Text),
        ),
      );
      expect(cta.data, contains(r'$13.50'));
      // Selected 3-month plan has no trial: no trial disclosure row appears
      // (the monthly card may still advertise its own 3-day trial badge —
      // that badge is a property of the monthly product, shown inside the
      // monthly card only).
      expect(find.byKey(const Key('premium_trial_billing_detail')), findsNothing);
    });

    testWidgets('6 months: CTA shows \$26.00 and no trial is displayed', (tester) async {
      await pumpPaywall(
        tester,
        initialSelectedPackageId: RevenueCatConfig.sixMonthPackageId,
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('premium_purchase_cta_button')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      final cta = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('premium_purchase_cta_button')),
          matching: find.byType(Text),
        ),
      );
      expect(cta.data, contains(r'$26.00'));
      expect(find.byKey(const Key('premium_trial_billing_detail')), findsNothing);
    });

    testWidgets('monthly: trial badge, trial disclosure and trial CTA are shown', (tester) async {
      await pumpPaywall(
        tester,
        initialSelectedPackageId: RevenueCatConfig.monthlyPackageId,
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('premium_trial_billing_detail')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('premium_trial_badge_\$rc_monthly')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('premium_trial_billing_detail')), findsOneWidget);
      final cta = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('premium_purchase_cta_button')),
          matching: find.byType(Text),
        ),
      );
      expect(cta.data, contains('3'));
    });
  });

  group('initialScrollOffset frames the pricing cards', () {
    testWidgets('paywall applies the requested initial scroll offset', (tester) async {
      await pumpPaywall(
        tester,
        initialSelectedPackageId: RevenueCatConfig.monthlyPackageId,
        initialScrollOffset: PreviewScreenshotConfig.paywallScrollOffset,
      );
      // Flush the delayed re-jumps (600ms / 2s) used for capture stability.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(
        scrollable.position.pixels,
        moreOrLessEquals(PreviewScreenshotConfig.paywallScrollOffset, epsilon: 1),
      );
    });

    testWidgets('without the offset the paywall opens at the top', (tester) async {
      await pumpPaywall(tester);
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(scrollable.position.pixels, 0);
    });
  });

  group('captureMode (single IAP screenshot)', () {
    testWidgets('hides the StoreKit preview development banner', (tester) async {
      await pumpPaywall(
        tester,
        initialSelectedPackageId: RevenueCatConfig.monthlyPackageId,
        captureMode: true,
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      // The "purchases are disabled in this preview build" warning must be
      // absent in capture mode; the rest of the pricing UI is unchanged.
      expect(
        find.byKey(const Key('premium_storekit_preview_banner')),
        findsNothing,
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('premium_purchase_cta_button')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('premium_purchase_cta_button')), findsOneWidget);
      expect(find.byKey(const Key('premium_trial_billing_detail')), findsOneWidget);
    });

    testWidgets('auto-frames the paywall list onto the plans (no white/hero view)', (tester) async {
      await pumpPaywall(
        tester,
        initialSelectedPackageId: RevenueCatConfig.monthlyPackageId,
        captureMode: true,
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      // The capture framing scrolls past the hero/benefits onto the plan
      // cards + trial disclosure + CTA + legal links region.
      expect(scrollable.position.pixels, greaterThan(500));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'preserves stable package and privacy keys and real plan switching with local preview catalog fallback',
      (tester) async {
        // Uses _EmptyStoreClient (RevenueCat offerings unavailable) with
        // storekitPreviewModeProvider = true so StoreKitPreviewCatalog supplies
        // the three subscription plans.
        await pumpPaywall(
          tester,
          initialSelectedPackageId: RevenueCatConfig.monthlyPackageId,
          captureMode: true,
        );
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();

        final scrollable = find.byType(Scrollable).first;
        final scrollableState = tester.state<ScrollableState>(scrollable);
        expect(scrollableState.position.pixels, greaterThan(500));
        expect(
          find.byKey(const Key('premium_storekit_preview_banner')),
          findsNothing,
        );

        Text ctaText() {
          return tester.widget<Text>(
            find.descendant(
              of: find.byKey(const Key('premium_purchase_cta_button')),
              matching: find.byType(Text),
            ),
          );
        }

        bool isCardSelected(String packageId) {
          final semanticsFinder = find.ancestor(
            of: find.byKey(Key('premium_package_$packageId')),
            matching: find.byType(Semantics),
          );
          final semantics = tester.widget<Semantics>(semanticsFinder.first);
          return semantics.properties.selected == true;
        }

        // 1. All three stable package keys exist with local preview fallback prices.
        final monthlyCard = find.byKey(
          const Key('premium_package_\$rc_monthly'),
        );
        final threeMonthCard = find.byKey(
          const Key('premium_package_\$rc_three_month'),
        );
        final sixMonthCard = find.byKey(
          const Key('premium_package_\$rc_six_month'),
        );
        expect(monthlyCard, findsOneWidget);
        expect(threeMonthCard, findsOneWidget);
        expect(sixMonthCard, findsOneWidget);
        expect(find.text(r'$4.99'), findsOneWidget);
        expect(find.text(r'$13.50'), findsOneWidget);
        expect(find.text(r'$26.00'), findsOneWidget);
        expect(
          find.byKey(const Key('premium_terms_link_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('premium_privacy_link_button')),
          findsOneWidget,
        );

        // 2. Monthly is initially selected with trial badge, billing detail, and trial CTA.
        expect(isCardSelected(RevenueCatConfig.monthlyPackageId), isTrue);
        expect(isCardSelected(RevenueCatConfig.threeMonthPackageId), isFalse);
        expect(isCardSelected(RevenueCatConfig.sixMonthPackageId), isFalse);
        expect(
          find.byKey(const Key('premium_trial_badge_\$rc_monthly')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('premium_trial_billing_detail')),
          findsOneWidget,
        );
        expect(ctaText().data, contains('3'));

        // 3. Selecting 3 Months removes the monthly trial details and updates CTA.
        await tester.ensureVisible(threeMonthCard);
        await tester.pumpAndSettle();
        await tester.tap(threeMonthCard);
        await tester.pumpAndSettle();
        expect(isCardSelected(RevenueCatConfig.monthlyPackageId), isFalse);
        expect(isCardSelected(RevenueCatConfig.threeMonthPackageId), isTrue);
        expect(isCardSelected(RevenueCatConfig.sixMonthPackageId), isFalse);
        expect(
          find.byKey(const Key('premium_trial_billing_detail')),
          findsNothing,
        );
        expect(ctaText().data, contains(r'$13.50'));

        // 4. Selecting 6 Months updates the selected plan and CTA.
        await tester.ensureVisible(sixMonthCard);
        await tester.pumpAndSettle();
        await tester.tap(sixMonthCard);
        await tester.pumpAndSettle();
        expect(isCardSelected(RevenueCatConfig.monthlyPackageId), isFalse);
        expect(isCardSelected(RevenueCatConfig.threeMonthPackageId), isFalse);
        expect(isCardSelected(RevenueCatConfig.sixMonthPackageId), isTrue);
        expect(
          find.byKey(const Key('premium_trial_billing_detail')),
          findsNothing,
        );
        expect(ctaText().data, contains(r'$26.00'));

        // 5. Returning to Monthly restores the monthly selection and trial details.
        await tester.ensureVisible(monthlyCard);
        await tester.pumpAndSettle();
        await tester.tap(monthlyCard);
        await tester.pumpAndSettle();
        expect(isCardSelected(RevenueCatConfig.monthlyPackageId), isTrue);
        expect(isCardSelected(RevenueCatConfig.threeMonthPackageId), isFalse);
        expect(isCardSelected(RevenueCatConfig.sixMonthPackageId), isFalse);
        expect(
          find.byKey(const Key('premium_trial_billing_detail')),
          findsOneWidget,
        );
        expect(ctaText().data, contains('3'));
      },
    );

    testWidgets('captureMode false keeps the preview banner (default behavior)', (tester) async {
      await pumpPaywall(
        tester,
        initialSelectedPackageId: RevenueCatConfig.monthlyPackageId,
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('premium_storekit_preview_banner')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('premium_storekit_preview_banner')),
        findsOneWidget,
      );
    });
  });
}

/// Minimal RevenueCat client fake whose offerings resolve EMPTY so the
/// StoreKit preview fallback supplies the three packages.
class _EmptyStoreClient implements RevenueCatClient {
  CustomerInfo _customerInfo = CustomerInfo(
    EntitlementInfos(const <String, EntitlementInfo>{},
        const <String, EntitlementInfo>{}),
    const <String, String?>{},
    const <String>[],
    const <String>[],
    const <StoreTransaction>[],
    '2026-12-22T00:00:00Z',
    'u',
    const <String, String?>{},
    '2026-12-22T00:00:00Z',
  );

  @override
  Future<void> setLogLevel(LogLevel level) async {}

  @override
  Future<void> configure(PurchasesConfiguration configuration) async {}

  @override
  Future<bool> isConfigured() async => true;

  @override
  Future<CustomerInfo> getCustomerInfo() async => _customerInfo;

  @override
  Future<void> invalidateCustomerInfoCache() async {}

  @override
  Future<Offerings> getOfferings() async =>
      Offerings(const <String, Offering>{}, current: null);

  @override
  Future<PurchaseResult> purchasePackage(Package package) async =>
      throw UnimplementedError();

  @override
  Future<CustomerInfo> restorePurchases() async => _customerInfo;

  @override
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) {}

  @override
  void removeCustomerInfoUpdateListener(
    CustomerInfoUpdateListener listener,
  ) {}
}
