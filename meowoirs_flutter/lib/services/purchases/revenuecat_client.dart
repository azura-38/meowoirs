import 'package:purchases_flutter/purchases_flutter.dart';

/// Abstraction over the official `purchases_flutter` SDK static API so
/// [RevenueCatService] can be deterministically unit tested without platform
/// channels or store credentials.
abstract class RevenueCatClient {
  Future<void> setLogLevel(LogLevel level);

  Future<void> configure(PurchasesConfiguration configuration);

  Future<bool> isConfigured();

  Future<CustomerInfo> getCustomerInfo();

  Future<void> invalidateCustomerInfoCache();

  Future<Offerings> getOfferings();

  Future<PurchaseResult> purchasePackage(Package package);

  Future<CustomerInfo> restorePurchases();

  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener);

  void removeCustomerInfoUpdateListener(CustomerInfoUpdateListener listener);
}

/// Production implementation backed directly by the official `purchases_flutter` SDK.
class OfficialRevenueCatClient implements RevenueCatClient {
  const OfficialRevenueCatClient();

  @override
  Future<void> setLogLevel(LogLevel level) => Purchases.setLogLevel(level);

  @override
  Future<void> configure(PurchasesConfiguration configuration) =>
      Purchases.configure(configuration);

  @override
  Future<bool> isConfigured() => Purchases.isConfigured;

  @override
  Future<CustomerInfo> getCustomerInfo() => Purchases.getCustomerInfo();

  @override
  Future<void> invalidateCustomerInfoCache() =>
      Purchases.invalidateCustomerInfoCache();

  @override
  Future<Offerings> getOfferings() => Purchases.getOfferings();

  @override
  Future<PurchaseResult> purchasePackage(Package package) =>
      Purchases.purchase(PurchaseParams.package(package));

  @override
  Future<CustomerInfo> restorePurchases() => Purchases.restorePurchases();

  @override
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) =>
      Purchases.addCustomerInfoUpdateListener(listener);

  @override
  void removeCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) =>
      Purchases.removeCustomerInfoUpdateListener(listener);
}
