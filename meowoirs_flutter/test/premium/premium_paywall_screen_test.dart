import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/routing/route_ui_policy.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/repositories/in_memory_meowoirs_repository.dart';
import 'package:meowoirs/features/legal/legal_document_viewer.dart';
import 'package:meowoirs/features/premium/premium_package_helper.dart';
import 'package:meowoirs/features/premium/premium_paywall_screen.dart';
import 'package:meowoirs/features/premium/premium_subscription_details.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class _FakePaywallRevenueCatClient implements RevenueCatClient {
  bool configured = false;
  int getOfferingsCalls = 0;
  int getCustomerInfoCalls = 0;
  int invalidateCacheCalls = 0;
  int purchaseCalls = 0;
  int restoreCalls = 0;
  Object? purchaseError;
  Object? restoreError;
  Completer<PurchaseResult>? pendingPurchaseCompleter;

  /// When false, a completed purchase returns CustomerInfo WITHOUT the
  /// `premium` entitlement (store confirmed, entitlement not yet granted).
  bool purchaseGrantsPremium = true;

  CustomerInfo customerInfo = _buildCustomerInfo(premiumActive: false);
  Offerings offerings = _buildOfferings(monthlyTrialEligible: true);

  final Set<CustomerInfoUpdateListener> listeners =
      <CustomerInfoUpdateListener>{};

  void emitCustomerInfo(CustomerInfo info) {
    customerInfo = info;
    for (final listener in List<CustomerInfoUpdateListener>.from(listeners)) {
      listener(info);
    }
  }

  @override
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) {
    listeners.add(listener);
  }

  @override
  void removeCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) {
    listeners.remove(listener);
  }

  @override
  Future<void> configure(PurchasesConfiguration configuration) async {
    configured = true;
  }

  @override
  Future<CustomerInfo> getCustomerInfo() async {
    getCustomerInfoCalls++;
    return customerInfo;
  }

  @override
  Future<void> invalidateCustomerInfoCache() async {
    invalidateCacheCalls++;
  }

  @override
  Future<Offerings> getOfferings() async {
    getOfferingsCalls++;
    return offerings;
  }

  @override
  Future<bool> isConfigured() async => configured;

  @override
  Future<PurchaseResult> purchasePackage(Package package) async {
    purchaseCalls++;
    if (pendingPurchaseCompleter != null) {
      return pendingPurchaseCompleter!.future;
    }
    if (purchaseError != null) {
      throw purchaseError!;
    }
    customerInfo = _buildCustomerInfo(premiumActive: purchaseGrantsPremium);
    return PurchaseResult(
      customerInfo,
      StoreTransaction(
        'txn_${package.identifier}',
        package.storeProduct.identifier,
        '2026-12-09T12:00:00Z',
      ),
    );
  }

  @override
  Future<CustomerInfo> restorePurchases() async {
    restoreCalls++;
    if (restoreError != null) {
      throw restoreError!;
    }
    return customerInfo;
  }

  @override
  Future<void> setLogLevel(LogLevel level) async {}
}

CustomerInfo _buildCustomerInfo({
  required bool premiumActive,
  String? managementUrl,
  bool willRenew = true,
  String productIdentifier = 'monthly',
  String? productPlanIdentifier,
  PeriodType periodType = PeriodType.normal,
  String? expirationDate = '2027-01-09T12:00:00Z',
  String? unsubscribeDetectedAt,
  String? billingIssueDetectedAt,
}) {
  final map = <String, EntitlementInfo>{};
  if (premiumActive) {
    map['premium'] = EntitlementInfo(
      'premium',
      true,
      willRenew,
      '2026-12-09T12:00:00Z',
      '2026-12-09T12:00:00Z',
      productIdentifier,
      true,
      periodType: periodType,
      expirationDate: expirationDate,
      unsubscribeDetectedAt: unsubscribeDetectedAt,
      billingIssueDetectedAt: billingIssueDetectedAt,
      productPlanIdentifier: productPlanIdentifier,
    );
  }
  return CustomerInfo(
    EntitlementInfos(map, map),
    const <String, String?>{},
    premiumActive ? <String>[productIdentifier] : const <String>[],
    premiumActive ? <String>[productIdentifier] : const <String>[],
    const <StoreTransaction>[],
    '2026-12-09T00:00:00Z',
    'rc_paywall_user',
    const <String, String?>{},
    '2026-12-09T12:00:00Z',
    managementURL: managementUrl,
  );
}

Offerings _buildOfferings({
  bool monthlyTrialEligible = true,
  String monthlyPrice = r'$4.99',
  String threeMonthPrice = r'$13.50',
  String sixMonthPrice = r'$26.00',
}) {
  const trialPeriod = Period(PeriodUnit.day, 3, 'P3D');
  const freePhase = PricingPhase(
    trialPeriod,
    RecurrenceMode.finiteRecurring,
    1,
    Price(r'$0.00', 0, 'USD'),
    OfferPaymentMode.freeTrial,
  );
  final monthlyOption = SubscriptionOption(
    'monthly-opt',
    'monthly',
    'monthly',
    const <PricingPhase>[],
    const <String>[],
    true,
    const Period(PeriodUnit.month, 1, 'P1M'),
    false,
    null,
    monthlyTrialEligible ? freePhase : null,
    null,
    null,
    null,
  );

  final monthly = Package(
    RevenueCatConfig.monthlyPackageId,
    PackageType.monthly,
    StoreProduct(
      RevenueCatConfig.monthlyProductId,
      'Monthly Premium',
      'Monthly',
      4.99,
      monthlyPrice,
      'USD',
      productCategory: ProductCategory.subscription,
      defaultOption: monthlyOption,
    ),
    const PresentedOfferingContext('default', null, null),
  );
  final threeMonth = Package(
    RevenueCatConfig.threeMonthPackageId,
    PackageType.threeMonth,
    StoreProduct(
      RevenueCatConfig.threeMonthProductId,
      '3 Months Premium',
      '3 Months',
      13.50,
      threeMonthPrice,
      'USD',
      productCategory: ProductCategory.subscription,
      // Even if a store misreports a free phase on 3-month, helper enforces monthly-only rule.
      defaultOption: monthlyOption,
    ),
    const PresentedOfferingContext('default', null, null),
  );
  final sixMonth = Package(
    RevenueCatConfig.sixMonthPackageId,
    PackageType.sixMonth,
    StoreProduct(
      RevenueCatConfig.sixMonthProductId,
      '6 Months Premium',
      '6 Months',
      26.00,
      sixMonthPrice,
      'USD',
      productCategory: ProductCategory.subscription,
    ),
    const PresentedOfferingContext('default', null, null),
  );

  final offering = Offering(
    RevenueCatConfig.defaultOfferingId,
    'Default Offering',
    const <String, Object>{},
    <Package>[sixMonth, monthly, threeMonth],
    monthly: monthly,
    threeMonth: threeMonth,
    sixMonth: sixMonth,
  );
  return Offerings(<String, Offering>{'default': offering}, current: offering);
}

Future<Widget> _buildTestApp({
  required WidgetTester tester,
  required RevenueCatService service,
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  VoidCallback? onBack,
  Future<bool> Function(Uri uri)? launchUrlOverride,
  RevenueCatPlatform? platformOverride,
  Size surfaceSize = const Size(412, 1800),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = surfaceSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await service.initialize();
  return ProviderScope(
    overrides: <Override>[revenueCatServiceProvider.overrideWithValue(service)],
    child: MaterialApp(
      locale: locale,
      theme: MeowoirsTheme.lightTheme,
      darkTheme: MeowoirsTheme.darkTheme,
      themeMode: themeMode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(
          size: surfaceSize,
          textScaler: TextScaler.linear(textScale),
        ),
        child: PremiumPaywallScreen(
          onBack: onBack,
          launchUrlOverride: launchUrlOverride,
          platformOverride: platformOverride,
        ),
      ),
    ),
  );
}

void main() {
  group('PremiumPackageHelper', () {
    test(
      'detects eligible free trial strictly on monthly packages and resolves store management URLs',
      () {
        final offerings = _buildOfferings(monthlyTrialEligible: true);
        final packages = offerings.current!.availablePackages;
        final monthly = offerings.current!.monthly!;
        final threeMonth = offerings.current!.threeMonth!;
        final sixMonth = offerings.current!.sixMonth!;

        expect(PremiumPackageHelper.eligibleFreeTrialDays(monthly), 3);
        expect(PremiumPackageHelper.isFreeTrialEligible(monthly), isTrue);
        expect(PremiumPackageHelper.eligibleFreeTrialDays(threeMonth), isNull);
        expect(PremiumPackageHelper.eligibleFreeTrialDays(sixMonth), isNull);
        expect(
          PremiumPackageHelper.resolveDefaultPackage(packages)?.identifier,
          RevenueCatConfig.monthlyPackageId,
        );

        final customInfo = _buildCustomerInfo(
          premiumActive: true,
          managementUrl: 'https://example.com/manage',
        );
        expect(
          PremiumPackageHelper.resolveSubscriptionManagementUri(
            customerInfo: customInfo,
          ).toString(),
          'https://example.com/manage',
        );
        expect(
          PremiumPackageHelper.resolveSubscriptionManagementUri(
            platform: RevenueCatPlatform.android,
          ).toString(),
          PremiumPackageHelper.androidSubscriptionsFallbackUrl,
        );
        expect(
          PremiumPackageHelper.resolveSubscriptionManagementUri(
            platform: RevenueCatPlatform.ios,
          ).toString(),
          PremiumPackageHelper.iosSubscriptionsFallbackUrl,
        );
      },
    );
  });

  group('PremiumPaywallScreen', () {
    late _FakePaywallRevenueCatClient client;
    late RevenueCatService service;

    setUp(() {
      client = _FakePaywallRevenueCatClient();
      service = RevenueCatService(
        client: client,
        platformResolver: () => RevenueCatPlatform.android,
        androidApiKeyOverride: 'goog_test_paywall_sdk_key',
      );
    });

    tearDown(() {
      service.dispose();
    });

    testWidgets(
      '1. displays 3 packages with dynamic store prices, defaults to monthly with trial CTA, and updates CTA on selection',
      (tester) async {
        client.offerings = _buildOfferings(
          monthlyTrialEligible: true,
          monthlyPrice: r'€5.49',
          threeMonthPrice: r'€14.99',
          sixMonthPrice: r'€27.99',
        );

        await tester.pumpWidget(
          await _buildTestApp(tester: tester, service: service),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('premium_package_\$rc_monthly')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('premium_package_\$rc_three_month')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('premium_package_\$rc_six_month')),
          findsOneWidget,
        );
        expect(find.text(r'€5.49'), findsOneWidget);
        expect(find.text(r'€14.99'), findsOneWidget);
        expect(find.text(r'€27.99'), findsOneWidget);

        // Monthly trial badge shown; 3-month & 6-month trial badges absent.
        expect(
          find.byKey(const Key('premium_trial_badge_\$rc_monthly')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('premium_trial_badge_\$rc_three_month')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('premium_trial_badge_\$rc_six_month')),
          findsNothing,
        );

        expect(find.text('Start 3-Day Free Trial'), findsOneWidget);

        // Switch selection to 6 Months -> CTA updates dynamically without trial promise.
        final sixMonthCard = find.byKey(
          const Key('premium_package_\$rc_six_month'),
        );
        await tester.ensureVisible(sixMonthCard);
        await tester.tap(sixMonthCard);
        await tester.pumpAndSettle();

        expect(find.text('Continue • €27.99'), findsOneWidget);
        expect(
          find.byKey(const Key('premium_trial_billing_detail')),
          findsNothing,
        );
      },
    );

    testWidgets(
      '2. hides free-trial badge and trial CTA when monthly user is ineligible',
      (tester) async {
        client.offerings = _buildOfferings(monthlyTrialEligible: false);

        await tester.pumpWidget(
          await _buildTestApp(tester: tester, service: service),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('premium_trial_badge_\$rc_monthly')),
          findsNothing,
        );
        expect(find.text('Start 3-Day Free Trial'), findsNothing);
        expect(find.text(r'Continue • $4.99'), findsOneWidget);
      },
    );

    testWidgets(
      '3. successful purchase activates Premium and switches UI to Active Premium card',
      (tester) async {
        await tester.pumpWidget(
          await _buildTestApp(tester: tester, service: service),
        );
        await tester.pumpAndSettle();

        final cta = find.byKey(const Key('premium_purchase_cta_button'));
        await tester.ensureVisible(cta);
        await tester.tap(cta);
        await tester.pumpAndSettle();

        expect(client.purchaseCalls, 1);
        expect(service.state.isPremiumActive, isTrue);
        expect(
          find.byKey(const Key('premium_active_status_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('premium_purchase_cta_button')),
          findsNothing,
        );
      },
    );

    testWidgets(
      '4. purchase cancellation, pending payment, and failures show clear feedback without granting Premium',
      (tester) async {
        await tester.pumpWidget(
          await _buildTestApp(tester: tester, service: service),
        );
        await tester.pumpAndSettle();

        // Cancellation
        client.purchaseError = PlatformException(
          code: '${PurchasesErrorCode.purchaseCancelledError.index}',
          message: 'Cancelled',
        );
        final cta = find.byKey(const Key('premium_purchase_cta_button'));
        await tester.ensureVisible(cta);
        await tester.tap(cta);
        await tester.pumpAndSettle();

        expect(service.state.isPremiumActive, isFalse);
        expect(find.byKey(const Key('premium_outcome_banner')), findsOneWidget);
        expect(
          find.text('Purchase was canceled. You were not charged.'),
          findsWidgets,
        );

        // Pending payment
        client.purchaseError = PlatformException(
          code: '${PurchasesErrorCode.paymentPendingError.index}',
          message: 'Pending',
        );
        await tester.ensureVisible(cta);
        await tester.tap(cta);
        await tester.pumpAndSettle();

        expect(service.state.isPremiumActive, isFalse);
        expect(
          find.text(
            'Your purchase is pending store confirmation. Premium will activate automatically once completed.',
          ),
          findsWidgets,
        );

        // Network failure
        client.purchaseError = PlatformException(
          code: '${PurchasesErrorCode.networkError.index}',
          message: 'Offline',
        );
        await tester.ensureVisible(cta);
        await tester.tap(cta);
        await tester.pumpAndSettle();

        expect(service.state.isPremiumActive, isFalse);
        expect(
          find.text(
            'Network error while contacting the store. Please check your connection and try again.',
          ),
          findsWidgets,
        );
      },
    );

    testWidgets(
      '5. disables CTA and blocks repeated taps while a purchase is in flight',
      (tester) async {
        final completer = Completer<PurchaseResult>();
        client.pendingPurchaseCompleter = completer;

        await tester.pumpWidget(
          await _buildTestApp(tester: tester, service: service),
        );
        await tester.pumpAndSettle();

        final cta = find.byKey(const Key('premium_purchase_cta_button'));
        await tester.ensureVisible(cta);
        await tester.tap(cta);
        await tester.pump();

        expect(
          find.byKey(const Key('premium_purchase_loading_indicator')),
          findsOneWidget,
        );

        // Second tap while busy must be ignored
        await tester.tap(cta, warnIfMissed: false);
        await tester.pump();
        expect(client.purchaseCalls, 1);

        final activeInfo = _buildCustomerInfo(premiumActive: true);
        client.customerInfo = activeInfo;
        completer.complete(
          PurchaseResult(
            activeInfo,
            const StoreTransaction(
              'txn_busy',
              'monthly',
              '2026-12-09T12:00:00Z',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(service.state.isPremiumActive, isTrue);
        expect(
          find.byKey(const Key('premium_active_status_card')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '6. handles restore success, restore empty, and restore failure',
      (tester) async {
        await tester.pumpWidget(
          await _buildTestApp(tester: tester, service: service),
        );
        await tester.pumpAndSettle();

        final restoreButton = find.byKey(const Key('premium_restore_button'));

        // Empty restore
        client.customerInfo = _buildCustomerInfo(premiumActive: false);
        await tester.ensureVisible(restoreButton);
        await tester.tap(restoreButton);
        await tester.pumpAndSettle();

        expect(client.restoreCalls, 1);
        expect(service.state.isPremiumActive, isFalse);
        expect(
          find.text(
            'No active Premium subscription was found for this store account.',
          ),
          findsWidgets,
        );

        // Failed restore
        client.restoreError = PlatformException(
          code: '${PurchasesErrorCode.storeProblemError.index}',
          message: 'Store error',
        );
        await tester.ensureVisible(restoreButton);
        await tester.tap(restoreButton);
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Store subscription plans are unavailable on this device right now.',
          ),
          findsWidgets,
        );

        // Successful restore
        client.restoreError = null;
        client.customerInfo = _buildCustomerInfo(premiumActive: true);
        await tester.ensureVisible(restoreButton);
        await tester.tap(restoreButton);
        await tester.pumpAndSettle();

        expect(service.state.isPremiumActive, isTrue);
        expect(
          find.byKey(const Key('premium_active_status_card')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '7. existing Premium user sees Active status & Return action without purchase CTA',
      (tester) async {
        client.customerInfo = _buildCustomerInfo(premiumActive: true);
        var backCalled = false;

        await tester.pumpWidget(
          await _buildTestApp(
            tester: tester,
            service: service,
            onBack: () => backCalled = true,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('premium_active_status_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('premium_purchase_cta_button')),
          findsNothing,
        );
        expect(find.byKey(const Key('premium_pricing_section')), findsNothing);

        final returnBtn = find.byKey(const Key('premium_active_return_button'));
        await tester.ensureVisible(returnBtn);
        await tester.tap(returnBtn);
        expect(backCalled, isTrue);
      },
    );

    testWidgets(
      '8. missing offerings shows unavailable card and Retry reloads offerings',
      (tester) async {
        client.offerings = const Offerings(<String, Offering>{}, current: null);

        await tester.pumpWidget(
          await _buildTestApp(tester: tester, service: service),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('premium_offerings_unavailable_card')),
          findsOneWidget,
        );

        final callsBeforeRetry = client.getOfferingsCalls;
        client.offerings = _buildOfferings(monthlyTrialEligible: true);

        final retryBtn = find.byKey(
          const Key('premium_retry_offerings_button'),
        );
        await tester.ensureVisible(retryBtn);
        await tester.tap(retryBtn);
        await tester.pumpAndSettle();

        expect(client.getOfferingsCalls, greaterThan(callsBeforeRetry));
        expect(
          find.byKey(const Key('premium_package_\$rc_monthly')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '9. opens Terms of Service and Privacy Policy dialogs and Manage Subscription URL',
      (tester) async {
        Uri? launchedUri;
        await tester.pumpWidget(
          await _buildTestApp(
            tester: tester,
            service: service,
            launchUrlOverride: (uri) async {
              launchedUri = uri;
              return true;
            },
          ),
        );
        await tester.pumpAndSettle();

        final manageBtn = find.byKey(
          const Key('premium_manage_subscription_button'),
        );
        await tester.ensureVisible(manageBtn);
        await tester.tap(manageBtn);
        await tester.pump();
        expect(launchedUri?.toString(), contains('subscriptions'));

        final termsBtn = find.byKey(const Key('premium_terms_link_button'));
        await tester.ensureVisible(termsBtn);
        await tester.tap(termsBtn);
        await tester.pumpAndSettle();
        expect(find.byType(LegalDocumentViewerDialog), findsOneWidget);

        Navigator.of(
          tester.element(find.byType(LegalDocumentViewerDialog)),
        ).pop();
        await tester.pumpAndSettle();

        final privacyBtn = find.byKey(const Key('premium_privacy_link_button'));
        await tester.ensureVisible(privacyBtn);
        await tester.tap(privacyBtn);
        await tester.pumpAndSettle();
        expect(find.byType(LegalDocumentViewerDialog), findsOneWidget);
      },
    );

    testWidgets(
      '10. renders cleanly in dark mode, small width (320dp), and 1.3x text scale without overflow',
      (tester) async {
        await tester.pumpWidget(
          await _buildTestApp(
            tester: tester,
            service: service,
            locale: const Locale('tr'),
            themeMode: ThemeMode.dark,
            surfaceSize: const Size(320, 640),
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.byKey(const Key('premium_transparency_card')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('MEOWOIRS PREMIUM'), findsOneWidget);
        expect(RouteUiPolicy.shouldShowBannerAd('/premium'), isFalse);
      },
    );

    testWidgets(
      '11. Premium active user sees redesigned Turkish thank-you screen, benefits, store membership details, and Manage button',
      (tester) async {
        Uri? launchedUri;
        client.offerings = _buildOfferings(
          monthlyPrice: '₺149,99',
          threeMonthPrice: '₺399,99',
          sixMonthPrice: '₺699,99',
        );
        client.customerInfo = _buildCustomerInfo(
          premiumActive: true,
          productIdentifier: 'monthly',
          expirationDate: '2027-01-09T12:00:00Z',
          managementUrl: 'https://play.google.com/store/account/subscriptions?package=com.limanex.meowoirs',
        );
        var backCalled = false;

        await tester.pumpWidget(
          await _buildTestApp(
            tester: tester,
            service: service,
            locale: const Locale('tr'),
            onBack: () => backCalled = true,
            launchUrlOverride: (uri) async {
              launchedUri = uri;
              return true;
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Meowoirs Premium Aktif!'), findsOneWidget);
        expect(
          find.text(
            'Meowoirs Support Pack ile bize destek olduğunuz için teşekkür ederiz! ❤️',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Kedilerinizin hikâyelerini saklamamıza destek olduğunuz için teşekkür ederiz. Premium avantajlarınız artık sizinle.',
          ),
          findsOneWidget,
        );

        expect(find.text('Reklamsız deneyim'), findsOneWidget);
        expect(find.text('Premium özelliklere anında erişim'), findsOneWidget);
        expect(
          find.text('Yeni Premium özelliklere yayınlandıklarında erişim'),
          findsOneWidget,
        );

        expect(find.text('Abonelik planı'), findsOneWidget);
        expect(find.text('Aylık'), findsOneWidget);
        expect(find.text('Abonelik durumu'), findsOneWidget);
        expect(find.text('Aktif · Otomatik yenileniyor'), findsOneWidget);
        expect(find.text('Sonraki yenileme tarihi'), findsOneWidget);
        expect(find.text('Yenileme fiyatı'), findsOneWidget);
        expect(find.text('₺149,99'), findsOneWidget);

        // Purchase cards/CTA must not be displayed.
        expect(find.byKey(const Key('premium_pricing_section')), findsNothing);
        expect(find.byKey(const Key('premium_purchase_cta_button')), findsNothing);

        // Clean apostrophe without \u0027.
        expect(find.text("Meowoirs'e Dön"), findsOneWidget);
        expect(find.textContaining(r'\u0027'), findsNothing);

        final manageBtn = find.byKey(const Key('premium_active_manage_button'));
        await tester.ensureVisible(manageBtn);
        await tester.tap(manageBtn);
        await tester.pump();
        expect(
          launchedUri?.toString(),
          'https://play.google.com/store/account/subscriptions?package=com.limanex.meowoirs',
        );

        final returnBtn = find.byKey(const Key('premium_active_return_button'));
        await tester.ensureVisible(returnBtn);
        await tester.tap(returnBtn);
        expect(backCalled, isTrue);
      },
    );

    testWidgets(
      '12. Premium active user with missing store metadata does not see estimated dates or prices',
      (tester) async {
        client.offerings = const Offerings(<String, Offering>{}, current: null);
        client.customerInfo = _buildCustomerInfo(
          premiumActive: true,
          productIdentifier: 'unknown_sku',
          expirationDate: null,
        );

        await tester.pumpWidget(
          await _buildTestApp(
            tester: tester,
            service: service,
            locale: const Locale('tr'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('premium_active_status_card')), findsOneWidget);
        expect(find.byKey(const Key('premium_detail_plan')), findsNothing);
        expect(find.byKey(const Key('premium_detail_renewal_date')), findsNothing);
        expect(find.byKey(const Key('premium_detail_access_until')), findsNothing);
        expect(find.byKey(const Key('premium_detail_renewal_price')), findsNothing);
        expect(find.byKey(const Key('premium_details_partial_note')), findsOneWidget);
      },
    );

    testWidgets(
      '13. Canceled but not-yet-expired subscription stays on Active screen with access-until date and no renewal price',
      (tester) async {
        client.offerings = _buildOfferings(threeMonthPrice: '₺399,99');
        client.customerInfo = _buildCustomerInfo(
          premiumActive: true,
          willRenew: false,
          productIdentifier: 'three_month',
          expirationDate: '2027-03-09T12:00:00Z',
          unsubscribeDetectedAt: '2026-12-10T10:00:00Z',
        );

        await tester.pumpWidget(
          await _buildTestApp(
            tester: tester,
            service: service,
            locale: const Locale('tr'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('premium_active_status_card')), findsOneWidget);
        expect(find.text('3 Aylık'), findsOneWidget);
        expect(
          find.text('İptal edildi · Bitiş tarihine kadar aktif'),
          findsOneWidget,
        );
        expect(find.text('Erişim bitiş tarihi'), findsOneWidget);
        expect(find.byKey(const Key('premium_detail_renewal_date')), findsNothing);
        expect(find.byKey(const Key('premium_detail_renewal_price')), findsNothing);
        expect(find.byKey(const Key('premium_details_partial_note')), findsNothing);
      },
    );

    testWidgets(
      '14. Turkish purchase screen shows clean Unicode strings, Google Play Auto-Renew text, and full trial disclosure',
      (tester) async {
        client.offerings = _buildOfferings(
          monthlyTrialEligible: true,
          monthlyPrice: '₺149,99',
          threeMonthPrice: '₺399,99',
          sixMonthPrice: '₺699,99',
        );

        await tester.pumpWidget(
          await _buildTestApp(
            tester: tester,
            service: service,
            locale: const Locale('tr'),
            platformOverride: RevenueCatPlatform.android,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Aylık'), findsOneWidget);
        expect(find.text('3 Aylık'), findsOneWidget);
        expect(find.text('6 Aylık'), findsOneWidget);
        expect(find.text('₺149,99'), findsOneWidget);
        expect(find.text('₺399,99'), findsOneWidget);
        expect(find.text('₺699,99'), findsOneWidget);

        expect(find.textContaining("Meowoirs'i destekleyin"), findsOneWidget);
        expect(find.textContaining(r'\u0027'), findsNothing);

        expect(
          find.text(
            'Aboneliğiniz, iptal edilmediği sürece her fatura döneminde otomatik olarak yenilenir. Ödeme Google Play hesabınız üzerinden tahsil edilir. Aboneliğinizi istediğiniz zaman Google Play ayarlarınızdan yönetebilir veya iptal edebilirsiniz.',
          ),
          findsOneWidget,
        );

        final trialDetail = find.byKey(const Key('premium_trial_billing_detail'));
        expect(trialDetail, findsOneWidget);
        expect(
          find.text(
            '3 günlük ücretsiz deneme: Deneme süresince ücret alınmaz. İlk ücret (₺149,99), deneme süresi sona erdiğinde mağaza hesabınızdan tahsil edilir. Abonelik iptal edilmediği sürece her ay ₺149,99 olarak yenilenir.',
          ),
          findsOneWidget,
        );

        // Switching to iOS platform uses platform-agnostic renewal notice.
        await tester.pumpWidget(
          await _buildTestApp(
            tester: tester,
            service: service,
            locale: const Locale('tr'),
            platformOverride: RevenueCatPlatform.ios,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Google Play'),
          findsNothing,
        );
      },
    );

    testWidgets(
      '15. Purchase completing without active premium entitlement does NOT show Premium Active screen',
      (tester) async {
        client.purchaseGrantsPremium = false;

        await tester.pumpWidget(
          await _buildTestApp(
            tester: tester,
            service: service,
            locale: const Locale('tr'),
          ),
        );
        await tester.pumpAndSettle();

        final cta = find.byKey(const Key('premium_purchase_cta_button'));
        await tester.ensureVisible(cta);
        await tester.tap(cta);
        await tester.pumpAndSettle();

        expect(client.purchaseCalls, 1);
        expect(service.state.isPremiumActive, isFalse);
        expect(find.byKey(const Key('premium_active_status_card')), findsNothing);
        expect(find.byKey(const Key('premium_outcome_banner')), findsOneWidget);
        expect(
          find.text(
            'Satın alma işleminiz mağaza onayı bekliyor. Onaylandığında Premium otomatik olarak etkinleşir.',
          ),
          findsWidgets,
        );
      },
    );

    testWidgets(
      '16. Subscription expiration returns user to 3 plans and preserves local cats, memories, notes, and photos',
      (tester) async {
        final localRepo = InMemoryMeowoirsRepository();
        addTearDown(localRepo.dispose);

        List<Cat> latestCats = const <Cat>[];
        List<Memory> latestMemories = const <Memory>[];
        final catsSub = localRepo.getCats().listen((cats) => latestCats = cats);
        final memSub = localRepo.getAllMemories().listen(
          (memories) => latestMemories = memories,
        );
        addTearDown(catsSub.cancel);
        addTearDown(memSub.cancel);

        await localRepo.addCat(
          const Cat(
            id: 'cat-1',
            name: 'Pamuk',
            type: CatType.home,
            photoUri: '/local/photos/pamuk.jpg',
            note: 'Pencere kenarı',
            createdAt: 1700000000000,
          ),
        );
        await localRepo.addMemory(
          const Memory(
            id: 'mem-1',
            catId: 'cat-1',
            catName: 'Pamuk',
            note: 'Güneşte uyudu',
            photoUri: '/local/photos/mem1.jpg',
            createdAt: 1700000500000,
          ),
        );

        client.customerInfo = _buildCustomerInfo(premiumActive: true);

        await tester.pumpWidget(
          await _buildTestApp(
            tester: tester,
            service: service,
            locale: const Locale('tr'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('premium_active_status_card')), findsOneWidget);
        expect(find.byKey(const Key('premium_pricing_section')), findsNothing);

        // Emit canceled (still active) -> still shows Active screen.
        client.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            willRenew: false,
            unsubscribeDetectedAt: '2026-12-12T10:00:00Z',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('premium_active_status_card')), findsOneWidget);

        // Emit expired -> returns to purchase plans screen.
        client.emitCustomerInfo(_buildCustomerInfo(premiumActive: false));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('premium_active_status_card')), findsNothing);
        expect(find.byKey(const Key('premium_pricing_section')), findsOneWidget);
        expect(
          find.byKey(const Key('premium_package_\$rc_monthly')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('premium_package_\$rc_three_month')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('premium_package_\$rc_six_month')),
          findsOneWidget,
        );

        // Local user data remains untouched.
        await tester.pump();
        expect(latestCats.length, 1);
        expect(latestCats.single.name, 'Pamuk');
        expect(latestCats.single.note, 'Pencere kenarı');
        expect(latestCats.single.photoUri, '/local/photos/pamuk.jpg');
        expect(latestMemories.length, 1);
        expect(latestMemories.single.note, 'Güneşte uyudu');
        expect(latestMemories.single.photoUri, '/local/photos/mem1.jpg');
      },
    );

    testWidgets(
      '17. No Premium localization string across all 10 locales contains raw \\u0027 or \\u escapes',
      (tester) async {
        for (final locale in AppLocalizations.supportedLocales) {
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  final strings = <String>[
                    l10n.premiumActiveTitle,
                    l10n.premiumActiveThanks,
                    l10n.premiumActiveDescription,
                    l10n.premiumActiveSubtitle,
                    l10n.premiumActiveReturnCta,
                    l10n.premiumActiveBenefitsTitle,
                    l10n.premiumActiveBenefitAdFree,
                    l10n.premiumActiveBenefitInstantAccess,
                    l10n.premiumActiveBenefitNewFeatures,
                    l10n.premiumMembershipTitle,
                    l10n.premiumDetailPlan,
                    l10n.premiumDetailStatus,
                    l10n.premiumDetailNextRenewal,
                    l10n.premiumDetailAccessUntil,
                    l10n.premiumDetailRenewalPrice,
                    l10n.premiumStatusActiveRenewing,
                    l10n.premiumStatusTrial,
                    l10n.premiumStatusCancelled,
                    l10n.premiumStatusNonRenewing,
                    l10n.premiumStatusBillingIssue,
                    l10n.premiumDetailsPartial,
                    l10n.premiumAutoRenewNoticeGooglePlay,
                    l10n.premiumTrialDisclosure(3, r'$4.99', l10n.premiumRenewalPeriodMonthly),
                    l10n.premiumHeroSubtitle,
                    l10n.premiumEntrySubtitle,
                    l10n.premiumPurchaseSuccess,
                    l10n.premiumManageSubscription,
                    l10n.premiumRestorePurchases,
                  ];
                  for (final s in strings) {
                    expect(s.trim(), isNotEmpty, reason: 'Locale $locale');
                    expect(s, isNot(contains(r'\u0027')), reason: 'Locale $locale: $s');
                    expect(s, isNot(contains(r'\u0026')), reason: 'Locale $locale: $s');
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          );
          await tester.pump();
        }
      },
    );

    testWidgets(
      '18. Billing issue and Trial -> Paid transition render accurate Turkish membership status without fake data',
      (tester) async {
        client.offerings = _buildOfferings(monthlyPrice: '₺149,99');
        client.customerInfo = _buildCustomerInfo(
          premiumActive: true,
          periodType: PeriodType.trial,
          willRenew: true,
          productIdentifier: 'monthly',
          expirationDate: '2026-12-12T12:00:00Z',
        );

        await tester.pumpWidget(
          await _buildTestApp(
            tester: tester,
            service: service,
            locale: const Locale('tr'),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Ücretsiz deneme · Otomatik yenileniyor'),
          findsOneWidget,
        );
        expect(find.text('₺149,99'), findsOneWidget);

        // Trial converts to Paid
        client.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            periodType: PeriodType.normal,
            willRenew: true,
            productIdentifier: 'monthly',
            expirationDate: '2027-01-12T12:00:00Z',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Aktif · Otomatik yenileniyor'), findsOneWidget);

        // Billing issue / grace period
        client.emitCustomerInfo(
          _buildCustomerInfo(
            premiumActive: true,
            willRenew: true,
            productIdentifier: 'monthly',
            billingIssueDetectedAt: '2027-01-12T12:00:00Z',
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Ödeme sorunu · Ödeme yönteminizi kontrol edin'),
          findsOneWidget,
        );
      },
    );
  });

  group('PremiumSubscriptionDetails', () {
    test('resolves plan, status, expiration, and matched price for active renewing subscription', () {
      final offerings = _buildOfferings(
        monthlyPrice: '₺149,99',
        threeMonthPrice: '₺399,99',
        sixMonthPrice: '₺699,99',
      );
      final info = _buildCustomerInfo(
        premiumActive: true,
        productIdentifier: 'six_month',
        expirationDate: '2027-06-09T12:00:00Z',
      );

      final details = PremiumSubscriptionDetails.fromCustomerInfo(
        info,
        packages: offerings.current!.availablePackages,
      );

      expect(details, isNotNull);
      expect(details!.tier, PremiumPlanTier.sixMonths);
      expect(details.status, PremiumSubscriptionStatus.activeRenewing);
      expect(details.willRenew, isTrue);
      expect(details.expirationDate, isNotNull);
      expect(details.renewalPriceString, '₺699,99');
      expect(details.hasMissingFields, isFalse);
    });

    test('matches Google Play subId:basePlanId exactly and omits price on mismatch or ambiguity', () {
      Package makePlayPackage(String id, PackageType type, String productId, String price) {
        return Package(
          id,
          type,
          StoreProduct(productId, 'Title', 'Desc', 9.99, price, 'TRY'),
          const PresentedOfferingContext('default', null, null),
        );
      }

      final pkgMonthly = makePlayPackage(
        RevenueCatConfig.monthlyPackageId,
        PackageType.monthly,
        'support_sub:monthly-base',
        '₺149,99',
      );
      final pkgThreeMonth = makePlayPackage(
        RevenueCatConfig.threeMonthPackageId,
        PackageType.threeMonth,
        'support_sub:three-month-base',
        '₺399,99',
      );

      final exactInfo = _buildCustomerInfo(
        premiumActive: true,
        productIdentifier: 'support_sub',
        productPlanIdentifier: 'three-month-base',
      );
      final exactDetails = PremiumSubscriptionDetails.fromCustomerInfo(
        exactInfo,
        packages: <Package>[pkgMonthly, pkgThreeMonth],
      );
      expect(exactDetails!.tier, PremiumPlanTier.threeMonths);
      expect(exactDetails.renewalPriceString, '₺399,99');

      final mismatchedInfo = _buildCustomerInfo(
        premiumActive: true,
        productIdentifier: 'support_sub',
        productPlanIdentifier: 'other-base',
      );
      final mismatchedDetails = PremiumSubscriptionDetails.fromCustomerInfo(
        mismatchedInfo,
        packages: <Package>[pkgMonthly, pkgThreeMonth],
      );
      expect(mismatchedDetails!.renewalPriceString, isNull);

      final ambiguousInfo = _buildCustomerInfo(
        premiumActive: true,
        productIdentifier: 'support_sub',
        productPlanIdentifier: null,
      );
      final ambiguousDetails = PremiumSubscriptionDetails.fromCustomerInfo(
        ambiguousInfo,
        packages: <Package>[pkgMonthly, pkgThreeMonth],
      );
      expect(ambiguousDetails!.renewalPriceString, isNull);
    });

    test('maps trial, canceled, non-renewing, billing issue, and missing fields accurately', () {
      final offerings = _buildOfferings();
      final packages = offerings.current!.availablePackages;

      final trialDetails = PremiumSubscriptionDetails.fromCustomerInfo(
        _buildCustomerInfo(
          premiumActive: true,
          periodType: PeriodType.trial,
          willRenew: true,
        ),
        packages: packages,
      );
      expect(trialDetails!.status, PremiumSubscriptionStatus.trial);

      final cancelledDetails = PremiumSubscriptionDetails.fromCustomerInfo(
        _buildCustomerInfo(
          premiumActive: true,
          willRenew: false,
          unsubscribeDetectedAt: '2026-12-10T00:00:00Z',
        ),
        packages: packages,
      );
      expect(cancelledDetails!.status, PremiumSubscriptionStatus.cancelled);
      expect(cancelledDetails.renewalPriceString, isNull);
      expect(cancelledDetails.hasMissingFields, isFalse);

      final nonRenewingDetails = PremiumSubscriptionDetails.fromCustomerInfo(
        _buildCustomerInfo(
          premiumActive: true,
          willRenew: false,
        ),
        packages: packages,
      );
      expect(nonRenewingDetails!.status, PremiumSubscriptionStatus.nonRenewing);

      final billingIssueDetails = PremiumSubscriptionDetails.fromCustomerInfo(
        _buildCustomerInfo(
          premiumActive: true,
          billingIssueDetectedAt: '2026-12-11T00:00:00Z',
        ),
        packages: packages,
      );
      expect(billingIssueDetails!.status, PremiumSubscriptionStatus.billingIssue);

      final missingDetails = PremiumSubscriptionDetails.fromCustomerInfo(
        _buildCustomerInfo(
          premiumActive: true,
          productIdentifier: 'custom_unknown',
          expirationDate: null,
        ),
        packages: const <Package>[],
      );
      expect(missingDetails!.tier, isNull);
      expect(missingDetails.expirationDate, isNull);
      expect(missingDetails.renewalPriceString, isNull);
      expect(missingDetails.hasMissingFields, isTrue);

      expect(
        PremiumSubscriptionDetails.fromCustomerInfo(
          _buildCustomerInfo(premiumActive: false),
          packages: packages,
        ),
        isNull,
      );
    });
  });
}
