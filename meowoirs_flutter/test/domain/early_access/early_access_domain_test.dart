import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class _FakeEarlyAccessRevenueCatClient implements RevenueCatClient {
  bool configured = false;
  bool throwOnConfigure = false;
  CustomerInfo customerInfo = _buildCustomerInfo(premiumActive: false);
  final Offerings offerings = _buildOfferings();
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
    if (throwOnConfigure) {
      throw StateError('Simulated RevenueCat configure failure');
    }
    configured = true;
  }

  @override
  Future<CustomerInfo> getCustomerInfo() async => customerInfo;

  @override
  Future<Offerings> getOfferings() async => offerings;

  @override
  Future<void> invalidateCustomerInfoCache() async {}

  @override
  Future<bool> isConfigured() async => configured;

  @override
  Future<PurchaseResult> purchasePackage(Package package) async {
    customerInfo = _buildCustomerInfo(premiumActive: true);
    return PurchaseResult(
      customerInfo,
      StoreTransaction(
        'txn_early_access_1',
        package.storeProduct.identifier,
        '2026-12-09T12:00:00Z',
      ),
    );
  }

  @override
  Future<CustomerInfo> restorePurchases() async => customerInfo;

  @override
  Future<void> setLogLevel(LogLevel level) async {}
}

CustomerInfo _buildCustomerInfo({required bool premiumActive}) {
  final map = <String, EntitlementInfo>{};
  if (premiumActive) {
    map[RevenueCatConfig.premiumEntitlementId] = const EntitlementInfo(
      RevenueCatConfig.premiumEntitlementId,
      true,
      true,
      '2026-12-09T12:00:00Z',
      '2026-12-09T12:00:00Z',
      'monthly',
      true,
    );
  }
  return CustomerInfo(
    EntitlementInfos(map, map),
    const <String, String?>{},
    premiumActive ? const <String>['monthly'] : const <String>[],
    premiumActive ? const <String>['monthly'] : const <String>[],
    const <StoreTransaction>[],
    '2026-12-09T00:00:00Z',
    'rc_early_access_user',
    const <String, String?>{},
    '2026-12-09T12:00:00Z',
  );
}

Offerings _buildOfferings() {
  final monthly = Package(
    RevenueCatConfig.monthlyPackageId,
    PackageType.monthly,
    const StoreProduct(
      RevenueCatConfig.monthlyProductId,
      'Monthly',
      'Meowoirs Monthly',
      4.99,
      r'$4.99',
      'USD',
      productCategory: ProductCategory.subscription,
    ),
    const PresentedOfferingContext('default', null, null),
  );
  final offering = Offering(
    RevenueCatConfig.defaultOfferingId,
    'Default offering',
    const <String, Object>{},
    <Package>[monthly],
    monthly: monthly,
  );
  return Offerings(<String, Offering>{'default': offering}, current: offering);
}

void main() {
  group('MeowoirsFeatureRegistry & EarlyAccessFeatureMetadata', () {
    test(
      'default Memory Collage metadata is ACTIVATED (22 Dec 2026 12:00 Istanbul, 90d+12h window), keeps /premium paywall route, unlocks only for confirmed Premium during the window, and never uses /supporter',
      () {
        final collage = MeowoirsFeatureRegistry.collageFeature();

        expect(collage.featureId, MeowoirsFeatureRegistry.collageFeatureId);
        expect(collage.launchDateUtc, DateTime.utc(2026, 12, 22, 9, 0, 0));
        expect(
          collage.freeUnlockDateUtc,
          DateTime.utc(2027, 3, 22, 21, 0, 0),
        );
        expect(collage.isActivatedInRelease, isTrue);
        expect(collage.visibilityStatus, FeatureVisibilityStatus.visible);
        expect(collage.paywallRoutePath, '/premium');
        expect(collage.paywallRoutePath, isNot(contains('supporter')));

        const engine = EarlyAccessEngine();
        // 2027-01-01 is inside the activated 90d+12h window.
        final freeEval = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2027, 1, 1),
        );
        expect(
          freeEval.availabilityStatus,
          FeatureAvailabilityStatus.premiumEarlyAccessLocked,
        );
        expect(freeEval.isUnlocked, isFalse);
        expect(freeEval.canCreateNew, isFalse);
        expect(freeEval.showCountdown, isTrue);
        expect(freeEval.isCountdownActive, isTrue);
        expect(freeEval.showPaywallCta, isTrue);
        expect(freeEval.paywallRoutePath, '/premium');
        expect(
          freeEval.savedArchiveAccessMode,
          SavedArchiveAccessMode.readOnlyPreserved,
        );
        expect(freeEval.preservesExistingSavedItems, isTrue);

        // After the window elapses, collage opens for everyone.
        final freeAfterWindow = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2028, 1, 1),
        );
        expect(
          freeAfterWindow.availabilityStatus,
          FeatureAvailabilityStatus.availableToEveryone,
        );
        expect(freeAfterWindow.isUnlocked, isTrue);
        expect(freeAfterWindow.canCreateNew, isTrue);
        expect(freeAfterWindow.isCountdownActive, isFalse);

        final premiumEval = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.premium,
          atTime: DateTime.utc(2027, 1, 1),
        );
        expect(
          premiumEval.availabilityStatus,
          FeatureAvailabilityStatus.availableViaPremiumEarlyAccess,
        );
        expect(premiumEval.isUnlocked, isTrue);
        expect(premiumEval.canCreateNew, isTrue);
        expect(premiumEval.showCountdown, isFalse);
        expect(premiumEval.isCountdownActive, isTrue);

        for (final state in [
          PremiumEntitlementState.unknown,
          PremiumEntitlementState.loading,
          PremiumEntitlementState.error,
        ]) {
          final gatedEval = engine.evaluate(
            feature: collage,
            entitlementState: state,
            atTime: DateTime.utc(2027, 1, 1),
          );
          expect(
            gatedEval.availabilityStatus,
            FeatureAvailabilityStatus.entitlementUnknown,
          );
          expect(gatedEval.isUnlocked, isFalse);
          expect(gatedEval.canCreateNew, isFalse);
          expect(gatedEval.isCountdownActive, isTrue);
        }

        // Unbuilt roadmap items remain comingSoon for all states.
        final catTimeline = MeowoirsFeatureRegistry.byId('cat_timeline')!;
        for (final state in PremiumEntitlementState.values) {
          final eval = engine.evaluate(
            feature: catTimeline,
            entitlementState: state,
            atTime: DateTime.utc(2027, 1, 1),
          );
          expect(eval.availabilityStatus, FeatureAvailabilityStatus.comingSoon);
          expect(
            eval.visibilityStatus,
            FeatureVisibilityStatus.comingSoonRoadmap,
          );
          expect(eval.isUnlocked, isFalse);
          expect(eval.savedArchiveAccessMode, SavedArchiveAccessMode.none);
        }
      },
    );

    test(
      'registry exposes all 8 roadmap entries from one canonical point and resolves byId',
      () {
        final all = MeowoirsFeatureRegistry.allFeatures();
        expect(all.length, 8);
        expect(
          MeowoirsFeatureRegistry.byId(
            MeowoirsFeatureRegistry.collageFeatureId,
          ),
          isNotNull,
        );
        expect(MeowoirsFeatureRegistry.byId('non_existent'), isNull);
        for (final feature in all) {
          expect(feature.paywallRoutePath, '/premium');
        }
      },
    );

    test(
      'freeUnlockDateUtc deterministically adds 90 days + 12 hours in UTC across normal, leap-year, and local-offset inputs',
      () {
        final normal = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2026, 12, 9, 15, 45),
          isActivatedInRelease: true,
        );
        expect(
          normal.normalizedLaunchDateUtc,
          DateTime.utc(2026, 12, 9, 15, 45),
        );
        expect(normal.freeUnlockDateUtc, DateTime.utc(2027, 3, 10, 3, 45));

        final leapYear = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2028, 1, 1),
          isActivatedInRelease: true,
        );
        // 2028 is a leap year (Jan: 31, Feb: 29 -> +90d 12h = March 31, 2028 12:00Z)
        expect(leapYear.freeUnlockDateUtc, DateTime.utc(2028, 3, 31, 12));

        // Local timestamp converts cleanly to its exact UTC instant + 90d 12h
        final nonUtcInput = DateTime(2027, 6, 1, 2, 30);
        final fromNonUtc = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: nonUtcInput,
          isActivatedInRelease: true,
        );
        final expectedUtcLaunch = nonUtcInput.toUtc();
        expect(fromNonUtc.normalizedLaunchDateUtc, expectedUtcLaunch);
        expect(
          fromNonUtc.freeUnlockDateUtc,
          expectedUtcLaunch.add(const Duration(days: 90, hours: 12)),
        );
      },
    );
  });

  group('EarlyAccessEngine — Entitlement & 90d + 12h UTC boundary matrix', () {
    final launchUtc = DateTime.utc(2027, 1, 10); // +90d 12h => 2027-04-10T12:00Z
    final collage = MeowoirsFeatureRegistry.collageFeature(
      launchDateUtc: launchUtc,
      isActivatedInRelease: true,
    );

    test('definite Premium vs definite Free inside 90-day window', () {
      const engine = EarlyAccessEngine();
      final day10 = DateTime.utc(2027, 1, 20);

      final premiumEval = engine.evaluate(
        feature: collage,
        entitlementState: PremiumEntitlementState.premium,
        atTime: day10,
      );
      expect(
        premiumEval.availabilityStatus,
        FeatureAvailabilityStatus.availableViaPremiumEarlyAccess,
      );
      expect(premiumEval.isUnlocked, isTrue);
      expect(premiumEval.canCreateNew, isTrue);
      expect(premiumEval.isLockedForFreeUser, isFalse);
      expect(premiumEval.showCountdown, isFalse);
      expect(premiumEval.showPaywallCta, isFalse);
      expect(premiumEval.paywallRoutePath, isNull);
      expect(premiumEval.showAdsInsideFeature, isFalse);
      expect(
        premiumEval.savedArchiveAccessMode,
        SavedArchiveAccessMode.fullAccess,
      );
      expect(premiumEval.canViewSavedItems, isTrue);
      expect(premiumEval.isSavedArchiveReadOnly, isFalse);
      expect(premiumEval.preservesExistingSavedItems, isTrue);

      final freeEval = engine.evaluate(
        feature: collage,
        entitlementState: PremiumEntitlementState.free,
        atTime: day10,
      );
      expect(
        freeEval.availabilityStatus,
        FeatureAvailabilityStatus.premiumEarlyAccessLocked,
      );
      expect(freeEval.isUnlocked, isFalse);
      expect(freeEval.canCreateNew, isFalse);
      expect(freeEval.isLockedForFreeUser, isTrue);
      expect(freeEval.showCountdown, isTrue);
      expect(freeEval.showPaywallCta, isTrue);
      expect(freeEval.paywallRoutePath, '/premium');
      expect(freeEval.showAdsInsideFeature, isFalse);
      expect(freeEval.remainingDays, 81);
      expect(freeEval.countdownDays, 80);
      expect(freeEval.countdownHours, 12);
      expect(
        freeEval.savedArchiveAccessMode,
        SavedArchiveAccessMode.readOnlyPreserved,
      );
      expect(freeEval.canViewSavedItems, isTrue);
      expect(freeEval.isSavedArchiveReadOnly, isTrue);
      expect(freeEval.preservesExistingSavedItems, isTrue);
    });

    test(
      'unknown, loading, and error fail closed without granting Premium access while preserving saved archive read-only and exposing loading/error state',
      () {
        const engine = EarlyAccessEngine();
        final day5 = DateTime.utc(2027, 1, 15);

        final unknownEval = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.unknown,
          atTime: day5,
        );
        expect(
          unknownEval.availabilityStatus,
          FeatureAvailabilityStatus.entitlementUnknown,
        );
        expect(unknownEval.isUnlocked, isFalse);
        expect(unknownEval.canCreateNew, isFalse);
        expect(unknownEval.isLockedForFreeUser, isFalse);
        expect(unknownEval.isEntitlementLoading, isTrue);
        expect(unknownEval.isEntitlementError, isFalse);
        expect(unknownEval.showCountdown, isFalse);
        expect(unknownEval.showPaywallCta, isFalse);
        expect(unknownEval.paywallRoutePath, isNull);
        expect(
          unknownEval.savedArchiveAccessMode,
          SavedArchiveAccessMode.readOnlyPreserved,
        );
        expect(unknownEval.preservesExistingSavedItems, isTrue);

        final loadingEval = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.loading,
          atTime: day5,
        );
        expect(
          loadingEval.availabilityStatus,
          FeatureAvailabilityStatus.entitlementUnknown,
        );
        expect(loadingEval.isUnlocked, isFalse);
        expect(loadingEval.isEntitlementLoading, isTrue);
        expect(loadingEval.isEntitlementError, isFalse);
        expect(loadingEval.showPaywallCta, isFalse);
        expect(
          loadingEval.savedArchiveAccessMode,
          SavedArchiveAccessMode.readOnlyPreserved,
        );

        final errorEval = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.error,
          atTime: day5,
        );
        expect(
          errorEval.availabilityStatus,
          FeatureAvailabilityStatus.entitlementUnknown,
        );
        expect(errorEval.isUnlocked, isFalse);
        expect(errorEval.canCreateNew, isFalse);
        expect(errorEval.isEntitlementLoading, isFalse);
        expect(errorEval.isEntitlementError, isTrue);
        expect(errorEval.showCountdown, isFalse);
        expect(errorEval.showPaywallCta, isFalse);
        expect(
          errorEval.savedArchiveAccessMode,
          SavedArchiveAccessMode.readOnlyPreserved,
        );
        expect(errorEval.preservesExistingSavedItems, isTrue);
      },
    );

    test(
      'UTC boundary precision across Day 0, Day 1, Day 45, Day 89, <24h, Day 90, and Day 91+',
      () {
        const engine = EarlyAccessEngine();

        // Day 0: 2027-01-10 00:00Z -> 90d 12h remaining
        final day0 = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2027, 1, 10, 0, 0),
        );
        expect(day0.countdownDays, 90);
        expect(day0.countdownHours, 12);
        expect(day0.countdownMinutes, 0);
        expect(day0.remainingDays, 91);
        expect(day0.remainingHours, 2172);
        expect(day0.isLessThan24HoursRemaining, isFalse);
        expect(
          day0.availabilityStatus,
          FeatureAvailabilityStatus.premiumEarlyAccessLocked,
        );

        // Day 1: 2027-01-11 00:00Z -> 89d 12h remaining
        final day1 = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2027, 1, 11, 0, 0),
        );
        expect(day1.countdownDays, 89);
        expect(day1.countdownHours, 12);
        expect(day1.remainingDays, 90);

        // Day 45: 2027-02-24 00:00Z -> 45d 12h remaining
        final day45 = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2027, 2, 24, 0, 0),
        );
        expect(day45.countdownDays, 45);
        expect(day45.countdownHours, 12);

        // 24 hours left: 2027-04-09 12:00Z -> 1 day, 24 hours remaining
        final day89Start = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2027, 4, 9, 12, 0),
        );
        expect(day89Start.remainingDays, 1);
        expect(day89Start.remainingHours, 24);
        expect(day89Start.isLessThan24HoursRemaining, isFalse);

        // +18h -> 6 hours remaining (2027-04-10 06:00Z), <24h true
        final day89Evening = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2027, 4, 10, 6, 0),
        );
        expect(day89Evening.remainingDays, 1);
        expect(day89Evening.remainingHours, 6);
        expect(day89Evening.isLessThan24HoursRemaining, isTrue);
        expect(day89Evening.isUnlocked, isFalse);

        // Last second before unlock: 2027-04-10 11:59:59Z -> still locked
        final lastSecond = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2027, 4, 10, 11, 59, 59),
        );
        expect(lastSecond.remainingDays, 1);
        expect(lastSecond.remainingHours, 1);
        expect(lastSecond.countdownMinutes, 1);
        expect(lastSecond.isLessThan24HoursRemaining, isTrue);
        expect(lastSecond.isUnlocked, isFalse);

        // Exact unlock instant (2027-04-10 12:00Z) and later -> unlocked for all states
        for (final time in [
          DateTime.utc(2027, 4, 10, 12, 0),
          DateTime.utc(2027, 4, 11, 14, 30),
          DateTime.utc(2028, 6, 1),
        ]) {
          for (final state in PremiumEntitlementState.values) {
            final unlockedEval = engine.evaluate(
              feature: collage,
              entitlementState: state,
              atTime: time,
            );
            expect(
              unlockedEval.availabilityStatus,
              FeatureAvailabilityStatus.availableToEveryone,
            );
            expect(unlockedEval.isUnlocked, isTrue);
            expect(unlockedEval.canCreateNew, isTrue);
            expect(unlockedEval.hasEarlyAccessExpired, isTrue);
            expect(unlockedEval.isEarlyAccessPeriodActive, isFalse);
            expect(unlockedEval.remainingDays, 0);
            expect(unlockedEval.remainingHours, 0);
            expect(unlockedEval.showCountdown, isFalse);
            expect(unlockedEval.showPaywallCta, isFalse);
            expect(unlockedEval.paywallRoutePath, isNull);
            expect(
              unlockedEval.savedArchiveAccessMode,
              SavedArchiveAccessMode.fullAccess,
            );
          }
        }
      },
    );

    test(
      'UTC conversion matches non-UTC DateTime inputs, clamps pre-launch timestamps, and uses injected clock',
      () {
        var currentNow = DateTime.utc(2027, 1, 9, 22, 0); // 2h before launch
        final engine = EarlyAccessEngine(clock: () => currentNow);

        final preLaunch = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
        );
        expect(preLaunch.countdownDays, 90);
        expect(preLaunch.countdownHours, 12);
        expect(preLaunch.remainingDays, 91);
        expect(preLaunch.isUnlocked, isFalse);

        currentNow = DateTime.utc(2027, 2, 24, 0, 0); // Day 45
        final fromClock = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
        );
        expect(fromClock.countdownDays, 45);
        expect(fromClock.countdownHours, 12);
        expect(fromClock.evaluatedAtUtc, DateTime.utc(2027, 2, 24, 0, 0));

        // Non-UTC local DateTime must evaluate identically to its .toUtc() instant
        final localEquivalent = DateTime.utc(2027, 3, 1, 12, 0).toLocal();
        final evalLocal = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
          atTime: localEquivalent,
        );
        final evalUtc = engine.evaluate(
          feature: collage,
          entitlementState: PremiumEntitlementState.free,
          atTime: localEquivalent.toUtc(),
        );
        expect(evalLocal, equals(evalUtc));
      },
    );
  });

  group('Riverpod + RevenueCat integration & expired Premium archive rules', () {
    test(
      'reflects RevenueCat cold start (unknown/error), active Premium, expired Premium (saved collages preserved read-only), and Day 90 free unlock',
      () async {
        var clockNowUtc = DateTime.utc(2027, 1, 10, 12, 0); // Day 0.5
        final fakeClient = _FakeEarlyAccessRevenueCatClient();
        final rcService = RevenueCatService(
          client: fakeClient,
          platformResolver: () => RevenueCatPlatform.android,
          androidApiKeyOverride: 'goog_test_early_access_key',
          clock: () => clockNowUtc,
        );
        final activatedCollage = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: DateTime.utc(2027, 1, 10),
          isActivatedInRelease: true,
        );

        final container = ProviderContainer(
          overrides: [
            revenueCatServiceProvider.overrideWithValue(rcService),
            earlyAccessClockProvider.overrideWith((_) => () => clockNowUtc),
            collageFeatureMetadataProvider.overrideWithValue(activatedCollage),
          ],
        );
        addTearDown(() {
          container.dispose();
          rcService.dispose();
        });

        // 1. Cold start uninitialized -> entitlementUnknown (loading), fail-closed
        var evaluation = container.read(collageAccessEvaluationProvider);
        expect(
          container.read(premiumEntitlementStateProvider),
          PremiumEntitlementState.unknown,
        );
        expect(
          evaluation.availabilityStatus,
          FeatureAvailabilityStatus.entitlementUnknown,
        );
        expect(evaluation.isEntitlementLoading, isTrue);
        expect(evaluation.isUnlocked, isFalse);
        expect(container.read(collagePaywallRouteProvider), isNull);

        // 2. Initialize RevenueCat while simulating configure failure -> error state, fail-closed
        fakeClient.throwOnConfigure = true;
        await container
            .read(revenueCatControllerProvider.notifier)
            .initialize();
        await pumpEventQueue();
        evaluation = container.read(collageAccessEvaluationProvider);
        expect(
          container.read(premiumEntitlementStateProvider),
          PremiumEntitlementState.error,
        );
        expect(
          evaluation.availabilityStatus,
          FeatureAvailabilityStatus.entitlementUnknown,
        );
        expect(evaluation.isEntitlementError, isTrue);
        expect(evaluation.isUnlocked, isFalse);
        expect(
          evaluation.savedArchiveAccessMode,
          SavedArchiveAccessMode.readOnlyPreserved,
        );

        // 3. Recover with active Premium subscription -> unlocked via Premium early access
        fakeClient.throwOnConfigure = false;
        fakeClient.customerInfo = _buildCustomerInfo(premiumActive: true);
        await container
            .read(revenueCatControllerProvider.notifier)
            .initialize();
        await pumpEventQueue();
        evaluation = container.read(collageAccessEvaluationProvider);
        expect(
          container.read(premiumEntitlementStateProvider),
          PremiumEntitlementState.premium,
        );
        expect(
          evaluation.availabilityStatus,
          FeatureAvailabilityStatus.availableViaPremiumEarlyAccess,
        );
        expect(evaluation.isUnlocked, isTrue);
        expect(evaluation.canCreateNew, isTrue);
        expect(
          evaluation.savedArchiveAccessMode,
          SavedArchiveAccessMode.fullAccess,
        );
        expect(container.read(collagePaywallRouteProvider), isNull);

        // 4. Premium expires during 90-day window -> locked for new creation,
        //    paywall routes to /premium, previously saved collages MUST remain preserved read-only
        fakeClient.emitCustomerInfo(_buildCustomerInfo(premiumActive: false));
        await pumpEventQueue();
        evaluation = container.read(collageAccessEvaluationProvider);
        expect(
          container.read(premiumEntitlementStateProvider),
          PremiumEntitlementState.free,
        );
        expect(
          evaluation.availabilityStatus,
          FeatureAvailabilityStatus.premiumEarlyAccessLocked,
        );
        expect(evaluation.isUnlocked, isFalse);
        expect(evaluation.canCreateNew, isFalse);
        expect(evaluation.preservesExistingSavedItems, isTrue);
        expect(evaluation.canViewSavedItems, isTrue);
        expect(evaluation.isSavedArchiveReadOnly, isTrue);
        expect(
          evaluation.savedArchiveAccessMode,
          SavedArchiveAccessMode.readOnlyPreserved,
        );
        expect(container.read(collagePaywallRouteProvider), '/premium');

        // 5. 90 days + 12 hours arrives -> invalidating the clock cascades through engine & evaluation
        //    so the feature is permanently unlocked for everyone even while free
        clockNowUtc = DateTime.utc(2027, 4, 10, 12, 0);
        container.invalidate(earlyAccessClockProvider);
        evaluation = container.read(collageAccessEvaluationProvider);
        expect(
          evaluation.availabilityStatus,
          FeatureAvailabilityStatus.availableToEveryone,
        );
        expect(evaluation.isUnlocked, isTrue);
        expect(evaluation.canCreateNew, isTrue);
        expect(
          evaluation.savedArchiveAccessMode,
          SavedArchiveAccessMode.fullAccess,
        );
        expect(container.read(collagePaywallRouteProvider), isNull);
      },
    );
  });
}
