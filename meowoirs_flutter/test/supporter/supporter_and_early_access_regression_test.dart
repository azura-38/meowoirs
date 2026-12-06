import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/routing/route_ui_policy.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/domain/early_access/early_access_engine.dart';
import 'package:meowoirs/domain/early_access/feature_access_metadata.dart';
import 'package:meowoirs/domain/early_access/feature_registry.dart';
import 'package:meowoirs/features/collage/collage_screen.dart';
import 'package:meowoirs/features/collage/models/collage_project.dart';
import 'package:meowoirs/features/collage/models/collage_template.dart';
import 'package:meowoirs/features/collage/repositories/collage_repository.dart';
import 'package:meowoirs/features/profile/coming_soon_screen.dart';
import 'package:meowoirs/features/supporter/supporter_paywall_screen.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:meowoirs/services/subscription/supporter_membership_models.dart';
import 'package:meowoirs/services/subscription/supporter_membership_service.dart';

class FakeRevenueCatGateway implements RevenueCatBillingGateway {
  FakeRevenueCatGateway({
    this.offerings = SupporterMembershipConfig.catalogOfferings,
    this.initialActive = false,
    this.nextPurchaseResult,
    this.restoreActive = false,
  });

  List<SupporterPackageOffering> offerings;
  bool initialActive;
  SupporterPurchaseResult? nextPurchaseResult;
  bool restoreActive;

  @override
  Future<void> configure({required String apiKey}) async {}

  @override
  Future<List<SupporterPackageOffering>> fetchOfferings() async => offerings;

  @override
  Future<SupporterEntitlementStatus> fetchEntitlementStatus() async {
    return SupporterEntitlementStatus(
      entitlementId: SupporterMembershipConfig.entitlementId,
      isActive: initialActive,
      willRenew: initialActive,
    );
  }

  @override
  Future<SupporterPurchaseResult> purchasePackage(String packageId) async {
    if (nextPurchaseResult != null) {
      return nextPurchaseResult!;
    }
    initialActive = true;
    return SupporterPurchaseResult(
      outcome: SupporterPurchaseOutcome.purchased,
      entitlementStatus: const SupporterEntitlementStatus(
        entitlementId: SupporterMembershipConfig.entitlementId,
        isActive: true,
        willRenew: true,
      ),
    );
  }

  @override
  Future<SupporterPurchaseResult> restorePurchases() async {
    if (restoreActive) {
      initialActive = true;
      return const SupporterPurchaseResult(
        outcome: SupporterPurchaseOutcome.restored,
        entitlementStatus: SupporterEntitlementStatus(
          entitlementId: SupporterMembershipConfig.entitlementId,
          isActive: true,
          willRenew: true,
        ),
      );
    }
    return const SupporterPurchaseResult(
      outcome: SupporterPurchaseOutcome.restoreEmpty,
      entitlementStatus: SupporterEntitlementStatus.inactive,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 8.1 — RevenueCat & Supporter Pack Membership Tests', () {
    test('Internal entitlement identifier remains "premium" and customer-facing name is "Supporter Pack"', () {
      expect(SupporterMembershipConfig.entitlementId, 'premium');
      expect(SupporterMembershipConfig.customerFacingName, 'Supporter Pack');
      expect(
        SupporterMembershipConfig.coreMessage,
        'Support the stories. Unlock more memories.',
      );
    });

    test('Catalog offerings include Monthly ($4.99), 3 Months ($13.50), and 6 Months ($26.00)', () {
      const offerings = SupporterMembershipConfig.catalogOfferings;
      expect(offerings.length, 3);
      expect(offerings[0].tier, SupporterPackageTier.monthly);
      expect(offerings[0].localizedPriceString, r'$4.99');
      expect(offerings[1].tier, SupporterPackageTier.threeMonths);
      expect(offerings[1].localizedPriceString, r'$13.50');
      expect(offerings[2].tier, SupporterPackageTier.sixMonths);
      expect(offerings[2].localizedPriceString, r'$26.00');
    });

    test('3-day free trial displays ONLY on monthly package when store product genuinely offers and user is eligible', () {
      const offerings = SupporterMembershipConfig.catalogOfferings;
      expect(offerings[0].isEligibleForFreeTrialDisplay, isTrue);
      expect(offerings[1].isEligibleForFreeTrialDisplay, isFalse);
      expect(offerings[2].isEligibleForFreeTrialDisplay, isFalse);

      // When user is not eligible or store product has no intro trial, badge is suppressed
      const ineligibleMonthly = SupporterPackageOffering(
        packageId: r'$rc_monthly',
        storeProductId: 'meowoirs_supporter_monthly',
        tier: SupporterPackageTier.monthly,
        localizedTitle: 'Supporter Pack — Monthly',
        localizedPriceString: r'$4.99',
        priceAmountMicros: 4990000,
        currencyCode: 'USD',
        billingPeriodIso: 'P1M',
        hasIntroFreeTrial: true,
        introTrialDays: 3,
        isTrialEligible: false,
      );
      expect(ineligibleMonthly.isEligibleForFreeTrialDisplay, isFalse);
    });

    test('Purchase success, cancellation, store unavailable, network error, restore success, and restore empty', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final gateway = FakeRevenueCatGateway();
      final service = SupporterMembershipService(gateway: gateway);
      await service.initialize(prefs);

      expect(service.isSupporterActive, isFalse);

      // 1. Purchase cancellation
      gateway.nextPurchaseResult = const SupporterPurchaseResult(
        outcome: SupporterPurchaseOutcome.cancelled,
        entitlementStatus: SupporterEntitlementStatus.inactive,
      );
      final cancelRes = await service.purchasePackage(r'$rc_monthly');
      expect(cancelRes.outcome, SupporterPurchaseOutcome.cancelled);
      expect(service.isSupporterActive, isFalse);

      // 2. Store unavailable
      gateway.nextPurchaseResult = const SupporterPurchaseResult(
        outcome: SupporterPurchaseOutcome.storeUnavailable,
        entitlementStatus: SupporterEntitlementStatus.inactive,
      );
      final storeRes = await service.purchasePackage(r'$rc_monthly');
      expect(storeRes.outcome, SupporterPurchaseOutcome.storeUnavailable);
      expect(service.isSupporterActive, isFalse);

      // 3. Network error
      gateway.nextPurchaseResult = const SupporterPurchaseResult(
        outcome: SupporterPurchaseOutcome.networkError,
        entitlementStatus: SupporterEntitlementStatus.inactive,
      );
      final netRes = await service.purchasePackage(r'$rc_monthly');
      expect(netRes.outcome, SupporterPurchaseOutcome.networkError);
      expect(service.isSupporterActive, isFalse);

      // 4. Purchase success
      gateway.nextPurchaseResult = null;
      final successRes = await service.purchasePackage(r'$rc_monthly');
      expect(successRes.outcome, SupporterPurchaseOutcome.purchased);
      expect(service.isSupporterActive, isTrue);
      expect(AdManager.instance.isSupporterActive, isTrue);

      // 5. Subscription expiration reverts entitlement without deleting user data
      await service.setEntitlementActive(false);
      expect(service.isSupporterActive, isFalse);
      expect(AdManager.instance.isSupporterActive, isFalse);

      // 6. Restore with no active subscription
      gateway.restoreActive = false;
      final emptyRestore = await service.restorePurchases();
      expect(emptyRestore.outcome, SupporterPurchaseOutcome.restoreEmpty);
      expect(service.isSupporterActive, isFalse);

      // 7. Restore with active subscription
      gateway.restoreActive = true;
      final restored = await service.restorePurchases();
      expect(restored.outcome, SupporterPurchaseOutcome.restored);
      expect(service.isSupporterActive, isTrue);
    });
  });

  group('Phase 8.2 & 8.3 — Global 90-Day Early-Access Engine & Countdown Math Tests', () {
    const engine = EarlyAccessEngine();
    final collage = MeowoirsFeatureRegistry.collageFeature;

    test('Collage launch date 2026-12-09 + 90 days = 2027-03-09 UTC', () {
      expect(collage.launchDateUtc, DateTime.utc(2026, 12, 9));
      expect(collage.earlyAccessDurationDays, 90);
      expect(collage.freeUnlockDateUtc, DateTime.utc(2027, 3, 9));
    });

    test('Rule A — Before launch: not accessible to free or supporter users', () {
      final beforeLaunch = DateTime.utc(2026, 12, 8, 12);
      final freeEval = engine.evaluate(
        feature: collage,
        hasSupporterEntitlement: false,
        nowUtc: beforeLaunch,
      );
      final supporterEval = engine.evaluate(
        feature: collage,
        hasSupporterEntitlement: true,
        nowUtc: beforeLaunch,
      );

      expect(freeEval.isAccessible, isFalse);
      expect(supporterEval.isAccessible, isFalse);
      expect(freeEval.visibilityStatus, FeatureVisibilityStatus.comingSoon);
      expect(freeEval.showFreeUnlockCountdown, isFalse);
    });

    test('Rules B & C — Day 0 (2026-12-09): Supporter unlocked, Free user locked with 90 days remaining', () {
      final day0 = DateTime.utc(2026, 12, 9, 0, 0);
      final supporterEval = engine.evaluate(
        feature: collage,
        hasSupporterEntitlement: true,
        nowUtc: day0,
      );
      final freeEval = engine.evaluate(
        feature: collage,
        hasSupporterEntitlement: false,
        nowUtc: day0,
      );

      expect(supporterEval.isAccessible, isTrue);
      expect(
        supporterEval.availabilityStatus,
        FeatureAvailabilityStatus.unlockedForSupporter,
      );
      expect(
        supporterEval.visibilityStatus,
        FeatureVisibilityStatus.availableNow,
      );
      expect(supporterEval.showFreeUnlockCountdown, isFalse);

      expect(freeEval.isAccessible, isFalse);
      expect(
        freeEval.availabilityStatus,
        FeatureAvailabilityStatus.lockedDuringEarlyAccess,
      );
      expect(
        freeEval.visibilityStatus,
        FeatureVisibilityStatus.supporterEarlyAccess,
      );
      expect(freeEval.remainingDays, 90);
      expect(freeEval.showFreeUnlockCountdown, isTrue);
    });

    test('Rule C — Day 1, Day 45, Day 89, and < 24 hours remaining', () {
      // Day 1: 2026-12-10 -> 89 days remaining
      final day1 = engine.evaluate(
        feature: collage,
        hasSupporterEntitlement: false,
        nowUtc: DateTime.utc(2026, 12, 10),
      );
      expect(day1.remainingDays, 89);

      // Day 45: 2027-01-23 -> 45 days remaining
      final day45 = engine.evaluate(
        feature: collage,
        hasSupporterEntitlement: false,
        nowUtc: DateTime.utc(2027, 1, 23),
      );
      expect(day45.remainingDays, 45);

      // Day 89: 2027-03-08 00:00 -> 1 day remaining
      final day89 = engine.evaluate(
        feature: collage,
        hasSupporterEntitlement: false,
        nowUtc: DateTime.utc(2027, 3, 8, 0, 0),
      );
      expect(day89.remainingDays, 1);

      // Less than 24 hours remaining: 2027-03-08 18:00 -> 6 hours remaining
      final lastHours = engine.evaluate(
        feature: collage,
        hasSupporterEntitlement: false,
        nowUtc: DateTime.utc(2027, 3, 8, 18, 0),
      );
      expect(lastHours.isUnder24HoursRemaining, isTrue);
      expect(lastHours.remainingHours, 6);
      expect(lastHours.remainingDays, 1);
    });

    test('Rule D — Day 90 (2027-03-09) and Day 91+: Unlocked for everyone, 0 remaining, no negative countdown', () {
      for (final date in [
        DateTime.utc(2027, 3, 9, 0, 0),
        DateTime.utc(2027, 3, 10, 15, 30),
        DateTime.utc(2028, 1, 1),
      ]) {
        final freeEval = engine.evaluate(
          feature: collage,
          hasSupporterEntitlement: false,
          nowUtc: date,
        );
        expect(freeEval.isAccessible, isTrue);
        expect(
          freeEval.availabilityStatus,
          FeatureAvailabilityStatus.unlockedForEveryone,
        );
        expect(
          freeEval.visibilityStatus,
          FeatureVisibilityStatus.availableNow,
        );
        expect(freeEval.remainingDays, 0);
        expect(freeEval.remainingHours, 0);
        expect(freeEval.showFreeUnlockCountdown, isFalse);
      }
    });
  });

  group('Phase 8.4 — Collage Templates, Defaults, Local Storage & Photo Safety Tests', () {
    test('All 9 required collage templates exist with valid slot geometry and photo limits', () {
      expect(CollageTemplateDefinition.all.length, 9);
      final expectedIds = [
        CollageTemplateId.classicGrid,
        CollageTemplateId.twoPhoto,
        CollageTemplateId.threePhoto,
        CollageTemplateId.fourPhotoGrid,
        CollageTemplateId.fivePhoto,
        CollageTemplateId.sixPhoto,
        CollageTemplateId.verticalStory,
        CollageTemplateId.polaroidInspired,
        CollageTemplateId.memoryBoard,
      ];
      expect(
        CollageTemplateDefinition.all.map((t) => t.id).toList(),
        expectedIds,
      );

      for (final template in CollageTemplateDefinition.all) {
        expect(template.minPhotos, greaterThanOrEqualTo(2));
        expect(template.maxPhotos, lessThanOrEqualTo(6));
        expect(template.slots.length, template.maxPhotos);
        expect(template.acceptsPhotoCount(template.maxPhotos), isTrue);
        expect(template.acceptsPhotoCount(1), isFalse);
        expect(template.acceptsPhotoCount(7), isFalse);
      }
    });

    test('Optional text and optional branding are OFF by default on new CollageProject', () {
      const project = CollageProject(
        id: 'col-1',
        templateId: CollageTemplateId.classicGrid,
        photoUris: ['a.jpg', 'b.jpg', 'c.jpg', 'd.jpg'],
        createdAtMs: 1000,
        updatedAtMs: 1000,
      );
      expect(project.includeText, isFalse);
      expect(project.includeBranding, isFalse);
      expect(project.presetQuote, CollagePresetQuote.none);
    });

    test('Deleting a saved collage removes only the app-owned collage file and NEVER deletes original user gallery photos', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final tempDir = await Directory.systemTemp.createTemp('meowoirs_collage_test_');
      addTearDown(() async {
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      });

      // Create a simulated original user gallery photo outside collages/
      final userPhotoFile = File('${tempDir.path}/user_gallery_cat_photo.jpg');
      await userPhotoFile.writeAsBytes([1, 2, 3, 4, 5]);
      expect(userPhotoFile.existsSync(), isTrue);

      final repo = CollageRepository(
        prefs,
        collageDirectoryResolver: () async {
          final dir = Directory('${tempDir.path}/collages');
          if (!dir.existsSync()) {
            await dir.create(recursive: true);
          }
          return dir;
        },
      );

      final saved = await repo.saveCollage(
        project: CollageProject(
          id: 'collage-safe-1',
          templateId: CollageTemplateId.twoPhoto,
          photoUris: [userPhotoFile.path, userPhotoFile.path],
          createdAtMs: 1000,
          updatedAtMs: 1000,
        ),
        renderedPngBytes: [137, 80, 78, 71],
      );

      expect(saved.renderedImagePath, isNotNull);
      final collageRenderedFile = File(saved.renderedImagePath!);
      expect(collageRenderedFile.existsSync(), isTrue);
      expect(repo.getSavedCollages().length, 1);

      // Delete collage
      await repo.deleteCollage('collage-safe-1');
      expect(repo.getSavedCollages(), isEmpty);
      expect(collageRenderedFile.existsSync(), isFalse);
      // Original user gallery photo MUST still exist untouched!
      expect(userPhotoFile.existsSync(), isTrue);
    });
  });

  group('Phase 8.5 — AdManager & Supporter Membership Integration Tests', () {
    test('Supporter user never loads banner or interstitial ads; 1:1 BannerAd ownership enforced; /collage and /supporter exclude ads', () {
      AdManager.instance.resetForTesting();
      expect(AdManager.instance.isSupporterActive, isFalse);

      // Activate Supporter entitlement
      AdManager.instance.setSupporterEntitlementActive(true);
      expect(AdManager.instance.isSupporterActive, isTrue);
      expect(AdManager.instance.canLoadAds, isFalse);
      expect(AdManager.instance.shouldDisplayBannerOnRoute('/'), isFalse);
      expect(AdManager.instance.shouldDisplayBannerOnRoute('/cats'), isFalse);

      // /collage and /supporter never show banner ads even for free users
      AdManager.instance.setSupporterEntitlementActive(false);
      expect(RouteUiPolicy.shouldShowBannerAd('/collage'), isFalse);
      expect(RouteUiPolicy.shouldShowBannerAd('/supporter'), isFalse);
      expect(AdManager.instance.shouldDisplayBannerOnRoute('/collage'), isFalse);
      expect(AdManager.instance.shouldDisplayBannerOnRoute('/supporter'), isFalse);

      // 1:1 BannerAd ownership guard prevents single BannerAd from mounting in two AdWidgets
      expect(AdManager.instance.claimBannerOwner(101, 1), isTrue);
      expect(AdManager.instance.claimBannerOwner(101, 2), isFalse);
      expect(AdManager.instance.claimBannerOwner(101, 1), isTrue);
      AdManager.instance.releaseBannerOwner(101, 1);
      expect(AdManager.instance.claimBannerOwner(101, 2), isTrue);
    });
  });

  group('Phase 8.6 — UI Responsiveness & Localization Tests (Paywall, Coming Soon, Collage)', () {
    testWidgets('SupporterPaywallScreen renders cleanly across 320dp, 360dp, 411dp, and 1.3x text scale without overflow', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await SupporterMembershipService.instance.initialize(prefs);

      for (final width in [320.0, 360.0, 411.0]) {
        tester.view.physicalSize = Size(width, 740);
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            theme: MeowoirsTheme.darkTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.3),
              ),
              child: child!,
            ),
            home: const SupporterPaywallScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('supporter_paywall_badge')), findsOneWidget);
        expect(find.byKey(const Key('supporter_primary_cta')), findsOneWidget);
      }

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    });

    testWidgets('ComingSoonScreen renders non-contradictory Collage states for Free user vs Supporter vs Day 90+', (tester) async {
      // 1. Free user on Day 10 (2026-12-19 -> 80 days remaining)
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          theme: MeowoirsTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ComingSoonScreen(
            isSupporterActiveOverride: false,
            nowUtcOverride: DateTime.utc(2026, 12, 19),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SUPPORTER EARLY ACCESS'), findsOneWidget);
      expect(find.text('Free for everyone in 80 days'), findsOneWidget);
      expect(find.byKey(const Key('coming_soon_collage_unlock_cta')), findsOneWidget);
      expect(find.byKey(const Key('coming_soon_collage_create_cta')), findsNothing);

      // 2. Active Supporter on Day 10 -> AVAILABLE NOW, no countdown, Create Collage CTA
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('supporter_cs'),
          locale: const Locale('en'),
          theme: MeowoirsTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ComingSoonScreen(
            isSupporterActiveOverride: true,
            nowUtcOverride: DateTime.utc(2026, 12, 19),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AVAILABLE NOW'), findsOneWidget);
      expect(find.byKey(const Key('coming_soon_collage_countdown_box')), findsNothing);
      expect(find.byKey(const Key('coming_soon_collage_create_cta')), findsOneWidget);

      // 3. Free user on Day 90 (2027-03-09) -> AVAILABLE NOW, no countdown, Create Collage CTA
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('free_day90_cs'),
          locale: const Locale('en'),
          theme: MeowoirsTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ComingSoonScreen(
            isSupporterActiveOverride: false,
            nowUtcOverride: DateTime.utc(2027, 3, 9),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AVAILABLE NOW'), findsOneWidget);
      expect(find.byKey(const Key('coming_soon_collage_countdown_box')), findsNothing);
      expect(find.byKey(const Key('coming_soon_collage_create_cta')), findsOneWidget);
    });

    test('Legal assets are updated to Version 1.3 and Effective Date December 9, 2026 (2026-12-09)', () {
      expect(AppConfig.currentLegalVersion, '1.3');
      expect(AppConfig.releaseEffectiveDateIso, '2026-12-09');

      for (final path in [
        'assets/legal/PRIVACY_POLICY.txt',
        'assets/legal/TERMS_OF_SERVICE.txt',
        'assets/legal/LEGAL_DISCLAIMER.txt',
      ]) {
        final text = File(path).readAsStringSync();
        expect(text, contains('Version: 1.3'));
        expect(text, contains('December 9, 2026 (2026-12-09)'));
      }
    });
  });
}
