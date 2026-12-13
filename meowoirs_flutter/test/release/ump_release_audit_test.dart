import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/debug/debug_center_screen.dart';
import 'package:meowoirs/services/ads/ad_config.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeInitializationStatus implements InitializationStatus {
  @override
  Map<String, AdapterStatus> get adapterStatuses => const {};
}

/// Mutable fake of the UMP SDK state used by AdManager's injectable fetchers.
class _FakeUmp {
  ConsentStatus consent = ConsentStatus.notRequired;
  PrivacyOptionsRequirementStatus privacy =
      PrivacyOptionsRequirementStatus.notRequired;
  bool canRequestAds = true;
  int resetCalls = 0;
  Object? resetError;
  Object? consentReadError;

  void configure(AdManager adMgr) {
    adMgr.configureForTesting(
      isSupportedPlatform: true,
      canRequestAdsFetcher: () async => canRequestAds,
      consentStatusFetcher: () async {
        if (consentReadError != null) throw consentReadError!;
        return consent;
      },
      privacyOptionsStatusFetcher: () async => privacy,
      mobileAdsInitializer: () async => _FakeInitializationStatus(),
      bannerLoadExecutor: () {
        adMgr.completeBannerLoadForTesting(success: true);
      },
      interstitialLoadExecutor: () {
        adMgr.completeInterstitialLoadForTesting(success: true);
      },
      initRetryDelays: const [],
      consentResetRunner: () async {
        resetCalls++;
        if (resetError != null) throw resetError!;
        // Real UMP reset(): stored consent cleared until next update.
        consent = ConsentStatus.unknown;
        privacy = PrivacyOptionsRequirementStatus.unknown;
        canRequestAds = false;
      },
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final adMgr = AdManager.instance;

  setUp(adMgr.resetForTesting);
  tearDown(adMgr.resetForTesting);

  group('UMP authoritative state & diagnostic reset', () {
    test(
      '1. refreshConsentDiagnostics records live notRequired values and read timestamp',
      () async {
        final ump = _FakeUmp()..configure(adMgr);
        expect(adMgr.lastConsentReadAt, isNull);

        await adMgr.refreshConsentDiagnostics();

        expect(adMgr.umpConsentStatus, ConsentStatus.notRequired);
        expect(
          adMgr.privacyOptionsStatus,
          PrivacyOptionsRequirementStatus.notRequired,
        );
        expect(adMgr.canRequestAds, isTrue);
        expect(adMgr.lastConsentReadAt, isNotNull);
        expect(adMgr.lastConsentReadError, isNull);
        expect(ump.resetCalls, 0);
      },
    );

    test(
      '2. UMP read failures are surfaced (not silently discarded) and cached values retained',
      () async {
        final ump = _FakeUmp()..configure(adMgr);
        await adMgr.refreshConsentDiagnostics();

        ump.consentReadError = Exception('channel unavailable');
        await adMgr.refreshConsentDiagnostics();

        expect(adMgr.lastConsentReadError, contains('consentStatus'));
        expect(adMgr.lastConsentReadError, contains('channel unavailable'));
        // Retains the previous cached value rather than fabricating a new one.
        expect(adMgr.umpConsentStatus, ConsentStatus.notRequired);
      },
    );

    test(
      '3. Diagnostic reset yields legitimate unknown state, tears down ads, and never fabricates consent',
      () async {
        final ump = _FakeUmp()..configure(adMgr);
        await adMgr.refreshConsentDiagnostics();
        await adMgr.initialize();
        adMgr.preloadBanner();
        expect(adMgr.bannerState, BannerState.loaded);
        expect(adMgr.isInterstitialLoaded, isTrue);

        final error = await adMgr.resetConsentForDiagnostics();

        expect(error, isNull);
        expect(ump.resetCalls, 1);
        expect(adMgr.consentResetThisSession, isTrue);
        expect(adMgr.umpConsentStatus, ConsentStatus.unknown);
        expect(
          adMgr.privacyOptionsStatus,
          PrivacyOptionsRequirementStatus.unknown,
        );
        expect(adMgr.canRequestAds, isFalse);
        expect(adMgr.bannerState, BannerState.idle);
        expect(adMgr.isInterstitialLoaded, isFalse);
      },
    );

    test(
      '4. Reset failure is reported and does not mark reset or alter consent state',
      () async {
        final ump = _FakeUmp()..configure(adMgr);
        await adMgr.refreshConsentDiagnostics();
        ump.resetError = Exception('reset unavailable');

        final error = await adMgr.resetConsentForDiagnostics();

        expect(error, contains('reset unavailable'));
        expect(adMgr.lastConsentError, contains('reset unavailable'));
        expect(adMgr.consentResetThisSession, isFalse);
        expect(adMgr.umpConsentStatus, ConsentStatus.notRequired);
        expect(adMgr.canRequestAds, isTrue);
      },
    );

    test(
      '5. canRequestAds == false keeps SDK uninitialized (no bypass)',
      () async {
        final ump = _FakeUmp()
          ..canRequestAds = false
          ..consent = ConsentStatus.required
          ..privacy = PrivacyOptionsRequirementStatus.required;
        ump.configure(adMgr);

        await adMgr.initialize();
        adMgr.preloadBanner();

        expect(adMgr.isMobileAdsInitialized, isFalse);
        expect(adMgr.bannerNetworkRequestSent, isFalse);
        expect(
          adMgr.initializationState,
          AdInitializationState.waitingForConsent,
        );
      },
    );

    testWidgets(
      '6. Debug Center sections 5 and 6 display the same authoritative UMP state before and after reset',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 4000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final prefsRepo = PreferencesRepository(prefs);
        final db = MeowoirsDatabase(NativeDatabase.memory());
        addTearDown(() => db.close());
        final repo = DriftMeowoirsRepository(
          catDao: db.catDao,
          memoryDao: db.memoryDao,
          preferencesRepository: prefsRepo,
        );

        final ump = _FakeUmp()..configure(adMgr);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              preferencesRepositoryProvider.overrideWithValue(prefsRepo),
              repositoryProvider.overrideWithValue(repo),
            ],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const DebugCenterScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('5. AdMob & Monetization'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('6. Consent & UMP'));
        await tester.pumpAndSettle();

        // Both sections: notRequired consent + notRequired privacy options.
        expect(find.text('notRequired'), findsNWidgets(4));
        expect(find.text('unknown'), findsNothing);
        expect(find.text('LIVE READ'), findsOneWidget);

        await tester.ensureVisible(find.text('Reset UMP Consent State'));
        await tester.tap(find.text('Reset UMP Consent State'));
        await tester.pumpAndSettle();

        expect(ump.resetCalls, 1);
        expect(find.text('notRequired'), findsNothing);
        expect(find.text('unknown'), findsNWidgets(4));
        expect(
          find.textContaining('UMP consent state cleared'),
          findsOneWidget,
        );
        expect(find.textContaining('RESET THIS SESSION'), findsOneWidget);
      },
    );
  });

  group('Ad configuration per build mode', () {
    test(
      '7. Debug and Profile use Google test units; Release uses production units',
      () {
        final debug = AdConfig.resolve(isRelease: false, isProfile: false);
        final profile = AdConfig.resolve(isRelease: false, isProfile: true);
        final release = AdConfig.resolve(isRelease: true, isProfile: false);

        expect(debug.bannerAdUnitId, 'ca-app-pub-3940256099942544/6300978111');
        expect(
          debug.interstitialAdUnitId,
          'ca-app-pub-3940256099942544/1033173712',
        );
        expect(profile.bannerAdUnitId, debug.bannerAdUnitId);
        expect(profile.interstitialAdUnitId, debug.interstitialAdUnitId);
        expect(debug.isTestAds && profile.isTestAds, isTrue);

        expect(release.isTestAds, isFalse);
        expect(release.environmentName, 'PRODUCTION');
        expect(release.appId, AdConfig.productionAppId);
        expect(release.bannerAdUnitId, AdConfig.productionBannerId);
        expect(release.interstitialAdUnitId, AdConfig.productionInterstitialId);
      },
    );
  });

  group('Legal version & schema metadata', () {
    test(
      '8. Legal 1.2 persists, is not re-requested, and a version bump requires re-acceptance',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final repo = PreferencesRepository(prefs);
        addTearDown(repo.dispose);

        expect(AppConfig.currentLegalVersion, '1.2');
        expect(AppConfig.currentLegalEffectiveDate, '9 December 2026');
        expect(AppConfig.hasFinalizedLegalEffectiveDate, isTrue);
        expect(
          AppConfig.isFinalizedLegalEffectiveDate(
            AppConfig.pendingLegalEffectiveDatePlaceholder,
          ),
          isFalse,
        );
        expect(repo.hasAcceptedRequiredLegalVersion('1.2'), isFalse);

        await repo.acceptLegalConsent(version: '1.2');
        final firstAt = repo.getAcceptedLegalAt();
        expect(firstAt, isNotEmpty);

        // Simulated relaunch: new repository over same persisted prefs.
        final relaunched = PreferencesRepository(prefs);
        addTearDown(relaunched.dispose);
        expect(relaunched.hasAcceptedRequiredLegalVersion('1.2'), isTrue);
        await relaunched.acceptLegalConsent(version: '1.2');
        expect(relaunched.getAcceptedLegalAt(), firstAt);

        expect(relaunched.hasAcceptedRequiredLegalVersion('1.3'), isFalse);
      },
    );

    test(
      '9. Drift schema version is currentSchemaVersion (2) and an in-memory database opens cleanly',
      () async {
        final db = MeowoirsDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        expect(db.schemaVersion, MeowoirsDatabase.currentSchemaVersion);
        expect(db.schemaVersion, 2);
        expect(await db.select(db.catsTable).get(), isEmpty);
        expect(await db.select(db.memoriesTable).get(), isEmpty);
        expect(await db.select(db.collagesTable).get(), isEmpty);
      },
    );
  });
}
