import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/models/theme_mode.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/main.dart' as app_entry;
import 'package:meowoirs/services/crashlytics/crashlytics_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  group('AndroidManifest Firebase consent-gating verification', () {
    test(
      'removes FirebaseInitProvider and disables default Firebase & Crashlytics collection',
      () {
        final manifest = File(
          'android/app/src/main/AndroidManifest.xml',
        ).readAsStringSync();

        expect(
          RegExp(
            r'<meta-data\s+android:name="firebase_data_collection_default_enabled"\s+android:value="false"\s*/>',
            multiLine: true,
          ).hasMatch(manifest),
          isTrue,
        );
        expect(
          RegExp(
            r'<meta-data\s+android:name="firebase_crashlytics_collection_enabled"\s+android:value="false"\s*/>',
            multiLine: true,
          ).hasMatch(manifest),
          isTrue,
        );
        expect(
          RegExp(
            r'<provider\s+android:name="com\.google\.firebase\.provider\.FirebaseInitProvider"\s+android:authorities="\$\{applicationId\}\.firebaseinitprovider"\s+tools:node="remove"\s*/>',
            multiLine: true,
          ).hasMatch(manifest),
          isTrue,
        );
        expect(
          RegExp(
            r'<provider\s+android:name="com\.google\.android\.gms\.ads\.MobileAdsInitProvider"\s+android:authorities="\$\{applicationId\}\.mobileadsinitprovider"\s+tools:node="remove"\s*/>',
            multiLine: true,
          ).hasMatch(manifest),
          isTrue,
        );
      },
    );
  });

  group('Pre-consent zero initialization & privacy', () {
    test(
      'direct enableCollectionIfLegallyConsented(false) never initializes Firebase or Crashlytics',
      () async {
        var firebaseInitCount = 0;
        final collectionSetterCalls = <bool>[];
        final remoteErrors = <Object>[];

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async =>
              collectionSetterCalls.add(enabled),
          errorRecorder: (exception, stack, {reason, required fatal}) async =>
              remoteErrors.add(exception),
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: false,
        );
        await crashlytics.recordNonFatal(
          StateError('Pre-consent failure'),
          StackTrace.current,
          reason: 'Pre-consent check',
        );

        expect(firebaseInitCount, 0);
        expect(collectionSetterCalls, isEmpty);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);
        expect(crashlytics.errorCount, 1);
        expect(crashlytics.lastError, contains('NonFatalError'));
        expect(remoteErrors, isEmpty);
      },
    );

    test(
      'startup helper leaves Firebase uninitialized for empty or stale v1.3 consent',
      () async {
        var firebaseInitCount = 0;
        final collectionSetterCalls = <bool>[];

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: false,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async =>
              collectionSetterCalls.add(enabled),
        );

        SharedPreferences.setMockInitialValues({});
        final emptyPrefs = await SharedPreferences.getInstance();
        final emptyRepo = PreferencesRepository(emptyPrefs);
        addTearDown(emptyRepo.dispose);

        await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
          emptyRepo,
        );

        expect(firebaseInitCount, 0);
        expect(collectionSetterCalls, isEmpty);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.isCollectionEnabled, isFalse);

        SharedPreferences.setMockInitialValues({
          'accepted_legal_version': '1.3',
          'accepted_privacy_policy_version': '1.3',
          'accepted_terms_version': '1.3',
          'accepted_legal_at': '2026-11-24T00:00:00.000Z',
        });
        final stalePrefs = await SharedPreferences.getInstance();
        final staleRepo = PreferencesRepository(stalePrefs);
        addTearDown(staleRepo.dispose);

        await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
          staleRepo,
        );

        expect(firebaseInitCount, 0);
        expect(collectionSetterCalls, isEmpty);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.isCollectionEnabled, isFalse);
      },
    );
  });

  group('Post-consent single-flight & idempotent initialization', () {
    test(
      'sequential post-consent calls initialize Firebase strictly once',
      () async {
        var firebaseInitCount = 0;
        final collectionSetterCalls = <bool>[];

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async =>
              collectionSetterCalls.add(enabled),
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );
        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );

        expect(firebaseInitCount, 1);
        expect(collectionSetterCalls, equals([true]));
        expect(crashlytics.isInitialized, isTrue);
        expect(crashlytics.isCollectionEnabled, isTrue);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isTrue);
      },
    );

    test(
      'concurrent post-consent calls share a single in-flight initialization',
      () async {
        var firebaseInitCount = 0;
        final collectionSetterCalls = <bool>[];
        final initGate = Completer<void>();

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async {
            firebaseInitCount++;
            await initGate.future;
          },
          collectionEnabledSetter: (enabled) async =>
              collectionSetterCalls.add(enabled),
        );

        final pendingCalls = Future.wait<void>([
          crashlytics.enableCollectionIfLegallyConsented(
            hasAcceptedRequiredLegalVersion: true,
            diagnosticsConsentEnabled: true,
          ),
          crashlytics.enableCollectionIfLegallyConsented(
            hasAcceptedRequiredLegalVersion: true,
            diagnosticsConsentEnabled: true,
          ),
          crashlytics.enableCollectionIfLegallyConsented(
            hasAcceptedRequiredLegalVersion: true,
            diagnosticsConsentEnabled: true,
          ),
        ]);

        await Future<void>.delayed(Duration.zero);
        expect(firebaseInitCount, 1);
        expect(crashlytics.isInitialized, isFalse);

        initGate.complete();
        await pendingCalls;

        expect(firebaseInitCount, 1);
        expect(collectionSetterCalls, equals([true]));
        expect(crashlytics.isInitialized, isTrue);
        expect(crashlytics.isCollectionEnabled, isTrue);
      },
    );
  });

  group('Failure resilience & local app continuity', () {
    test(
      'Firebase initialization failure leaves Crashlytics off, preserves handlers, and keeps Drift & Preferences working',
      () async {
        void sentinelFlutterHandler(FlutterErrorDetails details) {}
        bool sentinelPlatformHandler(Object error, StackTrace stack) => false;
        FlutterError.onError = sentinelFlutterHandler;
        PlatformDispatcher.instance.onError = sentinelPlatformHandler;

        var firebaseInitCount = 0;
        final collectionSetterCalls = <bool>[];

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async {
            firebaseInitCount++;
            throw StateError('Simulated Firebase initialization failure');
          },
          collectionEnabledSetter: (enabled) async =>
              collectionSetterCalls.add(enabled),
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );

        expect(firebaseInitCount, 1);
        expect(collectionSetterCalls, isEmpty);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);
        expect(identical(FlutterError.onError, sentinelFlutterHandler), isTrue);
        expect(
          identical(PlatformDispatcher.instance.onError, sentinelPlatformHandler),
          isTrue,
        );

        // Verify local SQLite (Drift) + SharedPreferences keep working cleanly
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final prefsRepo = PreferencesRepository(prefs);
        addTearDown(prefsRepo.dispose);

        final db = MeowoirsDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        final repo = DriftMeowoirsRepository(
          catDao: db.catDao,
          memoryDao: db.memoryDao,
          preferencesRepository: prefsRepo,
        );

        await prefsRepo.updateThemeMode(AppThemeMode.dark);
        expect(prefsRepo.getThemeMode(), AppThemeMode.dark);

        const cat = Cat(
          id: 'cat-resilience-1',
          name: 'Misket',
          type: CatType.home,
          createdAt: 1700000000000,
        );
        await repo.addCat(cat);
        final cats = await repo.getCats().first;
        expect(cats.map((c) => c.id), contains('cat-resilience-1'));

        const memory = Memory(
          id: 'mem-resilience-1',
          catId: 'cat-resilience-1',
          catName: 'Misket',
          note: 'Local journal still works even if Firebase fails',
          createdAt: 1700000001000,
        );
        await repo.addMemory(memory);
        final memories = await repo.getMemoriesForCat('cat-resilience-1').first;
        expect(memories.map((m) => m.id), contains('mem-resilience-1'));

        await crashlytics.recordNonFatal(
          Exception('Local non-fatal while Firebase down'),
          StackTrace.current,
          reason: 'Resilience check',
        );
        expect(crashlytics.errorCount, 1);
      },
    );

    test(
      'Crashlytics collection setter failure keeps initialized & collection flags false and handlers untouched',
      () async {
        void sentinelFlutterHandler(FlutterErrorDetails details) {}
        bool sentinelPlatformHandler(Object error, StackTrace stack) => false;
        FlutterError.onError = sentinelFlutterHandler;
        PlatformDispatcher.instance.onError = sentinelPlatformHandler;

        var firebaseInitCount = 0;

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (_) async {
            throw StateError('Simulated setter failure');
          },
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );

        expect(firebaseInitCount, 1);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);
        expect(identical(FlutterError.onError, sentinelFlutterHandler), isTrue);
        expect(
          identical(PlatformDispatcher.instance.onError, sentinelPlatformHandler),
          isTrue,
        );
      },
    );
  });

  group('Build-mode separation (Debug, Profile, Release)', () {
    test('Debug build with consent never initializes Firebase', () async {
      var firebaseInitCount = 0;
      final collectionSetterCalls = <bool>[];

      crashlytics.configureForTesting(
        isSupportedPlatform: true,
        isDebugMode: true,
        isProfileMode: false,
        isReleaseMode: false,
        firebaseInitializer: () async => firebaseInitCount++,
        collectionEnabledSetter: (enabled) async =>
            collectionSetterCalls.add(enabled),
      );

      await crashlytics.enableCollectionIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
        diagnosticsConsentEnabled: true,
      );

      expect(firebaseInitCount, 0);
      expect(collectionSetterCalls, equals([false]));
      expect(crashlytics.isInitialized, isFalse);
      expect(crashlytics.isCollectionEnabled, isFalse);
    });

    test('Profile build with consent never initializes Firebase', () async {
      var firebaseInitCount = 0;
      final collectionSetterCalls = <bool>[];

      crashlytics.configureForTesting(
        isSupportedPlatform: true,
        isDebugMode: false,
        isProfileMode: true,
        isReleaseMode: false,
        firebaseInitializer: () async => firebaseInitCount++,
        collectionEnabledSetter: (enabled) async =>
            collectionSetterCalls.add(enabled),
      );

      await crashlytics.enableCollectionIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
        diagnosticsConsentEnabled: true,
      );

      expect(firebaseInitCount, 0);
      expect(collectionSetterCalls, equals([false]));
      expect(crashlytics.isInitialized, isFalse);
      expect(crashlytics.isCollectionEnabled, isFalse);
    });

    test('Release build with consent initializes Firebase once', () async {
      var firebaseInitCount = 0;
      final collectionSetterCalls = <bool>[];

      crashlytics.configureForTesting(
        isSupportedPlatform: true,
        isDebugMode: false,
        isProfileMode: false,
        isReleaseMode: true,
        installErrorHandlers: false,
        firebaseInitializer: () async => firebaseInitCount++,
        collectionEnabledSetter: (enabled) async =>
            collectionSetterCalls.add(enabled),
      );

      await crashlytics.enableCollectionIfLegallyConsented(
        hasAcceptedRequiredLegalVersion: true,
        diagnosticsConsentEnabled: true,
      );

      expect(firebaseInitCount, 1);
      expect(collectionSetterCalls, equals([true]));
      expect(crashlytics.isInitialized, isTrue);
      expect(crashlytics.isCollectionEnabled, isTrue);
    });
  });
}
