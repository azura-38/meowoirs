import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:meowoirs/services/ads/launch_counter_manager.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:meowoirs/services/purchases/ad_entitlement_bridge.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:path/path.dart' as p;
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DataTestRevenueCatClient implements RevenueCatClient {
  bool configured = false;
  CustomerInfo customerInfo = _buildInfo(premiumActive: false);
  final Offerings offerings = _buildOfferings();
  final Set<CustomerInfoUpdateListener> listeners =
      <CustomerInfoUpdateListener>{};

  void emit(CustomerInfo info) {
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
  Future<CustomerInfo> getCustomerInfo() async => customerInfo;

  @override
  Future<void> invalidateCustomerInfoCache() async {}

  @override
  Future<Offerings> getOfferings() async => offerings;

  @override
  Future<bool> isConfigured() async => configured;

  @override
  Future<PurchaseResult> purchasePackage(Package package) async {
    customerInfo = _buildInfo(
      premiumActive: true,
      periodType: PeriodType.trial,
      requestDate: '2026-12-10T12:00:00Z',
    );
    return PurchaseResult(
      customerInfo,
      StoreTransaction(
        'txn_data_test',
        package.storeProduct.identifier,
        '2026-12-10T12:00:00Z',
      ),
    );
  }

  @override
  Future<CustomerInfo> restorePurchases() async => customerInfo;

  @override
  Future<void> setLogLevel(LogLevel level) async {}
}

CustomerInfo _buildInfo({
  required bool premiumActive,
  bool willRenew = true,
  PeriodType periodType = PeriodType.normal,
  String? unsubscribeDetectedAt,
  String? billingIssueDetectedAt,
  String requestDate = '2026-12-09T12:00:00Z',
}) {
  final map = <String, EntitlementInfo>{};
  if (premiumActive) {
    map['premium'] = EntitlementInfo(
      'premium',
      true,
      willRenew,
      '2026-12-09T12:00:00Z',
      '2026-12-09T12:00:00Z',
      'monthly',
      true,
      periodType: periodType,
      expirationDate: '2027-01-09T12:00:00Z',
      unsubscribeDetectedAt: unsubscribeDetectedAt,
      billingIssueDetectedAt: billingIssueDetectedAt,
    );
  }
  return CustomerInfo(
    EntitlementInfos(map, map),
    const <String, String?>{},
    premiumActive ? const <String>['monthly'] : const <String>[],
    premiumActive ? const <String>['monthly'] : const <String>[],
    const <StoreTransaction>[],
    '2026-12-09T00:00:00Z',
    'rc_data_user',
    const <String, String?>{},
    requestDate,
  );
}

Offerings _buildOfferings() {
  const monthly = Package(
    RevenueCatConfig.monthlyPackageId,
    PackageType.monthly,
    StoreProduct(
      RevenueCatConfig.monthlyProductId,
      'Monthly',
      'Monthly',
      4.99,
      r'$4.99',
      'USD',
    ),
    PresentedOfferingContext('default', null, null),
  );
  const offering = Offering(
    RevenueCatConfig.defaultOfferingId,
    'Default',
    <String, Object>{},
    <Package>[monthly],
    monthly: monthly,
  );
  return const Offerings(<String, Offering>{'default': offering}, current: offering);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Drift SQLite cat profiles, journal memories, notes, and local photo files remain 100% intact across full subscription lifecycle',
    () async {
      final tempRoot = await Directory.systemTemp.createTemp(
        'meowoirs_sub_data_',
      );
      final docsDir = Directory(p.join(tempRoot.path, 'docs'));
      final photosDir = Directory(
        p.join(docsDir.path, LocalPhotoStorage.photosDirectoryName),
      );
      await photosDir.create(recursive: true);

      final catPhoto = File(p.join(photosDir.path, 'cat_pamuk.jpg'));
      final memoryPhoto = File(p.join(photosDir.path, 'mem_sunbeam.jpg'));
      await catPhoto.writeAsBytes(const <int>[1, 2, 3, 4]);
      await memoryPhoto.writeAsBytes(const <int>[5, 6, 7, 8]);

      final db = MeowoirsDatabase(NativeDatabase.memory());
      final repo = DriftMeowoirsRepository(
        catDao: db.catDao,
        memoryDao: db.memoryDao,
        documentsDirProvider: () async => docsDir,
      );

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      AdManager.instance.resetForTesting();
      AdManager.instance.setLaunchCounterManager(LaunchCounterManager(prefs));

      final client = _DataTestRevenueCatClient();
      final rcService = RevenueCatService(
        client: client,
        platformResolver: () => RevenueCatPlatform.android,
        androidApiKeyOverride: 'goog_test_data_preservation',
      );
      final bridge = AdEntitlementBridge();

      addTearDown(() async {
        bridge.detach();
        rcService.dispose();
        AdManager.instance.resetForTesting();
        await db.close();
        if (tempRoot.existsSync()) {
          await tempRoot.delete(recursive: true);
        }
      });

      await repo.addCat(
        Cat(
          id: 'cat-1',
          name: 'Pamuk',
          type: CatType.home,
          photoUri: catPhoto.path,
          note: 'Cam kenarında uyur',
          createdAt: 1700000000000,
        ),
      );
      await repo.addMemory(
        Memory(
          id: 'mem-1',
          catId: 'cat-1',
          catName: 'Pamuk',
          note: 'Sabah güneşinde mırladı.',
          photoUri: memoryPhoto.path,
          catMood: 'Huzurlu',
          userMood: 'Mutlu',
          createdAt: 1700000500000,
        ),
      );

      bridge.attach(
        revenueCatService: rcService,
        adManager: AdManager.instance,
      );
      await rcService.initialize();

      Future<void> assertUserDataIntact() async {
        final cats = await repo.getCats().first;
        final memories = await repo.getAllMemories().first;
        expect(cats.length, 1);
        expect(cats.single.name, 'Pamuk');
        expect(cats.single.note, 'Cam kenarında uyur');
        expect(cats.single.photoUri, catPhoto.path);
        expect(memories.length, 1);
        expect(memories.single.note, 'Sabah güneşinde mırladı.');
        expect(memories.single.photoUri, memoryPhoto.path);
        expect(catPhoto.existsSync(), isTrue);
        expect(memoryPhoto.existsSync(), isTrue);
      }

      // Free initial state
      expect(rcService.state.isPremiumActive, isFalse);
      expect(rcService.state.customerInfo?.firstSeen, '2026-12-09T00:00:00Z');
      expect(rcService.state.customerInfo?.requestDate, '2026-12-09T12:00:00Z');
      await assertUserDataIntact();

      // Free -> Trial purchase
      await rcService.purchaseMonthly();
      expect(rcService.state.isPremiumActive, isTrue);
      expect(rcService.state.customerInfo?.firstSeen, '2026-12-09T00:00:00Z');
      expect(rcService.state.customerInfo?.requestDate, '2026-12-10T12:00:00Z');
      await assertUserDataIntact();

      // Paid -> Canceled -> Billing issue -> Expired
      client.emit(
        _buildInfo(
          premiumActive: true,
          periodType: PeriodType.normal,
          requestDate: '2026-12-13T12:00:00Z',
        ),
      );
      expect(rcService.state.customerInfo?.requestDate, '2026-12-13T12:00:00Z');
      client.emit(
        _buildInfo(
          premiumActive: true,
          willRenew: false,
          unsubscribeDetectedAt: '2026-12-15T12:00:00Z',
          requestDate: '2026-12-15T12:00:00Z',
        ),
      );
      expect(rcService.state.customerInfo?.requestDate, '2026-12-15T12:00:00Z');
      client.emit(
        _buildInfo(
          premiumActive: true,
          billingIssueDetectedAt: '2027-01-09T12:00:00Z',
          requestDate: '2027-01-09T12:00:00Z',
        ),
      );
      expect(rcService.state.customerInfo?.requestDate, '2027-01-09T12:00:00Z');
      client.emit(
        _buildInfo(
          premiumActive: false,
          requestDate: '2027-01-16T12:00:00Z',
        ),
      );
      expect(rcService.state.isPremiumActive, isFalse);
      expect(rcService.state.customerInfo?.requestDate, '2027-01-16T12:00:00Z');
      await assertUserDataIntact();

      // Reactivation via restore
      client.customerInfo = _buildInfo(
        premiumActive: true,
        requestDate: '2027-01-17T12:00:00Z',
      );
      final restoreOutcome = await rcService.restorePurchases();
      expect(restoreOutcome.isPremiumActive, isTrue);
      expect(rcService.state.customerInfo?.firstSeen, '2026-12-09T00:00:00Z');
      expect(rcService.state.customerInfo?.requestDate, '2027-01-17T12:00:00Z');
      await assertUserDataIntact();
    },
  );
}
