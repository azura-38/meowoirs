import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/features/premium/premium_package_helper.dart';
import 'package:meowoirs/features/premium/premium_paywall_screen.dart';
import 'package:meowoirs/services/purchases/revenuecat_config.dart';
import 'package:meowoirs/services/purchases/revenuecat_models.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:meowoirs/services/purchases/storekit_preview_catalog.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// StoreKit Preview catalog tests: catalog contents, .storekit file parity,
/// fallback wiring, and the paywall purchase gate for preview packages.
void main() {
  group('StoreKitPreviewCatalog — catalog contents', () {
    test('exposes exactly three packages in canonical order', () {
      final packages = StoreKitPreviewCatalog.previewPackages;
      expect(packages.length, 3);
      expect(packages[0].identifier, RevenueCatConfig.monthlyPackageId);
      expect(packages[1].identifier, RevenueCatConfig.threeMonthPackageId);
      expect(packages[2].identifier, RevenueCatConfig.sixMonthPackageId);
    });

    test('products mirror the .storekit configuration', () {
      final monthly = StoreKitPreviewCatalog.monthlyPreview;
      expect(
        monthly.storeProduct.identifier,
        'com.limanex.meowoirs.premium.monthly',
      );
      expect(monthly.storeProduct.price, 4.99);
      expect(monthly.storeProduct.priceString, '\$4.99');
      expect(monthly.storeProduct.subscriptionPeriod, 'P1M');

      final threeMonth = StoreKitPreviewCatalog.threeMonthPreview;
      expect(
        threeMonth.storeProduct.identifier,
        'com.limanex.meowoirs.premium.3months',
      );
      expect(threeMonth.storeProduct.price, 13.50);
      expect(threeMonth.storeProduct.priceString, '\$13.50');
      expect(threeMonth.storeProduct.subscriptionPeriod, 'P3M');
      expect(threeMonth.storeProduct.introductoryPrice, isNull);

      final sixMonth = StoreKitPreviewCatalog.sixMonthPreview;
      expect(
        sixMonth.storeProduct.identifier,
        'com.limanex.meowoirs.premium.6months',
      );
      expect(sixMonth.storeProduct.price, 26.00);
      expect(sixMonth.storeProduct.priceString, '\$26.00');
      expect(sixMonth.storeProduct.subscriptionPeriod, 'P6M');
      expect(sixMonth.storeProduct.introductoryPrice, isNull);
    });

    test('monthly carries a 3-day free introductory phase', () {
      final intro = StoreKitPreviewCatalog.monthlyPreview
          .storeProduct
          .introductoryPrice;
      expect(intro, isNotNull);
      expect(intro!.price, 0.0);
      expect(intro.periodUnit, PeriodUnit.day);
      expect(intro.periodNumberOfUnits, 3);
    });

    test('isPreviewPackage identifies catalog instances only', () {
      for (final package in StoreKitPreviewCatalog.previewPackages) {
        expect(StoreKitPreviewCatalog.isPreviewPackage(package), isTrue);
      }
      final unrelated = Package(
        'custom',
        PackageType.custom,
        StoreProduct('other', 'Other', 'Other', 1.0, '\$1.00', 'USD'),
        const PresentedOfferingContext('default', null, null),
      );
      expect(StoreKitPreviewCatalog.isPreviewPackage(unrelated), isFalse);
    });
  });

  group('StoreKitPreviewCatalog — paywall helper interop', () {
    test('monthly resolves a 3-day trial; other tiers resolve none', () {
      expect(
        PremiumPackageHelper.eligibleFreeTrialDays(
          StoreKitPreviewCatalog.monthlyPreview,
        ),
        3,
      );
      expect(
        PremiumPackageHelper.eligibleFreeTrialDays(
          StoreKitPreviewCatalog.threeMonthPreview,
        ),
        isNull,
      );
      expect(
        PremiumPackageHelper.eligibleFreeTrialDays(
          StoreKitPreviewCatalog.sixMonthPreview,
        ),
        isNull,
      );
    });

    test('default package selection prefers monthly', () {
      final selected = PremiumPackageHelper.resolveDefaultPackage(
        StoreKitPreviewCatalog.previewPackages,
      );
      expect(identical(selected, StoreKitPreviewCatalog.monthlyPreview),
          isTrue);
    });
  });

  group('StoreKitPreviewCatalog — fallback resolution', () {
    test('preview mode falls back to the catalog only when real is empty', () {
      final real = <Package>[
        Package(
          RevenueCatConfig.monthlyPackageId,
          PackageType.monthly,
          StoreProduct('monthly', 'Real', 'Real', 4.99, '\$4.99', 'USD'),
          const PresentedOfferingContext('default', null, null),
        ),
      ];

      // Non-preview builds never fall back.
      expect(
        identical(
          StoreKitPreviewCatalog.effectivePackages(
            const <Package>[],
            previewMode: false,
          ),
          const <Package>[],
        ),
        isTrue,
      );

      // Preview mode + empty real packages -> preview catalog.
      final fallback = StoreKitPreviewCatalog.effectivePackages(
        const <Package>[],
        previewMode: true,
      );
      expect(fallback.length, 3);

      // Preview mode + non-empty real packages -> real packages win.
      final resolved = StoreKitPreviewCatalog.effectivePackages(
        real,
        previewMode: true,
      );
      expect(identical(resolved, real), isTrue);
    });
  });

  group('MeowoirsStoreKitPreview.storekit — file parity', () {
    test('defines the premium group with the three configured products', () {
      final file = File(
        'ios/Runner/MeowoirsStoreKitPreview.storekit',
      );
      expect(file.existsSync(), isTrue,
          reason: 'StoreKit preview config must be committed');
      final config = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

      final groups =
          config['subscriptionGroups'] as List<dynamic>;
      expect(groups.length, 1);
      final group = groups.first as Map<String, dynamic>;
      expect(group['id'], 'premium');

      final subs = group['subscriptions'] as List<dynamic>;
      expect(subs.length, 3);

      final byProduct = <String, Map<String, dynamic>>{
        for (final sub in subs)
          (sub as Map<String, dynamic>)['productID'] as String:
              sub as Map<String, dynamic>,
      };
      expect(byProduct.keys, containsAll(<String>[
        'com.limanex.meowoirs.premium.monthly',
        'com.limanex.meowoirs.premium.3months',
        'com.limanex.meowoirs.premium.6months',
      ]));

      final monthly = byProduct['com.limanex.meowoirs.premium.monthly']!;
      expect(monthly['displayPrice'], '4.99');
      expect(monthly['recurringSubscriptionPeriod'], 'P1M');
      final intro = monthly['introductoryOffer'] as Map<String, dynamic>?;
      expect(intro, isNotNull,
          reason: 'monthly must carry the 3-day free trial');
      expect(intro!['paymentMode'], 'free');
      expect(intro['subscriptionPeriod'], 'P3D');

      expect(
        byProduct['com.limanex.meowoirs.premium.3months']!['displayPrice'],
        '13.50',
      );
      expect(
        byProduct['com.limanex.meowoirs.premium.3months']![
            'recurringSubscriptionPeriod'],
        'P3M',
      );
      expect(
        byProduct['com.limanex.meowoirs.premium.6months']!['displayPrice'],
        '26.00',
      );
      expect(
        byProduct['com.limanex.meowoirs.premium.6months']![
            'recurringSubscriptionPeriod'],
        'P6M',
      );
    });

    test('Runner scheme references the StoreKit configuration', () {
      final scheme = File(
        'ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme',
      );
      expect(scheme.existsSync(), isTrue);
      expect(
        scheme.readAsStringSync().contains('MeowoirsStoreKitPreview.storekit'),
        isTrue,
        reason: 'LaunchAction must bind the StoreKit configuration',
      );
    });
  });

  group('Paywall — StoreKit preview fallback (end to end)', () {
    testWidgets(
      'shows the three preview packages with trial and blocks purchases',
      (tester) async {
        tester.view.physicalSize = const Size(412, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final client = _EmptyStoreClient();
        final service = RevenueCatService(
          client: client,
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
              home: const PremiumPaywallScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // The pricing section renders the three StoreKit preview packages.
        await tester.scrollUntilVisible(
          find.text('\$4.99'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('\$4.99'), findsOneWidget);
        expect(find.text('\$13.50'), findsOneWidget);
        expect(find.text('\$26.00'), findsOneWidget);
        expect(
          find.byKey(const Key('premium_storekit_preview_banner')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('premium_trial_badge_\$rc_monthly')),
          findsOneWidget,
          reason: 'monthly must show the 3-day free trial badge',
        );

        // Subscribe is gated for preview packages: a notice is shown and
        // the store client is NEVER called.
        await tester.scrollUntilVisible(
          find.byKey(const Key('premium_purchase_cta_button')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('premium_purchase_cta_button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('premium_storekit_preview_snackbar')),
          findsOneWidget,
        );
        expect(
          client.purchaseCalls,
          0,
          reason: 'preview packages must never reach the store',
        );

        // Restore & subscription management remain available.
        expect(
          find.byKey(const Key('premium_restore_button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'without preview mode, empty offerings still show the unavailable card',
      (tester) async {
        tester.view.physicalSize = const Size(412, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final client = _EmptyStoreClient();
        final service = RevenueCatService(
          client: client,
          platformResolver: () => RevenueCatPlatform.ios,
          iosApiKeyOverride: 'appl_preview_test_key_0000000000',
        );
        addTearDown(service.dispose);
        await service.initialize();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              revenueCatServiceProvider.overrideWithValue(service),
              // Production behavior: preview fallback disabled.
              storekitPreviewModeProvider.overrideWithValue(false),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const PremiumPaywallScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.byKey(const Key('premium_offerings_unavailable_card')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('premium_offerings_unavailable_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('premium_storekit_preview_banner')),
          findsNothing,
          reason: 'preview prices must never appear without preview mode',
        );
      },
    );
  });
}

/// Minimal RevenueCat client fake whose offerings resolve EMPTY, simulating
/// an iOS simulator without App Store products (the ZIP preview scenario).
class _EmptyStoreClient implements RevenueCatClient {
  int purchaseCalls = 0;
  int restoreCalls = 0;

  CustomerInfo _customerInfo = CustomerInfo(
    EntitlementInfos(const <String, EntitlementInfo>{},
        const <String, EntitlementInfo>{}),
    const <String, String?>{},
    const <String>[],
    const <String>[],
    const <StoreTransaction>[],
    '2026-12-22T00:00:00Z',
    'rc_preview_user',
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
  Future<PurchaseResult> purchasePackage(Package package) async {
    purchaseCalls++;
    throw PlatformException(
      code: 'PURCHASE_FAILED',
      message: 'unexpected purchase attempt in preview test',
    );
  }

  @override
  Future<CustomerInfo> restorePurchases() async {
    restoreCalls++;
    return _customerInfo;
  }

  @override
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) {}

  @override
  void removeCustomerInfoUpdateListener(
      CustomerInfoUpdateListener listener) {}
}
