import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/services/crashlytics/crashlytics_service.dart';
import 'package:meowoirs/services/crashlytics/firebase_ios_options.dart';

/// Consent-gated Firebase initialization tests (T1–T7, T9 of the Firebase
/// privacy remediation):
/// - Firebase must never initialize before Legal + diagnostics consent.
/// - iOS uses explicit options (no bundled GoogleService-Info.plist), so the
///   iOS bundle and Xcode project must never carry the plist again.
/// - Revocation stops collection, deletes unsent reports, restores handlers.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final crashlytics = CrashlyticsService.instance;
  late FlutterExceptionHandler? savedFlutterOnError;
  late bool Function(Object, StackTrace)? savedPlatformOnError;

  setUp(() {
    crashlytics.resetForTesting();
    savedFlutterOnError = FlutterError.onError;
    savedPlatformOnError = PlatformDispatcher.instance.onError;
  });

  tearDown(() {
    FlutterError.onError = savedFlutterOnError;
    PlatformDispatcher.instance.onError = savedPlatformOnError;
    crashlytics.resetForTesting();
  });

  void configureSpies({
    required void Function() onInit,
    required void Function(bool enabled) onSetCollection,
    required void Function() onDeleteUnsent,
    Future<void> Function()? initializer,
  }) {
    crashlytics.configureForTesting(
      isSupportedPlatform: true,
      isDebugMode: false,
      isProfileMode: false,
      isReleaseMode: true,
      installErrorHandlers: true,
      firebaseInitializer: () async => onInit(),
      collectionEnabledSetter: (enabled) async => onSetCollection(enabled),
      deleteUnsentReports: () async => onDeleteUnsent(),
    );
  }

  group('T1/T2 — no Firebase initialization without full consent', () {
    test('T1: fresh install, no legal consent → initializer never runs', () async {
      var initCalls = 0;
      final setterCalls = <bool>[];
      configureSpies(
        onInit: () => initCalls++,
        onSetCollection: setterCalls.add,
        onDeleteUnsent: () {},
      );

      await crashlytics.enableCollectionIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: false,
        diagnosticsConsentEnabled: true,
      );

      expect(initCalls, 0);
      expect(setterCalls, isEmpty);
      expect(crashlytics.isFirebaseInitialized, isFalse);
      expect(crashlytics.isCollectionEnabled, isFalse);
    });

    test('T2: legal consent accepted, diagnostics disabled → initializer never runs', () async {
      var initCalls = 0;
      final setterCalls = <bool>[];
      configureSpies(
        onInit: () => initCalls++,
        onSetCollection: setterCalls.add,
        onDeleteUnsent: () {},
      );

      await crashlytics.enableCollectionIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
        diagnosticsConsentEnabled: false,
      );

      expect(initCalls, 0);
      expect(setterCalls, isEmpty);
      expect(crashlytics.isFirebaseInitialized, isFalse);
    });
  });

  group('T3 — both consents grant initialization exactly once', () {
    test('legal + diagnostics consent → single init, collection enabled', () async {
      var initCalls = 0;
      final setterCalls = <bool>[];
      configureSpies(
        onInit: () => initCalls++,
        onSetCollection: setterCalls.add,
        onDeleteUnsent: () {},
      );

      await crashlytics.enableCollectionIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
        diagnosticsConsentEnabled: true,
      );

      expect(initCalls, 1);
      expect(setterCalls, [true]);
      expect(crashlytics.isFirebaseInitialized, isTrue);
      expect(crashlytics.isInitialized, isTrue);
      expect(crashlytics.isCollectionEnabled, isTrue);

      // Idempotent re-enable must not initialize a second time.
      await crashlytics.enableCollectionIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
        diagnosticsConsentEnabled: true,
      );
      expect(initCalls, 1);
    });
  });

  group('T4 — in-session diagnostics revocation', () {
    test('revocation disables collection, deletes unsent reports, restores handlers', () async {
      var initCalls = 0;
      final setterCalls = <bool>[];
      var deleteCalls = 0;
      configureSpies(
        onInit: () => initCalls++,
        onSetCollection: setterCalls.add,
        onDeleteUnsent: () => deleteCalls++,
      );

      await crashlytics.enableCollectionIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
        diagnosticsConsentEnabled: true,
      );
      expect(crashlytics.areGlobalErrorHandlersInstalled, isTrue);

      await crashlytics.updateDiagnosticsConsent(false);

      expect(setterCalls, contains(false));
      expect(deleteCalls, greaterThanOrEqualTo(1));
      expect(crashlytics.isCollectionEnabled, isFalse);
      expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);
    });
  });

  group('T5 — restart with revoked diagnostics consent', () {
    test('re-enabled service with revoked consent never initializes Firebase', () async {
      // Session 1: consent granted (initialize once).
      var initCalls = 0;
      configureSpies(
        onInit: () => initCalls++,
        onSetCollection: (_) {},
        onDeleteUnsent: () {},
      );
      await crashlytics.enableCollectionIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
        diagnosticsConsentEnabled: true,
      );
      expect(initCalls, 1);

      // Session 2 (restart): resetForTesting drops in-process state exactly
      // like a cold start; persisted diagnostics consent is revoked.
      crashlytics.resetForTesting();
      var restartInitCalls = 0;
      configureSpies(
        onInit: () => restartInitCalls++,
        onSetCollection: (_) {},
        onDeleteUnsent: () {},
      );
      await crashlytics.enableCollectionIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
        diagnosticsConsentEnabled: false,
      );

      expect(restartInitCalls, 0);
      expect(crashlytics.isFirebaseInitialized, isFalse);
      expect(crashlytics.isCollectionEnabled, isFalse);
    });
  });

  group('T6 — Firebase initialization failure never crashes the app', () {
    test('throwing initializer is caught and surfaced as a failure state', () async {
      final setterCalls = <bool>[];
      crashlytics.configureForTesting(
        isSupportedPlatform: true,
        isDebugMode: false,
        isProfileMode: false,
        isReleaseMode: true,
        installErrorHandlers: true,
        firebaseInitializer: () async {
          throw StateError('Firebase iOS options are not configured.');
        },
        collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
        deleteUnsentReports: () async {},
      );

      await crashlytics.enableCollectionIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
        diagnosticsConsentEnabled: true,
      );

      // The await completed without throwing (app never crashes) and the
      // service stays safely uninitialized.
      expect(crashlytics.isInitialized, isFalse);
      expect(crashlytics.isCollectionEnabled, isFalse);
      expect(setterCalls, isEmpty);
      expect(crashlytics.isFirebaseInitialized, isFalse);
    });
  });

  group('T7 — iOS Firebase options fail closed', () {
    test('placeholder (non-CI) options refuse to initialize', () {
      if (FirebaseIOSOptions.isConfigured) {
        // A CI-generated options file with real values may be present in
        // this workspace; the fail-closed contract only applies to the
        // empty placeholder stub.
        return;
      }
      expect(() => FirebaseIOSOptions.current, throwsStateError);
    });

    test('committed options file keeps placeholder values empty (no secrets in git)', () {
      // The options file is committed with EMPTY placeholders so every
      // checkout (Android CI, local tests, clean clones) compiles without a
      // generation step. iOS CI overwrites it in its ephemeral workspace
      // AFTER the test suite, so during tests the committed placeholders
      // must still be intact — real values can never be committed here.
      final optionsFile = File(
        'lib/services/crashlytics/firebase_ios_options.dart',
      );
      expect(optionsFile.existsSync(), isTrue,
          reason: 'clean checkouts must include the placeholder options file');
      final source = optionsFile.readAsStringSync();
      for (final field in [
        'apiKey',
        'appId',
        'projectId',
        'messagingSenderId',
        'storageBucket',
      ]) {
        expect(
          source,
          contains("static const String $field = '';"),
          reason:
              'committed field $field must stay an empty placeholder '
              '(real values are only written by iOS CI at build time)',
        );
      }
      expect(
        FirebaseIOSOptions.isConfigured,
        isFalse,
        reason: 'the committed placeholder must fail closed',
      );
    });
  });

  group('T9 — iOS bundle guard (no GoogleService-Info.plist)', () {
    test('Xcode project no longer copies or references GoogleService-Info.plist', () {
      final pbxproj = File(
        'ios/Runner.xcodeproj/project.pbxproj',
      ).readAsStringSync();
      expect(
        pbxproj.contains('GoogleService-Info.plist'),
        isFalse,
        reason:
            'The Runner target must not reference or copy '
            'GoogleService-Info.plist into the bundle',
      );
    });

    test('options placeholder is tracked (not gitignored) and contains no secrets', () {
      final gitignore = File('.gitignore').readAsStringSync();
      expect(
        gitignore.contains('lib/services/crashlytics/firebase_ios_options.dart'),
        isFalse,
        reason:
            'the placeholder must be committed so clean checkouts compile '
            'without a generation step; iOS CI overwrites it after tests',
      );
      final optionsFile = File(
        'lib/services/crashlytics/firebase_ios_options.dart',
      );
      expect(optionsFile.existsSync(), isTrue);
    });
  });
}
