import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'firebase_ios_options.dart';

/// Privacy-safe exception wrapper forwarded to Firebase Crashlytics so raw
/// exception messages (which may contain file paths, SQL parameters, or
/// user-entered strings) are never transmitted in crash or non-fatal payloads.
class SanitizedCrashException implements Exception {
  const SanitizedCrashException({
    required this.category,
    required this.exceptionType,
  });

  final String category;
  final String exceptionType;

  @override
  String toString() => '$category: $exceptionType';
}

/// Minimal, privacy-compliant Crashlytics wrapper for Meowoirs.
/// Strictly captures technical crashes in Release builds (after required Legal Version
/// acceptance) without recording any user personal data, cat names, notes,
/// memories, photo paths, or user identifiers.
class CrashlyticsService {
  CrashlyticsService._();

  static final CrashlyticsService instance = CrashlyticsService._();

  bool _isInitialized = false;
  bool _firebaseAppInitialized = false;
  bool _isCollectionEnabled = false;
  bool _areGlobalErrorHandlersInstalled = false;
  bool _lastKnownLegalConsent = false;
  bool _desiredDiagnosticsConsent = false;
  Future<void>? _reconcileInFlight;
  bool _reconcileRequested = false;

  FlutterExceptionHandler? _previousFlutterOnError;
  bool Function(Object, StackTrace)? _previousPlatformOnError;
  bool _hasSavedPreviousErrorHandlers = false;

  // Injectable overrides for deterministic unit/widget testing
  bool? _isSupportedPlatformOverride;
  bool? _isDebugModeOverride;
  bool? _isProfileModeOverride;
  bool? _isReleaseModeOverride;
  Future<void> Function()? _firebaseInitializerOverride;
  Future<void> Function(bool enabled)? _collectionEnabledSetterOverride;
  Future<void> Function()? _deleteUnsentReportsOverride;
  Future<void> Function(
    Object exception,
    StackTrace? stack, {
    String? reason,
    required bool fatal,
  })? _errorRecorderOverride;
  bool _installErrorHandlers = true;

  /// Whether Crashlytics has been successfully initialized.
  bool get isInitialized => _isInitialized;

  /// Whether Firebase App initialization has already executed in this process.
  bool get isFirebaseInitialized => _firebaseAppInitialized;

  /// Whether Crashlytics crash collection is currently enabled.
  bool get isCollectionEnabled => _isCollectionEnabled;

  /// Whether Release global fatal error handlers have been installed.
  bool get areGlobalErrorHandlersInstalled => _areGlobalErrorHandlersInstalled;

  bool get _isSupportedMobilePlatform =>
      _isSupportedPlatformOverride ??
      (!kIsWeb && (Platform.isAndroid || Platform.isIOS));

  /// Pure Release-only build gate: Debug and Profile must NEVER collect.
  static bool shouldEnableCollectionFor({
    required bool isReleaseBuild,
    bool isDebugBuild = false,
    bool isProfileBuild = false,
  }) =>
      isReleaseBuild && !isDebugBuild && !isProfileBuild;

  bool get _effectiveReleaseMode {
    if (_isReleaseModeOverride == null &&
        _isProfileModeOverride == null &&
        _isDebugModeOverride == null) {
      return shouldEnableCollectionFor(
        isReleaseBuild: kReleaseMode,
        isDebugBuild: kDebugMode,
        isProfileBuild: kProfileMode,
      );
    }
    final isProfile = _isProfileModeOverride ?? kProfileMode;
    final isDebug = _isDebugModeOverride ??
        (_isReleaseModeOverride == true
            ? false
            : (isProfile ? false : kDebugMode));
    final isRelease = _isReleaseModeOverride ?? (!isDebug && !isProfile);
    return shouldEnableCollectionFor(
      isReleaseBuild: isRelease,
      isDebugBuild: isDebug,
      isProfileBuild: isProfile,
    );
  }

  /// Strips raw exception messages, file paths, quotes, and SQL arguments,
  /// retaining only a safe technical [category] and sanitized [runtimeType].
  static SanitizedCrashException sanitizeError(
    Object error, {
    String category = 'TechnicalError',
  }) {
    if (error is SanitizedCrashException) return error;
    final rawType = error.runtimeType.toString();
    final safeType = RegExp(r'^[A-Za-z0-9_<>., ]{1,64}$').hasMatch(rawType)
        ? rawType
        : 'SanitizedException';
    return SanitizedCrashException(
      category: category,
      exceptionType: safeType,
    );
  }

  /// Allows only short benign Flutter library names (no paths or arbitrary text).
  static String sanitizeLibraryLabel(String? library) {
    if (library == null || library.isEmpty) return 'flutter';
    final trimmed = library.trim();
    if (!RegExp(r'^[A-Za-z0-9 _-]{1,40}$').hasMatch(trimmed)) {
      return 'flutter';
    }
    return trimmed;
  }

  Future<void> initialize({
    bool hasAcceptedRequiredLegalVersion = false,
    bool diagnosticsConsentEnabled = false,
  }) {
    return enableCollectionIfLegallyConsented(
      hasAcceptedRequiredLegalVersion: hasAcceptedRequiredLegalVersion,
      diagnosticsConsentEnabled: diagnosticsConsentEnabled,
    );
  }

  /// Initializes Firebase Crashlytics and enables collection ONLY in Release
  /// builds AND ONLY after BOTH required Legal Version acceptance and optional
  /// diagnostics consent (`diagnosticsConsentEnabled`) have been verified.
  ///
  /// Debug and Profile builds never initialize Firebase/Crashlytics or replace
  /// Flutter's normal error handlers.
  Future<void> enableCollectionIfLegallyConsented({
    required bool hasAcceptedRequiredLegalVersion,
    bool diagnosticsConsentEnabled = false,
  }) async {
    _lastKnownLegalConsent = hasAcceptedRequiredLegalVersion;
    _desiredDiagnosticsConsent = diagnosticsConsentEnabled;

    if (!hasAcceptedRequiredLegalVersion || !diagnosticsConsentEnabled) {
      _isCollectionEnabled = false;
      _restoreGlobalErrorHandlers();
      if (_firebaseAppInitialized || _isInitialized || _reconcileInFlight != null) {
        await _scheduleReconcile();
      }
      return;
    }

    if (!_isSupportedMobilePlatform) return;

    final shouldCollect = _effectiveReleaseMode;
    if (!shouldCollect) {
      _isCollectionEnabled = false;
      if (_collectionEnabledSetterOverride != null) {
        try {
          await _collectionEnabledSetterOverride!(false);
        } catch (_) {}
      }
      return;
    }

    await _scheduleReconcile();
  }

  /// Updates the optional diagnostics reporting preference at runtime.
  ///
  /// Disabling (`enabled == false`) immediately blocks new outgoing error
  /// reports, restores prior global Flutter error handlers, and—if Firebase was
  /// already initialized—disables Crashlytics collection and deletes unsent
  /// reports. Once Firebase SDK has been initialized in-process, FirebaseApp
  /// cannot be uninitialized; only Crashlytics data collection is stopped.
  ///
  /// Enabling (`enabled == true`) re-verifies legal consent, platform, and
  /// Release build mode before single-flight Firebase/Crashlytics activation.
  Future<void> updateDiagnosticsConsent(
    bool enabled, {
    bool? hasAcceptedRequiredLegalVersion,
  }) async {
    if (hasAcceptedRequiredLegalVersion != null) {
      _lastKnownLegalConsent = hasAcceptedRequiredLegalVersion;
    }
    _desiredDiagnosticsConsent = enabled;

    if (!enabled) {
      _isCollectionEnabled = false;
      _restoreGlobalErrorHandlers();
      if (_firebaseAppInitialized || _isInitialized || _reconcileInFlight != null) {
        await _scheduleReconcile();
      }
      return;
    }

    if (!_lastKnownLegalConsent) return;
    if (!_isSupportedMobilePlatform) return;

    final shouldCollect = _effectiveReleaseMode;
    if (!shouldCollect) {
      _isCollectionEnabled = false;
      if (_collectionEnabledSetterOverride != null) {
        try {
          await _collectionEnabledSetterOverride!(false);
        } catch (_) {}
      }
      return;
    }

    await _scheduleReconcile();
  }

  Future<void> _scheduleReconcile() async {
    final inFlight = _reconcileInFlight;
    if (inFlight != null) {
      _reconcileRequested = true;
      return inFlight;
    }

    final future = _reconcileLoop();
    _reconcileInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_reconcileInFlight, future)) {
        _reconcileInFlight = null;
      }
    }
  }

  Future<void> _reconcileLoop() async {
    do {
      _reconcileRequested = false;
      final shouldEnable = _lastKnownLegalConsent &&
          _desiredDiagnosticsConsent &&
          _isSupportedMobilePlatform &&
          _effectiveReleaseMode;

      if (shouldEnable) {
        if (_isInitialized && _isCollectionEnabled && _firebaseAppInitialized) {
          continue;
        }
        await _performConsentGatedEnable();
      } else {
        await _performDisableAndCleanup();
      }
    } while (_reconcileRequested);
  }

  bool get _stillEligibleToEnable =>
      _lastKnownLegalConsent &&
      _desiredDiagnosticsConsent &&
      _isSupportedMobilePlatform &&
      _effectiveReleaseMode;

  /// iOS: explicit consent-time options. The iOS bundle deliberately carries
  /// NO GoogleService-Info.plist, so the FlutterFire plugin cannot call
  /// `FirebaseApp.configure()` during plugin registration (pre-consent).
  /// Options come from [FirebaseIOSOptions] (committed empty placeholder; iOS
  /// CI builds overwrite the values before `flutter build`) and fail closed
  /// (StateError) when absent — caught by the caller, never crashes the app.
  ///
  /// Android: `null` keeps the existing resource-based default
  /// initialization (google-services.json / FirebaseInitProvider-removed
  /// architecture) unchanged.
  FirebaseOptions? _firebaseOptionsForCurrentPlatform() {
    if (kIsWeb) return null;
    if (Platform.isIOS) {
      return FirebaseIOSOptions.current;
    }
    return null;
  }

  Future<void> _performConsentGatedEnable() async {
    try {
      if (!_firebaseAppInitialized) {
        if (_firebaseInitializerOverride != null) {
          await _firebaseInitializerOverride!();
        } else if (Firebase.apps.isEmpty) {
          // iOS: options-based init strictly after consent (no bundled
          // GoogleService-Info.plist → no native auto-configuration).
          // Android: default resource-based initialization is preserved.
          await Firebase.initializeApp(
            options: _firebaseOptionsForCurrentPlatform(),
          );
        }
        _firebaseAppInitialized = true;
      }

      if (!_stillEligibleToEnable) {
        _reconcileRequested = true;
        return;
      }

      if (_collectionEnabledSetterOverride != null) {
        await _collectionEnabledSetterOverride!(true);
      } else {
        // Ensure collection is enabled strictly in Release builds after consent
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          true,
        );
      }

      if (!_stillEligibleToEnable) {
        _reconcileRequested = true;
        return;
      }

      _isCollectionEnabled = true;

      if (_installErrorHandlers && !_areGlobalErrorHandlersInstalled) {
        _previousFlutterOnError = FlutterError.onError;
        _previousPlatformOnError = PlatformDispatcher.instance.onError;
        _hasSavedPreviousErrorHandlers = true;

        // Forward only sanitized exception categories + stack traces in Release
        FlutterError.onError = (errorDetails) {
          unawaited(
            _recordSanitizedFatal(
              errorDetails.exception,
              errorDetails.stack,
              category: 'FlutterFrameworkError',
              reason:
                  'Uncaught Flutter error (${sanitizeLibraryLabel(errorDetails.library)})',
            ),
          );
        };

        PlatformDispatcher.instance.onError = (error, stack) {
          unawaited(
            _recordSanitizedFatal(
              error,
              stack,
              category: 'UncaughtAsyncError',
              reason: 'Uncaught asynchronous platform error',
            ),
          );
          return true;
        };
        _areGlobalErrorHandlersInstalled = true;
      }

      _isInitialized = true;
    } catch (e) {
      _isCollectionEnabled = false;
      _restoreGlobalErrorHandlers();
      if (!_firebaseAppInitialized) {
        _isInitialized = false;
      }
      if (kDebugMode) {
        debugPrint('CrashlyticsService: initialization skipped or failed: $e');
      }
    }
  }

  Future<void> _performDisableAndCleanup() async {
    _isCollectionEnabled = false;
    _restoreGlobalErrorHandlers();

    if (!_firebaseAppInitialized && !_isInitialized) {
      return;
    }

    try {
      if (_collectionEnabledSetterOverride != null) {
        await _collectionEnabledSetterOverride!(false);
      } else {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          false,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('CrashlyticsService: failed disabling collection: $e');
      }
    }

    try {
      if (_deleteUnsentReportsOverride != null) {
        await _deleteUnsentReportsOverride!();
      } else {
        await FirebaseCrashlytics.instance.deleteUnsentReports();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('CrashlyticsService: failed deleting unsent reports: $e');
      }
    }
  }

  void _restoreGlobalErrorHandlers() {
    if (!_areGlobalErrorHandlersInstalled) return;
    if (_hasSavedPreviousErrorHandlers) {
      FlutterError.onError = _previousFlutterOnError;
      PlatformDispatcher.instance.onError = _previousPlatformOnError;
      _previousFlutterOnError = null;
      _previousPlatformOnError = null;
      _hasSavedPreviousErrorHandlers = false;
    }
    _areGlobalErrorHandlersInstalled = false;
  }

  Future<void> _recordSanitizedFatal(
    Object error,
    StackTrace? stack, {
    required String category,
    required String reason,
  }) async {
    final sanitized = sanitizeError(error, category: category);
    recordDebugError(sanitized, stack);
    if (!_isInitialized || !_isCollectionEnabled) return;
    try {
      if (_errorRecorderOverride != null) {
        await _errorRecorderOverride!(
          sanitized,
          stack,
          reason: reason,
          fatal: true,
        );
      } else {
        await FirebaseCrashlytics.instance.recordError(
          sanitized,
          stack,
          reason: reason,
          fatal: true,
        );
      }
    } catch (_) {}
  }

  /// In-memory diagnostic error tracking for Debug Center & Bug Reporting
  String? lastError;
  String? lastErrorType;
  String? lastErrorMessage;
  String? lastStackTrace;
  DateTime? lastErrorTimestamp;
  int errorCount = 0;

  void recordDebugError(dynamic error, StackTrace? stack) {
    errorCount++;
    lastError = error.toString();
    lastErrorType = error.runtimeType.toString();
    lastErrorMessage = error.toString();
    lastStackTrace = stack?.toString();
    lastErrorTimestamp = DateTime.now();
  }

  /// Records a non-fatal technical error without any user personal data.
  Future<void> recordNonFatal(
    dynamic exception,
    StackTrace? stack, {
    String? reason,
  }) async {
    final sanitized = exception == null
        ? const SanitizedCrashException(
            category: 'NonFatalError',
            exceptionType: 'UnknownError',
          )
        : sanitizeError(exception as Object, category: 'NonFatalError');
    recordDebugError(sanitized, stack);
    if (!_isInitialized || !_isCollectionEnabled) return;
    try {
      if (_errorRecorderOverride != null) {
        await _errorRecorderOverride!(
          sanitized,
          stack,
          reason: reason,
          fatal: false,
        );
      } else {
        await FirebaseCrashlytics.instance.recordError(
          sanitized,
          stack,
          reason: reason,
          fatal: false,
        );
      }
    } catch (_) {}
  }

  /// Alias for [recordNonFatal] to record non-fatal technical errors safely.
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    String? reason,
  }) =>
      recordNonFatal(exception, stack, reason: reason);

  /// Configures test overrides for deterministic Crashlytics consent gating tests.
  @visibleForTesting
  void configureForTesting({
    bool? isSupportedPlatform,
    bool? isDebugMode,
    bool? isProfileMode,
    bool? isReleaseMode,
    Future<void> Function()? firebaseInitializer,
    Future<void> Function(bool enabled)? collectionEnabledSetter,
    Future<void> Function()? deleteUnsentReports,
    Future<void> Function(
      Object exception,
      StackTrace? stack, {
      String? reason,
      required bool fatal,
    })? errorRecorder,
    bool? installErrorHandlers,
  }) {
    _isSupportedPlatformOverride = isSupportedPlatform;
    _isDebugModeOverride = isDebugMode;
    _isProfileModeOverride = isProfileMode;
    _isReleaseModeOverride = isReleaseMode;
    _firebaseInitializerOverride = firebaseInitializer;
    _collectionEnabledSetterOverride = collectionEnabledSetter;
    _deleteUnsentReportsOverride = deleteUnsentReports;
    _errorRecorderOverride = errorRecorder;
    if (installErrorHandlers != null) {
      _installErrorHandlers = installErrorHandlers;
    }
  }

  /// Resets singleton state and test overrides between tests.
  @visibleForTesting
  void resetForTesting() {
    _isInitialized = false;
    _firebaseAppInitialized = false;
    _isCollectionEnabled = false;
    _areGlobalErrorHandlersInstalled = false;
    _lastKnownLegalConsent = false;
    _desiredDiagnosticsConsent = false;
    _reconcileInFlight = null;
    _reconcileRequested = false;
    _previousFlutterOnError = null;
    _previousPlatformOnError = null;
    _hasSavedPreviousErrorHandlers = false;
    _isSupportedPlatformOverride = null;
    _isDebugModeOverride = null;
    _isProfileModeOverride = null;
    _isReleaseModeOverride = null;
    _firebaseInitializerOverride = null;
    _collectionEnabledSetterOverride = null;
    _deleteUnsentReportsOverride = null;
    _errorRecorderOverride = null;
    _installErrorHandlers = true;
    lastError = null;
    lastErrorType = null;
    lastErrorMessage = null;
    lastStackTrace = null;
    lastErrorTimestamp = null;
    errorCount = 0;
  }
}
