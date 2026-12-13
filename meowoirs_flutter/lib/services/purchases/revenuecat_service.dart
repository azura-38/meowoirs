import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'revenuecat_client.dart';
import 'revenuecat_config.dart';
import 'revenuecat_models.dart';

export 'revenuecat_client.dart';
export 'revenuecat_config.dart';
export 'revenuecat_models.dart';

/// Centralized service wrapping the official `purchases_flutter` SDK for
/// MEOWOIRS subscriptions (`premium` entitlement, `default` offering).
///
/// Designed to be completely independent of AdMob/UMP consent so legal-consent
/// and ad/Crashlytics gates in `main.dart` remain strictly preserved.
class RevenueCatService with WidgetsBindingObserver {
  /// Creates an isolated [RevenueCatService] instance (primarily for unit tests).
  RevenueCatService({
    RevenueCatClient? client,
    RevenueCatPlatform Function()? platformResolver,
    String? androidApiKeyOverride,
    String? iosApiKeyOverride,
    DateTime Function()? clock,
    Duration resumeRefreshThrottle = const Duration(seconds: 15),
  }) : _client = client ?? const OfficialRevenueCatClient(),
       _platformResolver = platformResolver ?? RevenueCatConfig.currentPlatform,
       _androidApiKeyOverride = androidApiKeyOverride,
       _iosApiKeyOverride = iosApiKeyOverride,
       _clock = clock ?? DateTime.now,
       _resumeRefreshThrottle = resumeRefreshThrottle;

  /// Shared application singleton.
  static final RevenueCatService instance = RevenueCatService();

  final RevenueCatClient _client;
  final RevenueCatPlatform Function() _platformResolver;
  final String? _androidApiKeyOverride;
  final String? _iosApiKeyOverride;
  final DateTime Function() _clock;
  final Duration _resumeRefreshThrottle;

  final StreamController<RevenueCatState> _stateController =
      StreamController<RevenueCatState>.broadcast();

  RevenueCatState _state = RevenueCatState();
  Future<RevenueCatInitializationStatus>? _initializeFuture;
  Future<void>? _resumeRefreshFuture;
  Future<CustomerInfo?>? _refreshCustomerInfoFuture;
  bool _refreshCustomerInfoForced = false;
  DateTime? _lastResumeRefreshAt;
  bool _isPurchaseOrRestoreInProgress = false;
  bool _listenerRegistered = false;
  bool _lifecycleObserverRegistered = false;
  bool _disposed = false;

  /// Latest immutable subscription snapshot.
  RevenueCatState get state => _state;

  /// Broadcast stream emitting every state transition.
  Stream<RevenueCatState> get stateStream => _stateController.stream;

  /// Whether the RevenueCat SDK has been successfully configured.
  bool get isInitialized => _state.isInitialized;

  /// Exposed for unit testing lifecycle observer registration & disposal.
  @visibleForTesting
  bool get isLifecycleObserverRegistered => _lifecycleObserverRegistered;

  /// True when the currently cached active `premium` entitlement carries an
  /// `expirationDate` that has already passed relative to [_clock], meaning
  /// a fresh server fetch is needed to prevent stale Premium access.
  bool get hasExpiredCachedEntitlement {
    final rawExpiration = _state.activePremiumEntitlement?.expirationDate;
    if (rawExpiration == null || rawExpiration.isEmpty) {
      return false;
    }
    final expiration = DateTime.tryParse(rawExpiration)?.toUtc();
    if (expiration == null) {
      return false;
    }
    return !_clock().toUtc().isBefore(expiration);
  }

  /// Convenience helper checking whether [info] holds an active `premium`
  /// entitlement strictly via `customerInfo.entitlements.active['premium']`.
  static bool hasPremiumEntitlement(CustomerInfo? info) {
    final entitlement =
        info?.entitlements.active[RevenueCatConfig.premiumEntitlementId];
    return entitlement != null && entitlement.isActive;
  }

  void _emit(RevenueCatState next) {
    if (_disposed || next == _state) {
      return;
    }
    _state = next;
    _stateController.add(next);
  }

  /// Initializes the RevenueCat SDK only when the required legal consent
  /// version has been accepted, ensuring no network/device telemetry starts
  /// prior to required Legal Version acceptance.
  Future<RevenueCatInitializationStatus> initializeIfLegallyConsented({
    required bool hasAcceptedRequiredLegalVersion,
    String? apiKey,
  }) {
    if (!hasAcceptedRequiredLegalVersion) {
      return Future<RevenueCatInitializationStatus>.value(
        _state.initializationStatus,
      );
    }
    return initialize(apiKey: apiKey);
  }

  /// Initializes the RevenueCat SDK idempotently.
  ///
  /// Concurrent calls share the same in-flight future, and subsequent calls
  /// after initialization return immediately without reconfiguring the SDK.
  /// Missing or invalid configuration transitions safely to
  /// [RevenueCatInitializationStatus.disabledMissingConfig] without throwing.
  Future<RevenueCatInitializationStatus> initialize({String? apiKey}) {
    if (_disposed) {
      return Future<RevenueCatInitializationStatus>.value(
        _state.initializationStatus,
      );
    }
    if (_state.isInitialized) {
      return Future<RevenueCatInitializationStatus>.value(
        RevenueCatInitializationStatus.initialized,
      );
    }
    final inFlight = _initializeFuture;
    if (inFlight != null) {
      return inFlight;
    }

    final future = _performInitialize(explicitApiKey: apiKey);
    _initializeFuture = future;
    future.whenComplete(() {
      if (identical(_initializeFuture, future)) {
        _initializeFuture = null;
      }
    });
    return future;
  }

  Future<RevenueCatInitializationStatus> _performInitialize({
    String? explicitApiKey,
  }) async {
    final platform = _platformResolver();
    if (platform == RevenueCatPlatform.unsupported) {
      const failure = RevenueCatFailure(
        type: RevenueCatErrorType.unsupportedPlatform,
        message: 'RevenueCat is only supported on Android and iOS.',
      );
      _emit(
        _state.copyWith(
          initializationStatus:
              RevenueCatInitializationStatus.unsupportedPlatform,
          lastError: failure,
          lastUpdatedAt: _clock().toUtc(),
        ),
      );
      return RevenueCatInitializationStatus.unsupportedPlatform;
    }

    final String? resolvedKey;
    if (explicitApiKey != null) {
      final trimmed = explicitApiKey.trim();
      resolvedKey =
          RevenueCatConfig.isValidPublicSdkKey(trimmed, platform: platform)
          ? trimmed
          : null;
    } else {
      resolvedKey = RevenueCatConfig.resolvePublicSdkKey(
        platform: platform,
        androidKeyOverride: _androidApiKeyOverride,
        iosKeyOverride: _iosApiKeyOverride,
      );
    }

    if (resolvedKey == null) {
      final redacted = explicitApiKey != null
          ? RevenueCatConfig.redactApiKey(explicitApiKey)
          : '<missing>';
      const failure = RevenueCatFailure(
        type: RevenueCatErrorType.missingConfiguration,
        message:
            'RevenueCat Public SDK Key is missing or invalid for this platform.',
      );
      debugPrint(
        'RevenueCatService: Disabled due to missing/invalid SDK key ($redacted).',
      );
      _emit(
        _state.copyWith(
          initializationStatus:
              RevenueCatInitializationStatus.disabledMissingConfig,
          lastError: failure,
          lastUpdatedAt: _clock().toUtc(),
        ),
      );
      return RevenueCatInitializationStatus.disabledMissingConfig;
    }

    _registerLifecycleObserver();

    _emit(
      _state.copyWith(
        initializationStatus: RevenueCatInitializationStatus.initializing,
        clearError: true,
        lastUpdatedAt: _clock().toUtc(),
      ),
    );

    try {
      await _client.setLogLevel(kDebugMode ? LogLevel.info : LogLevel.warn);

      final alreadyConfigured = await _client.isConfigured();
      if (!alreadyConfigured) {
        final configuration = PurchasesConfiguration(resolvedKey);
        await _client.configure(configuration);
      }

      if (!_listenerRegistered) {
        _client.addCustomerInfoUpdateListener(_handleCustomerInfoUpdate);
        _listenerRegistered = true;
      }

      debugPrint(
        'RevenueCatService: Configured cleanly with key ${RevenueCatConfig.redactApiKey(resolvedKey)}.',
      );

      _emit(
        _state.copyWith(
          initializationStatus: RevenueCatInitializationStatus.initialized,
          clearError: true,
          lastUpdatedAt: _clock().toUtc(),
        ),
      );

      // Initial hydration is best-effort and must not fail initialization if
      // the device starts offline.
      await Future.wait<void>(<Future<void>>[
        refreshCustomerInfo(),
        getCurrentOffering(),
      ]);

      return RevenueCatInitializationStatus.initialized;
    } catch (error) {
      final failure = _mapError(error);
      debugPrint(
        'RevenueCatService: Initialization failed (${failure.type.name}).',
      );
      _emit(
        _state.copyWith(
          initializationStatus: RevenueCatInitializationStatus.failed,
          lastError: failure,
          lastUpdatedAt: _clock().toUtc(),
        ),
      );
      return RevenueCatInitializationStatus.failed;
    }
  }

  void _registerLifecycleObserver() {
    if (_lifecycleObserverRegistered || _disposed) {
      return;
    }
    try {
      WidgetsBinding.instance.addObserver(this);
      _lifecycleObserverRegistered = true;
    } catch (_) {
      // Headless unit tests without WidgetsBinding skip observer binding.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(handleAppLifecycleStateChange(state));
  }

  /// Refreshes [CustomerInfo] (and missing offerings) — or retries failed
  /// initialization — when returning to foreground ([AppLifecycleState.resumed]),
  /// throttled by [_resumeRefreshThrottle]. Background/pause states leave
  /// cached state intact.
  Future<void> handleAppLifecycleStateChange(AppLifecycleState state) {
    final canRecoverOrRefresh =
        isInitialized ||
        _state.initializationStatus == RevenueCatInitializationStatus.failed;
    if (_disposed ||
        state != AppLifecycleState.resumed ||
        !canRecoverOrRefresh) {
      return Future<void>.value();
    }
    if (_isPurchaseOrRestoreInProgress) {
      return Future<void>.value();
    }
    final inFlight = _resumeRefreshFuture;
    if (inFlight != null) {
      return inFlight;
    }
    final now = _clock().toUtc();
    if (!hasExpiredCachedEntitlement &&
        _lastResumeRefreshAt != null &&
        now.difference(_lastResumeRefreshAt!) < _resumeRefreshThrottle) {
      return Future<void>.value();
    }

    _lastResumeRefreshAt = now;
    final future = _performResumeRefresh();
    _resumeRefreshFuture = future;
    future.whenComplete(() {
      if (identical(_resumeRefreshFuture, future)) {
        _resumeRefreshFuture = null;
      }
    });
    return future;
  }

  Future<void> _performResumeRefresh() async {
    if (_state.initializationStatus == RevenueCatInitializationStatus.failed) {
      await initialize();
      return;
    }
    await refreshCustomerInfo(forceRefresh: true);
    if (_state.currentOffering == null || _state.availablePackages.isEmpty) {
      await getCurrentOffering();
    }
  }

  void _handleCustomerInfoUpdate(CustomerInfo customerInfo) {
    if (_disposed) {
      return;
    }
    // Reject out-of-order stale listener snapshots when requestDate is older
    // than the currently held CustomerInfo.
    final currentInfo = _state.customerInfo;
    if (currentInfo != null) {
      final currentDate = DateTime.tryParse(currentInfo.requestDate)?.toUtc();
      final incomingDate = DateTime.tryParse(customerInfo.requestDate)?.toUtc();
      if (currentDate != null &&
          incomingDate != null &&
          incomingDate.isBefore(currentDate)) {
        return;
      }
    }
    _emit(
      _state.copyWith(
        customerInfo: customerInfo,
        clearError: true,
        lastUpdatedAt: _clock().toUtc(),
      ),
    );
  }

  /// Refreshes [CustomerInfo] from RevenueCat without throwing on transient
  /// store or network errors. Returns `null` when uninitialized or on failure.
  ///
  /// Concurrent calls are deduplicated. When [forceRefresh] is `true`, the
  /// SDK's in-memory CustomerInfo cache is invalidated first so server truth
  /// (e.g. background expiration, billing recovery, or Store changes) is fetched.
  Future<CustomerInfo?> refreshCustomerInfo({bool forceRefresh = false}) async {
    if (!isInitialized) {
      return null;
    }
    final inFlight = _refreshCustomerInfoFuture;
    if (inFlight != null) {
      if (!forceRefresh || _refreshCustomerInfoForced) {
        return inFlight;
      }
      await inFlight;
      if (!isInitialized || _disposed) {
        return null;
      }
      final existingForced = _refreshCustomerInfoFuture;
      if (existingForced != null && _refreshCustomerInfoForced) {
        return existingForced;
      }
    }

    _refreshCustomerInfoForced = forceRefresh;
    final future = _performRefreshCustomerInfo(forceRefresh: forceRefresh);
    _refreshCustomerInfoFuture = future;
    try {
      return await future;
    } finally {
      if (identical(_refreshCustomerInfoFuture, future)) {
        _refreshCustomerInfoFuture = null;
        _refreshCustomerInfoForced = false;
      }
    }
  }

  Future<CustomerInfo?> _performRefreshCustomerInfo({
    required bool forceRefresh,
  }) async {
    try {
      if (forceRefresh) {
        try {
          await _client.invalidateCustomerInfoCache();
        } catch (_) {}
      }
      final info = await _client.getCustomerInfo();
      _emit(
        _state.copyWith(
          customerInfo: info,
          clearError: true,
          lastUpdatedAt: _clock().toUtc(),
        ),
      );
      return info;
    } catch (error) {
      final failure = _mapError(error);
      debugPrint(
        'RevenueCatService: refreshCustomerInfo failed (${failure.type.name}).',
      );
      _emit(
        _state.copyWith(lastError: failure, lastUpdatedAt: _clock().toUtc()),
      );
      return null;
    }
  }

  /// Refreshes both [CustomerInfo] and the active [Offering].
  Future<void> refreshAll({bool forceRefresh = false}) async {
    if (!isInitialized) {
      return;
    }
    await Future.wait<void>(<Future<void>>[
      refreshCustomerInfo(forceRefresh: forceRefresh),
      getCurrentOffering(),
    ]);
  }

  /// Returns the latest [CustomerInfo], refreshing from the SDK.
  ///
  /// Throws a [StateError] if [initialize] has not completed successfully.
  Future<CustomerInfo> getCustomerInfo() async {
    _ensureInitialized();
    final info = await _client.getCustomerInfo();
    _emit(
      _state.copyWith(
        customerInfo: info,
        clearError: true,
        lastUpdatedAt: _clock().toUtc(),
      ),
    );
    return info;
  }

  /// Returns whether the user currently holds an active `premium` entitlement.
  Future<bool> isPremiumActive({bool refresh = true}) async {
    if (!isInitialized) {
      return false;
    }
    final expiredCached = hasExpiredCachedEntitlement;
    if (!refresh && _state.customerInfo != null && !expiredCached) {
      return _state.isPremiumActive;
    }
    final refreshed = await refreshCustomerInfo(forceRefresh: expiredCached);
    return hasPremiumEntitlement(refreshed ?? _state.customerInfo);
  }

  /// Fetches and caches the current Offering (falling back to the `'default'`
  /// offering if `offerings.current` is null) and sorts canonical packages.
  Future<Offering?> getCurrentOffering({bool refresh = true}) async {
    if (!isInitialized) {
      return null;
    }
    if (!refresh && _state.currentOffering != null) {
      return _state.currentOffering;
    }
    try {
      final offerings = await _client.getOfferings();
      final offering =
          offerings.current ??
          offerings.getOffering(RevenueCatConfig.defaultOfferingId);
      final packages = _sortPackages(offering?.availablePackages ?? const []);

      if (offering == null) {
        _emit(
          _state.copyWith(
            clearOffering: true,
            availablePackages: const <Package>[],
            lastUpdatedAt: _clock().toUtc(),
          ),
        );
        return null;
      }

      _emit(
        _state.copyWith(
          currentOffering: offering,
          availablePackages: packages,
          clearError: true,
          lastUpdatedAt: _clock().toUtc(),
        ),
      );
      return offering;
    } catch (error) {
      final failure = _mapError(error);
      debugPrint(
        'RevenueCatService: getCurrentOffering failed (${failure.type.name}).',
      );
      _emit(
        _state.copyWith(lastError: failure, lastUpdatedAt: _clock().toUtc()),
      );
      return null;
    }
  }

  /// Returns available packages from the current offering in canonical order:
  /// `$rc_monthly`, `$rc_three_month`, `$rc_six_month`.
  Future<List<Package>> getAvailablePackages({bool refresh = true}) async {
    if (!isInitialized) {
      return const <Package>[];
    }
    final offering = await getCurrentOffering(refresh: refresh);
    if (offering == null) {
      return const <Package>[];
    }
    return _state.availablePackages;
  }

  RevenueCatPurchaseOutcome _alreadyInProgressPurchaseOutcome() {
    const failure = RevenueCatFailure(
      type: RevenueCatErrorType.operationAlreadyInProgress,
      message: 'A purchase or restore operation is already in progress.',
    );
    return RevenueCatPurchaseOutcome(
      status: RevenueCatPurchaseStatus.alreadyInProgress,
      customerInfo: _state.customerInfo,
      isPremiumActive: _state.isPremiumActive,
      error: failure,
    );
  }

  RevenueCatRestoreOutcome _alreadyInProgressRestoreOutcome() {
    const failure = RevenueCatFailure(
      type: RevenueCatErrorType.operationAlreadyInProgress,
      message: 'A purchase or restore operation is already in progress.',
    );
    return RevenueCatRestoreOutcome(
      status: RevenueCatRestoreStatus.alreadyInProgress,
      customerInfo: _state.customerInfo,
      isPremiumActive: _state.isPremiumActive,
      error: failure,
    );
  }

  /// Purchases a specific RevenueCat [package] and refreshes CustomerInfo before
  /// confirming whether the `premium` entitlement is active.
  ///
  /// Protected against concurrent purchase/restore re-entrancy via
  /// [_isPurchaseOrRestoreInProgress].
  Future<RevenueCatPurchaseOutcome> purchasePackage(Package package) async {
    if (!isInitialized) {
      const failure = RevenueCatFailure(
        type: RevenueCatErrorType.notInitialized,
        message: 'RevenueCat SDK must be initialized before making a purchase.',
      );
      _emit(
        _state.copyWith(lastError: failure, lastUpdatedAt: _clock().toUtc()),
      );
      return const RevenueCatPurchaseOutcome(
        status: RevenueCatPurchaseStatus.notInitialized,
        isPremiumActive: false,
        error: failure,
      );
    }
    if (_isPurchaseOrRestoreInProgress) {
      return _alreadyInProgressPurchaseOutcome();
    }

    _isPurchaseOrRestoreInProgress = true;
    try {
      return await _purchasePackageLocked(package);
    } finally {
      _isPurchaseOrRestoreInProgress = false;
      if (_state.isBusy) {
        _emit(_state.copyWith(isBusy: false, lastUpdatedAt: _clock().toUtc()));
      }
    }
  }

  Future<RevenueCatPurchaseOutcome> _purchasePackageLocked(
    Package package,
  ) async {
    _emit(
      _state.copyWith(
        isBusy: true,
        clearError: true,
        lastUpdatedAt: _clock().toUtc(),
      ),
    );

    try {
      final purchaseResult = await _client.purchasePackage(package);

      // Explicitly refresh CustomerInfo after purchase so entitlement state is
      // authoritative rather than assuming every purchase unlocks premium.
      final purchaseInfo = purchaseResult.customerInfo;
      CustomerInfo resolvedInfo = purchaseInfo;
      try {
        if (!hasPremiumEntitlement(purchaseInfo)) {
          try {
            await _client.invalidateCustomerInfoCache();
          } catch (_) {}
        }
        final refreshedInfo = await _client.getCustomerInfo();
        // The CustomerInfo returned with the purchase transaction is the most
        // recent server-validated snapshot. If it already grants `premium`
        // but the follow-up fetch returns an older cached snapshot without
        // it, keep the purchase snapshot so a confirmed purchase is never
        // misreported as pending.
        if (hasPremiumEntitlement(refreshedInfo) ||
            !hasPremiumEntitlement(purchaseInfo)) {
          resolvedInfo = refreshedInfo;
        }
      } catch (_) {
        // Keep purchaseResult.customerInfo if follow-up refresh fails.
      }

      final premiumActive = hasPremiumEntitlement(resolvedInfo);
      if (premiumActive) {
        _emit(
          _state.copyWith(
            customerInfo: resolvedInfo,
            isBusy: false,
            clearError: true,
            lastUpdatedAt: _clock().toUtc(),
          ),
        );
        return RevenueCatPurchaseOutcome(
          status: RevenueCatPurchaseStatus.purchasedWithPremium,
          customerInfo: resolvedInfo,
          isPremiumActive: true,
        );
      }

      const pendingInfo = RevenueCatFailure(
        type: RevenueCatErrorType.paymentPending,
        message:
            'Purchase is awaiting confirmation. Premium access activates once confirmed.',
      );
      _emit(
        _state.copyWith(
          customerInfo: resolvedInfo,
          isBusy: false,
          lastError: pendingInfo,
          lastUpdatedAt: _clock().toUtc(),
        ),
      );
      return RevenueCatPurchaseOutcome(
        status: RevenueCatPurchaseStatus.purchasedPendingEntitlement,
        customerInfo: resolvedInfo,
        isPremiumActive: false,
        error: pendingInfo,
      );
    } catch (error) {
      final failure = _mapError(error);
      final status = _purchaseStatusForFailure(failure);

      CustomerInfo? latestInfo = _state.customerInfo;
      if (failure.type == RevenueCatErrorType.productAlreadyOwned) {
        final refreshed = await refreshCustomerInfo();
        if (refreshed != null) {
          latestInfo = refreshed;
        }
      }

      final clearError = failure.type == RevenueCatErrorType.purchaseCancelled;
      _emit(
        _state.copyWith(
          customerInfo: latestInfo,
          isBusy: false,
          lastError: clearError ? null : failure,
          clearError: clearError,
          lastUpdatedAt: _clock().toUtc(),
        ),
      );

      return RevenueCatPurchaseOutcome(
        status: status,
        customerInfo: latestInfo,
        isPremiumActive: hasPremiumEntitlement(latestInfo),
        error: failure,
      );
    }
  }

  /// Purchases a package matching [packageIdentifier] in the active offering.
  Future<RevenueCatPurchaseOutcome> purchaseByIdentifier(
    String packageIdentifier,
  ) async {
    if (!isInitialized) {
      return const RevenueCatPurchaseOutcome(
        status: RevenueCatPurchaseStatus.notInitialized,
        isPremiumActive: false,
        error: RevenueCatFailure(
          type: RevenueCatErrorType.notInitialized,
          message:
              'RevenueCat SDK must be initialized before making a purchase.',
        ),
      );
    }
    if (_isPurchaseOrRestoreInProgress) {
      return _alreadyInProgressPurchaseOutcome();
    }

    _isPurchaseOrRestoreInProgress = true;
    try {
      var packages = _state.availablePackages;
      if (packages.isEmpty) {
        _emit(
          _state.copyWith(
            isBusy: true,
            clearError: true,
            lastUpdatedAt: _clock().toUtc(),
          ),
        );
        packages = await getAvailablePackages(refresh: true);
      }

      Package? matched;
      for (final package in packages) {
        if (package.identifier == packageIdentifier) {
          matched = package;
          break;
        }
      }

      if (matched == null) {
        final failure = RevenueCatFailure(
          type: RevenueCatErrorType.storeUnavailable,
          message: 'Requested package ($packageIdentifier) is not available.',
        );
        _emit(
          _state.copyWith(
            isBusy: false,
            lastError: failure,
            lastUpdatedAt: _clock().toUtc(),
          ),
        );
        return RevenueCatPurchaseOutcome(
          status: RevenueCatPurchaseStatus.storeUnavailable,
          customerInfo: _state.customerInfo,
          isPremiumActive: _state.isPremiumActive,
          error: failure,
        );
      }

      return await _purchasePackageLocked(matched);
    } finally {
      _isPurchaseOrRestoreInProgress = false;
      if (_state.isBusy) {
        _emit(_state.copyWith(isBusy: false, lastUpdatedAt: _clock().toUtc()));
      }
    }
  }

  /// Purchases the canonical monthly (`$rc_monthly`) subscription package.
  Future<RevenueCatPurchaseOutcome> purchaseMonthly() =>
      purchaseByIdentifier(RevenueCatConfig.monthlyPackageId);

  /// Purchases the canonical three-month (`$rc_three_month`) subscription package.
  Future<RevenueCatPurchaseOutcome> purchaseThreeMonth() =>
      purchaseByIdentifier(RevenueCatConfig.threeMonthPackageId);

  /// Purchases the canonical six-month (`$rc_six_month`) subscription package.
  Future<RevenueCatPurchaseOutcome> purchaseSixMonth() =>
      purchaseByIdentifier(RevenueCatConfig.sixMonthPackageId);

  /// Restores previous store purchases and verifies the `premium` entitlement.
  ///
  /// Protected against concurrent purchase/restore re-entrancy via
  /// [_isPurchaseOrRestoreInProgress].
  Future<RevenueCatRestoreOutcome> restorePurchases() async {
    if (!isInitialized) {
      const failure = RevenueCatFailure(
        type: RevenueCatErrorType.notInitialized,
        message:
            'RevenueCat SDK must be initialized before restoring purchases.',
      );
      _emit(
        _state.copyWith(lastError: failure, lastUpdatedAt: _clock().toUtc()),
      );
      return const RevenueCatRestoreOutcome(
        status: RevenueCatRestoreStatus.notInitialized,
        isPremiumActive: false,
        error: failure,
      );
    }
    if (_isPurchaseOrRestoreInProgress) {
      return _alreadyInProgressRestoreOutcome();
    }

    _isPurchaseOrRestoreInProgress = true;
    _emit(
      _state.copyWith(
        isBusy: true,
        clearError: true,
        lastUpdatedAt: _clock().toUtc(),
      ),
    );

    try {
      final restoreInfo = await _client.restorePurchases();
      CustomerInfo resolvedInfo = restoreInfo;
      try {
        if (!hasPremiumEntitlement(restoreInfo)) {
          try {
            await _client.invalidateCustomerInfoCache();
          } catch (_) {}
        }
        final refreshedInfo = await _client.getCustomerInfo();
        if (hasPremiumEntitlement(refreshedInfo) ||
            !hasPremiumEntitlement(restoreInfo)) {
          resolvedInfo = refreshedInfo;
        }
      } catch (_) {
        // Keep restorePurchases() CustomerInfo if follow-up refresh fails.
      }

      final premiumActive = hasPremiumEntitlement(resolvedInfo);
      _emit(
        _state.copyWith(
          customerInfo: resolvedInfo,
          isBusy: false,
          clearError: true,
          lastUpdatedAt: _clock().toUtc(),
        ),
      );

      if (premiumActive) {
        return RevenueCatRestoreOutcome(
          status: RevenueCatRestoreStatus.restoredPremium,
          customerInfo: resolvedInfo,
          isPremiumActive: true,
        );
      }

      return RevenueCatRestoreOutcome(
        status: RevenueCatRestoreStatus.noActivePurchases,
        customerInfo: resolvedInfo,
        isPremiumActive: false,
      );
    } catch (error) {
      final failure = _mapError(error);
      final status = switch (failure.type) {
        RevenueCatErrorType.networkError =>
          RevenueCatRestoreStatus.networkError,
        RevenueCatErrorType.storeUnavailable =>
          RevenueCatRestoreStatus.storeUnavailable,
        RevenueCatErrorType.operationAlreadyInProgress =>
          RevenueCatRestoreStatus.alreadyInProgress,
        _ => RevenueCatRestoreStatus.failed,
      };
      _emit(
        _state.copyWith(
          isBusy: false,
          lastError: failure,
          lastUpdatedAt: _clock().toUtc(),
        ),
      );
      return RevenueCatRestoreOutcome(
        status: status,
        customerInfo: _state.customerInfo,
        isPremiumActive: _state.isPremiumActive,
        error: failure,
      );
    } finally {
      _isPurchaseOrRestoreInProgress = false;
      if (_state.isBusy) {
        _emit(_state.copyWith(isBusy: false, lastUpdatedAt: _clock().toUtc()));
      }
    }
  }

  /// Releases registered listeners and closes internal state streams.
  ///
  /// Should only be invoked on isolated/test service instances.
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    if (_listenerRegistered) {
      _client.removeCustomerInfoUpdateListener(_handleCustomerInfoUpdate);
      _listenerRegistered = false;
    }
    if (_lifecycleObserverRegistered) {
      try {
        WidgetsBinding.instance.removeObserver(this);
      } catch (_) {}
      _lifecycleObserverRegistered = false;
    }
    _stateController.close();
  }

  void _ensureInitialized() {
    if (!isInitialized) {
      throw StateError('RevenueCat has not been initialized.');
    }
  }

  List<Package> _sortPackages(List<Package> packages) {
    if (packages.isEmpty) {
      return const <Package>[];
    }
    const preferredOrder = RevenueCatConfig.supportedPackageIds;
    final sorted = List<Package>.from(packages);
    sorted.sort((a, b) {
      final aIndex = preferredOrder.indexOf(a.identifier);
      final bIndex = preferredOrder.indexOf(b.identifier);
      final normalizedA = aIndex == -1 ? preferredOrder.length : aIndex;
      final normalizedB = bIndex == -1 ? preferredOrder.length : bIndex;
      return normalizedA.compareTo(normalizedB);
    });
    return List<Package>.unmodifiable(sorted);
  }

  PurchasesErrorCode _safeParseErrorCode(PlatformException exception) {
    try {
      return PurchasesErrorHelper.getErrorCode(exception);
    } catch (_) {
      return PurchasesErrorCode.unknownError;
    }
  }

  RevenueCatFailure _mapError(Object error) {
    if (error is PlatformException) {
      final sdkCode = _safeParseErrorCode(error);
      final type = switch (sdkCode) {
        PurchasesErrorCode.purchaseCancelledError =>
          RevenueCatErrorType.purchaseCancelled,
        PurchasesErrorCode.productAlreadyPurchasedError ||
        PurchasesErrorCode.receiptAlreadyInUseError ||
        PurchasesErrorCode.receiptInUseByOtherSubscriberError =>
          RevenueCatErrorType.productAlreadyOwned,
        PurchasesErrorCode.networkError ||
        PurchasesErrorCode.offlineConnectionError ||
        PurchasesErrorCode.apiEndpointBlocked =>
          RevenueCatErrorType.networkError,
        PurchasesErrorCode.storeProblemError ||
        PurchasesErrorCode.purchaseNotAllowedError ||
        PurchasesErrorCode.productNotAvailableForPurchaseError ||
        PurchasesErrorCode.productRequestTimeout =>
          RevenueCatErrorType.storeUnavailable,
        PurchasesErrorCode.invalidCredentialsError =>
          RevenueCatErrorType.invalidCredentials,
        PurchasesErrorCode.configurationError =>
          RevenueCatErrorType.configurationError,
        PurchasesErrorCode.paymentPendingError =>
          RevenueCatErrorType.paymentPending,
        PurchasesErrorCode.operationAlreadyInProgressError =>
          RevenueCatErrorType.operationAlreadyInProgress,
        _ => RevenueCatErrorType.unknown,
      };
      return RevenueCatFailure(
        type: type,
        message: error.message?.trim().isNotEmpty == true
            ? error.message!.trim()
            : 'Store billing operation failed (${sdkCode.name}).',
        code: sdkCode.name,
      );
    }

    if (error is ArgumentError) {
      return RevenueCatFailure(
        type: RevenueCatErrorType.configurationError,
        message: error.message?.toString() ?? 'Invalid RevenueCat argument.',
      );
    }

    if (error is StateError) {
      return RevenueCatFailure(
        type: RevenueCatErrorType.notInitialized,
        message: error.message,
      );
    }

    return const RevenueCatFailure(
      type: RevenueCatErrorType.unknown,
      message: 'Unexpected billing service error.',
    );
  }

  RevenueCatPurchaseStatus _purchaseStatusForFailure(
    RevenueCatFailure failure,
  ) {
    return switch (failure.type) {
      RevenueCatErrorType.purchaseCancelled =>
        RevenueCatPurchaseStatus.cancelled,
      RevenueCatErrorType.productAlreadyOwned =>
        RevenueCatPurchaseStatus.alreadyOwned,
      RevenueCatErrorType.networkError => RevenueCatPurchaseStatus.networkError,
      RevenueCatErrorType.storeUnavailable =>
        RevenueCatPurchaseStatus.storeUnavailable,
      RevenueCatErrorType.notInitialized =>
        RevenueCatPurchaseStatus.notInitialized,
      RevenueCatErrorType.paymentPending =>
        RevenueCatPurchaseStatus.paymentPending,
      RevenueCatErrorType.operationAlreadyInProgress =>
        RevenueCatPurchaseStatus.alreadyInProgress,
      _ => RevenueCatPurchaseStatus.failed,
    };
  }
}
