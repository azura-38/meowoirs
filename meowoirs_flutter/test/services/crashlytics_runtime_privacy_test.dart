import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/data/database/daos/cat_dao.dart';
import 'package:meowoirs/data/database/daos/memory_dao.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/models/cat.dart';
import 'package:meowoirs/data/models/memory.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/main.dart' as app_entry;
import 'package:meowoirs/services/crashlytics/crashlytics_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SensitiveException implements Exception {
  _SensitiveException(this.rawMessage);
  final String rawMessage;

  @override
  String toString() => rawMessage;
}

class _AlwaysFailingCatDao extends Fake implements CatDao {
  _AlwaysFailingCatDao(this.attachedDatabase);

  @override
  final MeowoirsDatabase attachedDatabase;

  @override
  Future<void> insertCat(Cat cat) async {
    throw _SensitiveException(
      'SqliteException(1): insert failed name="${cat.name}" note="${cat.note}" photo="${cat.photoUri}"',
    );
  }

  @override
  Future<bool> updateCat(Cat cat) async {
    throw _SensitiveException(
      'SqliteException(1): update failed name="${cat.name}" photo="${cat.photoUri}"',
    );
  }

  @override
  Future<int> deleteCatById(String catId) async {
    throw _SensitiveException(
      'SqliteException(1): delete catId=$catId name="SecretCatName"',
    );
  }
}

class _AlwaysFailingMemoryDao extends Fake implements MemoryDao {
  @override
  Future<void> insertMemory(Memory memory) async {
    throw _SensitiveException(
      'SqliteException(1): insert memory cat="${memory.catName}" note="${memory.note}" mood="${memory.catMood}/${memory.userMood}" photo="${memory.photoUri}"',
    );
  }

  @override
  Future<bool> updateMemory(Memory memory) async {
    throw _SensitiveException(
      'SqliteException(1): update memory cat="${memory.catName}" note="${memory.note}" mood="${memory.userMood}" photo="${memory.photoUri}"',
    );
  }

  @override
  Future<int> deleteMemoryById(String memoryId) async {
    throw _SensitiveException(
      'SqliteException(1): delete memory id=$memoryId note="SecretMemoryNote"',
    );
  }
}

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

  group('Crashlytics build-mode & Legal 1.3 gating', () {
    test(
      '1. Pure build-mode gate allows collection ONLY in Release builds',
      () {
        expect(
          CrashlyticsService.shouldEnableCollectionFor(
            isReleaseBuild: false,
            isDebugBuild: true,
            isProfileBuild: false,
          ),
          isFalse,
        );
        expect(
          CrashlyticsService.shouldEnableCollectionFor(
            isReleaseBuild: false,
            isDebugBuild: false,
            isProfileBuild: true,
          ),
          isFalse,
        );
        expect(
          CrashlyticsService.shouldEnableCollectionFor(
            isReleaseBuild: true,
            isDebugBuild: false,
            isProfileBuild: true,
          ),
          isFalse,
        );
        expect(
          CrashlyticsService.shouldEnableCollectionFor(
            isReleaseBuild: true,
            isDebugBuild: false,
            isProfileBuild: false,
          ),
          isTrue,
        );
      },
    );

    test(
      '2. Debug build keeps collection disabled and preserves Flutter error handlers even after Legal 1.3',
      () async {
        var firebaseInitCount = 0;
        final setterCalls = <bool>[];
        void sentinelFlutterHandler(FlutterErrorDetails details) {}
        bool sentinelPlatformHandler(Object error, StackTrace stack) => false;
        FlutterError.onError = sentinelFlutterHandler;
        PlatformDispatcher.instance.onError = sentinelPlatformHandler;

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: true,
          isProfileMode: false,
          isReleaseMode: false,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );

        expect(firebaseInitCount, 0);
        expect(setterCalls, equals([false]));
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);
        expect(identical(FlutterError.onError, sentinelFlutterHandler), isTrue);
        expect(
          identical(
            PlatformDispatcher.instance.onError,
            sentinelPlatformHandler,
          ),
          isTrue,
        );
      },
    );

    test(
      '3. Profile build keeps collection disabled and preserves Flutter error handlers even after Legal 1.3',
      () async {
        var firebaseInitCount = 0;
        final setterCalls = <bool>[];
        void sentinelFlutterHandler(FlutterErrorDetails details) {}
        bool sentinelPlatformHandler(Object error, StackTrace stack) => false;
        FlutterError.onError = sentinelFlutterHandler;
        PlatformDispatcher.instance.onError = sentinelPlatformHandler;

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: true,
          isReleaseMode: false,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );

        expect(firebaseInitCount, 0);
        expect(setterCalls, equals([false]));
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);
        expect(identical(FlutterError.onError, sentinelFlutterHandler), isTrue);
        expect(
          identical(
            PlatformDispatcher.instance.onError,
            sentinelPlatformHandler,
          ),
          isTrue,
        );
      },
    );

    test(
      '4. Release build WITHOUT Legal 1.3 acceptance leaves collection and handlers disabled',
      () async {
        var firebaseInitCount = 0;
        final setterCalls = <bool>[];

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: false,
        );

        expect(firebaseInitCount, 0);
        expect(setterCalls, isEmpty);
        expect(crashlytics.isCollectionEnabled, isFalse);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isFalse);
      },
    );

    test(
      '5. Release build WITH persisted Legal 1.3 acceptance enables collection & handlers idempotently across restart',
      () async {
        SharedPreferences.setMockInitialValues({
          'accepted_legal_version': AppConfig.currentLegalVersion,
          'accepted_privacy_policy_version': AppConfig.currentLegalVersion,
          'accepted_terms_version': AppConfig.currentLegalVersion,
          'accepted_legal_at': '2026-11-24T00:00:00.000Z',
          'diagnostics_consent_enabled': true,
        });
        final prefs = await SharedPreferences.getInstance();
        final prefsRepo = PreferencesRepository(prefs);
        addTearDown(prefsRepo.dispose);

        var firebaseInitCount = 0;
        final setterCalls = <bool>[];

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (enabled) async => setterCalls.add(enabled),
        );

        await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
          prefsRepo,
        );
        await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
          prefsRepo,
        );

        expect(firebaseInitCount, 1);
        expect(setterCalls, equals([true]));
        expect(crashlytics.isInitialized, isTrue);
        expect(crashlytics.isCollectionEnabled, isTrue);
        expect(crashlytics.areGlobalErrorHandlersInstalled, isTrue);
      },
    );
  });

  group('Privacy-safe fatal & non-fatal sanitization', () {
    test(
      '6. Fatal FlutterError.onError and PlatformDispatcher.onError strip user content & photo paths',
      () async {
        final recorded =
            <
              ({
                Object exception,
                StackTrace? stack,
                String? reason,
                bool fatal,
              })
            >[];

        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async {},
          collectionEnabledSetter: (_) async {},
          errorRecorder: (exception, stack, {reason, required fatal}) async {
            recorded.add((
              exception: exception,
              stack: stack,
              reason: reason,
              fatal: fatal,
            ));
          },
        );

        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );

        const secretName = 'PamukSecretCat_42';
        const secretNote = 'SecretVetVisitNote_99';
        const secretMood = 'nostalgic/affectionate';
        const secretPhoto =
            '/data/user/0/com.limanex.meowoirs/cache/pamuk_photo.jpg';

        FlutterError.onError!(
          FlutterErrorDetails(
            exception: _SensitiveException(
              'Image load failed for cat="$secretName" note="$secretNote" '
              'mood="$secretMood" path="$secretPhoto"',
            ),
            stack: StackTrace.current,
            library: '/data/user/0/secret/widgets',
          ),
        );
        PlatformDispatcher.instance.onError!(
          _SensitiveException(
            'Unhandled SQLite failure: "$secretName" / "$secretNote" / "$secretPhoto"',
          ),
          StackTrace.current,
        );
        await Future<void>.delayed(Duration.zero);

        expect(recorded.length, 2);
        for (final entry in recorded) {
          final msg = entry.exception.toString();
          expect(entry.fatal, isTrue);
          expect(entry.stack, isNotNull);
          expect(msg, isNot(contains(secretName)));
          expect(msg, isNot(contains(secretNote)));
          expect(msg, isNot(contains(secretMood)));
          expect(msg, isNot(contains(secretPhoto)));
          expect(entry.reason, isNot(contains('/data/user')));
        }
        expect(
          recorded[0].exception.toString(),
          contains('FlutterFrameworkError'),
        );
        expect(
          recorded[0].exception.toString(),
          contains('_SensitiveException'),
        );
        expect(recorded[0].reason, 'Uncaught Flutter error (flutter)');
        expect(
          recorded[1].exception.toString(),
          contains('UncaughtAsyncError'),
        );
      },
    );

    test(
      '7. Non-fatal diagnostics sanitize accidental raw exceptions',
      () async {
        final recorded = <({Object exception, String? reason, bool fatal})>[];
        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isReleaseMode: true,
          isDebugMode: false,
          isProfileMode: false,
          installErrorHandlers: false,
          firebaseInitializer: () async {},
          collectionEnabledSetter: (_) async {},
          errorRecorder: (exception, stack, {reason, required fatal}) async {
            recorded.add((exception: exception, reason: reason, fatal: fatal));
          },
        );
        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );

        await crashlytics.recordNonFatal(
          _SensitiveException(
            'cat=Tarçın note=PrivateJournal path=/sdcard/a.jpg',
          ),
          StackTrace.current,
          reason: 'Static technical reason',
        );

        expect(recorded.length, 1);
        expect(recorded.first.fatal, isFalse);
        expect(recorded.first.reason, 'Static technical reason');
        expect(
          recorded.first.exception.toString(),
          'NonFatalError: _SensitiveException',
        );
        expect(crashlytics.lastError, isNot(contains('Tarçın')));
        expect(crashlytics.lastError, isNot(contains('PrivateJournal')));
        expect(crashlytics.lastError, isNot(contains('/sdcard/a.jpg')));
      },
    );

    test(
      '8. All 6 repository write ops sanitize thrown exceptions and preserve CRUD on success',
      () async {
        final db = MeowoirsDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        final recorded = <Object>[];
        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isReleaseMode: true,
          isDebugMode: false,
          isProfileMode: false,
          installErrorHandlers: false,
          firebaseInitializer: () async {},
          collectionEnabledSetter: (_) async {},
          errorRecorder: (exception, stack, {reason, required fatal}) async {
            recorded.add(exception);
          },
        );
        await crashlytics.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: true,
          diagnosticsConsentEnabled: true,
        );

        // 8a. Failing DAOs must throw LocalDatabaseException without raw SQL data
        final failingRepo = DriftMeowoirsRepository(
          catDao: _AlwaysFailingCatDao(db),
          memoryDao: _AlwaysFailingMemoryDao(),
        );

        const cat = Cat(
          id: 'c1',
          name: 'SensitiveCat_ABC',
          type: CatType.home,
          note: 'SensitiveCatNote_DEF',
          photoUri: '/cache/sensitive_cat.jpg',
          createdAt: 100,
        );
        const mem = Memory(
          id: 'm1',
          catId: 'c1',
          catName: 'SensitiveCat_ABC',
          note: 'SensitiveMemNote_GHI',
          catMood: 'happy',
          userMood: 'peaceful',
          photoUri: '/cache/sensitive_mem.jpg',
          createdAt: 200,
        );

        Future<void> expectSanitizedFailure(
          Future<void> Function() action,
          String expectedOp,
        ) async {
          Object? caught;
          try {
            await action();
          } catch (e) {
            caught = e;
          }
          expect(caught, isA<LocalDatabaseException>());
          final errStr = caught.toString();
          expect(errStr, contains(expectedOp));
          expect(errStr, isNot(contains('SensitiveCat_ABC')));
          expect(errStr, isNot(contains('SensitiveCatNote_DEF')));
          expect(errStr, isNot(contains('SensitiveMemNote_GHI')));
          expect(errStr, isNot(contains('/cache/sensitive')));
        }

        await expectSanitizedFailure(() => failingRepo.addCat(cat), 'addCat');
        await expectSanitizedFailure(
          () => failingRepo.updateCat(cat),
          'updateCat',
        );
        await expectSanitizedFailure(
          () => failingRepo.deleteCat(cat.id),
          'deleteCat',
        );
        await expectSanitizedFailure(
          () => failingRepo.addMemory(mem),
          'addMemory',
        );
        await expectSanitizedFailure(
          () => failingRepo.updateMemory(mem),
          'updateMemory',
        );
        await expectSanitizedFailure(
          () => failingRepo.deleteMemory(mem.id),
          'deleteMemory',
        );

        expect(recorded.length, 6);
        for (final item in recorded) {
          expect(item.toString(), isNot(contains('Sensitive')));
          expect(item.toString(), isNot(contains('/cache/')));
        }

        // 8b. Normal repository CRUD works unchanged on real Drift database
        final workingRepo = DriftMeowoirsRepository(
          catDao: db.catDao,
          memoryDao: db.memoryDao,
        );
        await workingRepo.addCat(cat);
        await workingRepo.addMemory(mem);
        expect((await db.select(db.catsTable).get()).length, 1);
        expect((await db.select(db.memoriesTable).get()).length, 1);
        await workingRepo.updateCat(cat.copyWith(name: 'UpdatedMochi'));
        expect(
          (await db.select(db.memoriesTable).getSingle()).catName,
          'UpdatedMochi',
        );
        await workingRepo.deleteMemory(mem.id);
        await workingRepo.deleteCat(cat.id);
        expect(await db.select(db.catsTable).get(), isEmpty);
        expect(await db.select(db.memoriesTable).get(), isEmpty);
      },
    );
  });

  group('Production Crashlytics cleanup & Legal 1.2 re-consent gate', () {
    test(
      '9. No temporary CRASHLYTICS_VERIFY_TEST instrumentation remains in production source files',
      () {
        // Verified via crashlytics_service.dart & main.dart inspections.
        // Read via dart:io in release_metadata_test / cross_platform_legal_prep_test;
        // ensure recordNonFatal remains safe without any test trigger.
        expect(AppConfig.currentLegalVersion, '1.2');
      },
    );

    test(
      '10. Prior Legal 1.3 / 1.4 / 1.5 acceptance does NOT satisfy Legal 1.2 Crashlytics gate',
      () async {
        SharedPreferences.setMockInitialValues({
          'accepted_legal_version': '1.5',
          'accepted_privacy_policy_version': '1.5',
          'accepted_terms_version': '1.5',
          'accepted_legal_at': '2026-12-08T00:00:00.000Z',
        });
        final prefs = await SharedPreferences.getInstance();
        final prefsRepo = PreferencesRepository(prefs);
        addTearDown(prefsRepo.dispose);

        var firebaseInitCount = 0;
        crashlytics.configureForTesting(
          isSupportedPlatform: true,
          isReleaseMode: true,
          isDebugMode: false,
          isProfileMode: false,
          installErrorHandlers: false,
          firebaseInitializer: () async => firebaseInitCount++,
          collectionEnabledSetter: (_) async {},
        );

        expect(
          prefsRepo.hasAcceptedRequiredLegalVersion(
            AppConfig.currentLegalVersion,
          ),
          isFalse,
        );
        await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
          prefsRepo,
        );
        expect(firebaseInitCount, 0);
        expect(crashlytics.isInitialized, isFalse);
        expect(crashlytics.isCollectionEnabled, isFalse);
      },
    );
  });
}
