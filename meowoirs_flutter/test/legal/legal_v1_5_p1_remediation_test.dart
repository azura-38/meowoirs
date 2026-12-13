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
import 'package:meowoirs/features/legal/legal_document.dart';
import 'package:meowoirs/features/legal/legal_document_viewer.dart';
import 'package:meowoirs/features/settings/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Görev 14 — Legal v1.5 P1 Remediation Tests', () {
    test(
      '1. pubspec.yaml explicitly bundles all 8 canonical TXT files and excludes README.txt',
      () {
        final pubspecText = File('pubspec.yaml').readAsStringSync();
        expect(pubspecText, isNot(contains('- assets/legal/\n')));
        expect(pubspecText, isNot(contains('- assets/legal/\r\n')));
        expect(pubspecText, isNot(contains('assets/legal/README.txt')));

        for (final doc in LegalDocument.values) {
          expect(
            pubspecText,
            contains('- ${doc.assetPath}'),
            reason: 'pubspec.yaml must explicitly list ${doc.assetPath}',
          );
        }

        final readme = File('assets/legal/README.txt').readAsStringSync();
        expect(readme, contains('LEGAL v1.2'));
        expect(readme, contains('9 December 2026'));
        expect(readme, contains('excluded from pubspec.yaml'));
        expect(readme, isNot(contains('LEGAL v1.5')));
        expect(readme, isNot(contains('LEGAL v1.4')));

        // Verify runtime lib/ code has zero references to assets/legal/README.txt.
        final libDartFiles = Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'));
        for (final file in libDartFiles) {
          expect(
            file.readAsStringSync(),
            isNot(contains('assets/legal/README.txt')),
            reason: '${file.path} should not depend on README.txt',
          );
        }
        expect(
          LegalDocument.values.every((d) => !d.assetPath.contains('README')),
          isTrue,
        );
      },
    );

    test(
      '2. LegalDocument counts, settings helpers, webUrls, and completeness validator match all 8 documents',
      () {
        expect(LegalDocument.values.length, 8);
        expect(LegalDocument.expectedBundledDocuments.length, 8);
        expect(LegalDocument.hasCompleteBundledDocumentSet, isTrue);
        expect(LegalDocument.userFacing.length, 7);
        expect(LegalDocument.forSettings(includeKvkk: false).length, 7);
        expect(LegalDocument.forSettings(includeKvkk: true).length, 8);

        expect(LegalDocument.gdprNotice.webUrl, AppConfig.gdprNoticeUrl);
        expect(
          LegalDocument.thirdPartyServices.webUrl,
          AppConfig.privacyPolicyUrl,
        );
        expect(LegalDocument.dataDeletion.webUrl, AppConfig.privacyPolicyUrl);
        expect(
          LegalDocument.advertisingAndConsent.webUrl,
          AppConfig.privacyPolicyUrl,
        );
      },
    );

    testWidgets(
      '3. DebugCenterScreen Release Gate verifies 8/8 Legal Documents and previews all 8 documents',
      (tester) async {
        AppConfig.debugBuildOverrideForTesting = true;
        addTearDown(() => AppConfig.debugBuildOverrideForTesting = null);

        tester.view.physicalSize = const Size(1080, 6000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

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

        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            repositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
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

        final enL10n = await AppLocalizations.delegate.load(const Locale('en'));
        await tester.tap(find.text('15. Legal & Compliance'));
        await tester.pumpAndSettle();
        for (final doc in LegalDocument.values) {
          expect(
            find.text(doc.localizedTitle(enL10n)),
            findsOneWidget,
            reason: 'Section 15 must preview ${doc.name}',
          );
        }

        await tester.tap(find.text('16. Production Release Gate'));
        await tester.pumpAndSettle();
        expect(
          find.text('4. Legal Documents Bundled (8/8 assets declared)'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '4. SettingsScreen exposes all 7 global + conditional KVKK legal documents and opens viewer for GDPR and supplementary docs',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': '1.2',
          'accepted_privacy_policy_version': '1.2',
          'accepted_terms_version': '1.2',
          'accepted_legal_at': '2026-12-09T00:00:00.000Z',
          'language_code': 'tr',
        });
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

        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            repositoryProvider.overrideWithValue(repo),
            kvkkNoticeVisibleProvider.overrideWithValue(true),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(onBack: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Gizlilik Politikası'), findsOneWidget);
        expect(find.text('Kullanım Koşulları'), findsOneWidget);
        expect(
          find.text('GDPR Gizlilik Bildirimi (AB / AEA / BK)'),
          findsOneWidget,
        );
        expect(find.text('Yasal Uyarı'), findsOneWidget);
        await tester.ensureVisible(find.byKey(const Key('settings_open_kvkk')));
        expect(find.text('KVKK Aydınlatma Metni'), findsOneWidget);

        for (final key in [
          const Key('settings_open_gdpr'),
          const Key('settings_open_third_party_services'),
          const Key('settings_open_data_deletion'),
          const Key('settings_open_advertising_consent'),
        ]) {
          final row = find.byKey(key);
          await tester.ensureVisible(row);
          await tester.tap(row);
          await tester.pumpAndSettle();
          expect(find.byType(LegalDocumentViewerDialog), findsOneWidget);
          await tester.tap(find.byIcon(Icons.close));
          await tester.pumpAndSettle();
        }
      },
    );

    test(
      '5. Website MeowoirsPage includes GDPR and Turkish KVKK links and postbuild.mjs comment reflects 8 pages',
      () {
        const websiteRoot = r'C:\Users\olum3\OneDrive\Masaüstü\website';
        if (!Directory(websiteRoot).existsSync()) {
          return;
        }
        final meowoirsPage = File(
          '$websiteRoot/src/pages/MeowoirsPage.tsx',
        ).readAsStringSync();
        expect(meowoirsPage, contains('href="/privacy/meowoirs"'));
        expect(meowoirsPage, contains('href="/gdpr/meowoirs"'));
        expect(meowoirsPage, contains('href="/terms/meowoirs"'));
        expect(meowoirsPage, contains('href="/disclaimer/meowoirs"'));
        expect(meowoirsPage, contains('href="/kvkk/meowoirs"'));
        expect(meowoirsPage, contains('Türkçe'));

        final postbuild = File(
          '$websiteRoot/scripts/postbuild.mjs',
        ).readAsStringSync();
        expect(postbuild, contains('Copy the 8 verbatim legal HTML pages'));
        expect(postbuild, isNot(contains('Copy the 7 verbatim')));
        expect(postbuild, isNot(contains('Copy the 6 verbatim')));
      },
    );

    test(
      '6. App Store Privacy Worksheet is updated to Legal v1.2 with provider breakdown and UNKNOWN markers',
      () {
        final worksheet = File(
          '../docs/release/APP_STORE_PRIVACY_WORKSHEET.md',
        ).readAsStringSync();
        expect(worksheet, contains('Legal Version:** `1.2`'));
        expect(worksheet, contains('9 December 2026'));
        expect(worksheet, contains('diagnostics_consent_enabled'));
        expect(worksheet, contains('defaults to `false`'));
        expect(worksheet, contains('Firebase Crashlytics'));
        expect(worksheet, contains('Firebase Installations'));
        expect(worksheet, contains('Google Mobile Ads'));
        expect(worksheet, contains('Google UMP'));
        expect(worksheet, contains('RevenueCat'));
        expect(worksheet, contains('UNKNOWN'));
        expect(worksheet, isNot(contains('Legal Version:** `1.5`')));
      },
    );

    test(
      '7. Stale Legal 1.4 and anonymous diagnostics comments are removed from lib files',
      () {
        for (final path in [
          'lib/main.dart',
          'lib/services/ads/ad_manager.dart',
          'lib/services/crashlytics/crashlytics_service.dart',
          'lib/services/purchases/revenuecat_service.dart',
        ]) {
          final text = File(path).readAsStringSync();
          expect(text, isNot(contains('Legal 1.4')), reason: path);
          expect(text, isNot(contains('Legal Version 1.4')), reason: path);
        }

        final prefsRepo = File(
          'lib/data/repositories/preferences_repository.dart',
        ).readAsStringSync();
        expect(prefsRepo, isNot(contains('optional anonymous')));
      },
    );
  });
}
