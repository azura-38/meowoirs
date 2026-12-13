import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../crashlytics/crashlytics_service.dart';
import 'ad_config.dart';
import 'ad_entitlement_state.dart';
import 'launch_counter_manager.dart';
import 'ump_debug_config.dart';

export 'ad_entitlement_state.dart';

enum BannerState { idle, loading, loaded, failed }

/// Explicit SDK initialization states for diagnostics and lifecycle tracking.
enum AdInitializationState {
  notStarted('NOT_STARTED'),
  waitingForConsent('WAITING_FOR_CONSENT'),
  initializing('INITIALIZING'),
  initialized('INITIALIZED'),
  initializationFailed('INITIALIZATION_FAILED');

  const AdInitializationState(this.diagnosticName);
  final String diagnosticName;
}

/// Explicit interstitial loading states for diagnostics.
enum InterstitialLoadState {
  notLoaded('NOT_LOADED'),
  loading('LOADING'),
  loaded('LOADED'),
  failed('FAILED');

  const InterstitialLoadState(this.diagnosticName);
  final String diagnosticName;
}

/// Signature for UMP consent info update execution (injectable for testing).
typedef RequestConsentInfoUpdateRunner =
    void Function(
      ConsentRequestParameters params,
      OnConsentInfoUpdateSuccessListener successListener,
      OnConsentInfoUpdateFailureListener failureListener,
    );

/// Signature for UMP consent form presentation (injectable for testing).
typedef LoadAndShowConsentFormRunner =
    Future<void> Function(
      OnConsentFormDismissedListener onConsentFormDismissed,
    );

/// Signature for UMP privacy options form presentation (injectable for testing).
typedef ShowPrivacyOptionsFormRunner =
    Future<void> Function(
      OnConsentFormDismissedListener onConsentFormDismissed,
    );

/// Signature for creating a per-widget [BannerAd] instance (injectable for testing).
typedef BannerAdFactory =
    BannerAd Function({
      required String adUnitId,
      required AdSize size,
      required AdRequest request,
      required BannerAdListener listener,
    });

/// Signature for building an [AdWidget] host widget (injectable for testing).
typedef AdWidgetBuilder = Widget Function(BannerAd ad);

/// Central orchestrator for AdMob initialization, UMP consent flow,
/// banner lifecycle coordination, and interstitial ad management in Meowoirs.
/// Direct parity with AdManager.kt with enhanced idempotent initialization
/// and Closed Testing diagnostics.
class AdManager with WidgetsBindingObserver {
  AdManager._();

  static final AdManager instance = AdManager._();

  bool _lifecycleObserverRegistered = false;
  AppLifecycleState? _currentLifecycleState;
  AppLifecycleState? _appLifecycleStateOverride;

  bool _isMobileAdsInitialized = false;
  AdInitializationState _initializationState = AdInitializationState.notStarted;
  Future<void>? _initializationFuture;
  String? _lastInitializationError;
  int _initRetryAttempt = 0;
  Timer? _initRetryTimer;

  bool _canRequestAds = false;
  ConsentStatus _umpConsentStatus = ConsentStatus.unknown;
  PrivacyOptionsRequirementStatus _privacyOptionsStatus =
      PrivacyOptionsRequirementStatus.unknown;
  String? _lastConsentError;
  bool _isConsentGatheringInProgress = false;
  bool _hasStartedConsentFlow = false;
  Future<void>? _consentFuture;
  int _consentRequestGeneration = 0;
  bool _isShowingPrivacyOptions = false;

  // Single authoritative UMP diagnostics metadata (freshness + read errors).
  DateTime? _lastConsentReadAt;
  String? _lastConsentReadError;
  bool _consentResetThisSession = false;
  Future<void> Function()? _consentResetRunnerOverride;
  bool? _lastConsentInfoUpdateSucceeded;
  bool _lastConsentFormRequired = false;
  bool _lastConsentFormPresented = false;

  // Injectable debug-mode & EEA UMP test configuration overrides.
  bool? _isDebugModeOverride;
  bool? _eeaTestGeographyOverride;
  List<String>? _testDeviceHashedIdsOverride;

  bool get _effectiveDebugMode => _isDebugModeOverride ?? kDebugMode;

  InterstitialAd? _interstitialAd;
  bool _isLoadingInterstitial = false;
  InterstitialLoadState _interstitialState = InterstitialLoadState.notLoaded;
  String? _lastInterstitialErrorMessage;
  int? _lastInterstitialErrorCode;
  Timer? _interstitialRetryTimer;
  int _interstitialRetryAttempt = 0;
  // Prevents repeated MainScaffold rebuilds from scheduling multiple show() calls.
  bool _isInterstitialShowPending = false;
  Timer? _interstitialShowTimer;
  String? _activeRoute;
  LaunchCounterManager? _launchCounterManager;

  // RevenueCat `premium` entitlement state pushed via AdEntitlementBridge.
  // Defaults to `free` only when unbound (isolated unit tests); Main app
  // binds AdEntitlementBridge at startup so cold start begins as `unknown`.
  PremiumEntitlementState _premiumEntitlementState =
      PremiumEntitlementState.free;
  final ValueNotifier<PremiumEntitlementState> premiumEntitlementStateNotifier =
      ValueNotifier<PremiumEntitlementState>(PremiumEntitlementState.free);

  // Banner State & Lifecycle Coordination (each MeowoirsBannerAd owns its own BannerAd)
  Timer? _retryTimer;
  int _bannerRetryAttempt = 0;
  int _bannerRequestGeneration = 0;
  int _interstitialRequestGeneration = 0;
  int _bannerDisposeCount = 0;
  int _interstitialDisposeCount = 0;
  int _mountedBannerSlotCount = 0;
  int _loadedBannerSlotCount = 0;
  int? _lastBannerErrorCode;
  String? _lastBannerErrorMessage;
  int _lastBannerFailureTime = 0;
  int _lastBannerLoadedTime = 0;
  bool _bannerRequested = false;
  bool _bannerNetworkRequestSent = false;

  static const List<int> _bannerRetryDelays = [5000, 15000, 30000, 60000];
  static const List<int> bannerRetryDelays = _bannerRetryDelays;
  static const List<int> _defaultInitRetryDelays = [5000, 15000, 30000];
  static const Duration _defaultInitTimeout = Duration(seconds: 15);
  static const Duration _defaultConsentTimeout = Duration(seconds: 10);
  static const Duration _defaultInterstitialShowDelay = Duration(
    milliseconds: 1200,
  );

  List<int> _initRetryDelays = _defaultInitRetryDelays;
  Duration _initTimeout = _defaultInitTimeout;
  Duration _consentTimeout = _defaultConsentTimeout;
  Duration _interstitialShowDelay = _defaultInterstitialShowDelay;

  final ValueNotifier<BannerState> bannerStateNotifier =
      ValueNotifier<BannerState>(BannerState.idle);

  /// Emits whether AdManager permits and has initialized banner ad loading.
  final ValueNotifier<bool> bannerReadinessNotifier = ValueNotifier<bool>(
    false,
  );

  /// Increments whenever cached ads are invalidated or consent is revoked so
  /// all mounted [MeowoirsBannerAd] slots unmount their [AdWidget] before disposing.
  final ValueNotifier<int> bannerCacheInvalidationNotifier = ValueNotifier<int>(
    0,
  );

  final ValueNotifier<AdInitializationState> initializationStateNotifier =
      ValueNotifier<AdInitializationState>(AdInitializationState.notStarted);

  final ValueNotifier<bool> isInitializedNotifier = ValueNotifier<bool>(false);

  /// Emits an incrementing counter whenever any diagnostic state changes so
  /// DebugCenterScreen can display live state without stale cached values.
  final ValueNotifier<int> diagnosticsRevisionNotifier = ValueNotifier<int>(0);

  // Injectable platform overrides for deterministic testing
  bool? _isSupportedPlatformOverride;
  bool? _isAdConfigReadyOverride;
  Future<bool> Function()? _canRequestAdsFetcherOverride;
  Future<ConsentStatus> Function()? _consentStatusFetcherOverride;
  Future<PrivacyOptionsRequirementStatus> Function()?
  _privacyOptionsStatusFetcherOverride;
  RequestConsentInfoUpdateRunner? _requestConsentInfoUpdateOverride;
  LoadAndShowConsentFormRunner? _loadAndShowConsentFormOverride;
  ShowPrivacyOptionsFormRunner? _showPrivacyOptionsFormOverride;
  Future<InitializationStatus> Function()? _mobileAdsInitializerOverride;
  void Function()? _bannerLoadExecutorOverride;
  void Function()? _interstitialLoadExecutorOverride;
  void Function()? _interstitialShowExecutorOverride;
  BannerAdFactory? _bannerAdFactoryOverride;
  AdWidgetBuilder? _adWidgetBuilderOverride;

  bool get _isSupportedMobilePlatform {
    if (_isSupportedPlatformOverride != null) {
      return _isSupportedPlatformOverride!;
    }
    return !kIsWeb && (Platform.isAndroid || Platform.isIOS);
  }

  bool get _isAdConfigReady =>
      _isAdConfigReadyOverride ?? AdConfig.isCurrentPlatformConfigured;

  bool get isMobileAdsInitialized => _isMobileAdsInitialized;
  AdInitializationState get initializationState => _initializationState;
  String? get lastInitializationError => _lastInitializationError;
  int get initRetryAttempt => _initRetryAttempt;

  bool get canRequestAds => _canRequestAds;
  bool get canRequestAdsValue => _canRequestAds;
  ConsentStatus get umpConsentStatus => _umpConsentStatus;
  PrivacyOptionsRequirementStatus get privacyOptionsStatus =>
      _privacyOptionsStatus;
  String? get lastConsentError => _lastConsentError;
  bool get hasStartedConsentFlow => _hasStartedConsentFlow;

  /// Time of the last completed live read of UMP status from the SDK, or null
  /// if no live read has completed in this process (values are initial).
  DateTime? get lastConsentReadAt => _lastConsentReadAt;

  /// Errors raised while reading UMP status in the last live read, if any.
  /// When set, the affected values retain their previously cached state.
  String? get lastConsentReadError => _lastConsentReadError;

  /// Whether the internal diagnostic UMP reset was executed in this process.
  /// After a reset, UMP legitimately reports `unknown` until the next
  /// `requestConsentInfoUpdate()` (performed on the next app launch).
  bool get consentResetThisSession => _consentResetThisSession;

  /// True strictly when running in a Debug build with EEA test geography enabled
  /// and at least one physical test device hashed ID configured.
  bool get isEeaTestGeographyActive =>
      UmpDebugConfig.isEeaTestGeographyActiveFor(
        isDebugBuild: _effectiveDebugMode,
        enableOverride: _eeaTestGeographyOverride,
        testDeviceIdsOverride: _testDeviceHashedIdsOverride,
      );

  /// Safe diagnostic status label describing whether EEA debug geography is active.
  String get eeaTestGeographyDiagnosticLabel =>
      UmpDebugConfig.diagnosticStatusFor(
        isDebugBuild: _effectiveDebugMode,
        enableOverride: _eeaTestGeographyOverride,
        testDeviceIdsOverride: _testDeviceHashedIdsOverride,
      );

  bool? get lastConsentInfoUpdateSucceeded => _lastConsentInfoUpdateSucceeded;
  bool get lastConsentFormRequired => _lastConsentFormRequired;
  bool get lastConsentFormPresented => _lastConsentFormPresented;

  bool get isSupportedMobilePlatform => _isSupportedMobilePlatform;
  bool get isAdConfigReady => _isAdConfigReady;
  PremiumEntitlementState get premiumEntitlementState =>
      _premiumEntitlementState;
  bool get isPremiumAdFree =>
      _premiumEntitlementState == PremiumEntitlementState.premium;
  bool get isEntitlementPermittingAds =>
      _premiumEntitlementState == PremiumEntitlementState.free;
  bool get isEligibleForAds => _canRequestAds && isEntitlementPermittingAds;
  bool get canLoadBannerAds =>
      _isSupportedMobilePlatform &&
      _isAdConfigReady &&
      _canRequestAds &&
      isEntitlementPermittingAds &&
      _isMobileAdsInitialized;
  bool get canRequestRewardedAds =>
      _isSupportedMobilePlatform &&
      _isAdConfigReady &&
      _canRequestAds &&
      isEntitlementPermittingAds &&
      _isMobileAdsInitialized;
  int get mountedBannerSlotCount => _mountedBannerSlotCount;
  BannerState get bannerState => bannerStateNotifier.value;
  bool get bannerRequested => _bannerRequested;
  bool get bannerNetworkRequestSent => _bannerNetworkRequestSent;
  int get bannerRetryAttempt => _bannerRetryAttempt;
  int? get lastBannerErrorCode => _lastBannerErrorCode;
  String? get lastBannerErrorMessage => _lastBannerErrorMessage;
  int get lastBannerFailureTime => _lastBannerFailureTime;
  int get lastBannerLoadedTime => _lastBannerLoadedTime;

  bool get isInterstitialLoaded =>
      _interstitialAd != null ||
      _interstitialState == InterstitialLoadState.loaded;
  bool get isLoadingInterstitial => _isLoadingInterstitial;
  InterstitialLoadState get interstitialState => _interstitialState;
  int get interstitialRetryAttempt => _interstitialRetryAttempt;
  int? get lastInterstitialErrorCode => _lastInterstitialErrorCode;
  String? get lastInterstitialErrorMessage => _lastInterstitialErrorMessage;

  @visibleForTesting
  int get bannerRequestGeneration => _bannerRequestGeneration;

  @visibleForTesting
  int get interstitialRequestGeneration => _interstitialRequestGeneration;

  @visibleForTesting
  int get bannerDisposeCount => _bannerDisposeCount;

  @visibleForTesting
  int get interstitialDisposeCount => _interstitialDisposeCount;

  /// Waits for any in-flight initialization or consent flow to complete.
  Future<void> waitUntilInitialized() async {
    if (_isMobileAdsInitialized) return;
    if (_consentFuture != null) {
      await _consentFuture;
    }
    if (_initializationFuture != null) {
      await _initializationFuture;
    }
  }

  void _setInitializationState(AdInitializationState newState) {
    _initializationState = newState;
    initializationStateNotifier.value = newState;
    isInitializedNotifier.value = _isMobileAdsInitialized;
    _notifyDiagnosticsChanged();
  }

  void _notifyDiagnosticsChanged() {
    diagnosticsRevisionNotifier.value = diagnosticsRevisionNotifier.value + 1;
  }

  void _syncBannerReadiness() {
    final ready = canLoadBannerAds;
    if (bannerReadinessNotifier.value != ready) {
      bannerReadinessNotifier.value = ready;
    }
  }

  void _ensureLifecycleObserverRegistered() {
    if (_lifecycleObserverRegistered) return;
    try {
      WidgetsBinding.instance.addObserver(this);
      _currentLifecycleState = WidgetsBinding.instance.lifecycleState;
      _lifecycleObserverRegistered = true;
    } catch (_) {}
  }

  bool get _isAppInForeground {
    final state = _appLifecycleStateOverride ?? _currentLifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _currentLifecycleState = state;
    if (state != AppLifecycleState.resumed && _interstitialShowTimer != null) {
      _interstitialShowTimer?.cancel();
      _interstitialShowTimer = null;
      _isInterstitialShowPending = false;
    }
  }

  /// Registers a mounted [MeowoirsBannerAd] slot without mutating any notifiers
  /// so calling during `initState()` is build-phase safe.
  void registerBannerWidget() {
    _mountedBannerSlotCount++;
    _ensureLifecycleObserverRegistered();
  }

  /// Unregisters a [MeowoirsBannerAd] slot during widget `dispose()`.
  void unregisterBannerWidget() {
    if (_mountedBannerSlotCount > 0) {
      _mountedBannerSlotCount--;
    }
  }

  /// Updates advertising eligibility whenever RevenueCat's [PremiumEntitlementState]
  /// changes (`unknown`, `loading`, `premium`, `free`, `error`).
  ///
  /// - Non-`free` states (`unknown`, `loading`, `premium`, `error`) block ad
  ///   requests and cancel/dispose any active or pending ads when transitioning
  ///   away from ad eligibility or entering `premium`.
  /// - Transitioning into `free` synchronizes banner readiness and resumes
  ///   UMP-permitted ad preloading without bypassing UMP consent.
  void updatePremiumEntitlementState(PremiumEntitlementState nextState) {
    if (_premiumEntitlementState == nextState) {
      return;
    }
    final wasPermittingAds = isEntitlementPermittingAds;
    _premiumEntitlementState = nextState;
    premiumEntitlementStateNotifier.value = nextState;

    if (!isEntitlementPermittingAds) {
      _initRetryTimer?.cancel();
      _initRetryTimer = null;
      _retryTimer?.cancel();
      _retryTimer = null;
      _interstitialRetryTimer?.cancel();
      _interstitialRetryTimer = null;
      _interstitialShowTimer?.cancel();
      _interstitialShowTimer = null;
      _isInterstitialShowPending = false;

      if (nextState == PremiumEntitlementState.premium || wasPermittingAds) {
        final preserveDeferredBannerDemand =
            !wasPermittingAds &&
            nextState != PremiumEntitlementState.premium &&
            _bannerRequested;
        destroyBanner(preserveBannerRequested: preserveDeferredBannerDemand);
        destroyInterstitial();
      } else {
        _syncBannerReadiness();
        _notifyDiagnosticsChanged();
      }
      return;
    }

    _syncBannerReadiness();
    if (_canRequestAds && _isMobileAdsInitialized) {
      _triggerPostInitAdLoads();
    } else if (_canRequestAds &&
        !_isMobileAdsInitialized &&
        _initializationFuture == null) {
      unawaited(initialize());
    }
    _notifyDiagnosticsChanged();
  }

  /// Called post-frame by [MeowoirsBannerAd] to record UI banner demand and
  /// kick off SDK initialization if UMP & entitlement permit ads.
  void requestBannerLoadFromWidget() {
    if (!_isSupportedMobilePlatform || !_isAdConfigReady || isPremiumAdFree) {
      return;
    }
    _bannerRequested = true;
    _notifyDiagnosticsChanged();
    if (_canRequestAds &&
        isEntitlementPermittingAds &&
        !_isMobileAdsInitialized &&
        _initializationState != AdInitializationState.initializing &&
        _initializationFuture == null &&
        _initRetryTimer == null) {
      unawaited(initialize());
    }
  }

  /// Creates an independent [BannerAd] owned 1:1 by a single [MeowoirsBannerAd].
  BannerAd createManagedBannerAd({
    required AdSize size,
    required BannerAdListener listener,
  }) {
    _bannerRequestGeneration++;
    _bannerRequested = true;
    _bannerNetworkRequestSent = true;
    if (_loadedBannerSlotCount == 0 &&
        bannerStateNotifier.value != BannerState.loaded) {
      bannerStateNotifier.value = BannerState.loading;
    }
    _notifyDiagnosticsChanged();
    _logDebug(
      'AdManager [Ads]: Banner load attempted '
      '(env=${AdConfig.environmentName}, canRequestAds=$_canRequestAds).',
    );
    if (_bannerAdFactoryOverride != null) {
      return _bannerAdFactoryOverride!(
        adUnitId: AdConfig.bannerAdUnitId,
        size: size,
        request: const AdRequest(),
        listener: listener,
      );
    }
    return BannerAd(
      adUnitId: AdConfig.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: listener,
    );
  }

  /// Builds the platform ad view for a specific [BannerAd] owned by one widget.
  Widget buildBannerAdWidget(BannerAd ad) {
    if (_adWidgetBuilderOverride != null) {
      return _adWidgetBuilderOverride!(ad);
    }
    return AdWidget(ad: ad);
  }

  /// Updates central diagnostics when a [MeowoirsBannerAd] slot loads.
  void reportBannerSlotLoaded({bool countSlot = true}) {
    if (countSlot) {
      _loadedBannerSlotCount++;
    }
    _bannerRetryAttempt = 0;
    _lastBannerErrorCode = null;
    _lastBannerErrorMessage = null;
    _lastBannerLoadedTime = DateTime.now().millisecondsSinceEpoch;
    bannerStateNotifier.value = BannerState.loaded;
    _notifyDiagnosticsChanged();
  }

  /// Updates central diagnostics when a [MeowoirsBannerAd] slot fails to load.
  void reportBannerSlotFailed({
    required int errorCode,
    required String errorMessage,
    required int retryAttempt,
  }) {
    _lastBannerErrorCode = errorCode;
    _lastBannerErrorMessage = errorMessage;
    _lastBannerFailureTime = DateTime.now().millisecondsSinceEpoch;
    _bannerRetryAttempt = retryAttempt;
    if (!_canRequestAds) {
      bannerStateNotifier.value = BannerState.idle;
    } else if (_loadedBannerSlotCount == 0) {
      bannerStateNotifier.value = BannerState.failed;
    }
    _notifyDiagnosticsChanged();
  }

  /// Updates central diagnostics when a [MeowoirsBannerAd] slot unloads/disposes.
  void reportBannerSlotUnloaded({
    required bool wasLoaded,
    bool countAsDispose = false,
    bool deferNotifications = false,
  }) {
    if (wasLoaded && _loadedBannerSlotCount > 0) {
      _loadedBannerSlotCount--;
    }
    if (countAsDispose) {
      _bannerDisposeCount++;
    }
    void applyNotifications() {
      if (_loadedBannerSlotCount == 0 &&
          bannerStateNotifier.value == BannerState.loaded) {
        bannerStateNotifier.value = BannerState.idle;
      }
      _notifyDiagnosticsChanged();
    }

    if (deferNotifications) {
      Future.microtask(applyNotifications);
    } else {
      applyNotifications();
    }
  }

  void _logDebug(String message) {
    if (kDebugMode) {
      debugPrint(message);
    }
  }

  /// Safe route check for interstitial presentation: only top-level browsing screens,
  /// strictly excluding form inputs, creation flows, settings, and onboarding.
  static bool isSafeRouteForInterstitial(String? route) {
    if (route == null) return false;
    if (route == '/' ||
        route == '/home' ||
        route == '/cats' ||
        route == '/memories' ||
        route == '/story' ||
        route == '/my_story') {
      return true;
    }
    return false;
  }

  void setLaunchCounterManager(LaunchCounterManager manager) {
    _launchCounterManager = manager;
  }

  Future<bool> _fetchCanRequestAds() async {
    if (_canRequestAdsFetcherOverride != null) {
      return _canRequestAdsFetcherOverride!();
    }
    return ConsentInformation.instance.canRequestAds();
  }

  Future<ConsentStatus> _fetchConsentStatus() async {
    if (_consentStatusFetcherOverride != null) {
      return _consentStatusFetcherOverride!();
    }
    return ConsentInformation.instance.getConsentStatus();
  }

  Future<PrivacyOptionsRequirementStatus> _fetchPrivacyOptionsStatus() async {
    if (_privacyOptionsStatusFetcherOverride != null) {
      return _privacyOptionsStatusFetcherOverride!();
    }
    return ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
  }

  Future<InitializationStatus> _runMobileAdsInitialize() {
    if (_mobileAdsInitializerOverride != null) {
      return _mobileAdsInitializerOverride!();
    }
    return MobileAds.instance.initialize();
  }

  /// Refreshes cached UMP consent status, privacy options requirement status,
  /// and `canRequestAds` from the UMP SDK for live diagnostics.
  Future<void> refreshConsentDiagnostics() async {
    if (!_isSupportedMobilePlatform) return;
    final readErrors = <String>[];
    try {
      _umpConsentStatus = await _fetchConsentStatus();
    } catch (e) {
      readErrors.add('consentStatus: $e');
      _logDebug('AdManager: Failed to read UMP consent status: $e');
    }
    try {
      _privacyOptionsStatus = await _fetchPrivacyOptionsStatus();
    } catch (e) {
      readErrors.add('privacyOptionsStatus: $e');
      _logDebug('AdManager: Failed to read UMP privacy options status: $e');
    }
    try {
      _canRequestAds = await _fetchCanRequestAds();
    } catch (e) {
      readErrors.add('canRequestAds: $e');
      _logDebug('AdManager: Failed to read UMP canRequestAds: $e');
    }
    _lastConsentReadAt = DateTime.now();
    _lastConsentReadError = readErrors.isEmpty ? null : readErrors.join('; ');
    _syncBannerReadiness();
    if (!_canRequestAds) {
      final hasActiveAdOrPendingWork =
          _mountedBannerSlotCount > 0 ||
          _loadedBannerSlotCount > 0 ||
          _bannerNetworkRequestSent ||
          bannerStateNotifier.value != BannerState.idle ||
          _interstitialAd != null ||
          _isLoadingInterstitial ||
          _interstitialState != InterstitialLoadState.notLoaded ||
          _interstitialShowTimer != null ||
          _isInterstitialShowPending ||
          _retryTimer != null ||
          _interstitialRetryTimer != null ||
          _initRetryTimer != null;
      if (hasActiveAdOrPendingWork) {
        _enforceConsentRevocation();
      } else {
        _notifyDiagnosticsChanged();
      }
    } else {
      _notifyDiagnosticsChanged();
    }
  }

  /// Internal Debug-only diagnostic action: clears the UMP SDK's stored
  /// consent state via `ConsentInformation.reset()` and then re-reads live
  /// SDK state. Strictly blocked in Release and Profile builds.
  ///
  /// Does not reset Meowoirs required Legal Version acceptance, SQLite data, cat
  /// profiles, memories, or app preferences, and never fabricates consent.
  ///
  /// Returns `null` on success, or the technical/guard error on failure.
  Future<String?> resetConsentForDiagnostics() async {
    if (!_effectiveDebugMode) {
      return 'UMP consent reset is disabled in non-debug builds';
    }
    if (!_isSupportedMobilePlatform) {
      return 'UMP is not available on this platform';
    }
    try {
      final runner =
          _consentResetRunnerOverride ?? ConsentInformation.instance.reset;
      await runner();
    } catch (e) {
      _lastConsentError = '[reset] $e';
      _logDebug('AdManager: UMP consent reset failed: $e');
      _notifyDiagnosticsChanged();
      return e.toString();
    }
    _consentResetThisSession = true;
    _lastConsentError = null;
    _lastConsentInfoUpdateSucceeded = null;
    _lastConsentFormRequired = false;
    _lastConsentFormPresented = false;
    await refreshConsentDiagnostics();
    _logDebug(
      'AdManager [UMP]: Reset complete. '
      'consentStatus=${_umpConsentStatus.name}, '
      'privacyOptions=${_privacyOptionsStatus.name}, '
      'canRequestAds=$_canRequestAds (next cold start runs UMP update).',
    );
    return null;
  }

  /// Clears cached banner and interstitial ads, cancels pending ad timers, and
  /// advances request generation tokens so stale async callbacks cannot mutate
  /// subsequent ad state.
  void _clearCachedAds({
    required bool preserveBannerRequested,
    required bool cancelInitRetry,
  }) {
    _bannerRequestGeneration++;
    _interstitialRequestGeneration++;

    if (cancelInitRetry) {
      _initRetryTimer?.cancel();
      _initRetryTimer = null;
    }

    _retryTimer?.cancel();
    _retryTimer = null;
    _bannerRetryAttempt = 0;

    _interstitialRetryTimer?.cancel();
    _interstitialRetryTimer = null;
    _interstitialRetryAttempt = 0;

    _interstitialShowTimer?.cancel();
    _interstitialShowTimer = null;
    _isInterstitialShowPending = false;

    final hadLoadedInterstitial =
        _interstitialAd != null ||
        _interstitialState == InterstitialLoadState.loaded;
    final oldInterstitial = _interstitialAd;
    _interstitialAd = null;
    if (hadLoadedInterstitial) {
      _interstitialDisposeCount++;
    }
    try {
      oldInterstitial?.dispose();
    } catch (_) {}
    _isLoadingInterstitial = false;
    _interstitialState = InterstitialLoadState.notLoaded;

    final hadVirtualLoadedBanner =
        _mountedBannerSlotCount == 0 &&
        bannerStateNotifier.value == BannerState.loaded;
    if (hadVirtualLoadedBanner) {
      _bannerDisposeCount++;
    }
    _loadedBannerSlotCount = 0;
    _bannerRequested = preserveBannerRequested;
    _bannerNetworkRequestSent = false;
    bannerStateNotifier.value = BannerState.idle;
    bannerCacheInvalidationNotifier.value =
        bannerCacheInvalidationNotifier.value + 1;
    _syncBannerReadiness();
    _notifyDiagnosticsChanged();
  }

  /// Invalidates previously cached ads after UMP Privacy Options changes and
  /// triggers fresh ad requests using the latest UMP/TCF signals without
  /// re-initializing the Mobile Ads SDK. Mounted [MeowoirsBannerAd] slots
  /// unmount their [AdWidget] first before disposing old ads and reloading.
  void _refreshCachedAdsForUpdatedPrivacyPreferences() {
    final shouldReloadBanner =
        _bannerRequested ||
        _mountedBannerSlotCount > 0 ||
        bannerStateNotifier.value != BannerState.idle;
    _clearCachedAds(
      preserveBannerRequested: shouldReloadBanner,
      cancelInitRetry: false,
    );
    _logDebug(
      'AdManager [UMP]: Cleared cached ads after privacy options update; '
      'reloading with current UMP/TCF signals.',
    );
    if (!isEntitlementPermittingAds) {
      return;
    }
    if (shouldReloadBanner && _bannerLoadExecutorOverride != null) {
      preloadBanner();
    }
    preloadInterstitial();
  }

  /// Disposes loaded ads and cancels all pending retry/show timers when
  /// UMP reports `canRequestAds == false`, without permanently disabling AdMob
  /// if consent is later granted again.
  void _enforceConsentRevocation() {
    _clearCachedAds(preserveBannerRequested: false, cancelInitRetry: true);
    if (!_isMobileAdsInitialized) {
      _setInitializationState(AdInitializationState.waitingForConsent);
    } else {
      _notifyDiagnosticsChanged();
    }
  }

  /// Initializes the Google Mobile Ads SDK idempotently once per app lifecycle.
  ///
  /// - Proceeds whenever UMP reports `canRequestAds == true`, regardless of
  ///   whether `umpConsentStatus` is `obtained`, `notRequired`, or `unknown`.
  /// - Never forces `canRequestAds = true` and never bypasses UMP consent.
  /// - Deduplicates concurrent initialization calls via `_initializationFuture`.
  /// - Captures technical errors and schedules controlled exponential-backoff
  ///   retries if initialization fails.
  Future<void> initialize() async {
    if (!_isSupportedMobilePlatform) return;
    _ensureLifecycleObserverRegistered();
    if (!_isAdConfigReady) {
      _logDebug(
        'AdManager: Skipping initialize() because AdConfig is not configured for current platform/build mode.',
      );
      return;
    }
    if (!isEntitlementPermittingAds) {
      _syncBannerReadiness();
      _logDebug(
        'AdManager: Skipping initialize() because entitlement does not permit ads '
        '(state=${_premiumEntitlementState.name}).',
      );
      return;
    }

    // Already initialized: ensure any pending ad requests are triggered.
    if (_isMobileAdsInitialized) {
      _syncBannerReadiness();
      if (_initializationState != AdInitializationState.initialized) {
        _setInitializationState(AdInitializationState.initialized);
      }
      _triggerPostInitAdLoads();
      return;
    }

    // Deduplicate concurrent initialization calls before any async gap.
    if (_initializationFuture != null) {
      return _initializationFuture!;
    }

    final completer = Completer<void>();
    _initializationFuture = completer.future;

    try {
      // Verify UMP permission if _canRequestAds is not yet true.
      // Never force _canRequestAds = true and never bypass UMP.
      if (!_canRequestAds) {
        try {
          _canRequestAds = await _fetchCanRequestAds();
          _syncBannerReadiness();
          _notifyDiagnosticsChanged();
        } catch (e) {
          _logDebug('AdManager: Unable to query canRequestAds before init: $e');
        }
      }

      if (!_canRequestAds) {
        _syncBannerReadiness();
        _logDebug(
          'AdManager: initialize() skipped because UMP canRequestAds is false '
          '(consentStatus: ${_umpConsentStatus.name}).',
        );
        if (_initializationState == AdInitializationState.notStarted) {
          _setInitializationState(AdInitializationState.waitingForConsent);
        }
        return;
      }

      if (!isEntitlementPermittingAds) {
        _syncBannerReadiness();
        _logDebug(
          'AdManager: Aborting initialize() because entitlement no longer permits ads '
          'after UMP check (state=${_premiumEntitlementState.name}).',
        );
        return;
      }

      _initRetryTimer?.cancel();
      _initRetryTimer = null;
      _setInitializationState(AdInitializationState.initializing);

      await _runMobileAdsInitialize().timeout(_initTimeout);
      _isMobileAdsInitialized = true;
      _lastInitializationError = null;
      _initRetryAttempt = 0;
      _syncBannerReadiness();
      _setInitializationState(AdInitializationState.initialized);
      _triggerPostInitAdLoads();
    } catch (e, stackTrace) {
      _isMobileAdsInitialized = false;
      _syncBannerReadiness();
      _lastInitializationError = _formatTechnicalError(e);
      _setInitializationState(AdInitializationState.initializationFailed);
      _logDebug(
        'AdManager: Failed to initialize MobileAds '
        '(attempt $_initRetryAttempt): $_lastInitializationError',
      );
      CrashlyticsService.instance.recordNonFatal(
        e,
        stackTrace,
        reason: 'AdMob SDK Initialization Failed',
      );
      _scheduleInitializationRetry();
    } finally {
      _initializationFuture = null;
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
  }

  void _triggerPostInitAdLoads() {
    if (!_canRequestAds ||
        !isEntitlementPermittingAds ||
        !_isMobileAdsInitialized) {
      return;
    }
    if (_bannerRequested) {
      preloadBanner();
    }
    preloadInterstitial();
  }

  void _scheduleInitializationRetry() {
    if (_isMobileAdsInitialized ||
        !_canRequestAds ||
        !isEntitlementPermittingAds) {
      return;
    }
    if (_initRetryAttempt >= _initRetryDelays.length) return;

    final delayMs = _initRetryDelays[_initRetryAttempt++];
    _notifyDiagnosticsChanged();
    _initRetryTimer?.cancel();
    _initRetryTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!_isMobileAdsInitialized &&
          _canRequestAds &&
          isEntitlementPermittingAds) {
        initialize();
      }
    });
  }

  String _formatTechnicalError(Object error) {
    final raw = error.toString().trim();
    if (raw.isEmpty) return error.runtimeType.toString();
    return raw;
  }

  /// Triggers UMP consent gathering and Mobile Ads SDK initialization at most
  /// once per app lifecycle, strictly gated behind Legal Consent acceptance.
  ///
  /// Safe to invoke from both app startup (for users who already accepted the
  /// required Legal Version) and immediately after [LegalConsentGateScreen]
  /// verifies consent persistence.
  Future<void> initializeAdsIfLegallyConsented({
    required bool hasAcceptedRequiredLegalVersion,
    VoidCallback? onComplete,
  }) async {
    if (!hasAcceptedRequiredLegalVersion) {
      onComplete?.call();
      return;
    }
    if (_hasStartedConsentFlow ||
        _isConsentGatheringInProgress ||
        _isMobileAdsInitialized) {
      if (_consentFuture != null) {
        await _consentFuture;
      }
      onComplete?.call();
      return;
    }
    _hasStartedConsentFlow = true;
    return requestConsentAndInitialize(onComplete: onComplete);
  }

  /// Gathers consent using Google's User Messaging Platform (UMP).
  /// If consent is required (e.g., EEA/UK), loads and presents the consent form.
  /// Whenever UMP reports `canRequestAds == true` (including when UMP status is
  /// `unknown` or `notRequired`), proceeds with Mobile Ads SDK initialization.
  Future<void> requestConsentAndInitialize({VoidCallback? onComplete}) async {
    if (!_isSupportedMobilePlatform) {
      onComplete?.call();
      return;
    }
    _ensureLifecycleObserverRegistered();
    if (!_isAdConfigReady) {
      _logDebug(
        'AdManager: Skipping requestConsentAndInitialize() because AdConfig is not configured for current platform/build mode.',
      );
      onComplete?.call();
      return;
    }

    // Deduplicate concurrent consent+init requests before any async gap.
    if (_isConsentGatheringInProgress && _consentFuture != null) {
      await _consentFuture;
      onComplete?.call();
      return;
    }

    _isConsentGatheringInProgress = true;
    final completer = Completer<void>();
    _consentFuture = completer.future;

    if (!_isMobileAdsInitialized &&
        _initializationState != AdInitializationState.initializing) {
      _setInitializationState(AdInitializationState.waitingForConsent);
    }

    // Check if UMP already permits requesting ads from a previous session
    // so SDK initialization is not blocked while UMP refreshes in parallel,
    // without bypassing UMP or forcing consent.
    try {
      final initialCanRequest = await _fetchCanRequestAds();
      _canRequestAds = initialCanRequest;
      _umpConsentStatus = await _fetchConsentStatus();
      _privacyOptionsStatus = await _fetchPrivacyOptionsStatus();
      _syncBannerReadiness();
      _notifyDiagnosticsChanged();
      if (initialCanRequest &&
          isEntitlementPermittingAds &&
          !_isMobileAdsInitialized) {
        unawaited(initialize());
      }
    } catch (e) {
      _logDebug('AdManager: Pre-update UMP status check failed: $e');
    }

    final params = UmpDebugConfig.buildConsentRequestParameters(
      isDebugBuild: _effectiveDebugMode,
      enableOverride: _eeaTestGeographyOverride,
      testDeviceIdsOverride: _testDeviceHashedIdsOverride,
    );
    _lastConsentFormRequired = false;
    _lastConsentFormPresented = false;
    if (_effectiveDebugMode &&
        UmpDebugConfig.isEeaTestGeographyEnabled(
          enableOverride: _eeaTestGeographyOverride,
        ) &&
        !isEeaTestGeographyActive) {
      _logDebug(
        'AdManager [UMP]: EEA test geography is enabled, but no hashed test '
        'device ID is set. Check Logcat for '
        'ConsentDebugSettings.Builder().addTestDeviceHashedId(...) and add it '
        'in lib/services/ads/ump_debug_config.dart or --dart-define=UMP_TEST_DEVICE_ID=<HASH>.',
      );
    } else {
      _logDebug(
        'AdManager [UMP]: Starting consent info update '
        '(eeaTestGeography=$eeaTestGeographyDiagnosticLabel).',
      );
    }

    final consentGen = ++_consentRequestGeneration;
    bool initialFlowSettled = false;
    bool infoUpdateCompleted = false;
    Timer? consentTimeoutTimer;

    void settleInitialFlow() {
      if (initialFlowSettled) return;
      initialFlowSettled = true;
      _isConsentGatheringInProgress = false;
      _consentFuture = null;
      onComplete?.call();
      if (!completer.isCompleted) {
        completer.complete();
      }
    }

    Future<void> applyConsentResolution({
      FormError? consentError,
      required bool infoUpdateSucceeded,
    }) async {
      if (consentGen != _consentRequestGeneration) {
        settleInitialFlow();
        return;
      }
      consentTimeoutTimer?.cancel();
      consentTimeoutTimer = null;
      _lastConsentInfoUpdateSucceeded = infoUpdateSucceeded;

      try {
        if (consentError != null) {
          _lastConsentError =
              '[${consentError.errorCode}] ${consentError.message}';
          _logDebug('AdManager: UMP consent error: $_lastConsentError');
        } else {
          _lastConsentError = null;
        }

        await refreshConsentDiagnostics();
        if (consentGen != _consentRequestGeneration) return;

        _logDebug(
          'AdManager [UMP]: Resolution summary — '
          'infoUpdateSucceeded=$_lastConsentInfoUpdateSucceeded, '
          'eeaTestGeographyActive=$isEeaTestGeographyActive, '
          'consentStatus=${_umpConsentStatus.name}, '
          'formRequired=$_lastConsentFormRequired, '
          'formPresented=$_lastConsentFormPresented, '
          'privacyOptions=${_privacyOptionsStatus.name}, '
          'canRequestAds=$_canRequestAds (permission only, not ad delivery).',
        );

        if (_canRequestAds) {
          if (isEntitlementPermittingAds) {
            await initialize();
          } else {
            _syncBannerReadiness();
            _logDebug(
              'AdManager [UMP]: Deferring MobileAds initialization until entitlement '
              'resolves free (state=${_premiumEntitlementState.name}).',
            );
          }
        } else {
          _logDebug(
            'AdManager [UMP]: Ad initialization and ad requests blocked '
            '(canRequestAds=false).',
          );
          if (_isMobileAdsInitialized) {
            _enforceConsentRevocation();
          } else {
            _setInitializationState(AdInitializationState.waitingForConsent);
          }
        }
      } catch (e, stackTrace) {
        _logDebug('AdManager: Error in UMP resolution handler: $e');
        CrashlyticsService.instance.recordError(
          e,
          stackTrace,
          reason: 'UMP Consent Resolution Handler Error',
        );
      } finally {
        settleInitialFlow();
      }
    }

    // Timeout guards ONLY the network requestConsentInfoUpdate() phase.
    // Once info update succeeds, the timer is cancelled immediately so an
    // interactive GDPR/consent form is never aborted while the user reads it.
    consentTimeoutTimer = Timer(_consentTimeout, () {
      if (consentGen != _consentRequestGeneration || infoUpdateCompleted) {
        return;
      }
      unawaited(
        applyConsentResolution(
          infoUpdateSucceeded: false,
          consentError: FormError(
            errorCode: -2,
            message:
                'UMP requestConsentInfoUpdate timed out after ${_consentTimeout.inSeconds}s',
          ),
        ),
      );
    });

    try {
      final requestUpdate =
          _requestConsentInfoUpdateOverride ??
          ConsentInformation.instance.requestConsentInfoUpdate;
      final loadAndShowForm =
          _loadAndShowConsentFormOverride ??
          ConsentForm.loadAndShowConsentFormIfRequired;

      requestUpdate(
        params,
        () async {
          if (consentGen != _consentRequestGeneration) return;
          // Cancel network timeout before querying consent status or presenting
          // any interactive consent UI; late callbacks still resolve cleanly.
          infoUpdateCompleted = true;
          consentTimeoutTimer?.cancel();
          consentTimeoutTimer = null;
          _logDebug('AdManager [UMP]: requestConsentInfoUpdate succeeded.');
          try {
            final preStatus = await _fetchConsentStatus();
            if (consentGen != _consentRequestGeneration) return;
            _umpConsentStatus = preStatus;
            final formRequired = preStatus == ConsentStatus.required;
            _lastConsentFormRequired = formRequired;
            _lastConsentFormPresented = formRequired;
            _logDebug(
              'AdManager [UMP]: Calling loadAndShowConsentFormIfRequired '
              '(preStatus=${preStatus.name}, formRequired=$formRequired).',
            );
            await loadAndShowForm((formError) async {
              await applyConsentResolution(
                infoUpdateSucceeded: true,
                consentError: formError,
              );
            });
          } catch (e) {
            _lastConsentFormPresented = false;
            await applyConsentResolution(
              infoUpdateSucceeded: true,
              consentError: FormError(errorCode: -1, message: e.toString()),
            );
          }
        },
        (formError) async {
          if (consentGen != _consentRequestGeneration) return;
          infoUpdateCompleted = true;
          consentTimeoutTimer?.cancel();
          consentTimeoutTimer = null;
          _logDebug(
            'AdManager [UMP]: requestConsentInfoUpdate failed '
            '[${formError.errorCode}] ${formError.message}.',
          );
          await applyConsentResolution(
            infoUpdateSucceeded: false,
            consentError: formError,
          );
        },
      );
    } catch (e) {
      infoUpdateCompleted = true;
      await applyConsentResolution(
        infoUpdateSucceeded: false,
        consentError: FormError(errorCode: -1, message: e.toString()),
      );
    }

    return completer.future;
  }

  /// Shows the UMP privacy options form if required in the user's region/session.
  Future<void> showPrivacyOptions({
    required void Function(bool isAvailable, String? error) onComplete,
  }) async {
    if (!_isSupportedMobilePlatform) {
      onComplete(false, null);
      return;
    }
    if (_isShowingPrivacyOptions) return;
    _isShowingPrivacyOptions = true;

    try {
      final status = await _fetchPrivacyOptionsStatus();
      _privacyOptionsStatus = status;
      _notifyDiagnosticsChanged();
      _logDebug('AdManager [UMP]: showPrivacyOptions status=${status.name}.');
      if (status == PrivacyOptionsRequirementStatus.required) {
        final showForm =
            _showPrivacyOptionsFormOverride ??
            ConsentForm.showPrivacyOptionsForm;
        await showForm((formError) async {
          try {
            if (formError != null) {
              _lastConsentError =
                  '[${formError.errorCode}] ${formError.message}';
              _logDebug(
                'AdManager: UMP privacy options error: $_lastConsentError',
              );
            } else {
              _lastConsentError = null;
            }

            await refreshConsentDiagnostics();
            if (_canRequestAds) {
              if (!isEntitlementPermittingAds) {
                _syncBannerReadiness();
              } else if (!_isMobileAdsInitialized) {
                await initialize();
              } else if (formError == null) {
                _refreshCachedAdsForUpdatedPrivacyPreferences();
              } else {
                _triggerPostInitAdLoads();
              }
            } else {
              _enforceConsentRevocation();
            }
            onComplete(true, formError?.message);
          } finally {
            _isShowingPrivacyOptions = false;
          }
        });
      } else {
        _isShowingPrivacyOptions = false;
        onComplete(false, null);
      }
    } catch (e) {
      _isShowingPrivacyOptions = false;
      _lastConsentError = e.toString();
      _notifyDiagnosticsChanged();
      onComplete(false, e.toString());
    }
  }

  /// Coordinates banner readiness & demand tracking.
  ///
  /// In production, each mounted [MeowoirsBannerAd] owns and loads its own
  /// independent [BannerAd] instance (strict 1:1 [BannerAd] <-> [AdWidget]
  /// lifecycle). Calling [preloadBanner] records demand, ensures SDK init if
  /// UMP permits ads, and executes test overrides when configured.
  void preloadBanner() {
    if (!_isSupportedMobilePlatform) return;
    if (!_isAdConfigReady) {
      _logDebug(
        'AdManager: Skipping preloadBanner() because AdConfig is not configured for current platform/build mode.',
      );
      return;
    }
    if (isPremiumAdFree) {
      _bannerRequested = false;
      _syncBannerReadiness();
      _notifyDiagnosticsChanged();
      _logDebug('AdManager: preloadBanner blocked for active Premium user.');
      return;
    }

    _bannerRequested = true;
    _notifyDiagnosticsChanged();

    // Do not load BannerAd before entitlement resolves `free`, advertising
    // requests are permitted, and SDK is initialized.
    if (!isEntitlementPermittingAds ||
        !_canRequestAds ||
        !_isMobileAdsInitialized) {
      _logDebug(
        'AdManager: preloadBanner deferred '
        '(entitlement=${_premiumEntitlementState.name}, '
        'canRequestAds: $_canRequestAds, init: $_isMobileAdsInitialized, '
        'initState: ${_initializationState.diagnosticName})',
      );
      if (isEntitlementPermittingAds &&
          _canRequestAds &&
          !_isMobileAdsInitialized &&
          _initializationState != AdInitializationState.initializing &&
          _initializationFuture == null &&
          _initRetryTimer == null) {
        unawaited(initialize());
      }
      return;
    }

    _syncBannerReadiness();

    if (_bannerLoadExecutorOverride != null) {
      if (bannerStateNotifier.value == BannerState.loaded ||
          bannerStateNotifier.value == BannerState.loading) {
        return;
      }
      _retryTimer?.cancel();
      _retryTimer = null;
      _bannerRequestGeneration++;
      bannerStateNotifier.value = BannerState.loading;
      _bannerNetworkRequestSent = true;
      _notifyDiagnosticsChanged();
      _logDebug(
        'AdManager [Ads]: Banner load attempted '
        '(env=${AdConfig.environmentName}, canRequestAds=$_canRequestAds).',
      );
      _bannerLoadExecutorOverride!();
    }
  }

  /// Invalidates active banner ads and signals mounted banner slots to unmount
  /// their [AdWidget] before disposing old [BannerAd] instances.
  void destroyBanner({bool preserveBannerRequested = false}) {
    _bannerRequestGeneration++;
    _retryTimer?.cancel();
    _retryTimer = null;
    final hadVirtualLoadedBanner =
        _mountedBannerSlotCount == 0 &&
        bannerStateNotifier.value == BannerState.loaded;
    if (hadVirtualLoadedBanner) {
      _bannerDisposeCount++;
    }
    _loadedBannerSlotCount = 0;
    _bannerRequested = preserveBannerRequested;
    _bannerNetworkRequestSent = false;
    bannerStateNotifier.value = BannerState.idle;
    bannerCacheInvalidationNotifier.value =
        bannerCacheInvalidationNotifier.value + 1;
    _syncBannerReadiness();
    _notifyDiagnosticsChanged();
  }

  /// Disposes any loaded interstitial ad and cancels retry/show timers.
  void destroyInterstitial() {
    _interstitialRequestGeneration++;
    _interstitialRetryTimer?.cancel();
    _interstitialRetryTimer = null;
    _interstitialRetryAttempt = 0;
    _interstitialShowTimer?.cancel();
    _interstitialShowTimer = null;
    _isInterstitialShowPending = false;

    final hadLoadedInterstitial =
        _interstitialAd != null ||
        _interstitialState == InterstitialLoadState.loaded;
    final oldAd = _interstitialAd;
    _interstitialAd = null;
    if (hadLoadedInterstitial) {
      _interstitialDisposeCount++;
    }
    if (oldAd != null) {
      try {
        unawaited(oldAd.dispose().catchError((_) {}));
      } catch (_) {}
    }
    _isLoadingInterstitial = false;
    _interstitialState = InterstitialLoadState.notLoaded;
    _notifyDiagnosticsChanged();
  }

  /// Preloads an interstitial ad in memory for the 5-7 launch cycle.
  void preloadInterstitial() {
    if (!_isSupportedMobilePlatform) return;
    if (!_isAdConfigReady) {
      _logDebug(
        'AdManager: Skipping preloadInterstitial() because AdConfig is not configured for current platform/build mode.',
      );
      return;
    }
    if (!_canRequestAds ||
        !isEntitlementPermittingAds ||
        !_isMobileAdsInitialized) {
      _logDebug(
        'AdManager [Ads]: preloadInterstitial blocked '
        '(entitlement=${_premiumEntitlementState.name}, '
        'canRequestAds=$_canRequestAds, init=$_isMobileAdsInitialized).',
      );
      return;
    }
    if (_interstitialAd != null ||
        _isLoadingInterstitial ||
        _interstitialState == InterstitialLoadState.loaded) {
      return;
    }

    _interstitialRetryTimer?.cancel();
    _interstitialRetryTimer = null;
    final requestGen = ++_interstitialRequestGeneration;

    _isLoadingInterstitial = true;
    _interstitialState = InterstitialLoadState.loading;
    _notifyDiagnosticsChanged();
    _logDebug(
      'AdManager [Ads]: Interstitial load attempted '
      '(env=${AdConfig.environmentName}, canRequestAds=$_canRequestAds).',
    );

    if (_interstitialLoadExecutorOverride != null) {
      _interstitialLoadExecutorOverride!();
      return;
    }

    InterstitialAd.load(
      adUnitId: AdConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          if (requestGen != _interstitialRequestGeneration) {
            try {
              ad.dispose();
            } catch (_) {}
            return;
          }
          if (!_canRequestAds ||
              !isEntitlementPermittingAds ||
              !_isMobileAdsInitialized) {
            try {
              ad.dispose();
            } catch (_) {}
            _interstitialAd = null;
            _isLoadingInterstitial = false;
            _interstitialState = InterstitialLoadState.notLoaded;
            _notifyDiagnosticsChanged();
            return;
          }
          _interstitialAd = ad;
          _isLoadingInterstitial = false;
          _interstitialRetryAttempt = 0;
          _interstitialRetryTimer?.cancel();
          _interstitialRetryTimer = null;
          _interstitialState = InterstitialLoadState.loaded;
          _lastInterstitialErrorCode = null;
          _lastInterstitialErrorMessage = null;
          _notifyDiagnosticsChanged();
          _interstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
                onAdDismissedFullScreenContent: (ad) {
                  try {
                    ad.dispose();
                  } catch (_) {}
                  if (requestGen != _interstitialRequestGeneration) return;
                  _interstitialAd = null;
                  _interstitialState = InterstitialLoadState.notLoaded;
                  _isInterstitialShowPending = false;
                  _launchCounterManager?.onInterstitialShown();
                  _notifyDiagnosticsChanged();
                },
                onAdFailedToShowFullScreenContent: (ad, error) {
                  try {
                    ad.dispose();
                  } catch (_) {}
                  if (requestGen != _interstitialRequestGeneration) return;
                  _interstitialAd = null;
                  _interstitialState = InterstitialLoadState.notLoaded;
                  _isInterstitialShowPending = false;
                  _notifyDiagnosticsChanged();
                },
              );
        },
        onAdFailedToLoad: (error) {
          if (requestGen != _interstitialRequestGeneration) {
            return;
          }
          _isLoadingInterstitial = false;
          _interstitialAd = null;
          if (!_canRequestAds) {
            _interstitialState = InterstitialLoadState.notLoaded;
            _notifyDiagnosticsChanged();
            return;
          }
          _interstitialState = InterstitialLoadState.failed;
          _lastInterstitialErrorCode = error.code;
          _lastInterstitialErrorMessage = error.message;
          _notifyDiagnosticsChanged();
          _logDebug('AdManager: Interstitial failed to load: $error');

          if (_canRequestAds &&
              isEntitlementPermittingAds &&
              _isMobileAdsInitialized &&
              _interstitialRetryAttempt < _bannerRetryDelays.length) {
            final delayMs = _bannerRetryDelays[_interstitialRetryAttempt++];
            _notifyDiagnosticsChanged();
            _interstitialRetryTimer?.cancel();
            _interstitialRetryTimer = Timer(
              Duration(milliseconds: delayMs),
              () {
                if (requestGen == _interstitialRequestGeneration &&
                    _canRequestAds &&
                    isEntitlementPermittingAds &&
                    _isMobileAdsInitialized) {
                  preloadInterstitial();
                }
              },
            );
          }
        },
      ),
    );
  }

  String? get activeRoute => _activeRoute;
  bool get isInterstitialShowPending => _isInterstitialShowPending;

  /// Updates the active route tracked by AdManager and cancels any pending
  /// delayed interstitial presentation if navigation moves onto an unsafe route.
  void updateActiveRoute(String? route) {
    _activeRoute = route;
    if (route != null &&
        !isSafeRouteForInterstitial(route) &&
        _interstitialShowTimer != null) {
      _interstitialShowTimer?.cancel();
      _interstitialShowTimer = null;
      _isInterstitialShowPending = false;
    }
  }

  /// Checks if interstitial is eligible on launch, waits 1200ms delay (matching Kotlin reference),
  /// re-verifies consent and active route safety, and presents the ad.
  void checkAndShowLaunchInterstitial({
    String? currentRoute,
    String? Function()? currentRouteProvider,
  }) {
    _ensureLifecycleObserverRegistered();
    if (currentRoute != null) {
      _activeRoute = currentRoute;
    }
    if (!_canRequestAds || !isEntitlementPermittingAds) return;
    if (!_isAppInForeground) return;
    if (!_isMobileAdsInitialized && _interstitialShowExecutorOverride == null) {
      return;
    }
    final initialRoute =
        currentRoute ?? currentRouteProvider?.call() ?? _activeRoute;
    if (initialRoute != null && !isSafeRouteForInterstitial(initialRoute)) {
      return;
    }

    if (_launchCounterManager == null) return;
    if (_isInterstitialShowPending) return;

    if (_launchCounterManager!.isEligibleForInterstitial()) {
      final hasReadyAd =
          _interstitialAd != null ||
          (_interstitialShowExecutorOverride != null &&
              _interstitialState == InterstitialLoadState.loaded);
      if (hasReadyAd) {
        final showGen = _interstitialRequestGeneration;
        _isInterstitialShowPending = true;
        _interstitialShowTimer?.cancel();
        _interstitialShowTimer = Timer(_interstitialShowDelay, () {
          _interstitialShowTimer = null;
          if (showGen != _interstitialRequestGeneration ||
              !_canRequestAds ||
              !isEntitlementPermittingAds ||
              !_isAppInForeground) {
            _isInterstitialShowPending = false;
            return;
          }
          final liveRoute =
              currentRouteProvider?.call() ?? _activeRoute ?? initialRoute;
          if (liveRoute != null && !isSafeRouteForInterstitial(liveRoute)) {
            _isInterstitialShowPending = false;
            return;
          }

          final ad = _interstitialAd;
          if (ad != null) {
            // Clear the reference before showing so the same InterstitialAd can
            // never be presented twice, and handle async/sync show() failures cleanly.
            _interstitialAd = null;
            try {
              unawaited(
                ad.show().catchError((Object error, StackTrace stackTrace) {
                  _handleInterstitialShowFailure(
                    ad,
                    showGen,
                    error,
                    stackTrace,
                  );
                }),
              );
            } catch (error, stackTrace) {
              _handleInterstitialShowFailure(ad, showGen, error, stackTrace);
            }
          } else if (_interstitialShowExecutorOverride != null &&
              _interstitialState == InterstitialLoadState.loaded) {
            _isInterstitialShowPending = false;
            _interstitialShowExecutorOverride!();
          } else {
            _isInterstitialShowPending = false;
          }
        });
      } else {
        preloadInterstitial();
      }
    }
  }

  void _handleInterstitialShowFailure(
    InterstitialAd ad,
    int showGen,
    Object error,
    StackTrace stackTrace,
  ) {
    try {
      ad.dispose();
    } catch (_) {}
    CrashlyticsService.instance.recordNonFatal(
      error,
      stackTrace,
      reason: 'Interstitial Show Failed',
    );
    if (showGen == _interstitialRequestGeneration) {
      _interstitialAd = null;
      _interstitialState = InterstitialLoadState.notLoaded;
      _isInterstitialShowPending = false;
      _notifyDiagnosticsChanged();
    }
  }

  /// Configures test overrides and resets internal state for unit/widget tests.
  @visibleForTesting
  void configureForTesting({
    bool? isSupportedPlatform,
    bool? isAdConfigReady,
    Future<bool> Function()? canRequestAdsFetcher,
    Future<ConsentStatus> Function()? consentStatusFetcher,
    Future<PrivacyOptionsRequirementStatus> Function()?
    privacyOptionsStatusFetcher,
    RequestConsentInfoUpdateRunner? requestConsentInfoUpdateRunner,
    LoadAndShowConsentFormRunner? loadAndShowConsentFormRunner,
    ShowPrivacyOptionsFormRunner? showPrivacyOptionsFormRunner,
    Future<InitializationStatus> Function()? mobileAdsInitializer,
    void Function()? bannerLoadExecutor,
    void Function()? interstitialLoadExecutor,
    void Function()? interstitialShowExecutor,
    BannerAdFactory? bannerAdFactory,
    AdWidgetBuilder? adWidgetBuilder,
    AppLifecycleState? appLifecycleState,
    Future<void> Function()? consentResetRunner,
    bool? isDebugMode,
    bool? enableEeaTestGeography,
    List<String>? testDeviceHashedIds,
    List<int>? initRetryDelays,
    Duration? initTimeout,
    Duration? consentTimeout,
    Duration? interstitialShowDelay,
  }) {
    _consentResetRunnerOverride = consentResetRunner;
    _isDebugModeOverride = isDebugMode;
    _eeaTestGeographyOverride = enableEeaTestGeography;
    _testDeviceHashedIdsOverride = testDeviceHashedIds;
    _isSupportedPlatformOverride = isSupportedPlatform;
    _isAdConfigReadyOverride = isAdConfigReady;
    _canRequestAdsFetcherOverride = canRequestAdsFetcher;
    _consentStatusFetcherOverride = consentStatusFetcher;
    _privacyOptionsStatusFetcherOverride = privacyOptionsStatusFetcher;
    _requestConsentInfoUpdateOverride = requestConsentInfoUpdateRunner;
    _loadAndShowConsentFormOverride = loadAndShowConsentFormRunner;
    _showPrivacyOptionsFormOverride = showPrivacyOptionsFormRunner;
    _mobileAdsInitializerOverride = mobileAdsInitializer;
    _bannerLoadExecutorOverride = bannerLoadExecutor;
    _interstitialLoadExecutorOverride = interstitialLoadExecutor;
    _interstitialShowExecutorOverride = interstitialShowExecutor;
    _bannerAdFactoryOverride = bannerAdFactory;
    _adWidgetBuilderOverride = adWidgetBuilder;
    _appLifecycleStateOverride = appLifecycleState;
    if (initRetryDelays != null) {
      _initRetryDelays = initRetryDelays;
    }
    if (initTimeout != null) {
      _initTimeout = initTimeout;
    }
    if (consentTimeout != null) {
      _consentTimeout = consentTimeout;
    }
    if (interstitialShowDelay != null) {
      _interstitialShowDelay = interstitialShowDelay;
    }
    _syncBannerReadiness();
  }

  /// Marks banner load outcome in unit tests when using `bannerLoadExecutor`.
  @visibleForTesting
  void completeBannerLoadForTesting({
    required bool success,
    int? errorCode,
    String? errorMessage,
    int? requestGeneration,
  }) {
    if (requestGeneration != null &&
        requestGeneration != _bannerRequestGeneration) {
      return;
    }
    if (success &&
        _canRequestAds &&
        isEntitlementPermittingAds &&
        _isMobileAdsInitialized) {
      _bannerRetryAttempt = 0;
      _retryTimer?.cancel();
      _retryTimer = null;
      _lastBannerErrorCode = null;
      _lastBannerErrorMessage = null;
      _lastBannerLoadedTime = DateTime.now().millisecondsSinceEpoch;
      bannerStateNotifier.value = BannerState.loaded;
    } else if (!success && _canRequestAds && isEntitlementPermittingAds) {
      _lastBannerErrorCode = errorCode ?? -1;
      _lastBannerErrorMessage = errorMessage ?? 'Test banner load failure';
      _lastBannerFailureTime = DateTime.now().millisecondsSinceEpoch;
      bannerStateNotifier.value = BannerState.failed;
    } else {
      bannerStateNotifier.value = BannerState.idle;
    }
    _notifyDiagnosticsChanged();
  }

  /// Marks interstitial load outcome in unit tests when using `interstitialLoadExecutor`.
  @visibleForTesting
  void completeInterstitialLoadForTesting({
    required bool success,
    int? errorCode,
    String? errorMessage,
    int? requestGeneration,
  }) {
    if (requestGeneration != null &&
        requestGeneration != _interstitialRequestGeneration) {
      return;
    }
    _isLoadingInterstitial = false;
    if (success &&
        _canRequestAds &&
        isEntitlementPermittingAds &&
        _isMobileAdsInitialized) {
      _interstitialState = InterstitialLoadState.loaded;
      _lastInterstitialErrorCode = null;
      _lastInterstitialErrorMessage = null;
    } else if (!success && _canRequestAds && isEntitlementPermittingAds) {
      _interstitialState = InterstitialLoadState.failed;
      _lastInterstitialErrorCode = errorCode ?? -1;
      _lastInterstitialErrorMessage =
          errorMessage ?? 'Test interstitial load failure';
    } else {
      _interstitialState = InterstitialLoadState.notLoaded;
    }
    _notifyDiagnosticsChanged();
  }

  /// Attaches a mock/fake [InterstitialAd] directly in unit tests to verify
  /// `ad.show()` exception handling and lifecycle cleanup.
  @visibleForTesting
  void attachLoadedInterstitialForTesting(InterstitialAd ad) {
    _interstitialAd = ad;
    _isLoadingInterstitial = false;
    _interstitialState = InterstitialLoadState.loaded;
    _notifyDiagnosticsChanged();
  }

  /// Resets all singleton state and timers between tests.
  @visibleForTesting
  void resetForTesting() {
    _initRetryTimer?.cancel();
    _initRetryTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _interstitialRetryTimer?.cancel();
    _interstitialRetryTimer = null;
    _interstitialShowTimer?.cancel();
    _interstitialShowTimer = null;
    if (_interstitialAd != null) {
      unawaited(_interstitialAd!.dispose().catchError((_) {}));
      _interstitialAd = null;
    }

    _isMobileAdsInitialized = false;
    _initializationState = AdInitializationState.notStarted;
    initializationStateNotifier.value = AdInitializationState.notStarted;
    isInitializedNotifier.value = false;
    _initializationFuture = null;
    _lastInitializationError = null;
    _initRetryAttempt = 0;

    _canRequestAds = false;
    _umpConsentStatus = ConsentStatus.unknown;
    _privacyOptionsStatus = PrivacyOptionsRequirementStatus.unknown;
    _lastConsentError = null;
    _isConsentGatheringInProgress = false;
    _hasStartedConsentFlow = false;
    _consentFuture = null;
    _consentRequestGeneration++;
    _isShowingPrivacyOptions = false;
    _lastConsentReadAt = null;
    _lastConsentReadError = null;
    _consentResetThisSession = false;
    _consentResetRunnerOverride = null;
    _lastConsentInfoUpdateSucceeded = null;
    _lastConsentFormRequired = false;
    _lastConsentFormPresented = false;
    _isDebugModeOverride = null;
    _eeaTestGeographyOverride = null;
    _testDeviceHashedIdsOverride = null;

    _isLoadingInterstitial = false;
    _interstitialState = InterstitialLoadState.notLoaded;
    _interstitialRetryAttempt = 0;
    _lastInterstitialErrorCode = null;
    _lastInterstitialErrorMessage = null;
    _isInterstitialShowPending = false;
    _activeRoute = null;

    _bannerRetryAttempt = 0;
    _bannerRequestGeneration = 0;
    _interstitialRequestGeneration = 0;
    _bannerDisposeCount = 0;
    _interstitialDisposeCount = 0;
    _mountedBannerSlotCount = 0;
    _loadedBannerSlotCount = 0;
    _lastBannerErrorCode = null;
    _lastBannerErrorMessage = null;
    _lastBannerFailureTime = 0;
    _lastBannerLoadedTime = 0;
    _bannerRequested = false;
    _bannerNetworkRequestSent = false;
    bannerStateNotifier.value = BannerState.idle;
    bannerReadinessNotifier.value = false;
    bannerCacheInvalidationNotifier.value = 0;

    _premiumEntitlementState = PremiumEntitlementState.free;
    premiumEntitlementStateNotifier.value = PremiumEntitlementState.free;

    _isSupportedPlatformOverride = null;
    _isAdConfigReadyOverride = null;
    _canRequestAdsFetcherOverride = null;
    _consentStatusFetcherOverride = null;
    _privacyOptionsStatusFetcherOverride = null;
    _requestConsentInfoUpdateOverride = null;
    _loadAndShowConsentFormOverride = null;
    _showPrivacyOptionsFormOverride = null;
    _mobileAdsInitializerOverride = null;
    _bannerLoadExecutorOverride = null;
    _interstitialLoadExecutorOverride = null;
    _interstitialShowExecutorOverride = null;
    _bannerAdFactoryOverride = null;
    _adWidgetBuilderOverride = null;
    _appLifecycleStateOverride = null;
    _currentLifecycleState = null;
    _initRetryDelays = _defaultInitRetryDelays;
    _initTimeout = _defaultInitTimeout;
    _consentTimeout = _defaultConsentTimeout;
    _interstitialShowDelay = _defaultInterstitialShowDelay;

    _notifyDiagnosticsChanged();
  }
}
