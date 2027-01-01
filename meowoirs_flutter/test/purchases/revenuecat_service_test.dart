import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/main.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRevenueCatClient implements RevenueCatClient {
  int configureCalls = 0;
  int getCustomerInfoCalls = 0;
  int invalidateCacheCalls = 0;
  int getOfferingsCalls = 0;
  int purchaseCalls = 0;
  int restoreCalls = 0;
  String? lastConfiguredApiKey;
  bool configured = false;
  Object? configureError;
  Object? getCustomerInfoError;
  Object? getOfferingsError;
  Object? purchaseError;
  Object? restoreError;
  Completer<PurchaseResult>? pendingPurchaseCompleter;
  Completer<CustomerInfo>? pendingRestoreCompleter;
  Completer<CustomerInfo>? pendingCustomerInfoCompleter;

  CustomerInfo customerInfo = _buildCustomerInfo(premiumActive: false);
  CustomerInfo? followUpCustomerInfo;
  Offerings offerings = _buildDefaultOfferings();

  final Set<CustomerInfoUpdateListener> listeners =
      <CustomerInfoUpdateListener>{};

  void emitCustomerInfoUpdate(CustomerInfo info) {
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
    configureCalls++;
    if (configureError != null) {
      throw configureError!;
    }
    lastConfiguredApiKey = configuration.apiKey;
    configured = true;
  }

  @override
  Future<CustomerInfo> getCustomerInfo() async {
    getCustomerInfoCalls++;
    if (pendingCustomerInfoCompleter != null) {
      return pendingCustomerInfoCompleter!.future;
    }
    if (getCustomerInfoError != null) {
      throw getCustomerInfoError!;
    }
    return customerInfo;
  }

  @override
  Future<void> invalidateCustomerInfoCache() async {
    invalidateCacheCalls++;
  }

  @override
  Future<Offerings> getOfferings() async {
    getOfferingsCalls++;
    if (getOfferingsError != null) {
      throw getOfferingsError!;
    }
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
    final resultInfo = customerInfo;
    if (followUpCustomerInfo != null) {
      customerInfo = followUpCustomerInfo!;
    }
    return PurchaseResult(
      resultInfo,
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
    if (pendingRestoreCompleter != null) {
      return pendingRestoreCompleter!.future;
    }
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
  bool isActive = true,
  bool willRenew = true,
  PeriodType periodType = PeriodType.normal,
  String? expirationDate = '2027-01-09T12:00:00Z',
  String? unsubscribeDetectedAt,
  String? billingIssueDetectedAt,
  String requestDate = '2026-12-09T12:00:00Z',
}) {
  final entitlementsMap = <String, EntitlementInfo>{};
  final activeMap = <String, EntitlementInfo>{};
  if (premiumActive) {
    final entitlement = EntitlementInfo(
      'premium',
      isActive,
      willRenew,
      '2026-12-09T12:00:00Z',
      '2026-12-09T12:00:00Z',
      'monthly',
      true,
      periodType: periodType,
      expirationDate: expirationDate,
      unsubscribeDetectedAt: unsubscribeDetectedAt,
      billingIssueDetectedAt: billingIssueDetectedAt,
    );
    entitlementsMap['premium'] = entitlement;
    activeMap['premium'] = entitlement;
  }
  return CustomerInfo(
    EntitlementInfos(entitlementsMap, activeMap),
    const <String, String?>{},
    premiumActive ? const <String>['monthly'] : const <String>[],
    premiumActive ? const <String>['monthly'] : const <String>[],
    const <StoreTransaction>[],
    '2026-12-09T00:00:00Z',
    'rc_user_1',
    const <String, String?>{},
    requestDate,
    managementURL: 'https://play.google.com/store/account/subscriptions',
  );
}

Package _buildPackage({
  required String packageId,
  required PackageType packageType,
  required String productId,
  required double price,
  required String priceString,
}) {
  return Package(
    packageId,
    packageType,
    StoreProduct(
      productId,
      'Meowoirs Premium ($productId)',
      'Meowoirs Premium',
      price,
      priceString,
      'USD',
      productCategory: ProductCategory.subscription,
    ),
    const PresentedOfferingContext('default', null, null),
  );
}

Offerings _buildDefaultOfferings({bool reversePackageOrder = false}) {
  final monthly = _buildPackage(
    packageId: RevenueCatConfig.monthlyPackageId,
    packageType: PackageType.monthly,
    productId: RevenueCatConfig.monthlyProductId,
    price: 4.99,
    priceString: r'$4.99',
  );
  final threeMonth = _buildPackage(
    packageId: RevenueCatConfig.threeMonthPackageId,
    packageType: PackageType.threeMonth,
    productId: RevenueCatConfig.threeMonthProductId,
    price: 13.50,
    priceString: r'$13.50',
  );
  final sixMonth = _buildPackage(
    packageId: RevenueCatConfig.sixMonthPackageId,
    packageType: PackageType.sixMonth,
    productId: RevenueCatConfig.sixMonthProductId,
    price: 26.00,
    priceString: r'$26.00',
  );

  final packages = reversePackageOrder
      ? <Package>[sixMonth, threeMonth, monthly]
      : <Package>[monthly, threeMonth, sixMonth];

  final offering = Offering(
    RevenueCatConfig.defaultOfferingId,
    'Meowoirs Premium',
    const <String, Object>{},
    packages,
    monthly: monthly,
    threeMonth: threeMonth,
    sixMonth: sixMonth,
  );
  return Offerings(<String, Offering>{
    offering.identifier: offering,
  }, current: offering);
}

void main() {
  const validAndroidKey = 'goog_test_public_android_sdk_key_12345';
  const validIosKey = 'appl_test_public_ios_sdk_key_12345';

  group('RevenueCatConfig security and validation', () {
    test('rejects missing keys, secret keys, and cross-platform keys', () {
      expect(
        RevenueCatConfig.isValidPublicSdkKey(
          '',
          platform: RevenueCatPlatform.android,
        ),
        isFalse,
      );
      expect(
        RevenueCatConfig.isValidPublicSdkKey(
          'sk_secret_key_never_ship',
          platform: RevenueCatPlatform.android,
        ),
        isFalse,
      );
      expect(
        RevenueCatConfig.isValidPublicSdkKey(
          validIosKey,
          platform: RevenueCatPlatform.android,
        ),
        isFalse,
      );
      expect(
        RevenueCatConfig.isValidPublicSdkKey(
          validAndroidKey,
          platform: RevenueCatPlatform.android,
        ),
        isTrue,
      );
      expect(
        RevenueCatConfig.isValidPublicSdkKey(
          validIosKey,
          platform: RevenueCatPlatform.ios,
        ),
        isTrue,
      );
    });

    test('redacts sensitive SDK keys before logging', () {
      expect(RevenueCatConfig.redactApiKey(null), '<missing>');
      expect(RevenueCatConfig.redactApiKey(''), '<missing>');
      expect(RevenueCatConfig.redactApiKey(validAndroidKey), 'goog_***');
      expect(RevenueCatConfig.redactApiKey(validIosKey), 'appl_***');
      expect(
        RevenueCatConfig.redactApiKey('sk_live_secret'),
        'sk_*** (rejected)',
      );
    });
  });

  group('RevenueCatService', () {
    late _FakeRevenueCatClient client;
    late RevenueCatService service;

    setUp(() {
      client = _FakeRevenueCatClient();
      service = RevenueCatService(
        client: client,
        platformResolver: () => RevenueCatPlatform.android,
        androidApiKeyOverride: validAndroidKey,
        iosApiKeyOverride: validIosKey,
        clock: () => DateTime.utc(2026, 12, 9, 12, 0),
      );
    });

    tearDown(() {
      service.dispose();
    });

    test('1. initializes successfully with valid Android public key', () async {
      final status = await service.initialize();

      expect(status, RevenueCatInitializationStatus.initialized);
      expect(service.isInitialized, isTrue);
      expect(client.configureCalls, 1);
      expect(client.lastConfiguredApiKey, validAndroidKey);
      expect(client.listeners.length, 1);
      expect(service.state.currentOffering?.identifier, 'default');
      expect(service.state.availablePackages.length, 3);
    });

    test(
      '2. prevents duplicate initialization sequentially and concurrently',
      () async {
        final results = await Future.wait<RevenueCatInitializationStatus>([
          service.initialize(),
          service.initialize(),
          service.initialize(),
        ]);

        expect(
          results,
          everyElement(RevenueCatInitializationStatus.initialized),
        );
        final second = await service.initialize();
        expect(second, RevenueCatInitializationStatus.initialized);
        expect(client.configureCalls, 1);
        expect(client.listeners.length, 1);
      },
    );

    test('3. handles missing SDK key safely without crashing', () async {
      final missingService = RevenueCatService(
        client: client,
        platformResolver: () => RevenueCatPlatform.android,
        androidApiKeyOverride: '',
      );
      addTearDown(missingService.dispose);

      final status = await missingService.initialize();

      expect(status, RevenueCatInitializationStatus.disabledMissingConfig);
      expect(missingService.isInitialized, isFalse);
      expect(
        missingService.state.lastError?.type,
        RevenueCatErrorType.missingConfiguration,
      );
      expect(client.configureCalls, 0);
    });

    test(
      '3b. does not initialize RevenueCat before Legal 1.3 consent and initializes once after consent',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final prefs = await SharedPreferences.getInstance();
        final prefsRepo = PreferencesRepository(prefs);

        final consentedService = RevenueCatService(
          client: client,
          platformResolver: () => RevenueCatPlatform.android,
          androidApiKeyOverride: validAndroidKey,
        );
        addTearDown(consentedService.dispose);

        final beforeConsent =
            await initializeStartupRevenueCatIfLegallyConsented(
              prefsRepo,
              service: consentedService,
            );
        expect(beforeConsent, RevenueCatInitializationStatus.uninitialized);
        expect(consentedService.isInitialized, isFalse);
        expect(client.configureCalls, 0);

        await prefsRepo.acceptLegalConsent(
          version: AppConfig.currentLegalVersion,
        );

        final afterConsent =
            await initializeStartupRevenueCatIfLegallyConsented(
              prefsRepo,
              service: consentedService,
            );
        expect(afterConsent, RevenueCatInitializationStatus.initialized);
        expect(consentedService.isInitialized, isTrue);
        expect(client.configureCalls, 1);

        final secondAfterConsent = await consentedService
            .initializeIfLegallyConsented(
              hasAcceptedRequiredLegalVersion: true,
            );
        expect(secondAfterConsent, RevenueCatInitializationStatus.initialized);
        expect(client.configureCalls, 1);
      },
    );

    test('4. detects active premium entitlement', () async {
      client.customerInfo = _buildCustomerInfo(premiumActive: true);
      await service.initialize();

      final active = await service.isPremiumActive();
      expect(active, isTrue);
      expect(service.state.isPremiumActive, isTrue);
    });

    test('5. detects inactive premium entitlement', () async {
      client.customerInfo = _buildCustomerInfo(premiumActive: false);
      await service.initialize();

      final active = await service.isPremiumActive();
      expect(active, isFalse);
      expect(service.state.isPremiumActive, isFalse);
    });

    test('6. handles unavailable offering cleanly', () async {
      client.offerings = const Offerings(<String, Offering>{}, current: null);
      await service.initialize();

      final offering = await service.getCurrentOffering();
      final packages = await service.getAvailablePackages();

      expect(offering, isNull);
      expect(packages, isEmpty);
      expect(service.state.currentOffering, isNull);
      expect(service.state.availablePackages, isEmpty);
    });

    test('7. retrieves and canonically orders available packages', () async {
      client.offerings = _buildDefaultOfferings(reversePackageOrder: true);
      await service.initialize();

      final packages = await service.getAvailablePackages();
      expect(packages.map((p) => p.identifier).toList(), <String>[
        RevenueCatConfig.monthlyPackageId,
        RevenueCatConfig.threeMonthPackageId,
        RevenueCatConfig.sixMonthPackageId,
      ]);
      expect(service.state.monthlyPackage?.storeProduct.identifier, 'monthly');
      expect(
        service.state.threeMonthPackage?.storeProduct.identifier,
        'three_month',
      );
      expect(
        service.state.sixMonthPackage?.storeProduct.identifier,
        'six_month',
      );
    });

    test(
      '8. successful purchase refreshes CustomerInfo and confirms premium',
      () async {
        await service.initialize();
        client.customerInfo = _buildCustomerInfo(premiumActive: true);
        client.followUpCustomerInfo = _buildCustomerInfo(premiumActive: true);

        final outcome = await service.purchaseMonthly();

        expect(outcome.status, RevenueCatPurchaseStatus.purchasedWithPremium);
        expect(outcome.isSuccess, isTrue);
        expect(outcome.isPremiumActive, isTrue);
        expect(service.state.isPremiumActive, isTrue);
        expect(client.purchaseCalls, 1);
        expect(client.getCustomerInfoCalls, greaterThanOrEqualTo(2));
      },
    );

    test(
      '8b. classifies purchase without active premium entitlement as pending (never success)',
      () async {
        await service.initialize();
        client.customerInfo = _buildCustomerInfo(premiumActive: false);
        client.followUpCustomerInfo = _buildCustomerInfo(premiumActive: false);

        final outcome = await service.purchaseThreeMonth();

        expect(
          outcome.status,
          RevenueCatPurchaseStatus.purchasedPendingEntitlement,
        );
        expect(outcome.isSuccess, isFalse);
        expect(outcome.isPending, isTrue);
        expect(outcome.isFailure, isFalse);
        expect(outcome.isPremiumActive, isFalse);
        expect(outcome.error?.type, RevenueCatErrorType.paymentPending);
        expect(service.state.isPremiumActive, isFalse);
        expect(service.state.isBusy, isFalse);
      },
    );

    test(
      '8c. maps Google Play paymentPendingError to pending status cleanly',
      () async {
        await service.initialize();
        client.purchaseError = PlatformException(
          code: '${PurchasesErrorCode.paymentPendingError.index}',
          message: 'Payment is pending confirmation',
        );

        final outcome = await service.purchaseMonthly();

        expect(outcome.status, RevenueCatPurchaseStatus.paymentPending);
        expect(outcome.isSuccess, isFalse);
        expect(outcome.isPending, isTrue);
        expect(outcome.isFailure, isFalse);
        expect(outcome.isPremiumActive, isFalse);
        expect(outcome.error?.type, RevenueCatErrorType.paymentPending);
        expect(
          service.state.lastError?.type,
          RevenueCatErrorType.paymentPending,
        );
        expect(service.state.isBusy, isFalse);
      },
    );

    test('9. handles cancelled purchase separately without failing', () async {
      await service.initialize();
      client.purchaseError = PlatformException(
        code: '${PurchasesErrorCode.purchaseCancelledError.index}',
        message: 'User cancelled the purchase flow',
      );

      final outcome = await service.purchaseSixMonth();

      expect(outcome.status, RevenueCatPurchaseStatus.cancelled);
      expect(outcome.isCancelled, isTrue);
      expect(outcome.isSuccess, isFalse);
      expect(outcome.error?.type, RevenueCatErrorType.purchaseCancelled);
      expect(service.state.lastError, isNull);
      expect(service.state.isBusy, isFalse);
    });

    test(
      '10. handles network, store, already-owned, and non-numeric errors',
      () async {
        await service.initialize();

        client.purchaseError = PlatformException(
          code: '${PurchasesErrorCode.networkError.index}',
          message: 'Network unavailable',
        );
        final networkOutcome = await service.purchaseMonthly();
        expect(networkOutcome.status, RevenueCatPurchaseStatus.networkError);
        expect(networkOutcome.error?.type, RevenueCatErrorType.networkError);

        client.purchaseError = PlatformException(
          code: '${PurchasesErrorCode.storeProblemError.index}',
          message: 'Play Store unavailable',
        );
        final storeOutcome = await service.purchaseMonthly();
        expect(storeOutcome.status, RevenueCatPurchaseStatus.storeUnavailable);
        expect(storeOutcome.error?.type, RevenueCatErrorType.storeUnavailable);

        client.purchaseError = PlatformException(
          code: '${PurchasesErrorCode.productAlreadyPurchasedError.index}',
          message: 'Already owned',
        );
        client.customerInfo = _buildCustomerInfo(premiumActive: true);
        final ownedOutcome = await service.purchaseMonthly();
        expect(ownedOutcome.status, RevenueCatPurchaseStatus.alreadyOwned);
        expect(ownedOutcome.isPremiumActive, isTrue);

        client.purchaseError = PlatformException(
          code: 'INVALID_NON_NUMERIC',
          message: 'Unexpected billing glitch',
        );
        final unknownOutcome = await service.purchaseMonthly();
        expect(unknownOutcome.status, RevenueCatPurchaseStatus.failed);
        expect(unknownOutcome.error?.type, RevenueCatErrorType.unknown);
      },
    );

    test('11. restores active premium entitlement', () async {
      await service.initialize();
      client.customerInfo = _buildCustomerInfo(premiumActive: true);

      final outcome = await service.restorePurchases();

      expect(outcome.status, RevenueCatRestoreStatus.restoredPremium);
      expect(outcome.isPremiumActive, isTrue);
      expect(service.state.isPremiumActive, isTrue);
      expect(client.restoreCalls, 1);
    });

    test('12. handles restore when no active purchases are found', () async {
      await service.initialize();
      client.customerInfo = _buildCustomerInfo(premiumActive: false);

      final outcome = await service.restorePurchases();

      expect(outcome.status, RevenueCatRestoreStatus.noActivePurchases);
      expect(outcome.isPremiumActive, isFalse);
      expect(service.state.isPremiumActive, isFalse);
    });

    test('13. refreshes CustomerInfo and reacts to update listeners', () async {
      await service.initialize();
      expect(service.state.isPremiumActive, isFalse);

      client.customerInfo = _buildCustomerInfo(premiumActive: true);
      await service.refreshCustomerInfo();
      expect(service.state.isPremiumActive, isTrue);

      client.emitCustomerInfoUpdate(_buildCustomerInfo(premiumActive: false));
      expect(service.state.isPremiumActive, isFalse);

      service.dispose();
      expect(client.listeners, isEmpty);
    });

    test(
      '14. handles SDK initialization failure cleanly without crashing',
      () async {
        client.configureError = PlatformException(
          code: '${PurchasesErrorCode.configurationError.index}',
          message: 'Configuration error',
        );

        final status = await service.initialize();

        expect(status, RevenueCatInitializationStatus.failed);
        expect(service.isInitialized, isFalse);
        expect(
          service.state.lastError?.type,
          RevenueCatErrorType.configurationError,
        );
      },
    );

    test(
      '15. blocks concurrent purchase attempts and clears busy state cleanly',
      () async {
        await service.initialize();
        final completer = Completer<PurchaseResult>();
        client.pendingPurchaseCompleter = completer;

        final firstFuture = service.purchaseMonthly();
        await Future<void>.delayed(Duration.zero);

        expect(service.state.isBusy, isTrue);

        final secondOutcome = await service.purchaseThreeMonth();
        expect(
          secondOutcome.status,
          RevenueCatPurchaseStatus.alreadyInProgress,
        );
        expect(secondOutcome.isSuccess, isFalse);
        expect(secondOutcome.isFailure, isFalse);
        expect(
          secondOutcome.error?.type,
          RevenueCatErrorType.operationAlreadyInProgress,
        );
        expect(client.purchaseCalls, 1);

        final premiumInfo = _buildCustomerInfo(premiumActive: true);
        client.customerInfo = premiumInfo;
        completer.complete(
          PurchaseResult(
            premiumInfo,
            const StoreTransaction(
              'txn_concurrent',
              'monthly',
              '2026-12-09T12:05:00Z',
            ),
          ),
        );

        final firstOutcome = await firstFuture;
        expect(
          firstOutcome.status,
          RevenueCatPurchaseStatus.purchasedWithPremium,
        );
        expect(firstOutcome.isSuccess, isTrue);
        expect(service.state.isBusy, isFalse);
      },
    );

    test(
      '16. blocks concurrent purchase and restore operations in both directions',
      () async {
        await service.initialize();
        final purchaseCompleter = Completer<PurchaseResult>();
        client.pendingPurchaseCompleter = purchaseCompleter;

        final purchaseFuture = service.purchaseMonthly();
        await Future<void>.delayed(Duration.zero);

        final blockedRestore = await service.restorePurchases();
        expect(
          blockedRestore.status,
          RevenueCatRestoreStatus.alreadyInProgress,
        );
        expect(client.restoreCalls, 0);

        final info = _buildCustomerInfo(premiumActive: false);
        purchaseCompleter.complete(
          PurchaseResult(
            info,
            const StoreTransaction('txn_1', 'monthly', '2026-12-09T12:05:00Z'),
          ),
        );
        await purchaseFuture;
        expect(service.state.isBusy, isFalse);

        // Opposite direction: restore in progress blocks purchase
        client.pendingPurchaseCompleter = null;
        final restoreCompleter = Completer<CustomerInfo>();
        client.pendingRestoreCompleter = restoreCompleter;

        final restoreFuture = service.restorePurchases();
        await Future<void>.delayed(Duration.zero);

        final blockedPurchase = await service.purchaseSixMonth();
        expect(
          blockedPurchase.status,
          RevenueCatPurchaseStatus.alreadyInProgress,
        );
        expect(client.purchaseCalls, 1);

        final restoredInfo = _buildCustomerInfo(premiumActive: true);
        client.customerInfo = restoredInfo;
        restoreCompleter.complete(restoredInfo);
        final restoreOutcome = await restoreFuture;
        expect(restoreOutcome.status, RevenueCatRestoreStatus.restoredPremium);
        expect(service.state.isBusy, isFalse);
      },
    );

    test(
      '17. handles restore failures cleanly and resets busy state',
      () async {
        final uninitializedOutcome = await service.restorePurchases();
        expect(
          uninitializedOutcome.status,
          RevenueCatRestoreStatus.notInitialized,
        );

        await service.initialize();
        client.restoreError = PlatformException(
          code: '${PurchasesErrorCode.networkError.index}',
          message: 'Offline during restore',
        );
        final networkOutcome = await service.restorePurchases();
        expect(networkOutcome.status, RevenueCatRestoreStatus.networkError);
        expect(service.state.isBusy, isFalse);

        client.restoreError = PlatformException(
          code: '${PurchasesErrorCode.storeProblemError.index}',
          message: 'Play Store down',
        );
        final storeOutcome = await service.restorePurchases();
        expect(storeOutcome.status, RevenueCatRestoreStatus.storeUnavailable);
        expect(service.state.isBusy, isFalse);
      },
    );

    test(
      '18. refreshes CustomerInfo on app resumed with throttling and preserves state on error',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        var now = DateTime.utc(2026, 12, 9, 12, 0, 0);
        final lifecycleService = RevenueCatService(
          client: client,
          platformResolver: () => RevenueCatPlatform.android,
          androidApiKeyOverride: validAndroidKey,
          clock: () => now,
          resumeRefreshThrottle: const Duration(seconds: 15),
        );
        addTearDown(lifecycleService.dispose);

        await lifecycleService.initialize();
        expect(lifecycleService.isLifecycleObserverRegistered, isTrue);
        final initialInfoCalls = client.getCustomerInfoCalls;

        // Background/paused does not clear or refresh state
        await lifecycleService.handleAppLifecycleStateChange(
          AppLifecycleState.paused,
        );
        expect(client.getCustomerInfoCalls, initialInfoCalls);

        // First resume refreshes CustomerInfo and reflects new entitlement state
        client.customerInfo = _buildCustomerInfo(premiumActive: true);
        await lifecycleService.handleAppLifecycleStateChange(
          AppLifecycleState.resumed,
        );
        expect(client.getCustomerInfoCalls, initialInfoCalls + 1);
        expect(lifecycleService.state.isPremiumActive, isTrue);

        // Rapid resume within throttle window is skipped
        now = now.add(const Duration(seconds: 5));
        await lifecycleService.handleAppLifecycleStateChange(
          AppLifecycleState.resumed,
        );
        expect(client.getCustomerInfoCalls, initialInfoCalls + 1);

        // Resume after throttle window with error preserves existing premium state
        now = now.add(const Duration(seconds: 20));
        client.getCustomerInfoError = PlatformException(
          code: '${PurchasesErrorCode.networkError.index}',
          message: 'Transient network error',
        );
        await lifecycleService.handleAppLifecycleStateChange(
          AppLifecycleState.resumed,
        );
        expect(client.getCustomerInfoCalls, initialInfoCalls + 2);
        expect(lifecycleService.state.isPremiumActive, isTrue);

        lifecycleService.dispose();
        expect(lifecycleService.isLifecycleObserverRegistered, isFalse);
      },
    );

    test(
      '19. purchase and restore keep active premium if follow-up getCustomerInfo returns stale non-premium snapshot',
      () async {
        await service.initialize();

        // Purchase returns active premium, follow-up getCustomerInfo returns stale free.
        client.customerInfo = _buildCustomerInfo(premiumActive: true);
        client.followUpCustomerInfo = _buildCustomerInfo(premiumActive: false);

        final purchaseOutcome = await service.purchaseMonthly();
        expect(
          purchaseOutcome.status,
          RevenueCatPurchaseStatus.purchasedWithPremium,
        );
        expect(purchaseOutcome.isPremiumActive, isTrue);
        expect(service.state.isPremiumActive, isTrue);

        // Restore: reset state to free, then make restorePurchases return active
        // while subsequent getCustomerInfo() throws or returns stale free.
        client.emitCustomerInfoUpdate(_buildCustomerInfo(premiumActive: false));
        expect(service.state.isPremiumActive, isFalse);

        final staleClient = _StaleFollowUpRestoreClient(
          restoreResult: _buildCustomerInfo(premiumActive: true),
          followUpResult: _buildCustomerInfo(premiumActive: false),
          offerings: client.offerings,
        );
        final restoreService = RevenueCatService(
          client: staleClient,
          platformResolver: () => RevenueCatPlatform.android,
          androidApiKeyOverride: validAndroidKey,
        );
        addTearDown(restoreService.dispose);

        await restoreService.initialize();
        final restoreOutcome = await restoreService.restorePurchases();

        expect(restoreOutcome.status, RevenueCatRestoreStatus.restoredPremium);
        expect(restoreOutcome.isPremiumActive, isTrue);
        expect(restoreService.state.isPremiumActive, isTrue);
      },
    );

    test(
      '20. ignores out-of-order stale CustomerInfoUpdateListener snapshots and rejects inactive entitlement entries',
      () async {
        await service.initialize();

        // Newer snapshot activates premium.
        client.emitCustomerInfoUpdate(
          _buildCustomerInfo(
            premiumActive: true,
            requestDate: '2026-12-09T14:00:00Z',
          ),
        );
        expect(service.state.isPremiumActive, isTrue);

        // Older snapshot arrives out-of-order -> must NOT downgrade state.
        client.emitCustomerInfoUpdate(
          _buildCustomerInfo(
            premiumActive: false,
            requestDate: '2026-12-09T13:00:00Z',
          ),
        );
        expect(service.state.isPremiumActive, isTrue);

        // Newer snapshot with `premium` key present in active map but isActive=false -> NOT premium.
        client.emitCustomerInfoUpdate(
          _buildCustomerInfo(
            premiumActive: true,
            isActive: false,
            requestDate: '2026-12-09T15:00:00Z',
          ),
        );
        expect(service.state.isPremiumActive, isFalse);
        expect(
          service.state.premiumEntitlementState,
          PremiumEntitlementState.free,
        );
      },
    );

    test(
      '21. app resume invalidates cache for fresh fetch and bypasses throttle when cached entitlement is expired',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        var now = DateTime.utc(2026, 12, 9, 12, 0, 0);
        final lifecycleService = RevenueCatService(
          client: client,
          platformResolver: () => RevenueCatPlatform.android,
          androidApiKeyOverride: validAndroidKey,
          clock: () => now,
          resumeRefreshThrottle: const Duration(seconds: 15),
        );
        addTearDown(lifecycleService.dispose);

        client.customerInfo = _buildCustomerInfo(
          premiumActive: true,
          expirationDate: '2026-12-09T13:00:00Z',
        );
        await lifecycleService.initialize();
        expect(lifecycleService.state.isPremiumActive, isTrue);
        expect(lifecycleService.hasExpiredCachedEntitlement, isFalse);
        final initInvalidateCount = client.invalidateCacheCalls;

        // Resume past throttle window -> invalidates cache before fetching.
        now = now.add(const Duration(seconds: 20));
        await lifecycleService.handleAppLifecycleStateChange(
          AppLifecycleState.resumed,
        );
        expect(client.invalidateCacheCalls, initInvalidateCount + 1);
        expect(lifecycleService.state.isPremiumActive, isTrue);

        // Within throttle window (5s later), normal valid subscription skips refresh.
        now = now.add(const Duration(seconds: 5));
        await lifecycleService.handleAppLifecycleStateChange(
          AppLifecycleState.resumed,
        );
        expect(client.invalidateCacheCalls, initInvalidateCount + 1);

        // Advance clock past entitlement expirationDate (still within 15s of last resume!).
        // Cached entitlement is now expired -> must bypass throttle, invalidate cache, and refresh.
        now = DateTime.utc(2026, 12, 9, 13, 0, 1);
        expect(lifecycleService.hasExpiredCachedEntitlement, isTrue);

        // Simulate rapid resume right after expiration within a short throttle test.
        var shortClock = DateTime.utc(2026, 12, 9, 12, 59, 55);
        final expiryService = RevenueCatService(
          client: client,
          platformResolver: () => RevenueCatPlatform.android,
          androidApiKeyOverride: validAndroidKey,
          clock: () => shortClock,
          resumeRefreshThrottle: const Duration(minutes: 5),
        );
        addTearDown(expiryService.dispose);
        await expiryService.initialize();

        // First resume at 12:59:58
        shortClock = DateTime.utc(2026, 12, 9, 12, 59, 58);
        await expiryService.handleAppLifecycleStateChange(
          AppLifecycleState.resumed,
        );
        final beforeExpiryInvalidate = client.invalidateCacheCalls;

        // 3 seconds later (13:00:01) — well within 5-minute throttle, but cached
        // entitlement expired at 13:00:00 -> bypasses throttle & clears stale Premium.
        shortClock = DateTime.utc(2026, 12, 9, 13, 0, 1);
        client.customerInfo = _buildCustomerInfo(premiumActive: false);
        await expiryService.handleAppLifecycleStateChange(
          AppLifecycleState.resumed,
        );
        expect(client.invalidateCacheCalls, beforeExpiryInvalidate + 1);
        expect(expiryService.state.isPremiumActive, isFalse);
        expect(
          expiryService.state.premiumEntitlementState,
          PremiumEntitlementState.free,
        );
      },
    );

    test(
      '22. offline startup preserves safe error state and recovers CustomerInfo and Offerings on resume',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        var now = DateTime.utc(2026, 12, 9, 12, 0, 0);
        final offlineService = RevenueCatService(
          client: client,
          platformResolver: () => RevenueCatPlatform.android,
          androidApiKeyOverride: validAndroidKey,
          clock: () => now,
          resumeRefreshThrottle: const Duration(seconds: 15),
        );
        addTearDown(offlineService.dispose);

        client.getCustomerInfoError = PlatformException(
          code: '${PurchasesErrorCode.offlineConnectionError.index}',
          message: 'No internet connection',
        );
        client.getOfferingsError = PlatformException(
          code: '${PurchasesErrorCode.offlineConnectionError.index}',
          message: 'No internet connection',
        );

        final status = await offlineService.initialize();
        expect(status, RevenueCatInitializationStatus.initialized);
        expect(offlineService.state.isPremiumActive, isFalse);
        expect(
          offlineService.state.premiumEntitlementState,
          PremiumEntitlementState.error,
        );
        expect(offlineService.state.availablePackages, isEmpty);

        // Device regains connectivity and user resumes app.
        client.getCustomerInfoError = null;
        client.getOfferingsError = null;
        client.customerInfo = _buildCustomerInfo(premiumActive: true);
        now = now.add(const Duration(seconds: 20));

        await offlineService.handleAppLifecycleStateChange(
          AppLifecycleState.resumed,
        );

        expect(offlineService.state.isPremiumActive, isTrue);
        expect(
          offlineService.state.premiumEntitlementState,
          PremiumEntitlementState.premium,
        );
        expect(offlineService.state.availablePackages.length, 3);
      },
    );

    test(
      '23. purchase invalidates cache if pending and supports full trial -> paid -> canceled -> billing issue -> expired -> restored lifecycle',
      () async {
        await service.initialize();

        // Pending purchase (non-premium initially) must invalidate cache before follow-up check.
        client.customerInfo = _buildCustomerInfo(premiumActive: false);
        client.followUpCustomerInfo = _buildCustomerInfo(premiumActive: false);
        final beforeInvalidations = client.invalidateCacheCalls;
        final pendingOutcome = await service.purchaseMonthly();
        expect(
          pendingOutcome.status,
          RevenueCatPurchaseStatus.purchasedPendingEntitlement,
        );
        expect(client.invalidateCacheCalls, beforeInvalidations + 1);
        expect(service.state.isPremiumActive, isFalse);

        // 1) Purchase grants Trial
        client.customerInfo = _buildCustomerInfo(
          premiumActive: true,
          periodType: PeriodType.trial,
          willRenew: true,
        );
        client.followUpCustomerInfo = client.customerInfo;
        final trialOutcome = await service.purchaseMonthly();
        expect(trialOutcome.isSuccess, isTrue);
        expect(service.state.activePremiumEntitlement?.periodType, PeriodType.trial);

        // 2) Trial converts to Paid
        client.emitCustomerInfoUpdate(
          _buildCustomerInfo(
            premiumActive: true,
            periodType: PeriodType.normal,
            willRenew: true,
            requestDate: '2026-12-12T12:00:00Z',
          ),
        );
        expect(service.state.isPremiumActive, isTrue);
        expect(service.state.activePremiumEntitlement?.periodType, PeriodType.normal);

        // 3) Cancelled (still active until period end)
        client.emitCustomerInfoUpdate(
          _buildCustomerInfo(
            premiumActive: true,
            willRenew: false,
            unsubscribeDetectedAt: '2026-12-15T12:00:00Z',
            requestDate: '2026-12-15T12:00:00Z',
          ),
        );
        expect(service.state.isPremiumActive, isTrue);
        expect(service.state.activePremiumEntitlement?.willRenew, isFalse);

        // 4) Billing issue / grace period (still active while in grace)
        client.emitCustomerInfoUpdate(
          _buildCustomerInfo(
            premiumActive: true,
            willRenew: true,
            billingIssueDetectedAt: '2027-01-09T12:00:00Z',
            requestDate: '2027-01-09T12:00:00Z',
          ),
        );
        expect(service.state.isPremiumActive, isTrue);
        expect(
          service.state.activePremiumEntitlement?.billingIssueDetectedAt,
          isNotNull,
        );

        // 5) Expired
        client.emitCustomerInfoUpdate(
          _buildCustomerInfo(
            premiumActive: false,
            requestDate: '2027-01-16T12:00:00Z',
          ),
        );
        expect(service.state.isPremiumActive, isFalse);
        expect(
          service.state.premiumEntitlementState,
          PremiumEntitlementState.free,
        );

        // 6) Restored
        client.customerInfo = _buildCustomerInfo(
          premiumActive: true,
          requestDate: '2027-01-17T12:00:00Z',
        );
        final restoreOutcome = await service.restorePurchases();
        expect(restoreOutcome.status, RevenueCatRestoreStatus.restoredPremium);
        expect(service.state.isPremiumActive, isTrue);
      },
    );

    test(
      '24. deduplicates concurrent refreshCustomerInfo calls to avoid redundant API storms',
      () async {
        await service.initialize();
        final callsBefore = client.getCustomerInfoCalls;

        final completer = Completer<CustomerInfo>();
        client.pendingCustomerInfoCompleter = completer;

        final f1 = service.refreshCustomerInfo();
        final f2 = service.refreshCustomerInfo();
        final f3 = service.refreshCustomerInfo();

        expect(client.getCustomerInfoCalls, callsBefore + 1);
        completer.complete(_buildCustomerInfo(premiumActive: true));
        final results = await Future.wait<CustomerInfo?>(<Future<CustomerInfo?>>[
          f1,
          f2,
          f3,
        ]);

        expect(client.getCustomerInfoCalls, callsBefore + 1);
        expect(results.every((r) => RevenueCatService.hasPremiumEntitlement(r)), isTrue);
      },
    );
  });
}

class _StaleFollowUpRestoreClient extends _FakeRevenueCatClient {
  _StaleFollowUpRestoreClient({
    required this.restoreResult,
    required this.followUpResult,
    required Offerings offerings,
  }) {
    this.offerings = offerings;
    customerInfo = followUpResult;
  }

  final CustomerInfo restoreResult;
  final CustomerInfo followUpResult;

  @override
  Future<CustomerInfo> restorePurchases() async {
    restoreCalls++;
    customerInfo = followUpResult;
    return restoreResult;
  }
}
