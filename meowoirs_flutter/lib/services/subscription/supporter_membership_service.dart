import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../ads/ad_manager.dart';
import '../crashlytics/crashlytics_service.dart';
import 'supporter_membership_models.dart';

/// Snapshot of RevenueCat customer entitlement information for `'premium'`.
@immutable
class RevenueCatEntitlementSnapshot {
  const RevenueCatEntitlementSnapshot({
    required this.status,
    this.expirationDateUtc,
    this.productIdentifier,
  });

  final SupporterEntitlementStatus status;
  final DateTime? expirationDateUtc;
  final String? productIdentifier;
}

/// Abstract gateway interface for RevenueCat SDK / platform billing operations.
///
/// Enables deterministic testing of active, inactive, expired, restored,
/// cancelled, store-unavailable, and network-error flows while using real
/// platform channel / RevenueCat calls in production.
abstract class RevenueCatBillingGateway {
  Future<bool> isConfigured();
  Future<void> configure({required String apiKey});
  Future<RevenueCatEntitlementSnapshot> fetchEntitlementSnapshot({
    required String entitlementId,
  });
  Future<List<SupporterPackageOffering>> fetchAvailablePackages();
  Future<SupporterPurchaseResult> purchasePackage({
    required SupporterPackageOffering package,
    required String entitlementId,
  });
  Future<SupporterPurchaseResult> restorePurchases({
    required String entitlementId,
  });
}

/// Production RevenueCat billing gateway communicating via the standard
/// `purchases_flutter` MethodChannel (`purchases_flutter`) when configured
/// with a real RevenueCat API key.
///
/// Never invents fake product IDs, never hardcodes prices, and never simulates
/// a successful purchase if the store or RevenueCat API key is unavailable.
class MethodChannelRevenueCatGateway implements RevenueCatBillingGateway {
  MethodChannelRevenueCatGateway({
    MethodChannel? channel,
  }) : _channel = channel ?? const MethodChannel('purchases_flutter');

  final MethodChannel _channel;
  bool _configured = false;

  @override
  Future<bool> isConfigured() async {
    if (_configured) return true;
    try {
      final result = await _channel.invokeMethod<bool>('isConfigured');
      _configured = result ?? false;
      return _configured;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> configure({required String apiKey}) async {
    if (apiKey.trim().isEmpty) {
      _configured = false;
      return;
    }
    await _channel.invokeMethod<void>('setupPurchases', <String, dynamic>{
      'apiKey': apiKey.trim(),
      'appUserId': null,
      'observerMode': false,
    });
    _configured = true;
  }

  @override
  Future<RevenueCatEntitlementSnapshot> fetchEntitlementSnapshot({
    required String entitlementId,
  }) async {
    if (!await isConfigured()) {
      return const RevenueCatEntitlementSnapshot(
        status: SupporterEntitlementStatus.inactive,
      );
    }
    final raw =
        await _channel.invokeMapMethod<String, dynamic>('getCustomerInfo');
    return parseCustomerInfoMap(raw, entitlementId: entitlementId);
  }

  @override
  Future<List<SupporterPackageOffering>> fetchAvailablePackages() async {
    if (!await isConfigured()) {
      return const [];
    }
    final raw = await _channel.invokeMapMethod<String, dynamic>('getOfferings');
    return parseOfferingsMap(raw);
  }

  @override
  Future<SupporterPurchaseResult> purchasePackage({
    required SupporterPackageOffering package,
    required String entitlementId,
  }) async {
    if (!await isConfigured()) {
      return const SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.configurationMissing,
        entitlementStatus: SupporterEntitlementStatus.inactive,
        errorCode: 'CONFIGURATION_MISSING',
        errorMessage: 'RevenueCat is not configured with a store API key.',
      );
    }
    try {
      final response = await _channel.invokeMapMethod<String, dynamic>(
        'purchasePackage',
        <String, dynamic>{
          'packageIdentifier': package.packageIdentifier,
          'offeringIdentifier': 'default',
        },
      );
      final userCancelled = response?['userCancelled'] == true;
      if (userCancelled) {
        final current =
            await fetchEntitlementSnapshot(entitlementId: entitlementId);
        return SupporterPurchaseResult(
          status: SupporterPurchaseOutcomeStatus.cancelled,
          entitlementStatus: current.status,
          errorCode: 'PURCHASE_CANCELLED',
        );
      }
      final customerInfo =
          response?['customerInfo'] as Map<dynamic, dynamic>? ?? response;
      final snapshot = parseCustomerInfoMap(
        customerInfo?.cast<String, dynamic>(),
        entitlementId: entitlementId,
      );
      return SupporterPurchaseResult(
        status: snapshot.status == SupporterEntitlementStatus.active
            ? SupporterPurchaseOutcomeStatus.success
            : SupporterPurchaseOutcomeStatus.failed,
        entitlementStatus: snapshot.status,
      );
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (e) {
      return SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.failed,
        entitlementStatus: SupporterEntitlementStatus.inactive,
        errorMessage: e.toString(),
      );
    }
  }

  @override
  Future<SupporterPurchaseResult> restorePurchases({
    required String entitlementId,
  }) async {
    if (!await isConfigured()) {
      return const SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.configurationMissing,
        entitlementStatus: SupporterEntitlementStatus.inactive,
        errorCode: 'CONFIGURATION_MISSING',
        errorMessage: 'RevenueCat is not configured with a store API key.',
      );
    }
    try {
      final raw =
          await _channel.invokeMapMethod<String, dynamic>('restorePurchases');
      final snapshot = parseCustomerInfoMap(
        raw,
        entitlementId: entitlementId,
      );
      return SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.success,
        entitlementStatus: snapshot.status,
      );
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (e) {
      return SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.failed,
        entitlementStatus: SupporterEntitlementStatus.inactive,
        errorMessage: e.toString(),
      );
    }
  }

  SupporterPurchaseResult _mapPlatformException(PlatformException e) {
    final code = e.code.toUpperCase();
    final details = (e.details?.toString() ?? '').toUpperCase();
    final msg = e.message ?? 'Billing error';

    if (code == '1' ||
        code.contains('CANCEL') ||
        details.contains('PURCHASE_CANCELLED')) {
      return SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.cancelled,
        entitlementStatus: SupporterEntitlementStatus.inactive,
        errorCode: e.code,
        errorMessage: msg,
      );
    }
    if (code == '2' ||
        code.contains('STORE_PROBLEM') ||
        code.contains('BILLING_UNAVAILABLE') ||
        details.contains('STORE_PROBLEM')) {
      return SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.storeUnavailable,
        entitlementStatus: SupporterEntitlementStatus.inactive,
        errorCode: e.code,
        errorMessage: msg,
      );
    }
    if (code == '10' ||
        code.contains('NETWORK') ||
        code.contains('OFFLINE') ||
        details.contains('NETWORK_ERROR')) {
      return SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.networkError,
        entitlementStatus: SupporterEntitlementStatus.inactive,
        errorCode: e.code,
        errorMessage: msg,
      );
    }
    return SupporterPurchaseResult(
      status: SupporterPurchaseOutcomeStatus.failed,
      entitlementStatus: SupporterEntitlementStatus.inactive,
      errorCode: e.code,
      errorMessage: msg,
    );
  }

  /// Parses RevenueCat `CustomerInfo` JSON map into a [RevenueCatEntitlementSnapshot].
  static RevenueCatEntitlementSnapshot parseCustomerInfoMap(
    Map<String, dynamic>? map, {
    required String entitlementId,
  }) {
    if (map == null) {
      return const RevenueCatEntitlementSnapshot(
        status: SupporterEntitlementStatus.inactive,
      );
    }

    final entitlementsRoot = map['entitlements'] as Map<dynamic, dynamic>?;
    final allEntitlements =
        entitlementsRoot?['all'] as Map<dynamic, dynamic>? ?? {};
    final activeEntitlements =
        entitlementsRoot?['active'] as Map<dynamic, dynamic>? ?? {};

    final entitlementData = (activeEntitlements[entitlementId] ??
        allEntitlements[entitlementId]) as Map<dynamic, dynamic>?;

    if (entitlementData == null) {
      return const RevenueCatEntitlementSnapshot(
        status: SupporterEntitlementStatus.inactive,
      );
    }

    final isActive = entitlementData['isActive'] == true ||
        activeEntitlements.containsKey(entitlementId);
    final expString = entitlementData['expirationDate'] as String?;
    final expDate =
        expString != null ? DateTime.tryParse(expString)?.toUtc() : null;
    final productId = entitlementData['productIdentifier'] as String?;

    return RevenueCatEntitlementSnapshot(
      status: isActive
          ? SupporterEntitlementStatus.active
          : SupporterEntitlementStatus.expired,
      expirationDateUtc: expDate,
      productIdentifier: productId,
    );
  }

  /// Parses RevenueCat `Offerings` JSON map into typed [SupporterPackageOffering] items.
  static List<SupporterPackageOffering> parseOfferingsMap(
    Map<String, dynamic>? map,
  ) {
    if (map == null) return const [];
    final current = map['current'] as Map<dynamic, dynamic>?;
    if (current == null) return const [];
    final rawPackages = current['availablePackages'] as List<dynamic>?;
    if (rawPackages == null || rawPackages.isEmpty) return const [];

    final parsed = <SupporterPackageOffering>[];
    for (final item in rawPackages) {
      if (item is! Map) continue;
      final pkgId = (item['identifier'] as String?) ?? '';
      final product = item['product'] as Map<dynamic, dynamic>? ?? {};
      final productId = (product['identifier'] as String?) ?? '';
      final title = (product['title'] as String?) ?? '';
      final priceString = (product['priceString'] as String?) ?? '';
      final currencyCode = (product['currencyCode'] as String?) ?? 'USD';
      final rawPrice = (product['price'] as num?)?.toDouble() ?? 0.0;

      if (pkgId.isEmpty || priceString.isEmpty) continue;

      final duration = _resolveDuration(pkgId, productId);
      final introPrice = product['introPrice'] as Map<dynamic, dynamic>?;
      final introAmount = (introPrice?['price'] as num?)?.toDouble();
      final introCycles = (introPrice?['cycles'] as num?)?.toInt() ?? 0;
      final introPeriodNumberOfUnits =
          (introPrice?['periodNumberOfUnits'] as num?)?.toInt() ?? 0;
      final introPeriodUnit =
          (introPrice?['periodUnit'] as String?)?.toUpperCase() ?? '';

      // Strictly verify genuine free trial availability from the store product:
      // only true if intro price is 0.0 and valid trial days exist on the monthly package.
      final hasGenuineFreeTrial =
          duration == SupporterPackageDuration.monthly &&
              introPrice != null &&
              introAmount == 0.0 &&
              introCycles > 0 &&
              introPeriodNumberOfUnits > 0;
      final trialDays = hasGenuineFreeTrial
          ? (introPeriodUnit == 'DAY'
              ? introPeriodNumberOfUnits
              : introPeriodNumberOfUnits * 7)
          : 0;

      parsed.add(
        SupporterPackageOffering(
          packageIdentifier: pkgId,
          productIdentifier: productId,
          duration: duration,
          localizedTitle: title,
          localizedPriceString: priceString,
          currencyCode: currencyCode,
          rawPriceAmount: rawPrice,
          hasFreeTrial: hasGenuineFreeTrial,
          freeTrialDays: trialDays,
        ),
      );
    }
    return parsed;
  }

  static SupporterPackageDuration _resolveDuration(
    String packageId,
    String productId,
  ) {
    final combined = '${packageId.toLowerCase()} ${productId.toLowerCase()}';
    if (combined.contains('six') ||
        combined.contains('6m') ||
        combined.contains('6_month')) {
      return SupporterPackageDuration.sixMonths;
    }
    if (combined.contains('three') ||
        combined.contains('3m') ||
        combined.contains('3_month')) {
      return SupporterPackageDuration.threeMonths;
    }
    return SupporterPackageDuration.monthly;
  }
}

/// Central orchestrator for Supporter Pack membership, RevenueCat offerings,
/// purchase/restore flows, and AdManager synchronization.
class SupporterMembershipService extends ChangeNotifier {
  SupporterMembershipService({
    RevenueCatBillingGateway? gateway,
    String? apiKeyOverride,
    bool syncWithAdManager = true,
  })  : _gateway = gateway ?? MethodChannelRevenueCatGateway(),
        _apiKeyOverride = apiKeyOverride,
        _syncWithAdManager = syncWithAdManager;

  static final SupporterMembershipService instance =
      SupporterMembershipService();

  RevenueCatBillingGateway _gateway;
  String? _apiKeyOverride;
  bool _syncWithAdManager;

  SupporterMembershipState _state = const SupporterMembershipState();
  SupporterMembershipState get state => _state;

  bool get isActiveSupporter => _state.isActiveSupporter;
  SupporterEntitlementStatus get entitlementStatus => _state.entitlementStatus;

  void _updateState(SupporterMembershipState newState) {
    _state = newState;
    if (_syncWithAdManager) {
      AdManager.instance.setSupporterEntitlementActive(
        _state.isActiveSupporter,
      );
    }
    notifyListeners();
  }

  /// Initializes RevenueCat SDK if an API key is provided and refreshes
  /// current entitlement status and store offerings.
  Future<void> initialize() async {
    _updateState(
      _state.copyWith(
        isLoadingOfferings: true,
        clearLastError: true,
      ),
    );

    final effectiveKey =
        _apiKeyOverride ?? SupporterMembershipConfig.revenueCatAndroidApiKey;

    try {
      final alreadyConfigured = await _gateway.isConfigured();
      if (!alreadyConfigured && effectiveKey.trim().isNotEmpty) {
        await _gateway.configure(apiKey: effectiveKey.trim());
      }

      final configured = await _gateway.isConfigured();
      if (!configured) {
        _updateState(
          _state.copyWith(
            isInitialized: true,
            isLoadingOfferings: false,
            isStoreAvailable: false,
            entitlementStatus: SupporterEntitlementStatus.inactive,
            availablePackages: const [],
          ),
        );
        return;
      }

      await refreshCustomerInfoAndOfferings();
    } catch (e, stack) {
      await CrashlyticsService.instance.recordNonFatal(
        e,
        stack,
        reason: 'SupporterMembershipService.initialize failed',
      );
      _updateState(
        _state.copyWith(
          isInitialized: true,
          isLoadingOfferings: false,
          isStoreAvailable: false,
          lastErrorMessage: e.toString(),
        ),
      );
    }
  }

  /// Refreshes customer entitlement snapshot and offerings from RevenueCat.
  Future<void> refreshCustomerInfoAndOfferings() async {
    _updateState(_state.copyWith(isLoadingOfferings: true));
    try {
      final snapshot = await _gateway.fetchEntitlementSnapshot(
        entitlementId: SupporterMembershipConfig.entitlementId,
      );
      final packages = await _gateway.fetchAvailablePackages();

      final defaultSelectedId = _state.selectedPackageId ??
          (packages.isNotEmpty ? packages.first.packageIdentifier : null);

      _updateState(
        _state.copyWith(
          isInitialized: true,
          isLoadingOfferings: false,
          isStoreAvailable: packages.isNotEmpty,
          entitlementStatus: snapshot.status,
          expirationDateUtc: snapshot.expirationDateUtc,
          clearExpirationDate: snapshot.expirationDateUtc == null,
          activeProductIdentifier: snapshot.productIdentifier,
          clearActiveProduct: snapshot.productIdentifier == null,
          availablePackages: packages,
          selectedPackageId: defaultSelectedId,
          clearLastError: true,
        ),
      );
    } catch (e) {
      _updateState(
        _state.copyWith(
          isInitialized: true,
          isLoadingOfferings: false,
          isStoreAvailable: false,
          lastErrorMessage: e.toString(),
        ),
      );
    }
  }

  /// Selects a subscription package in the paywall UI.
  void selectPackage(String packageIdentifier) {
    final exists = _state.availablePackages
        .any((pkg) => pkg.packageIdentifier == packageIdentifier);
    if (!exists) return;
    _updateState(
      _state.copyWith(
        selectedPackageId: packageIdentifier,
        clearLastError: true,
        clearLastOutcome: true,
      ),
    );
  }

  /// Initiates a purchase of the selected [SupporterPackageOffering] via RevenueCat.
  /// Never simulates a successful purchase.
  Future<SupporterPurchaseResult> purchaseSelectedPackage() async {
    final pkg = _state.selectedPackage;
    if (pkg == null) {
      const result = SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.storeUnavailable,
        entitlementStatus: SupporterEntitlementStatus.inactive,
        errorCode: 'NO_OFFERING_AVAILABLE',
        errorMessage: 'Subscription offerings are currently unavailable.',
      );
      _updateState(
        _state.copyWith(
          lastOutcomeStatus: result.status,
          lastErrorMessage: result.errorMessage,
        ),
      );
      return result;
    }
    return purchasePackage(pkg);
  }

  /// Initiates a purchase of [package] via RevenueCat.
  Future<SupporterPurchaseResult> purchasePackage(
    SupporterPackageOffering package,
  ) async {
    if (_state.isPurchasing) {
      return SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.failed,
        entitlementStatus: _state.entitlementStatus,
        errorMessage: 'Purchase already in progress.',
      );
    }

    _updateState(
      _state.copyWith(
        isPurchasing: true,
        clearLastError: true,
        clearLastOutcome: true,
      ),
    );

    try {
      final result = await _gateway.purchasePackage(
        package: package,
        entitlementId: SupporterMembershipConfig.entitlementId,
      );

      final updatedStatus =
          result.status == SupporterPurchaseOutcomeStatus.cancelled
              ? _state.entitlementStatus
              : result.entitlementStatus;

      _updateState(
        _state.copyWith(
          isPurchasing: false,
          entitlementStatus: updatedStatus,
          activeProductIdentifier:
              result.isSuccess ? package.productIdentifier : null,
          lastOutcomeStatus: result.status,
          lastErrorMessage: result.errorMessage,
          clearLastError: result.errorMessage == null,
        ),
      );
      return result;
    } catch (e) {
      final fallbackResult = SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.failed,
        entitlementStatus: _state.entitlementStatus,
        errorMessage: e.toString(),
      );
      _updateState(
        _state.copyWith(
          isPurchasing: false,
          lastOutcomeStatus: fallbackResult.status,
          lastErrorMessage: fallbackResult.errorMessage,
        ),
      );
      return fallbackResult;
    }
  }

  /// Restores previous purchases from RevenueCat and recalculates entitlement state.
  Future<SupporterPurchaseResult> restorePurchases() async {
    if (_state.isRestoring) {
      return SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.failed,
        entitlementStatus: _state.entitlementStatus,
        errorMessage: 'Restore already in progress.',
      );
    }

    _updateState(
      _state.copyWith(
        isRestoring: true,
        clearLastError: true,
        clearLastOutcome: true,
      ),
    );

    try {
      final result = await _gateway.restorePurchases(
        entitlementId: SupporterMembershipConfig.entitlementId,
      );
      _updateState(
        _state.copyWith(
          isRestoring: false,
          entitlementStatus: result.entitlementStatus,
          lastOutcomeStatus: result.status,
          lastErrorMessage: result.errorMessage,
          clearLastError: result.errorMessage == null,
        ),
      );
      return result;
    } catch (e) {
      final fallbackResult = SupporterPurchaseResult(
        status: SupporterPurchaseOutcomeStatus.failed,
        entitlementStatus: _state.entitlementStatus,
        errorMessage: e.toString(),
      );
      _updateState(
        _state.copyWith(
          isRestoring: false,
          lastOutcomeStatus: fallbackResult.status,
          lastErrorMessage: fallbackResult.errorMessage,
        ),
      );
      return fallbackResult;
    }
  }

  /// Allows tests to inject a custom [RevenueCatBillingGateway] or state.
  @visibleForTesting
  void configureForTesting({
    RevenueCatBillingGateway? gateway,
    String? apiKeyOverride,
    bool? syncWithAdManager,
    SupporterMembershipState? initialState,
  }) {
    if (gateway != null) {
      _gateway = gateway;
    }
    _apiKeyOverride = apiKeyOverride;
    if (syncWithAdManager != null) {
      _syncWithAdManager = syncWithAdManager;
    }
    if (initialState != null) {
      _updateState(initialState);
    }
  }

  @visibleForTesting
  void resetForTesting() {
    _gateway = MethodChannelRevenueCatGateway();
    _apiKeyOverride = null;
    _syncWithAdManager = true;
    _state = const SupporterMembershipState();
    notifyListeners();
  }
}
