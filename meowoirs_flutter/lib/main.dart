import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:uuid/uuid.dart';

import 'core/config/app_config.dart';
import 'core/config/preview_screenshot_config.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/locale_resolver.dart';
import 'core/routing/app_router.dart';
import 'core/theme/meowoirs_theme.dart';
import 'data/database/meowoirs_database.dart';
import 'data/providers/database_provider.dart';
import 'data/repositories/drift_meowoirs_repository.dart';
import 'data/repositories/preferences_repository.dart';
import 'services/ads/ad_manager.dart';
import 'services/ads/launch_counter_manager.dart';
import 'services/crashlytics/crashlytics_service.dart';
import 'services/photo_picker/local_photo_storage.dart';
import 'services/purchases/ad_entitlement_bridge.dart';
import 'services/purchases/revenuecat_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalPhotoStorage.warmUpDocumentsDirectory();

  // Initialize shared preferences
  final prefs = await SharedPreferences.getInstance();
  final preferencesRepo = PreferencesRepository(prefs);

  // Internal-test-only IAP review screenshot capture: seed the same
  // onboarding + Legal Version consent a user would grant manually so the
  // real Premium paywall can be opened on the simulator without UI
  // automation. Inert in production builds (compile-time flag + launch env
  // gated); diagnostics consent stays false so Firebase remains off.
  if (PreviewScreenshotConfig.isPaywallCaptureMode &&
      !preferencesRepo.isOnboardingCompleted()) {
    await preferencesRepo.completeOnboarding(AppConfig.currentLegalVersion);
  }

  // Initialize Firebase Crashlytics ONLY when required Legal Version and diagnostics opt-in are already accepted.
  await initializeStartupCrashlyticsIfLegallyConsented(preferencesRepo);

  // Auto-detect system locale on very first launch (Phase 18.1 Issue 1)
  if (preferencesRepo.getLanguageCode().isEmpty) {
    final systemLocales = WidgetsBinding.instance.platformDispatcher.locales;
    final initialLang = LocaleResolver.resolveDeviceLocale(systemLocales);
    await preferencesRepo.updateLanguageCode(initialLang);
  }

  // Initialize LaunchCounterManager & Ads (Phase 15)
  final launchCounter = LaunchCounterManager(prefs);
  AdManager.instance.setLaunchCounterManager(launchCounter);
  final sessionId = const Uuid().v4();
  launchCounter.recordGenuineLaunch(sessionId);

  // Bind RevenueCat entitlement state to AdManager before ads initialize so
  // cold-start ads wait until Premium status resolves (zero ad flash for Premium).
  AdEntitlementBridge.instance.attach(
    revenueCatService: RevenueCatService.instance,
    adManager: AdManager.instance,
  );

  // Initialize local SQLite database
  final db = MeowoirsDatabase();
  final repository = DriftMeowoirsRepository(
    catDao: db.catDao,
    memoryDao: db.memoryDao,
    collageDao: db.collageDao,
    preferencesRepository: preferencesRepo,
  );

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        preferencesRepositoryProvider.overrideWithValue(preferencesRepo),
        repositoryProvider.overrideWithValue(repository),
      ],
      child: const MeowoirsApp(),
    ),
  );

  // Schedule UMP consent, AdMob SDK, and RevenueCat initialization after the
  // first frame ONLY when the required Legal Version is already accepted.
  // Unconsented users trigger initialization after LegalConsentGateScreen or
  // OnboardingPage4 persists acceptance.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    initializeStartupRevenueCatIfLegallyConsented(preferencesRepo);
    initializeStartupAdsIfLegallyConsented(preferencesRepo);
  });
}

/// Initializes Firebase Crashlytics collection ONLY if the user has already
/// persisted acceptance of the required Legal Version AND enabled optional
/// diagnostics consent.
Future<void> initializeStartupCrashlyticsIfLegallyConsented(
  PreferencesRepository preferencesRepo, {
  String requiredLegalVersion = AppConfig.currentLegalVersion,
}) async {
  final hasAccepted = preferencesRepo.hasAcceptedRequiredLegalVersion(
    requiredLegalVersion,
  );
  final diagnosticsEnabled = preferencesRepo.isDiagnosticsConsentEnabled();
  await CrashlyticsService.instance.enableCollectionIfLegallyConsented(
    hasAcceptedRequiredLegalVersion: hasAccepted,
    diagnosticsConsentEnabled: diagnosticsEnabled,
  );
}

/// Schedules or executes UMP/AdMob startup initialization ONLY if the user has
/// already persisted acceptance of the required Legal Version.
Future<void> initializeStartupAdsIfLegallyConsented(
  PreferencesRepository preferencesRepo, {
  String requiredLegalVersion = AppConfig.currentLegalVersion,
}) {
  return AdManager.instance.initializeAdsIfLegallyConsented(
    hasAcceptedRequiredLegalVersion: preferencesRepo
        .hasAcceptedRequiredLegalVersion(requiredLegalVersion),
  );
}

/// Initializes RevenueCat after the first frame ONLY when the required Legal
/// Version has already been accepted, aligning subscription telemetry/SDK
/// startup with required Legal Version privacy expectations without touching AdMob/UMP or
/// Crashlytics consent gates.
///
/// Missing SDK keys resolve to
/// [RevenueCatInitializationStatus.disabledMissingConfig], unconsented users keep
/// [RevenueCatInitializationStatus.uninitialized], and unexpected SDK failures
/// return [RevenueCatInitializationStatus.failed] without crashing.
Future<RevenueCatInitializationStatus>
initializeStartupRevenueCatIfLegallyConsented(
  PreferencesRepository preferencesRepo, {
  String requiredLegalVersion = AppConfig.currentLegalVersion,
  RevenueCatService? service,
}) async {
  try {
    final hasAccepted = preferencesRepo.hasAcceptedRequiredLegalVersion(
      requiredLegalVersion,
    );
    return await (service ?? RevenueCatService.instance)
        .initializeIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: hasAccepted,
        );
  } catch (_) {
    return RevenueCatInitializationStatus.failed;
  }
}

class MeowoirsApp extends ConsumerWidget {
  const MeowoirsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeStreamProvider).value;
    final languageCode = ref.watch(languageCodeStreamProvider).value;
    final router = ref.watch(routerProvider);

    // Resolve locale with fallback to English if unsupported
    final resolvedLang = (languageCode != null && languageCode.isNotEmpty)
        ? languageCode
        : LocaleResolver.resolveDeviceLocale(
            WidgetsBinding.instance.platformDispatcher.locales,
          );
    final locale = LocaleResolver.resolveLocale(resolvedLang);

    return MaterialApp.router(
      title: 'Meowoirs',
      debugShowCheckedModeBanner: false,
      theme: MeowoirsTheme.lightTheme,
      darkTheme: MeowoirsTheme.darkTheme,
      themeMode: switch (themeMode) {
        null => ThemeMode.system,
        _ => switch (themeMode) {
          AppThemeMode.light => ThemeMode.light,
          AppThemeMode.dark => ThemeMode.dark,
          AppThemeMode.system => ThemeMode.system,
        },
      },
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}
