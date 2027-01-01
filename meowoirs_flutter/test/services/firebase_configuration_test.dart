import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/main.dart' as app_entry;
import 'package:meowoirs/services/crashlytics/crashlytics_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PHASE 16.5 — FIREBASE & GOOGLE SERVICES CONFIGURATION SUITE (TD-07)', () {
    const expectedApplicationId = 'com.limanex.meowoirs';
    const expectedProjectId = 'meowoirs';
    const expectedProjectNumber = '327952023374';

    late FlutterExceptionHandler? savedFlutterOnError;
    late bool Function(Object, StackTrace)? savedPlatformOnError;

    setUp(() {
      CrashlyticsService.instance.resetForTesting();
      savedFlutterOnError = FlutterError.onError;
      savedPlatformOnError = PlatformDispatcher.instance.onError;
    });

    tearDown(() {
      FlutterError.onError = savedFlutterOnError;
      PlatformDispatcher.instance.onError = savedPlatformOnError;
      CrashlyticsService.instance.resetForTesting();
    });

    test(
      '1. .gitignore keeps private Firebase platform config files out of Git',
      () {
        final gitignore = File('.gitignore');
        expect(gitignore.existsSync(), isTrue);

        final content = gitignore.readAsStringSync();
        expect(content.contains('/android/app/google-services.json'), isTrue);
        expect(
          content.contains('/ios/Runner/GoogleService-Info.plist'),
          isTrue,
        );
      },
    );

    test(
      '2. android/app/google-services.json is optional locally; validates structure if present',
      () {
        final file = File('android/app/google-services.json');
        if (!file.existsSync()) {
          // Intentionally absent in clean checkouts / CI until supplied locally
          // or injected securely via CI secrets.
          expect(file.existsSync(), isFalse);
          return;
        }

        final decoded = jsonDecode(file.readAsStringSync());
        expect(decoded, isA<Map<String, dynamic>>());
        final json = decoded as Map<String, dynamic>;

        final projectInfo = json['project_info'] as Map<String, dynamic>?;
        expect(projectInfo, isNotNull);
        expect(projectInfo!['project_id'], equals(expectedProjectId));
        expect(projectInfo['project_number'], equals(expectedProjectNumber));

        final clients = json['client'] as List<dynamic>?;
        expect(clients, isNotNull);
        expect(clients, isNotEmpty);

        final firstClient = clients!.first as Map<String, dynamic>;
        final clientInfo = firstClient['client_info'] as Map<String, dynamic>?;
        final androidClientInfo =
            clientInfo?['android_client_info'] as Map<String, dynamic>?;
        expect(
          androidClientInfo?['package_name'],
          equals(expectedApplicationId),
        );
      },
    );

    test(
      '3. iOS Info.plist, xcconfig, and pbxproj enforce consent-gated Firebase and optional plist bundling',
      () {
        final infoPlist = File('ios/Runner/Info.plist');
        expect(infoPlist.existsSync(), isTrue);
        final infoContent = infoPlist.readAsStringSync();
        expect(
          RegExp(
            r'<key>FirebaseDataCollectionDefaultEnabled</key>\s*<false\s*/>',
            multiLine: true,
          ).hasMatch(infoContent),
          isTrue,
        );
        expect(
          RegExp(
            r'<key>FirebaseCrashlyticsCollectionEnabled</key>\s*<false\s*/>',
            multiLine: true,
          ).hasMatch(infoContent),
          isTrue,
        );
        expect(
          RegExp(
            r'<key>ITSAppUsesNonExemptEncryption</key>\s*<false\s*/>',
            multiLine: true,
          ).hasMatch(infoContent),
          isTrue,
        );

        final debugXcconfig = File('ios/Flutter/Debug.xcconfig').readAsStringSync();
        final releaseXcconfig = File(
          'ios/Flutter/Release.xcconfig',
        ).readAsStringSync();
        expect(
          debugXcconfig.contains(
            '#include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.debug.xcconfig"',
          ),
          isTrue,
        );
        expect(
          releaseXcconfig.contains(
            '#include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.release.xcconfig"',
          ),
          isTrue,
        );

        final pbxproj = File(
          'ios/Runner.xcodeproj/project.pbxproj',
        ).readAsStringSync();
        // Privacy remediation: the iOS bundle must NEVER carry
        // GoogleService-Info.plist — a bundled plist would make the
        // FlutterFire firebase_core plugin call FirebaseApp.configure()
        // during plugin registration, before Dart main() and before user
        // consent. Firebase options are generated at CI build time into the
        // committed placeholder lib/services/crashlytics/firebase_ios_options.dart (iOS CI
        // overwrites it with real values after tests) and
        // consumed strictly after consent.
        expect(
          pbxproj.contains('Copy Optional GoogleService-Info.plist'),
          isFalse,
          reason: 'plist copy build phase must stay removed',
        );
        expect(
          pbxproj.contains('GoogleService-Info.plist'),
          isFalse,
          reason: 'the Runner target must not reference the plist at all',
        );

        // A developer-local plist file may exist untracked on disk (never
        // bundled, never committed) — when present it must still match the
        // registered application id.
        final iosFirebase = File('ios/Runner/GoogleService-Info.plist');
        if (!iosFirebase.existsSync()) {
          expect(iosFirebase.existsSync(), isFalse);
          return;
        }

        final iosFirebaseContent = iosFirebase.readAsStringSync();
        expect(iosFirebaseContent.contains(expectedApplicationId), isTrue);
      },
    );

    test(
      '4. Missing Firebase configuration never crashes startup and keeps Firebase/Crashlytics disabled',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final prefsRepo = PreferencesRepository(prefs);
        addTearDown(prefsRepo.dispose);

        await prefsRepo.acceptLegalConsent(
          version: AppConfig.currentLegalVersion,
          acceptedAt: DateTime.utc(2026, 12, 9),
        );
        await prefsRepo.setDiagnosticsConsentEnabled(true);

        var recorderCalls = 0;
        CrashlyticsService.instance.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          isProfileMode: false,
          isReleaseMode: true,
          installErrorHandlers: true,
          firebaseInitializer: () async {
            throw StateError('Missing local Firebase configuration');
          },
          collectionEnabledSetter: (_) async {
            fail('Collection must not be enabled when Firebase config fails');
          },
          errorRecorder:
              (exception, stack, {reason, required fatal}) async {
                recorderCalls++;
              },
        );

        await app_entry.initializeStartupCrashlyticsIfLegallyConsented(
          prefsRepo,
        );

        expect(CrashlyticsService.instance.isFirebaseInitialized, isFalse);
        expect(CrashlyticsService.instance.isInitialized, isFalse);
        expect(CrashlyticsService.instance.isCollectionEnabled, isFalse);
        expect(
          CrashlyticsService.instance.areGlobalErrorHandlersInstalled,
          isFalse,
        );
        expect(identical(FlutterError.onError, savedFlutterOnError), isTrue);
        expect(
          identical(
            PlatformDispatcher.instance.onError,
            savedPlatformOnError,
          ),
          isTrue,
        );

        await CrashlyticsService.instance.recordNonFatal(
          StateError('Simulated error without Firebase config'),
          StackTrace.current,
          reason: 'Startup safety verification',
        );
        expect(recorderCalls, 0);
      },
    );

    test(
      '5. AndroidManifest removes FirebaseInitProvider and disables default Firebase collection',
      () {
        final manifest = File('android/app/src/main/AndroidManifest.xml');
        expect(manifest.existsSync(), isTrue);
        final content = manifest.readAsStringSync();

        expect(
          RegExp(
            r'<meta-data\s+android:name="firebase_data_collection_default_enabled"\s+android:value="false"\s*/>',
            multiLine: true,
          ).hasMatch(content),
          isTrue,
        );
        expect(
          RegExp(
            r'<meta-data\s+android:name="firebase_crashlytics_collection_enabled"\s+android:value="false"\s*/>',
            multiLine: true,
          ).hasMatch(content),
          isTrue,
        );
        expect(
          RegExp(
            r'<provider\s+android:name="com\.google\.firebase\.provider\.FirebaseInitProvider"\s+android:authorities="\$\{applicationId\}\.firebaseinitprovider"\s+tools:node="remove"\s*/>',
            multiLine: true,
          ).hasMatch(content),
          isTrue,
        );
      },
    );

    test(
      '6. android/app/build.gradle.kts configures applicationId = "com.limanex.meowoirs"',
      () {
        final file = File('android/app/build.gradle.kts');
        expect(file.existsSync(), isTrue);

        final content = file.readAsStringSync();
        expect(
          content.contains('applicationId = "com.limanex.meowoirs"'),
          isTrue,
          reason: 'Android applicationId must be com.limanex.meowoirs',
        );
        expect(
          content.contains('namespace = "com.limanex.meowoirs"'),
          isTrue,
          reason: 'Android namespace must be com.limanex.meowoirs',
        );
      },
    );

    test(
      '7. android/settings.gradle.kts and app/build.gradle.kts apply Google Services and Crashlytics plugins',
      () {
        final settingsFile = File('android/settings.gradle.kts');
        expect(settingsFile.existsSync(), isTrue);
        final settingsContent = settingsFile.readAsStringSync();
        expect(
          settingsContent.contains('com.google.gms.google-services'),
          isTrue,
        );
        expect(
          settingsContent.contains('com.google.firebase.crashlytics'),
          isTrue,
        );

        final appGradleFile = File('android/app/build.gradle.kts');
        expect(appGradleFile.existsSync(), isTrue);
        final appGradleContent = appGradleFile.readAsStringSync();
        expect(
          appGradleContent.contains('id("com.google.gms.google-services")'),
          isTrue,
        );
        expect(
          appGradleContent.contains('id("com.google.firebase.crashlytics")'),
          isTrue,
        );
      },
    );

    test(
      '8. android/app/build.gradle.kts specifies compileSdk 36, minSdk 26, targetSdk 36',
      () {
        final appGradleFile = File('android/app/build.gradle.kts');
        expect(appGradleFile.existsSync(), isTrue);
        final content = appGradleFile.readAsStringSync();
        expect(content.contains('compileSdk = 36'), isTrue);
        expect(content.contains('minSdk = 26'), isTrue);
        expect(content.contains('targetSdk = 36'), isTrue);
      },
    );
  });
}
