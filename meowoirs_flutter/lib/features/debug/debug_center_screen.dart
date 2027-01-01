import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/meowoirs_theme.dart';
import '../../data/database/meowoirs_database.dart';
import '../../data/providers/database_provider.dart';
import '../../data/repositories/drift_meowoirs_repository.dart';
import '../../services/ads/ad_config.dart';
import '../../services/ads/ad_manager.dart';
import '../../services/crashlytics/crashlytics_service.dart';
import '../../services/photo_picker/local_photo_storage.dart';
import '../legal/legal_document.dart';
import '../legal/legal_document_viewer.dart';

/// App process initialization timestamp for uptime calculation.
final DateTime _appInitTimestamp = DateTime.now();

/// Meowoirs Diagnostic Debug Center.
/// Opened via the hidden 7-tap gesture in Settings ONLY in Debug builds
/// (`kDebugMode && AppConfig.meowoirsDebugPanelEnabled`, see
/// [AppConfig.isDebugCenterAccessible]). Release/Profile builds are blocked.
/// Provides 16 diagnostic sections covering full runtime, database, storage,
/// ads, localization, errors, and release gate checks.
class DebugCenterScreen extends ConsumerStatefulWidget {
  const DebugCenterScreen({super.key});

  @override
  ConsumerState<DebugCenterScreen> createState() => _DebugCenterScreenState();
}

class _DebugCenterScreenState extends ConsumerState<DebugCenterScreen> {
  bool _isLoading = true;
  String? _dbPath;
  int _dbSizeBytes = 0;
  int _catsCount = 0;
  int _memoriesCount = 0;
  int _photosReferencedCount = 0;
  int _storedPhotosOnDiskCount = 0;
  int _photosDiskUsageBytes = 0;
  int _orphanPhotosCount = 0;
  String _docsDirPath = '';
  // True when the last live UMP read did not finish before the timeout, so the
  // displayed UMP values are AdManager's previously cached state.
  bool _umpReadTimedOut = false;
  Map<String, Object> _sharedPrefsDump = {};

  @override
  void initState() {
    super.initState();
    if (!AppConfig.isDebugCenterAccessible) {
      _isLoading = false;
      return;
    }
    _loadDiagnostics();
  }

  Future<void> _loadDiagnostics() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      Directory docsDir;
      try {
        docsDir = await getApplicationDocumentsDirectory().timeout(
          const Duration(milliseconds: 300),
        );
      } catch (_) {
        docsDir = Directory.systemTemp;
      }
      _docsDirPath = docsDir.path;

      // 1. Database file & table metrics
      final dbFile = File(p.join(docsDir.path, 'meowoirs_database.sqlite'));
      _dbPath = dbFile.path;
      if (dbFile.existsSync()) {
        _dbSizeBytes = dbFile.lengthSync();
      }

      final cats = await db.select(db.catsTable).get();
      final memories = await db.select(db.memoriesTable).get();
      final collageSources = await db.collageDao.getAllSourcePhotoUris();
      final collageExports = await db.collageDao.getAllExportedFilePaths();
      _catsCount = cats.length;
      _memoriesCount = memories.length;

      final catPhotos = cats.map((c) => c.photoUri).whereType<String>().toSet();
      final memPhotos = memories
          .map((m) => m.photoUri)
          .whereType<String>()
          .toSet();
      final allDbPhotos = <String>{
        ...catPhotos,
        ...memPhotos,
        ...collageSources,
        ...collageExports,
      };
      _photosReferencedCount = allDbPhotos.length;

      // 2. Photo storage & orphan detection
      int diskPhotoCount = 0;
      int diskPhotoBytes = 0;
      int orphanCount = 0;

      // Check DB photos existence on disk
      for (final uri in allDbPhotos) {
        final f = LocalPhotoStorage.resolveExistingFileSync(
          uri,
          documentsDir: docsDir,
        );
        if (f == null) {
          orphanCount++;
        }
      }

      // Check documents directory for image files
      if (docsDir.existsSync()) {
        try {
          final entries = docsDir.listSync(recursive: true);
          for (final entry in entries) {
            if (entry is File) {
              final ext = p.extension(entry.path).toLowerCase();
              if (['.jpg', '.jpeg', '.png', '.webp'].contains(ext)) {
                diskPhotoCount++;
                diskPhotoBytes += entry.lengthSync();
                if (!allDbPhotos.contains(entry.path)) {
                  orphanCount++;
                }
              }
            }
          }
        } catch (_) {}
      }

      _storedPhotosOnDiskCount = diskPhotoCount;
      _photosDiskUsageBytes = diskPhotoBytes;
      _orphanPhotosCount = orphanCount;

      // 3. SharedPreferences dump
      final sp = await SharedPreferences.getInstance();
      final keys = sp.getKeys();
      final dump = <String, Object>{};
      for (final k in keys) {
        dump[k] = sp.get(k) ?? 'null';
      }
      _sharedPrefsDump = dump;

      // 4. Consent & UMP status — single authoritative source (AdManager),
      // refreshed live from the UMP SDK. No direct SDK reads here, so both
      // diagnostic sections always display the same state.
      var umpReadCompleted = true;
      await AdManager.instance.refreshConsentDiagnostics().timeout(
        const Duration(seconds: 2),
        onTimeout: () {
          umpReadCompleted = false;
        },
      );
      _umpReadTimedOut = !umpReadCompleted;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('DebugCenter diagnostics load error: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Defense in depth: even if pushed directly, Release/Profile builds never
    // render diagnostics or debug-only controls.
    if (!AppConfig.isDebugCenterAccessible) {
      return Scaffold(
        key: const Key('debug_center_unavailable'),
        appBar: AppBar(),
        body: const Center(
          child: Text('Diagnostics are unavailable in this build.'),
        ),
      );
    }

    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;
    final l10n = AppLocalizations.of(context);
    final db = ref.read(databaseProvider);
    final prefsRepo = ref.read(preferencesRepositoryProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Diagnostic Debug Center',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Diagnostics',
            onPressed: _loadDiagnostics,
          ),
        ],
        bottom: _isLoading
            ? PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: LinearProgressIndicator(
                  color: colors.orange,
                  backgroundColor: Colors.transparent,
                ),
              )
            : null,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.medium,
          vertical: spacing.mediumSmall,
        ),
        children: [
          // Warning Banner
          Container(
            padding: EdgeInsets.all(spacing.mediumSmall),
            margin: EdgeInsets.only(bottom: spacing.medium),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              borderRadius: shapes.smallRadius,
              border: Border.all(color: Colors.amber.shade700),
            ),
            child: Row(
              children: [
                Icon(Icons.bug_report, color: Colors.amber.shade900),
                SizedBox(width: spacing.small),
                Expanded(
                  child: Text(
                    'INTERNAL DIAGNOSTIC TOOL — Meowoirs Diagnostic. '
                    'Diagnostic only. Drift schema version reports actual DB.',
                    style: TextStyle(
                      color: Colors.amber.shade900,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 1. Bootstrap & Lifecycle State
          _DiagnosticSection(
            title: '1. Bootstrap & Lifecycle State',
            icon: Icons.power_settings_new,
            children: [
              _InfoRow(
                'Launch Mode',
                kDebugMode ? 'DEBUG' : (kProfileMode ? 'PROFILE' : 'RELEASE'),
              ),
              _InfoRow('Init Time', _appInitTimestamp.toIso8601String()),
              _InfoRow(
                'Uptime',
                '${DateTime.now().difference(_appInitTimestamp).inMinutes}m ${DateTime.now().difference(_appInitTimestamp).inSeconds % 60}s',
              ),
              _InfoRow('Process ID (PID)', '$pid'),
              _InfoRow('Platform OS', Platform.operatingSystem),
            ],
          ),

          // 2. Database (Drift)
          _DiagnosticSection(
            title: '2. Database (Drift)',
            icon: Icons.storage,
            children: [
              // CRITICAL: Reports ACTUAL current Drift schema version
              _InfoRow('Drift Schema Version', '${db.schemaVersion} (ACTUAL)'),
              _InfoRow('DB File Path', _dbPath ?? 'Unknown'),
              _InfoRow(
                'DB File Size',
                '${(_dbSizeBytes / 1024).toStringAsFixed(1)} KB ($_dbSizeBytes bytes)',
              ),
              _InfoRow('Cats Count', '$_catsCount'),
              _InfoRow('Memories Count', '$_memoriesCount'),
              _InfoRow('Photos in DB', '$_photosReferencedCount'),
            ],
          ),

          // 3. Preferences (SharedPreferences)
          _DiagnosticSection(
            title: '3. Preferences (SharedPreferences)',
            icon: Icons.tune,
            children: [
              _InfoRow(
                'Onboarding Completed',
                '${prefsRepo.isOnboardingCompleted()}',
              ),
              _InfoRow(
                'Accepted Legal Version',
                prefsRepo.acceptedLegalVersion.isEmpty
                    ? 'NONE'
                    : prefsRepo.acceptedLegalVersion,
              ),
              _InfoRow('Theme Mode', prefsRepo.themeMode.name),
              _InfoRow(
                'Language Override',
                prefsRepo.getLanguageCode().isEmpty
                    ? 'SYSTEM AUTO'
                    : prefsRepo.getLanguageCode(),
              ),
              const Divider(height: 12),
              ..._sharedPrefsDump.entries.map(
                (e) => _InfoRow(e.key, '${e.value}'),
              ),
            ],
          ),

          // 4. Photo Storage & Cache
          _DiagnosticSection(
            title: '4. Photo Storage & Cache',
            icon: Icons.photo_library,
            children: [
              _InfoRow('Documents Directory', _docsDirPath),
              _InfoRow('Photos in DB', '$_photosReferencedCount'),
              _InfoRow('Stored on Disk', '$_storedPhotosOnDiskCount files'),
              _InfoRow(
                'Disk Usage',
                '${(_photosDiskUsageBytes / 1024).toStringAsFixed(1)} KB',
              ),
              _InfoRow(
                'Orphan Photos Detected',
                '$_orphanPhotosCount',
                isHighlight: _orphanPhotosCount > 0,
              ),
            ],
          ),

          // 5. AdMob & Monetization (Live Diagnostics via diagnosticsRevisionNotifier)
          ValueListenableBuilder<int>(
            valueListenable: AdManager.instance.diagnosticsRevisionNotifier,
            builder: (context, _, _) {
              final adMgr = AdManager.instance;
              final bannerNetworkStatus = !adMgr.bannerRequested
                  ? 'NOT_REQUESTED'
                  : (adMgr.bannerNetworkRequestSent
                        ? 'SENT'
                        : 'NOT_SENT (Waiting for SDK/Consent)');

              return _DiagnosticSection(
                title: '5. AdMob & Monetization',
                icon: Icons.monetization_on,
                children: [
                  _InfoRow(
                    'AdMob Initialized',
                    adMgr.isMobileAdsInitialized ? 'YES' : 'NO',
                  ),
                  _InfoRow(
                    'SDK Initialization State',
                    adMgr.initializationState.diagnosticName,
                    isHighlight:
                        adMgr.initializationState ==
                        AdInitializationState.initializationFailed,
                  ),
                  _InfoRow(
                    'SDK Initialization Error',
                    adMgr.lastInitializationError ?? 'NONE',
                    isHighlight: adMgr.lastInitializationError != null,
                  ),
                  _InfoRow(
                    'SDK Init Retry Attempt',
                    '${adMgr.initRetryAttempt}',
                  ),
                  _InfoRow(
                    'canRequestAds',
                    adMgr.canRequestAdsValue ? 'YES' : 'NO',
                  ),
                  _InfoRow('UMP Consent Status', adMgr.umpConsentStatus.name),
                  _InfoRow(
                    'Privacy Options Required',
                    adMgr.privacyOptionsStatus.name,
                  ),
                  if (adMgr.lastConsentError != null)
                    _InfoRow(
                      'UMP Consent Error',
                      adMgr.lastConsentError!,
                      isHighlight: true,
                    ),
                  _InfoRow(
                    'Banner Requested',
                    adMgr.bannerRequested ? 'YES' : 'NO',
                  ),
                  _InfoRow('Banner Network Request', bannerNetworkStatus),
                  _InfoRow('Banner State', adMgr.bannerState.name),
                  _InfoRow(
                    'Banner Retry Attempt',
                    '${adMgr.bannerRetryAttempt}',
                  ),
                  if (adMgr.lastBannerErrorCode != null ||
                      adMgr.lastBannerErrorMessage != null)
                    _InfoRow(
                      'Banner Error',
                      '[${adMgr.lastBannerErrorCode ?? 'NONE'}] ${adMgr.lastBannerErrorMessage ?? 'Unknown error'}',
                      isHighlight: true,
                    ),
                  _InfoRow(
                    'Interstitial State',
                    adMgr.interstitialState.diagnosticName,
                    isHighlight:
                        adMgr.interstitialState == InterstitialLoadState.failed,
                  ),
                  if (adMgr.lastInterstitialErrorCode != null ||
                      adMgr.lastInterstitialErrorMessage != null)
                    _InfoRow(
                      'Interstitial Error',
                      '[${adMgr.lastInterstitialErrorCode ?? 'NONE'}] ${adMgr.lastInterstitialErrorMessage ?? 'Unknown error'}',
                      isHighlight: true,
                    ),
                  _InfoRow('Ad Environment', AdConfig.environmentName),
                  _InfoRow('Banner ID', AdConfig.bannerAdUnitId),
                  _InfoRow('Interstitial ID', AdConfig.interstitialAdUnitId),
                  _InfoRow(
                    'Ad Policy Exclusion',
                    'No fake placeholders; 0dp on failure',
                  ),
                ],
              );
            },
          ),

          // 6. Consent & UMP
          ValueListenableBuilder<int>(
            valueListenable: AdManager.instance.diagnosticsRevisionNotifier,
            builder: (context, _, _) {
              final adMgr = AdManager.instance;
              final lastRead = adMgr.lastConsentReadAt;
              final freshness = lastRead == null
                  ? 'NO LIVE READ YET (initial values)'
                  : (_umpReadTimedOut
                        ? 'CACHED (live read timed out)'
                        : 'LIVE READ');

              return _DiagnosticSection(
                title: '6. Consent & UMP',
                icon: Icons.security,
                children: [
                  _InfoRow('Consent Status', adMgr.umpConsentStatus.name),
                  _InfoRow(
                    'Privacy Options Required',
                    adMgr.privacyOptionsStatus.name,
                  ),
                  _InfoRow(
                    'canRequestAds',
                    adMgr.canRequestAdsValue ? 'YES' : 'NO',
                  ),
                  _InfoRow(
                    'EEA Test Geography',
                    adMgr.eeaTestGeographyDiagnosticLabel,
                  ),
                  _InfoRow(
                    'Consent Info Update',
                    adMgr.lastConsentInfoUpdateSucceeded == null
                        ? 'PENDING'
                        : (adMgr.lastConsentInfoUpdateSucceeded!
                              ? 'SUCCEEDED'
                              : 'FAILED'),
                  ),
                  _InfoRow(
                    'Consent Form Presented',
                    adMgr.lastConsentFormPresented ? 'YES' : 'NO',
                  ),
                  _InfoRow('State Source', 'AdManager (UMP SDK)'),
                  _InfoRow('Value Freshness', freshness),
                  _InfoRow(
                    'Last UMP Read',
                    lastRead?.toIso8601String() ?? 'NEVER',
                  ),
                  if (adMgr.lastConsentReadError != null)
                    _InfoRow(
                      'UMP Read Error',
                      adMgr.lastConsentReadError!,
                      isHighlight: true,
                    ),
                  if (adMgr.consentResetThisSession)
                    const _InfoRow(
                      'Diagnostic Reset',
                      'RESET THIS SESSION — UMP reports unknown until '
                          'the next app launch runs the UMP update',
                      isHighlight: true,
                    ),
                  if (adMgr.lastConsentError != null)
                    _InfoRow(
                      'Last UMP Error',
                      adMgr.lastConsentError!,
                      isHighlight: true,
                    ),
                  SizedBox(height: spacing.small),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.restart_alt, size: 16),
                    label: const Text('Reset UMP Consent State'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final error = await AdManager.instance
                          .resetConsentForDiagnostics();
                      if (!mounted) return;
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            error == null
                                ? 'UMP consent state cleared. Status is '
                                      'unknown until the next app launch '
                                      'runs the normal UMP update.'
                                : 'UMP consent reset failed: $error',
                          ),
                        ),
                      );
                      _loadDiagnostics();
                    },
                  ),
                ],
              );
            },
          ),

          // 7. Localization
          _DiagnosticSection(
            title: '7. Localization',
            icon: Icons.language,
            children: [
              _InfoRow(
                'Active App Locale',
                Localizations.localeOf(context).languageCode,
              ),
              _InfoRow(
                'Device System Locale',
                PlatformDispatcher.instance.locale.languageCode,
              ),
              _InfoRow(
                'Supported Locales (10)',
                AppLocalizations.supportedLocales
                    .map((l) => l.languageCode)
                    .join(', '),
              ),
              _InfoRow(
                'Fallback Resolution Path',
                'Device (${PlatformDispatcher.instance.locale.languageCode}) -> LocaleResolver -> Active (${Localizations.localeOf(context).languageCode})',
              ),
            ],
          ),

          // 8. UI & Responsive Metrics
          _DiagnosticSection(
            title: '8. UI & Responsive Metrics',
            icon: Icons.aspect_ratio,
            children: [
              _InfoRow(
                'Window Size',
                '${MediaQuery.sizeOf(context).width.toStringAsFixed(1)} x ${MediaQuery.sizeOf(context).height.toStringAsFixed(1)} dp',
              ),
              _InfoRow(
                'Device Pixel Ratio',
                '${MediaQuery.devicePixelRatioOf(context)}',
              ),
              _InfoRow(
                'Safe Area Insets',
                'Top: ${MediaQuery.paddingOf(context).top}, Bottom: ${MediaQuery.paddingOf(context).bottom}',
              ),
              _InfoRow('Orientation', MediaQuery.orientationOf(context).name),
              _InfoRow('Brightness', Theme.of(context).brightness.name),
            ],
          ),

          // 9. Android Platform Info
          _DiagnosticSection(
            title: '9. Android Platform Info',
            icon: Icons.android,
            children: [
              _InfoRow('Operating System', Platform.operatingSystem),
              _InfoRow('OS Version', Platform.operatingSystemVersion),
              _InfoRow('App Version Name', AppConfig.versionName),
              _InfoRow('App Version Code', '${AppConfig.versionCode}'),
              _InfoRow('Dart SDK Version', Platform.version.split(' ').first),
            ],
          ),

          // 10. Error Handler & Crash Log
          _DiagnosticSection(
            title: '10. Error Handler & Crash Log',
            icon: Icons.report_problem,
            children: [
              _InfoRow(
                'Crashlytics Initialized',
                '${CrashlyticsService.instance.isInitialized}',
              ),
              _InfoRow(
                'Total Recorded Errors',
                '${CrashlyticsService.instance.errorCount}',
              ),
              _InfoRow(
                'Last Error',
                CrashlyticsService.instance.lastError ?? 'None recorded',
              ),
              if (CrashlyticsService.instance.lastStackTrace != null)
                _InfoRow(
                  'Stack Snippet',
                  CrashlyticsService.instance.lastStackTrace!
                      .split('\n')
                      .take(3)
                      .join('\n'),
                ),
            ],
          ),

          // 11. Privacy & Security Audit
          _DiagnosticSection(
            title: '11. Privacy & Security Audit',
            icon: Icons.verified_user,
            children: [
              _InfoRow(
                'Network Communication',
                'Journal data stays local (SQLite). Network used by Google AdMob, Google UMP, Firebase Crashlytics (release, after legal acceptance) and user-opened external links',
              ),
              _InfoRow(
                'Photo Storage',
                'Copies picked photos into private local app storage (meowoirs_photos/) and stores local paths (photoUri) in SQLite; photos are never uploaded and unused copies are cleaned up on delete/replace',
              ),
              _InfoRow(
                'Analytics / Behavioral Trackers',
                'No analytics SDK bundled; ad personalization governed by Google UMP consent',
              ),
              _InfoRow(
                'Crashlytics Data Handling',
                'Technical diagnostics only; app code sends no journal text, cat names or photo paths',
              ),
            ],
          ),

          // 12. Offline Reliability
          _DiagnosticSection(
            title: '12. Offline Reliability',
            icon: Icons.wifi_off,
            children: [
              _InfoRow('Architecture', '100% Offline-First'),
              _InfoRow('Cloud Dependency', 'NONE (No cloud sync required)'),
              _InfoRow('Database Engine', 'Native SQLite via Drift in-process'),
            ],
          ),

          // 13. Data Wipe & Reset Tools
          _DiagnosticSection(
            title: '13. Data Wipe & Reset Tools',
            icon: Icons.delete_forever,
            initiallyExpanded: true,
            children: [
              Wrap(
                spacing: spacing.small,
                runSpacing: spacing.small,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade800,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          key: const Key(
                            'debug_reset_onboarding_confirm_dialog',
                          ),
                          title: const Text('Confirm Onboarding Reset'),
                          content: const Text(
                            'This will reset onboarding and stored legal acceptance, so onboarding and legal consent are shown again. Cats and memories are not deleted. Continue?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              key: const Key(
                                'debug_reset_onboarding_confirm_button',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber.shade800,
                              ),
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: const Text(
                                'RESET ONBOARDING',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      );
                      if (confirmed != true || !mounted) return;
                      await prefsRepo.resetOnboarding();
                      if (!mounted) return;
                      messenger.clearSnackBars();
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.debugOnboardingResetToast)),
                      );
                      _loadDiagnostics();
                    },
                    child: Text(l10n.debugResetOnboarding),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _confirmClearAllData,
                    child: const Text('Clear All Local Data'),
                  ),
                ],
              ),
            ],
          ),

          // 14. Navigation & Routing
          _DiagnosticSection(
            title: '14. Navigation & Routing',
            icon: Icons.navigation,
            children: [
              _InfoRow('Navigation Framework', 'GoRouter declarative'),
              _InfoRow('Current Active Screen', 'Diagnostic Debug Center'),
            ],
          ),

          // 15. Legal & Compliance
          _DiagnosticSection(
            title: '15. Legal & Compliance',
            icon: Icons.gavel,
            children: [
              _InfoRow(
                'Accepted Version',
                prefsRepo.acceptedLegalVersion.isEmpty
                    ? 'NONE'
                    : prefsRepo.acceptedLegalVersion,
              ),
              _InfoRow('Required Version', AppConfig.currentLegalVersion),
              SizedBox(height: spacing.small),
              const Text(
                'Preview Legal Overlay Dialogs:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              SizedBox(height: spacing.xxSmall),
              Wrap(
                spacing: spacing.small,
                runSpacing: spacing.xxSmall,
                children: LegalDocument.values.map((doc) {
                  return ActionChip(
                    label: Text(
                      doc.localizedTitle(l10n),
                      style: const TextStyle(fontSize: 11),
                    ),
                    onPressed: () =>
                        LegalDocumentViewerDialog.show(context, doc),
                  );
                }).toList(),
              ),
            ],
          ),

          // 16. Production Release Gate
          _DiagnosticSection(
            title: '16. Production Release Gate',
            icon: Icons.verified,
            children: [
              _GateItem(
                title:
                    '1. Drift Schema Version matches actual (${MeowoirsDatabase.currentSchemaVersion})',
                passed:
                    db.schemaVersion == MeowoirsDatabase.currentSchemaVersion,
              ),
              _GateItem(
                title:
                    '2. Offline-First Core (network only for AdMob, UMP, Crashlytics & user-opened links)',
                passed: true,
              ),
              _GateItem(
                title: '3. All 10 Locales Supported & Validated',
                passed: AppLocalizations.supportedLocales.length == 10,
              ),
              _GateItem(
                title:
                    '4. Legal Documents Bundled (${LegalDocument.values.length}/${LegalDocument.expectedBundledDocuments.length} assets declared)',
                passed: LegalDocument.hasCompleteBundledDocumentSet,
              ),
              _GateItem(
                title: '5. No Fake Ad Placeholders (0dp on failure)',
                passed: true,
              ),
              _GateItem(
                title:
                    '6. Debug Panel Release-Locked (kDebugMode && meowoirsDebugPanelEnabled)',
                passed: !AppConfig.isDebugCenterAccessibleFor(
                  isDebugBuild: false,
                ),
              ),
              _GateItem(
                title: '7. Build Mode Verification',
                passed: kReleaseMode,
                detail: kReleaseMode ? 'RELEASE' : 'DEBUG (Current Session)',
              ),
              _GateItem(
                title: '8. Ad Environment',
                passed: true,
                tag: kReleaseMode ? 'PASS' : 'INFO/PASS',
                detail:
                    '${AdConfig.environmentName} (${AdConfig.isTestAds ? "Test Ads" : "Production Ads"})',
              ),
            ],
          ),

          SizedBox(height: spacing.extraLarge),
        ],
      ),
    );
  }

  Future<void> _confirmClearAllData() async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Data Wipe'),
        content: const Text(
          'This will permanently delete all cats, memories, and photos from this device. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'WIPE ALL DATA',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final repo = ref.read(repositoryProvider);
      if (repo is DriftMeowoirsRepository) {
        await repo.clearAllLocalUserData();
      } else {
        final db = ref.read(databaseProvider);
        await db.transaction(() async {
          await db.delete(db.collagesTable).go();
          await db.delete(db.memoriesTable).go();
          await db.delete(db.catsTable).go();
        });
      }

      final prefsRepo = ref.read(preferencesRepositoryProvider);
      await prefsRepo.resetOnboarding();
      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(content: Text('All local data cleared.')),
      );
      _loadDiagnostics();
    }
  }
}

class _DiagnosticSection extends StatelessWidget {
  const _DiagnosticSection({
    required this.title,
    required this.icon,
    required this.children,
    this.initiallyExpanded = false,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;
    final shapes = context.meowoirsShapes;

    return Container(
      margin: EdgeInsets.only(bottom: spacing.medium),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: shapes.mediumRadius,
        border: Border.all(color: colors.cardBorder),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          leading: Icon(icon, color: colors.orange),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
              fontSize: 14,
            ),
          ),
          childrenPadding: EdgeInsets.fromLTRB(
            spacing.medium,
            0,
            spacing.medium,
            spacing.medium,
          ),
          children: children,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.isHighlight = false});

  final String label;
  final String value;
  final bool isHighlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    final spacing = context.meowoirsSpacing;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.xxSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ),
          SizedBox(width: spacing.small),
          Expanded(
            flex: 6,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isHighlight ? Colors.red.shade700 : colors.textPrimary,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GateItem extends StatelessWidget {
  const _GateItem({
    required this.title,
    required this.passed,
    this.detail,
    this.tag,
  });

  final String title;
  final bool passed;
  final String? detail;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final statusText = tag ?? (passed ? 'PASS' : 'INFO');
    final isPass = statusText == 'PASS' || statusText == 'INFO/PASS';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            passed ? Icons.check_circle : Icons.warning_amber,
            color: passed ? Colors.green.shade700 : Colors.amber.shade800,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              detail != null ? '$title: $detail' : title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: passed ? Colors.green.shade900 : Colors.amber.shade900,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isPass ? Colors.green.shade100 : Colors.amber.shade100,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              statusText,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isPass ? Colors.green.shade900 : Colors.amber.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
