import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:meowoirs/main.dart' as app;

/// Runs on a real iOS Simulator via:
///   flutter test integration_test/iap_review_paywall_flow_test.dart -d <UDID>
///     --dart-define=MEOWOIRS_INTERNAL_TEST=true
///     --dart-define=MEOWOIRS_PREVIEW_PAYWALL_PLAN=monthly
///
/// Drives the REAL app startup (capture-mode entry, internal test only) to
/// the REAL PremiumPaywallScreen and verifies, by real widget interaction:
/// 1. The Premium paywall route is on screen (premium title visible).
/// 2. The three subscriptions render with their prices.
/// 3. Monthly is preselected with the 3-day free trial (badge + disclosure
///    + trial CTA); tapping 3 Months / 6 Months switches the selection
///    (prices in the CTA, no trial disclosure); tapping Monthly restores it.
/// 4. Renewal notice, Terms of Service, Privacy Policy and the purchase CTA
///    are present, and the StoreKit preview banner is hidden (capture mode).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Text ctaText(WidgetTester tester) {
    return tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('premium_purchase_cta_button')),
        matching: find.byType(Text),
      ),
    );
  }

  testWidgets(
    'real paywall: three plans visible, monthly trial, real tap selection',
    (tester) async {
      await app.main();
      await tester.pumpAndSettle();
      // Let the capture-mode auto-framing settle (delayed re-jumps).
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      // 1. Real Premium paywall on screen.
      expect(
        find.byKey(const Key('premium_paywall_scroll_view')),
        findsOneWidget,
      );
      expect(find.text('MEOWOIRS PREMIUM'), findsOneWidget);

      final scrollable = find.byType(Scrollable).first;

      // 2. All three subscriptions + prices.
      for (final id in [
        r'$rc_monthly',
        r'$rc_three_month',
        r'$rc_six_month',
      ]) {
        final card = find.byKey(Key('premium_package_$id'));
        await tester.scrollUntilVisible(card, 200, scrollable: scrollable);
        await tester.pumpAndSettle();
        expect(card, findsOneWidget, reason: 'package card $id');
      }
      expect(find.text(r'$4.99'), findsOneWidget);
      expect(find.text(r'$13.50'), findsOneWidget);
      expect(find.text(r'$26.00'), findsOneWidget);

      // Capture mode hides the StoreKit preview development banner.
      expect(
        find.byKey(const Key('premium_storekit_preview_banner')),
        findsNothing,
        reason: 'preview warning must be hidden in screenshot capture mode',
      );

      // 3. Monthly preselected -> 3-day free trial visible (badge + row + CTA).
      await tester.scrollUntilVisible(
        find.byKey(const Key('premium_trial_billing_detail')),
        200,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('premium_trial_badge_\$rc_monthly')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('premium_trial_billing_detail')),
        findsOneWidget,
      );
      expect(ctaText(tester).data, contains('Free Trial'));

      // 4. Real interaction: tap 3 Months -> selection switches, no trial row.
      final threeMonth = find.byKey(const Key('premium_package_\$rc_three_month'));
      await tester.scrollUntilVisible(threeMonth, 200, scrollable: scrollable);
      await tester.pumpAndSettle();
      await tester.tap(threeMonth);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('premium_trial_billing_detail')), findsNothing);
      expect(ctaText(tester).data, contains(r'$13.50'));

      // 5. Real interaction: tap 6 Months -> CTA shows $26.00, no trial row.
      final sixMonth = find.byKey(const Key('premium_package_\$rc_six_month'));
      await tester.scrollUntilVisible(sixMonth, 200, scrollable: scrollable);
      await tester.pumpAndSettle();
      await tester.tap(sixMonth);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('premium_trial_billing_detail')), findsNothing);
      expect(ctaText(tester).data, contains(r'$26.00'));

      // 6. Real interaction: back to Monthly -> trial returns.
      final monthly = find.byKey(const Key('premium_package_\$rc_monthly'));
      await tester.scrollUntilVisible(monthly, 200, scrollable: scrollable);
      await tester.pumpAndSettle();
      await tester.tap(monthly);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('premium_trial_billing_detail')),
        findsOneWidget,
      );
      expect(ctaText(tester).data, contains('Free Trial'));

      // 7. Renewal notice, purchase CTA and legal links present.
      await tester.scrollUntilVisible(
        find.byKey(const Key('premium_renewal_notice')),
        200,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('premium_renewal_notice')), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('premium_purchase_cta_button')),
        200,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('premium_purchase_cta_button')),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('premium_terms_link_button')),
        200,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('premium_terms_link_button')), findsOneWidget);
      expect(
        find.byKey(const Key('premium_privacy_link_button')),
        findsOneWidget,
      );
    },
  );
}
