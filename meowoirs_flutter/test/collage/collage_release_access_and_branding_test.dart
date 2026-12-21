import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/routing/app_router.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/collage_template.dart';
import 'package:meowoirs/data/providers/collage_providers.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/collage_repository.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/domain/early_access/early_access.dart';
import 'package:meowoirs/features/collage/collage_screen.dart';
import 'package:meowoirs/features/home/home_screen.dart';
import 'package:meowoirs/features/settings/settings_screen.dart';
import 'package:meowoirs/services/collage/collage_branding_renderer.dart';
import 'package:meowoirs/services/collage/collage_export_service.dart';
import 'package:meowoirs/services/photo_picker/local_photo_storage.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';
import 'package:path/path.dart' as p;
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRevenueCatClient implements RevenueCatClient {
  bool configured = false;
  CustomerInfo customerInfo = _makeCustomerInfo(premiumActive: false);
  final Set<CustomerInfoUpdateListener> listeners = {};

  static CustomerInfo _makeCustomerInfo({required bool premiumActive}) {
    final map = <String, EntitlementInfo>{};
    if (premiumActive) {
      map[RevenueCatConfig.premiumEntitlementId] = const EntitlementInfo(
        RevenueCatConfig.premiumEntitlementId,
        true,
        true,
        '2026-12-09T00:00:00Z',
        '2026-12-09T00:00:00Z',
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
      'rc_collage_test_user',
      const <String, String?>{},
      '2026-12-09T00:00:00Z',
    );
  }

  void emitPremium(bool active) {
    customerInfo = _makeCustomerInfo(premiumActive: active);
    for (final listener in List<CustomerInfoUpdateListener>.from(listeners)) {
      listener(customerInfo);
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
  Future<Offerings> getOfferings() async =>
      const Offerings(<String, Offering>{}, current: null);

  @override
  Future<void> invalidateCustomerInfoCache() async {}

  @override
  Future<bool> isConfigured() async => configured;

  @override
  Future<PurchaseResult> purchasePackage(Package package) async {
    customerInfo = _makeCustomerInfo(premiumActive: true);
    return PurchaseResult(
      customerInfo,
      StoreTransaction('tx_1', package.storeProduct.identifier, '2026-12-09Z'),
    );
  }

  @override
  Future<CustomerInfo> restorePurchases() async => customerInfo;

  @override
  Future<void> setLogLevel(LogLevel level) async {}
}

class _FixedSequenceRandom implements math.Random {
  _FixedSequenceRandom(this.values);
  final List<int> values;
  int _index = 0;

  @override
  bool nextBool() => nextInt(2) == 1;

  @override
  double nextDouble() => 0.0;

  @override
  int nextInt(int max) {
    final val = values[_index % values.length] % max;
    _index++;
    return val;
  }
}

Future<Uint8List> _createSolidPngBytes({
  int width = 400,
  int height = 400,
  Color background = const Color(0xFFFFF8F0),
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = background,
  );
  // Paint a cat silhouette in the center only so corners remain clean background
  canvas.drawCircle(
    Offset(width / 2, height / 2),
    width * 0.14,
    Paint()..color = const Color(0xFFC05C3A),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

Future<({int width, int height, Uint8List rgba})> _decodeRgba(
  Uint8List pngBytes,
) async {
  final codec = await ui.instantiateImageCodec(pngBytes);
  final frame = await codec.getNextFrame();
  final image = frame.image;
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    return (
      width: image.width,
      height: image.height,
      rgba: data!.buffer.asUint8List(),
    );
  } finally {
    image.dispose();
    codec.dispose();
  }
}

int _countChangedPixelsInCorner({
  required Uint8List baselineRgba,
  required Uint8List targetRgba,
  required int width,
  required int height,
  required CollageBrandingCorner corner,
}) {
  final halfW = width ~/ 2;
  final halfH = height ~/ 2;
  final startX =
      (corner == CollageBrandingCorner.topLeft ||
          corner == CollageBrandingCorner.bottomLeft)
      ? 0
      : halfW;
  final endX = startX + halfW;
  final startY =
      (corner == CollageBrandingCorner.topLeft ||
          corner == CollageBrandingCorner.topRight)
      ? 0
      : halfH;
  final endY = startY + halfH;

  var diffCount = 0;
  for (var y = startY; y < endY; y++) {
    for (var x = startX; x < endX; x++) {
      final idx = (y * width + x) * 4;
      if (baselineRgba[idx] != targetRgba[idx] ||
          baselineRgba[idx + 1] != targetRgba[idx + 1] ||
          baselineRgba[idx + 2] != targetRgba[idx + 2] ||
          baselineRgba[idx + 3] != targetRgba[idx + 3]) {
        diffCount++;
      }
    }
  }
  return diffCount;
}

Future<
  ({
    Directory root,
    Directory docs,
    MeowoirsDatabase db,
    PreferencesRepository prefsRepo,
    DriftMeowoirsRepository mainRepo,
    CollageRepository collageRepo,
  })
>
_createFullDeps({Map<String, Object> initialPrefs = const {}}) async {
  final root = Directory.systemTemp.createTempSync('meowoirs_release_sys_');
  final docs = Directory(p.join(root.path, 'docs'));
  Directory(p.join(docs.path, 'meowoirs_photos')).createSync(recursive: true);
  Directory(p.join(docs.path, 'collages')).createSync(recursive: true);
  LocalPhotoStorage.setCachedDocumentsDirForTesting(docs);

  SharedPreferences.setMockInitialValues(<String, Object>{
    'onboarding_completed': true,
    'accepted_legal_version': '1.2',
    'accepted_privacy_policy_version': '1.2',
    'accepted_terms_version': '1.2',
    'accepted_legal_at': '2026-12-09T00:00:00.000Z',
    ...initialPrefs,
  });
  final prefs = await SharedPreferences.getInstance();
  final prefsRepo = PreferencesRepository(prefs);
  final db = MeowoirsDatabase(NativeDatabase.memory());
  await db.customSelect('SELECT 1').get();
  final mainRepo = DriftMeowoirsRepository(
    catDao: db.catDao,
    memoryDao: db.memoryDao,
    collageDao: db.collageDao,
    preferencesRepository: prefsRepo,
    documentsDirProvider: () async => docs,
  );
  var seq = 0;
  final collageRepo = CollageRepository(
    collageDao: db.collageDao,
    memoryDao: db.memoryDao,
    catDao: db.catDao,
    documentsDirProvider: () async => docs,
    idGenerator: () => 'proj-${seq++}',
  );
  return (
    root: root,
    docs: docs,
    db: db,
    prefsRepo: prefsRepo,
    mainRepo: mainRepo,
    collageRepo: collageRepo,
  );
}

Future<void> _disposeDeps(dynamic deps) async {
  LocalPhotoStorage.setCachedDocumentsDirForTesting(null);
  await deps.db.close();
  deps.prefsRepo.dispose();
  if (deps.root.existsSync()) {
    try {
      deps.root.deleteSync(recursive: true);
    } catch (_) {}
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 3 & 4 — Official Release Timestamp & Anti-Reset Contracts', () {
    test(
      '1 & 2. Release timestamp is ACTIVATED: 22 Dec 2026 12:00 Istanbul, 90d+12h window, unlock 2027-03-22T21:00Z',
      () {
        expect(
          CollageReleaseConfig.collageReleaseTimestampUtcIso,
          '2026-12-22T09:00:00Z',
        );
        expect(
          CollageReleaseConfig.collageReleaseTimestampUtc,
          DateTime.utc(2026, 12, 22, 9, 0, 0),
        );
        expect(
          CollageReleaseConfig.collageUnlockTimestampUtc,
          DateTime.utc(2027, 3, 22, 21, 0, 0),
        );
        expect(CollageReleaseConfig.isCountdownActivated, isTrue);
        expect(
          CollageReleaseConfig.collageAccessDuration,
          const Duration(days: 90, hours: 12),
        );

        final metadata = MeowoirsFeatureRegistry.collageFeature();
        expect(
          metadata.launchDateUtc,
          DateTime.utc(2026, 12, 22, 9, 0, 0),
        );
        expect(
          metadata.freeUnlockDateUtc,
          DateTime.utc(2027, 3, 22, 21, 0, 0),
        );
        expect(metadata.isActivatedInRelease, isTrue);

        // Free user inside the window: locked with an active countdown.
        final freeInsideWindow = const EarlyAccessEngine().evaluate(
          feature: metadata,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2027, 1, 15),
        );
        expect(
          freeInsideWindow.availabilityStatus,
          FeatureAvailabilityStatus.premiumEarlyAccessLocked,
        );
        expect(freeInsideWindow.isCountdownActive, isTrue);
        expect(freeInsideWindow.showCountdown, isTrue);
        expect(freeInsideWindow.isUnlocked, isFalse);
        expect(freeInsideWindow.showPaywallCta, isTrue);
        expect(freeInsideWindow.paywallRoutePath, '/premium');
        expect(
          freeInsideWindow.freeUnlockDateUtc,
          DateTime.utc(2027, 3, 22, 21, 0, 0),
        );

        // After the window elapses, collage opens for everyone.
        final freeAfterWindow = const EarlyAccessEngine().evaluate(
          feature: metadata,
          entitlementState: PremiumEntitlementState.free,
          atTime: DateTime.utc(2028, 1, 1),
        );
        expect(
          freeAfterWindow.availabilityStatus,
          FeatureAvailabilityStatus.availableToEveryone,
        );
        expect(freeAfterWindow.isUnlocked, isTrue);
        expect(freeAfterWindow.isCountdownActive, isFalse);

        // Premium is unlocked immediately throughout the window.
        final premiumInsideWindow = const EarlyAccessEngine().evaluate(
          feature: metadata,
          entitlementState: PremiumEntitlementState.premium,
          atTime: DateTime.utc(2027, 1, 15),
        );
        expect(premiumInsideWindow.isUnlocked, isTrue);
        expect(premiumInsideWindow.showCountdown, isFalse);
      },
    );

    test('3, 4 & 5. Official release activation computes exact 90 days + 12 hours in UTC and exposes local display timestamp', () {
      final releaseUtc = DateTime.utc(2027, 1, 1, 10, 0, 0);
      // 2027 non-leap year: Jan(31)+Feb(28)+Mar(31) = 90 days -> Apr 1 10:00Z
      // + 12 hours = 2027-04-01 22:00:00Z.
      final expectedUnlockUtc = DateTime.utc(2027, 4, 1, 22, 0, 0);
      expect(
        CollageReleaseConfig.computeUnlockTimestampUtc(releaseUtc),
        expectedUnlockUtc,
      );

      final activeMetadata = MeowoirsFeatureRegistry.collageFeature(
        launchDateUtc: releaseUtc,
        isActivatedInRelease: true,
      );
      const engine = EarlyAccessEngine();

      // 1 second before unlock (21:59:59Z) -> still locked with 0d 0h 1m
      final oneSecBefore = engine.evaluate(
        feature: activeMetadata,
        entitlementState: PremiumEntitlementState.free,
        atTime: DateTime.utc(2027, 4, 1, 21, 59, 59),
      );
      expect(oneSecBefore.isUnlocked, isFalse);
      expect(
        oneSecBefore.availabilityStatus,
        FeatureAvailabilityStatus.premiumEarlyAccessLocked,
      );
      expect(oneSecBefore.isCountdownActive, isTrue);
      expect(oneSecBefore.showCountdown, isTrue);
      expect(oneSecBefore.countdownDays, 0);
      expect(oneSecBefore.countdownHours, 0);
      expect(oneSecBefore.countdownMinutes, 1);
      expect(oneSecBefore.freeUnlockDateUtc, expectedUnlockUtc);
      expect(oneSecBefore.freeUnlockDateLocal, expectedUnlockUtc.toLocal());

      // Exact unlock instant (22:00:00Z) -> automatically unlocked for Free
      final atExactUnlock = engine.evaluate(
        feature: activeMetadata,
        entitlementState: PremiumEntitlementState.free,
        atTime: expectedUnlockUtc,
      );
      expect(atExactUnlock.isUnlocked, isTrue);
      expect(
        atExactUnlock.availabilityStatus,
        FeatureAvailabilityStatus.availableToEveryone,
      );
      expect(atExactUnlock.isCountdownActive, isFalse);
      expect(atExactUnlock.hasEarlyAccessExpired, isTrue);
    });

    test('14, 15, 16 & 17. Reinstall, clearing local data, app update, and timezone offsets never reset countdown', () async {
      final releaseUtc = DateTime.utc(2027, 2, 1, 8, 30);
      final activeFeature = MeowoirsFeatureRegistry.collageFeature(
        launchDateUtc: releaseUtc,
        isActivatedInRelease: true,
      );

      // Fresh install 1
      final deps1 = await _createFullDeps();
      final c1 = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(deps1.db),
          preferencesRepositoryProvider.overrideWithValue(deps1.prefsRepo),
          repositoryProvider.overrideWithValue(deps1.mainRepo),
          collageFeatureMetadataProvider.overrideWithValue(activeFeature),
          earlyAccessClockProvider.overrideWithValue(
            () => DateTime.utc(2027, 3, 1, 8, 30),
          ),
          premiumEntitlementStateProvider.overrideWithValue(
            PremiumEntitlementState.free,
          ),
        ],
      );
      final evalBeforeClear = c1.read(collageAccessEvaluationProvider);

      // Simulate clearing local data / SharedPreferences & DB wipe + reinstall
      await deps1.prefsRepo.clearLegalConsent();
      await deps1.collageRepo.clearAllCollages();
      c1.dispose();
      await _disposeDeps(deps1);

      final deps2 = await _createFullDeps(
        initialPrefs: {'nickname': 'NewInstallProfile'},
      );
      final c2 = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(deps2.db),
          preferencesRepositoryProvider.overrideWithValue(deps2.prefsRepo),
          repositoryProvider.overrideWithValue(deps2.mainRepo),
          collageFeatureMetadataProvider.overrideWithValue(activeFeature),
          // Equivalent instant expressed in Tokyo (+09:00) non-UTC DateTime
          earlyAccessClockProvider.overrideWithValue(
            () => DateTime.parse('2027-03-01T17:30:00+09:00'),
          ),
          premiumEntitlementStateProvider.overrideWithValue(
            PremiumEntitlementState.free,
          ),
        ],
      );
      final evalAfterReinstallAndTz = c2.read(collageAccessEvaluationProvider);
      c2.dispose();
      await _disposeDeps(deps2);

      expect(
        evalAfterReinstallAndTz.freeUnlockDateUtc,
        evalBeforeClear.freeUnlockDateUtc,
      );
      expect(
        evalAfterReinstallAndTz.countdownDays,
        evalBeforeClear.countdownDays,
      );
      expect(
        evalAfterReinstallAndTz.countdownHours,
        evalBeforeClear.countdownHours,
      );
      expect(
        evalAfterReinstallAndTz.countdownMinutes,
        evalBeforeClear.countdownMinutes,
      );
    });
  });

  group('Phase 5, 6 & 7 — Free Preview, Unlocked Editor & RevenueCat Transitions', () {
    testWidgets(
      '6, 7, 8 & 9. Free preview before unlock vs automatic Free unlock vs immediate Premium access',
      (tester) async {
        final deps = await _createFullDeps();
        final releaseUtc = DateTime.utc(2027, 1, 1, 0, 0);
        final activeFeature = MeowoirsFeatureRegistry.collageFeature(
          launchDateUtc: releaseUtc,
          isActivatedInRelease: true,
        );

        Future<void> pumpCollage({
          required PremiumEntitlementState entitlement,
          required DateTime clockUtc,
          required EarlyAccessFeatureMetadata feature,
        }) async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                databaseProvider.overrideWithValue(deps.db),
                preferencesRepositoryProvider.overrideWithValue(deps.prefsRepo),
                collageRepositoryProvider.overrideWithValue(deps.collageRepo),
                collageFeatureMetadataProvider.overrideWithValue(feature),
                earlyAccessClockProvider.overrideWithValue(() => clockUtc),
                premiumEntitlementStateProvider.overrideWithValue(entitlement),
                isPremiumProvider.overrideWithValue(
                  entitlement == PremiumEntitlementState.premium,
                ),
              ],
              child: MaterialApp(
                theme: MeowoirsTheme.lightTheme,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const CollageScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        // 8a. Premium before countdown activation -> unlocked immediately
        await pumpCollage(
          entitlement: PremiumEntitlementState.premium,
          clockUtc: DateTime.utc(2027, 1, 1),
          feature: MeowoirsFeatureRegistry.collageFeature(),
        );
        expect(
          find.byKey(const Key('collage_early_access_lock_card')),
          findsNothing,
        );
        expect(find.byKey(const Key('collage_coming_soon_card')), findsNothing);
        expect(find.byTooltip('Save'), findsOneWidget);
        expect(find.text('Export'), findsOneWidget);

        // 6. Free user inside 90d+12h window -> large countdown, examples, 9 templates, CTA, NO create/export
        await pumpCollage(
          entitlement: PremiumEntitlementState.free,
          clockUtc: DateTime.utc(2027, 1, 15, 6, 15),
          feature: activeFeature,
        );
        expect(find.text('COLLAGE UNLOCKS IN'), findsOneWidget);
        expect(
          find.byKey(const Key('collage_large_countdown_display')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('collage_local_unlock_timestamp')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('collage_unlock_premium_button')),
          findsOneWidget,
        );
        final sixPhotoTemplate = find.byKey(
          const Key('collage_template_six_photo'),
        );
        await tester.ensureVisible(sixPhotoTemplate);
        await tester.pumpAndSettle();
        expect(sixPhotoTemplate, findsOneWidget);
        await tester.tap(sixPhotoTemplate);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const Key('collage_preview_examples_section')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('collage_preview_examples_section')),
          findsOneWidget,
        );
        expect(find.byTooltip('Save'), findsNothing);
        expect(find.text('Export'), findsNothing);

        // 8b. Premium user inside 90d+12h window -> unlocked immediately, hides countdown
        await pumpCollage(
          entitlement: PremiumEntitlementState.premium,
          clockUtc: DateTime.utc(2027, 1, 15, 6, 15),
          feature: activeFeature,
        );
        expect(
          find.byKey(const Key('collage_early_access_lock_card')),
          findsNothing,
        );
        expect(find.byTooltip('Save'), findsOneWidget);
        expect(find.text('Export'), findsOneWidget);

        // 7. Free user after 90d+12h -> unlocked automatically with Free banner
        await pumpCollage(
          entitlement: PremiumEntitlementState.free,
          clockUtc: DateTime.utc(2027, 4, 1, 12, 0),
          feature: activeFeature,
        );
        expect(
          find.byKey(const Key('collage_free_unlocked_banner')),
          findsOneWidget,
        );
        expect(find.byTooltip('Save'), findsOneWidget);
        expect(find.text('Export'), findsOneWidget);

        // 9. Premium user after unlock -> full editor without lock/Free banner
        await pumpCollage(
          entitlement: PremiumEntitlementState.premium,
          clockUtc: DateTime.utc(2027, 4, 1, 12, 0),
          feature: activeFeature,
        );
        expect(
          find.byKey(const Key('collage_free_unlocked_banner')),
          findsNothing,
        );
        expect(find.byTooltip('Save'), findsOneWidget);
        expect(find.text('Export'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await _disposeDeps(deps);
      },
    );

    test('10, 11, 12 & 23. Refresh, restore purchases, expiration, and saved Collage DB preservation', () async {
      final deps = await _createFullDeps();
      final fakeClient = _FakeRevenueCatClient();
      var clockNowUtc = DateTime.utc(2027, 1, 10, 12, 0);
      final rcService = RevenueCatService(
        client: fakeClient,
        platformResolver: () => RevenueCatPlatform.android,
        androidApiKeyOverride: 'goog_test_collage_key',
        clock: () => clockNowUtc,
      );
      final feature = MeowoirsFeatureRegistry.collageFeature(
        launchDateUtc: DateTime.utc(2027, 1, 10),
        isActivatedInRelease: true,
      );
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(deps.db),
          preferencesRepositoryProvider.overrideWithValue(deps.prefsRepo),
          collageRepositoryProvider.overrideWithValue(deps.collageRepo),
          revenueCatServiceProvider.overrideWithValue(rcService),
          collageFeatureMetadataProvider.overrideWithValue(feature),
          earlyAccessClockProvider.overrideWithValue(() => clockNowUtc),
        ],
      );
      addTearDown(() async {
        container.dispose();
        rcService.dispose();
        await _disposeDeps(deps);
      });

      await container.read(revenueCatControllerProvider.notifier).initialize();
      await pumpEventQueue();
      expect(
        container.read(collageAccessEvaluationProvider).isUnlocked,
        isFalse,
      );

      // 10. Refresh customer info grants Premium unlock
      fakeClient.customerInfo = _FakeRevenueCatClient._makeCustomerInfo(
        premiumActive: true,
      );
      await container
          .read(revenueCatControllerProvider.notifier)
          .refreshCustomerInfo(forceRefresh: true);
      await pumpEventQueue();
      expect(
        container.read(collageAccessEvaluationProvider).isUnlocked,
        isTrue,
      );

      // Save a collage & set Premium branding preference while active
      final p1 = File(p.join(deps.docs.path, 'meowoirs_photos', 'p1.png'));
      await p1.writeAsBytes(await _createSolidPngBytes());
      await deps.prefsRepo.setCollageBrandingEnabled(true);
      final created = await deps.collageRepo.createCollage(
        templateId: CollageTemplateId.polaroidInspired,
        sourcePhotoUris: [p1.path],
        accessEvaluation: container.read(collageAccessEvaluationProvider),
      );

      // 12. Premium expires -> Collage locks & Free branding rule applies,
      // YET saved collage AND saved Premium branding preference are preserved!
      fakeClient.emitPremium(false);
      await pumpEventQueue();
      expect(
        container.read(collageAccessEvaluationProvider).isUnlocked,
        isFalse,
      );
      expect(
        CollageBrandingPolicy.shouldIncludeBranding(
          entitlementState: container.read(premiumEntitlementStateProvider),
          premiumShowBrandingPreference: deps.prefsRepo
              .isCollageBrandingEnabled(),
        ),
        isTrue,
      );
      expect(deps.prefsRepo.isCollageBrandingEnabled(), isTrue);
      expect((await deps.collageRepo.getSavedCollages()).single.id, created.id);

      // 11. Restore purchases restores Premium access AND user's saved branding pref
      fakeClient.customerInfo = _FakeRevenueCatClient._makeCustomerInfo(
        premiumActive: true,
      );
      await container
          .read(revenueCatControllerProvider.notifier)
          .restorePurchases();
      await pumpEventQueue();
      expect(
        container.read(collageAccessEvaluationProvider).isUnlocked,
        isTrue,
      );
      expect(deps.prefsRepo.isCollageBrandingEnabled(), isTrue);
    });
  });

  group('Phase 2 & 12 — Permanent Home Entry, Responsive & Dark Mode', () {
    testWidgets(
      '13. Collage button beside Meowoirs heading is ALWAYS visible across all entitlement states and navigates to /collage',
      (tester) async {
        final deps = await _createFullDeps();

        for (final state in PremiumEntitlementState.values) {
          final container = ProviderContainer(
            overrides: [
              databaseProvider.overrideWithValue(deps.db),
              preferencesRepositoryProvider.overrideWithValue(deps.prefsRepo),
              repositoryProvider.overrideWithValue(deps.mainRepo),
              catsStreamProvider.overrideWith((_) => Stream.value(const [])),
              recentMemoriesStreamProvider.overrideWith(
                (_) => Stream.value(const []),
              ),
              premiumEntitlementStateProvider.overrideWithValue(state),
              isPremiumProvider.overrideWithValue(
                state == PremiumEntitlementState.premium,
              ),
            ],
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: Consumer(
                builder: (context, ref, _) {
                  return MaterialApp.router(
                    theme: MeowoirsTheme.lightTheme,
                    locale: const Locale('en'),
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    routerConfig: ref.watch(routerProvider),
                  );
                },
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 400));
          await tester.pump(const Duration(milliseconds: 100));

          final btn = find.byKey(const Key('home_collage_entry_button'));
          expect(btn, findsOneWidget, reason: 'Visible for ${state.name}');
          expect(find.byType(HomeScreen), findsOneWidget);

          if (state == PremiumEntitlementState.free ||
              state == PremiumEntitlementState.premium) {
            await tester.tap(btn);
            await tester.pump(const Duration(milliseconds: 300));
            await tester.pump(const Duration(milliseconds: 200));
            expect(find.byType(CollageScreen), findsOneWidget);
          }

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
          container.dispose();
        }

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await _disposeDeps(deps);
      },
    );

    testWidgets(
      '13b & 24. Home and Collage screens render cleanly across Android & iOS sizes in Dark Mode & Light Mode',
      (tester) async {
        final deps = await _createFullDeps();
        await deps.mainRepo.addCat(
          Cat(
            id: 'cat-vis',
            name: 'Misket',
            type: CatType.home,
            createdAt: 1000,
          ),
        );

        final sizes = <Size>[
          const Size(360, 800), // compact Android
          const Size(375, 667), // iPhone SE
          const Size(393, 852), // iPhone 15 Pro
          const Size(834, 1194), // Tablet
        ];

        for (final size in sizes) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          for (final themeMode in [ThemeMode.dark, ThemeMode.light]) {
            final container = ProviderContainer(
              overrides: [
                databaseProvider.overrideWithValue(deps.db),
                preferencesRepositoryProvider.overrideWithValue(deps.prefsRepo),
                repositoryProvider.overrideWithValue(deps.mainRepo),
                catsStreamProvider.overrideWith(
                  (_) => Stream.value([
                    Cat(
                      id: 'cat-vis',
                      name: 'Misket',
                      type: CatType.home,
                      createdAt: 1000,
                    ),
                  ]),
                ),
                recentMemoriesStreamProvider.overrideWith(
                  (_) => Stream.value(const []),
                ),
                collageRepositoryProvider.overrideWithValue(deps.collageRepo),
                collageFeatureMetadataProvider.overrideWithValue(
                  MeowoirsFeatureRegistry.collageFeature(
                    launchDateUtc: DateTime.utc(2027, 1, 1),
                    isActivatedInRelease: true,
                  ),
                ),
                earlyAccessClockProvider.overrideWithValue(
                  () => DateTime.utc(2027, 1, 15),
                ),
                premiumEntitlementStateProvider.overrideWithValue(
                  PremiumEntitlementState.free,
                ),
              ],
            );

            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: MaterialApp(
                  theme: MeowoirsTheme.lightTheme,
                  darkTheme: MeowoirsTheme.darkTheme,
                  themeMode: themeMode,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: const Scaffold(body: HomeScreen()),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 400));
            expect(
              find.byKey(const Key('home_collage_entry_button')),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);

            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: MaterialApp(
                  theme: MeowoirsTheme.lightTheme,
                  darkTheme: MeowoirsTheme.darkTheme,
                  themeMode: themeMode,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: const CollageScreen(),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 200));
            expect(
              find.byKey(const Key('collage_large_countdown_display')),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);

            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();
            container.dispose();
          }
        }
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await _disposeDeps(deps);
      },
    );
  });

  group('Phase 8 & 9 — Export Watermark Pixels, 4-Corner Randomization & Settings', () {
    test('18, 19, 20, 21 & 22. Actual PNG pixels render MEOWOIRS branding in each random corner for Free/Premium-Show and zero pixel change when Premium-Hide', () async {
      final deps = await _createFullDeps();
      addTearDown(() => _disposeDeps(deps));

      final photoFile = File(
        p.join(deps.docs.path, 'meowoirs_photos', 'src.png'),
      );
      final baselinePng = await _createSolidPngBytes(width: 400, height: 400);
      await photoFile.writeAsBytes(baselinePng, flush: true);
      final baselineDecoded = await _decodeRgba(baselinePng);

      final feature = MeowoirsFeatureRegistry.collageFeature(
        launchDateUtc: DateTime.utc(2026, 1, 1),
        isActivatedInRelease: true,
      );
      final engine = EarlyAccessEngine(
        clock: () => DateTime.utc(2026, 6, 1), // unlocked after 90d+12h
      );
      final freeAfterUnlockEval = engine.evaluate(
        feature: feature,
        entitlementState: PremiumEntitlementState.free,
      );
      final premiumEval = engine.evaluate(
        feature: feature,
        entitlementState: PremiumEntitlementState.premium,
      );

      final project = await deps.collageRepo.createCollage(
        templateId: CollageTemplateId.twoPhoto,
        sourcePhotoUris: [photoFile.path, photoFile.path],
        accessEvaluation: freeAfterUnlockEval,
      );

      var tok = 0;
      final exportService = CollageExportService(
        collageRepository: deps.collageRepo,
        uniqueTokenGenerator: () => 'px${++tok}',
        // Visits all 4 corners: topLeft (0), topRight (1), bottomLeft (2), bottomRight (3)
        random: _FixedSequenceRandom([0, 1, 2, 3]),
        // Deterministic fallback logo shape (avoids bundle loading differences in pure test)
        brandingRenderer: CollageBrandingRenderer(logoLoader: () async => null),
      );

      // 18, 21 & 22: Free user even passing includeBranding: false MUST get
      // branding stamped in all 4 random corners sequentially.
      final observedCorners = <CollageBrandingCorner>{};
      for (final expectedCorner in CollageBrandingCorner.values) {
        final res = await exportService.exportPngBytesForProject(
          project: project.copyWith(includeAppBranding: false),
          pngBytes: baselinePng,
          accessEvaluation: freeAfterUnlockEval,
          includeBranding: false,
          enforceValidPhotoCount: false,
        );
        expect(res.isSuccess, isTrue);
        expect(res.brandingApplied, isTrue);
        expect(res.brandingCorner, expectedCorner);
        observedCorners.add(res.brandingCorner!);

        final exportedBytes = File(res.exportedFilePath!).readAsBytesSync();
        final exportedDecoded = await _decodeRgba(exportedBytes);

        for (final corner in CollageBrandingCorner.values) {
          final changed = _countChangedPixelsInCorner(
            baselineRgba: baselineDecoded.rgba,
            targetRgba: exportedDecoded.rgba,
            width: exportedDecoded.width,
            height: exportedDecoded.height,
            corner: corner,
          );
          if (corner == expectedCorner) {
            expect(
              changed,
              greaterThan(500),
              reason: 'Expected visible branding pixels in $expectedCorner',
            );
          } else {
            expect(
              changed,
              0,
              reason:
                  'Other corner $corner must stay clean when $expectedCorner is chosen',
            );
          }
        }
      }
      expect(observedCorners, CollageBrandingCorner.values.toSet());

      // 20: Premium default (Hide branding = false) -> ZERO pixel changes
      expect(deps.prefsRepo.isCollageBrandingEnabled(), isFalse);
      final hiddenRes = await exportService.exportPngBytesForProject(
        project: project,
        pngBytes: baselinePng,
        accessEvaluation: premiumEval,
        includeBranding: CollageBrandingPolicy.shouldIncludeBranding(
          entitlementState: premiumEval.entitlementState,
          premiumShowBrandingPreference: deps.prefsRepo
              .isCollageBrandingEnabled(),
        ),
        enforceValidPhotoCount: false,
      );
      expect(hiddenRes.isSuccess, isTrue);
      expect(hiddenRes.brandingApplied, isFalse);
      expect(hiddenRes.brandingCorner, isNull);
      final hiddenDecoded = await _decodeRgba(
        File(hiddenRes.exportedFilePath!).readAsBytesSync(),
      );
      for (final corner in CollageBrandingCorner.values) {
        expect(
          _countChangedPixelsInCorner(
            baselineRgba: baselineDecoded.rgba,
            targetRgba: hiddenDecoded.rgba,
            width: hiddenDecoded.width,
            height: hiddenDecoded.height,
            corner: corner,
          ),
          0,
        );
      }

      // 19: Premium with Show branding = true -> applies branding in random corner
      await deps.prefsRepo.setCollageBrandingEnabled(true);
      final shownRes = await exportService.exportPngBytesForProject(
        project: project,
        pngBytes: baselinePng,
        accessEvaluation: premiumEval,
        includeBranding: CollageBrandingPolicy.shouldIncludeBranding(
          entitlementState: premiumEval.entitlementState,
          premiumShowBrandingPreference: deps.prefsRepo
              .isCollageBrandingEnabled(),
        ),
        enforceValidPhotoCount: false,
      );
      expect(shownRes.isSuccess, isTrue);
      expect(shownRes.brandingApplied, isTrue);
      expect(shownRes.brandingCorner, CollageBrandingCorner.topLeft);

      // Verify default CollageBrandingRenderer() loads bundled MEOWOIRS app_icon.png
      // via rootBundle and renders distinct branded corner pixels without error.
      final bundledRenderer = CollageBrandingRenderer();
      final bundledBranded = await bundledRenderer.applyBrandingToPngBytes(
        pngBytes: baselinePng,
        corner: CollageBrandingCorner.bottomRight,
      );
      final bundledDecoded = await _decodeRgba(bundledBranded);
      expect(
        _countChangedPixelsInCorner(
          baselineRgba: baselineDecoded.rgba,
          targetRgba: bundledDecoded.rgba,
          width: bundledDecoded.width,
          height: bundledDecoded.height,
          corner: CollageBrandingCorner.bottomRight,
        ),
        greaterThan(500),
      );
      expect(
        _countChangedPixelsInCorner(
          baselineRgba: baselineDecoded.rgba,
          targetRgba: bundledDecoded.rgba,
          width: bundledDecoded.width,
          height: bundledDecoded.height,
          corner: CollageBrandingCorner.topLeft,
        ),
        0,
      );
    });

    testWidgets(
      '19 & 20b. SettingsScreen Branding on Collage defaults to Hide for Premium, toggles & persists, and enforces Show for Free',
      (tester) async {
        final deps = await _createFullDeps();

        Widget buildSettings(PremiumEntitlementState entitlement) {
          return ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(deps.db),
              preferencesRepositoryProvider.overrideWithValue(deps.prefsRepo),
              repositoryProvider.overrideWithValue(deps.mainRepo),
              premiumEntitlementStateProvider.overrideWithValue(entitlement),
              isPremiumProvider.overrideWithValue(
                entitlement == PremiumEntitlementState.premium,
              ),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(onBack: () {}),
            ),
          );
        }

        // Premium defaults to Hide branding
        await tester.pumpWidget(buildSettings(PremiumEntitlementState.premium));
        await tester.pumpAndSettle();
        final row = find.byKey(const Key('settings_collage_branding_row'));
        expect(row, findsOneWidget);
        expect(find.text('Hide branding'), findsOneWidget);

        await tester.tap(row);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('collage_branding_option_show')));
        await tester.pumpAndSettle();
        expect(deps.prefsRepo.isCollageBrandingEnabled(), isTrue);
        expect(find.text('Show branding'), findsOneWidget);

        // Free user cannot disable branding; saved Premium preference remains intact
        await tester.pumpWidget(buildSettings(PremiumEntitlementState.free));
        await tester.pumpAndSettle();
        expect(find.text('Show branding'), findsOneWidget);
        await tester.tap(row);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('settings_collage_branding_upgrade_button')),
          findsOneWidget,
        );
        expect(deps.prefsRepo.isCollageBrandingEnabled(), isTrue);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await _disposeDeps(deps);
      },
    );
  });

  group('Phase 10 — All 10 Localization ARB Coverage', () {
    test(
      '25. All 10 ARB files contain all 17 new keys and {dateTime} placeholder',
      () {
        final arbDir = Directory('lib/core/localization');
        final arbFiles = arbDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.arb'))
            .toList();
        expect(arbFiles, hasLength(10));

        const newKeys = <String>[
          'collageUnlocksInTitle',
          'collageCountdownDaysLabel',
          'collageCountdownHoursLabel',
          'collageCountdownMinutesLabel',
          'collageCountdownInactiveNotice',
          'collageLocalUnlockDateLabel',
          'collagePreviewExamplesTitle',
          'collagePreviewExamplesSubtitle',
          'collagePreviewModeBadge',
          'collageAccessUnlockedTitle',
          'collageFreeAccessInfo',
          'collageBrandingSettingTitle',
          'collageBrandingShow',
          'collageBrandingHide',
          'collageBrandingPremiumDesc',
          'collageBrandingFreeLockedDesc',
          'settingsCollageSectionTitle',
        ];

        for (final file in arbFiles) {
          final decoded =
              jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
          for (final key in newKeys) {
            final value = decoded[key];
            expect(value, isA<String>(), reason: '${file.path}: $key');
            expect(
              (value as String).trim(),
              isNotEmpty,
              reason: '${file.path}: $key',
            );
          }
          expect(
            decoded['collageLocalUnlockDateLabel'] as String,
            contains('{dateTime}'),
            reason: file.path,
          );
        }
      },
    );
  });
}
