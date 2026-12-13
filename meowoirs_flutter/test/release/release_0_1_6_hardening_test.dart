import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/database/meowoirs_database.dart';
import 'package:meowoirs/data/providers/database_provider.dart';
import 'package:meowoirs/data/repositories/drift_meowoirs_repository.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/debug/debug_center_screen.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Release 0.1.6+8 hardening: Debug Center release lock, accurate privacy
/// diagnostics, Reset Onboarding confirmation and release signing fail-fast.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(AdManager.instance.resetForTesting);
  tearDown(() {
    AppConfig.debugBuildOverrideForTesting = null;
    AdManager.instance.resetForTesting();
  });

  Future<PreferencesRepository> pumpDebugCenter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'accepted_legal_version': '1.2',
      'accepted_privacy_policy_version': '1.2',
      'accepted_terms_version': '1.2',
      'accepted_legal_at': '2026-12-09T00:00:00.000Z',
    });
    final prefs = await SharedPreferences.getInstance();
    final prefsRepo = PreferencesRepository(prefs);
    final db = MeowoirsDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftMeowoirsRepository(
      catDao: db.catDao,
      memoryDao: db.memoryDao,
      preferencesRepository: prefsRepo,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          preferencesRepositoryProvider.overrideWithValue(prefsRepo),
          repositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: MeowoirsTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DebugCenterScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return prefsRepo;
  }

  group('Debug Center release lock', () {
    test('1. Gate requires a Debug build AND the config flag', () {
      expect(
        AppConfig.isDebugCenterAccessibleFor(isDebugBuild: false),
        isFalse,
      );
      expect(
        AppConfig.isDebugCenterAccessibleFor(
          isDebugBuild: false,
          panelEnabled: true,
        ),
        isFalse,
      );
      expect(
        AppConfig.isDebugCenterAccessibleFor(
          isDebugBuild: true,
          panelEnabled: false,
        ),
        isFalse,
      );
      expect(
        AppConfig.isDebugCenterAccessibleFor(
          isDebugBuild: true,
          panelEnabled: true,
        ),
        isTrue,
      );
      // Tests run in Debug mode: development access is preserved.
      expect(AppConfig.isDebugCenterAccessible, isTrue);
      AppConfig.debugBuildOverrideForTesting = false;
      expect(AppConfig.isDebugCenterAccessible, isFalse);
    });

    testWidgets(
      '2. DebugCenterScreen renders no diagnostics or controls in Release builds',
      (tester) async {
        AppConfig.debugBuildOverrideForTesting = false;
        await pumpDebugCenter(tester);

        expect(
          find.byKey(const Key('debug_center_unavailable')),
          findsOneWidget,
        );
        expect(find.text('Diagnostic Debug Center'), findsNothing);
        expect(find.text('Reset UMP Consent State'), findsNothing);
        expect(find.text('Clear All Local Data'), findsNothing);
        expect(find.text('DEVELOPER: RESET ONBOARDING'), findsNothing);
      },
    );

    testWidgets(
      '3. DebugCenterScreen remains fully available in Debug builds',
      (tester) async {
        await pumpDebugCenter(tester);
        expect(find.text('Diagnostic Debug Center'), findsOneWidget);
        expect(find.byKey(const Key('debug_center_unavailable')), findsNothing);
        expect(find.text('DEVELOPER: RESET ONBOARDING'), findsOneWidget);
      },
    );
  });

  group('Reset Onboarding confirmation', () {
    testWidgets('4. Cancel keeps onboarding/legal state; confirm resets it', (
      tester,
    ) async {
      final prefsRepo = await pumpDebugCenter(tester);

      await tester.ensureVisible(find.text('DEVELOPER: RESET ONBOARDING'));
      await tester.tap(find.text('DEVELOPER: RESET ONBOARDING'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('debug_reset_onboarding_confirm_dialog')),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(prefsRepo.isOnboardingCompleted(), isTrue);
      expect(prefsRepo.hasAcceptedRequiredLegalVersion('1.2'), isTrue);

      await tester.tap(find.text('DEVELOPER: RESET ONBOARDING'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('debug_reset_onboarding_confirm_button')),
      );
      await tester.pumpAndSettle();
      expect(prefsRepo.isOnboardingCompleted(), isFalse);
    });
  });

  group('Accurate privacy diagnostics', () {
    testWidgets(
      '5. Sections 11 and 16 disclose real network use and photo path references',
      (tester) async {
        await pumpDebugCenter(tester);
        await tester.tap(find.text('11. Privacy & Security Audit'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('16. Production Release Gate'));
        await tester.tap(find.text('16. Production Release Gate'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Zero-Network'), findsNothing);
        expect(find.textContaining('Zero Network'), findsNothing);
        expect(find.textContaining('App sandboxed directory'), findsNothing);
        expect(find.textContaining('Zero PII'), findsNothing);

        expect(
          find.textContaining('Google AdMob, Google UMP, Firebase Crashlytics'),
          findsOneWidget,
        );
        expect(find.textContaining('meowoirs_photos/'), findsOneWidget);
        expect(
          find.textContaining('photos are never uploaded'),
          findsOneWidget,
        );
        expect(
          find.textContaining('network only for AdMob, UMP, Crashlytics'),
          findsOneWidget,
        );
        expect(find.textContaining('Release-Locked'), findsOneWidget);
      },
    );
  });

  group('Release signing fail-fast (static configuration guard)', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();

    test('6. Release build type never falls back to debug signing', () {
      final releaseBlock = RegExp(
        r'buildTypes\s*\{\s*release\s*\{(.*?)\n        \}',
        dotAll: true,
      ).firstMatch(gradle);
      expect(releaseBlock, isNotNull);
      expect(releaseBlock!.group(1), isNot(contains('getByName("debug")')));
      expect(gradle, isNot(contains('signingConfigs.getByName("debug")')));
    });

    test(
      '7. Release variant aborts with a clear error when signing is missing',
      () {
        expect(gradle, contains('preReleaseBuild'));
        expect(gradle, contains('throw GradleException('));
        expect(gradle, contains('will not fall back to debug signing'));
        expect(gradle, contains('applicationId = "com.limanex.meowoirs"'));
      },
    );
  });
}
