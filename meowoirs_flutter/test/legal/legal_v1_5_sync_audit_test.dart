import 'dart:convert';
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
import 'package:meowoirs/features/legal/legal_document.dart';
import 'package:meowoirs/features/settings/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Legal v1.5 Synchronization & Canonical Assets Audit', () {
    const assetDocuments = [
      LegalDocument.privacyPolicy,
      LegalDocument.termsOfService,
      LegalDocument.gdprNotice,
      LegalDocument.dataDeletion,
      LegalDocument.thirdPartyServices,
      LegalDocument.advertisingAndConsent,
      LegalDocument.legalDisclaimer,
      LegalDocument.kvkkNotice,
    ];

    final bannedTechnicalPatterns = <RegExp>[
      RegExp(r'\.txt\b', caseSensitive: false),
      RegExp(r'SharedPreferences'),
      RegExp(r'FirebaseInitProvider'),
      RegExp(r'diagnostics_consent_enabled'),
      RegExp(r'legal_consent_history'),
      RegExp(r'meowoirs_database'),
      RegExp(r'meowoirs_photos'),
      RegExp(r'data_extraction_rules'),
      RegExp(r'allowBackup'),
      RegExp(r'fullBackupContent'),
      RegExp(r'SanitizedCrashException'),
      RegExp(r'LocalDatabaseException'),
      RegExp(r'key_launch_count'),
      RegExp(r'key_current_threshold'),
      RegExp(r'key_total_launches'),
      RegExp(r'purchases_flutter'),
      RegExp(r'canRequestAds'),
      RegExp(r'setCrashlyticsCollectionEnabled'),
      RegExp(r'deleteUnsentReports'),
      RegExp(r'firebase_data_collection_default_enabled'),
      RegExp(r'firebase_crashlytics_collection_enabled'),
      RegExp(r'FirebaseCrashlyticsCollectionEnabled'),
      RegExp(r'NSUserTrackingUsageDescription'),
      RegExp(r'NSPrivacyTracking'),
      RegExp(r'NSPhotoLibraryUsageDescription'),
      RegExp(r'requestConsentInfoUpdate'),
      RegExp(r'Room SQLite'),
    ];

    test(
      '1. All 8 canonical assets/legal/*.txt files load cleanly, declare v1.2 / 9 December 2026 (9 Aralık 2026 for KVKK), and match root legal/ byte-for-byte',
      () {
        expect(AppConfig.currentLegalVersion, '1.2');
        expect(AppConfig.currentLegalEffectiveDate, '9 December 2026');
        expect(LegalDocument.values.length, 8);
        expect(LegalDocument.userFacing.length, 7);
        expect(LegalDocument.hasCompleteBundledDocumentSet, isTrue);

        for (final doc in assetDocuments) {
          final assetFile = File(doc.assetPath);
          expect(
            assetFile.existsSync(),
            isTrue,
            reason: 'Missing bundled asset: ${doc.assetPath}',
          );
          final assetText = assetFile.readAsStringSync();
          expect(assetText, contains('1.2'), reason: doc.assetPath);
          expect(
            assetText,
            contains(
              doc == LegalDocument.kvkkNotice
                  ? '9 Aralık 2026'
                  : '9 December 2026',
            ),
            reason: doc.assetPath,
          );

          final filename = doc.assetPath.split('/').last;
          final rootCopy = File('../legal/$filename');
          expect(
            rootCopy.existsSync(),
            isTrue,
            reason: 'Missing synced root copy: ../legal/$filename',
          );
          expect(
            rootCopy.readAsStringSync(),
            equals(assetText),
            reason:
                '../legal/$filename drifted from canonical ${doc.assetPath}',
          );
        }
      },
    );

    test(
      '2. Privacy, Terms, GDPR, KVKK, and Disclaimer LegalDocument URLs resolve to their dedicated public pages',
      () {
        expect(
          AppConfig.privacyPolicyUrl,
          'https://limanexstudio.com/privacy/meowoirs',
        );
        expect(
          AppConfig.termsOfServiceUrl,
          'https://limanexstudio.com/terms/meowoirs',
        );
        expect(
          AppConfig.gdprNoticeUrl,
          'https://limanexstudio.com/gdpr/meowoirs',
        );
        expect(
          AppConfig.disclaimerUrl,
          'https://limanexstudio.com/disclaimer/meowoirs',
        );
        expect(
          AppConfig.kvkkNoticeUrl,
          'https://limanexstudio.com/kvkk/meowoirs',
        );

        expect(
          LegalDocument.privacyPolicy.webUrl,
          'https://limanexstudio.com/privacy/meowoirs',
        );
        expect(
          LegalDocument.termsOfService.webUrl,
          'https://limanexstudio.com/terms/meowoirs',
        );
        expect(
          LegalDocument.gdprNotice.webUrl,
          'https://limanexstudio.com/gdpr/meowoirs',
        );
        expect(
          LegalDocument.legalDisclaimer.webUrl,
          'https://limanexstudio.com/disclaimer/meowoirs',
        );
        expect(
          LegalDocument.kvkkNotice.webUrl,
          'https://limanexstudio.com/kvkk/meowoirs',
        );
      },
    );

    test(
      '3. Website legal pages (including GDPR & KVKK), LegalCenterPage, MeowoirsPage, HomePage, AppsPage, SupportPage, studioData, sitemap.xml, and postbuild are synchronized to v1.2',
      () {
        const websiteRoot = r'C:\Users\olum3\OneDrive\Masaüstü\website';
        if (!Directory(websiteRoot).existsSync()) {
          return;
        }

        final webPages = <({String path, String date, String version})>[
          (
            path: '$websiteRoot/privacy/meowoirs.html',
            date: '9 December 2026',
            version: 'Legal Version: 1.2',
          ),
          (
            path: '$websiteRoot/gdpr/meowoirs.html',
            date: '9 December 2026',
            version: 'Legal Version: 1.2',
          ),
          (
            path: '$websiteRoot/terms/meowoirs.html',
            date: '9 December 2026',
            version: 'Legal Version: 1.2',
          ),
          (
            path: '$websiteRoot/disclaimer/meowoirs.html',
            date: '9 December 2026',
            version: 'Legal Version: 1.2',
          ),
          (
            path: '$websiteRoot/kvkk/meowoirs.html',
            date: '9 Aralık 2026',
            version: 'Yasal Sürüm: 1.2',
          ),
        ];

        for (final page in webPages) {
          final file = File(page.path);
          expect(file.existsSync(), isTrue, reason: 'Missing ${page.path}');
          final content = file.readAsStringSync();
          expect(content, contains(page.version), reason: page.path);
          expect(content, contains(page.date), reason: page.path);
          expect(
            content,
            contains('href="/kvkk/meowoirs"'),
            reason: '${page.path} must link to /kvkk/meowoirs',
          );
          expect(
            content,
            contains('href="/gdpr/meowoirs"'),
            reason: '${page.path} must link to /gdpr/meowoirs',
          );
          expect(
            content,
            isNot(contains('Legal Version: 1.4')),
            reason: page.path,
          );
          expect(
            content,
            isNot(contains('Legal Version: 1.5')),
            reason: page.path,
          );
          expect(
            content,
            isNot(contains('Yasal Sürüm: 1.5')),
            reason: page.path,
          );
        }

        // User-facing KVKK checks (no raw code identifiers)
        final kvkkHtml = File(
          '$websiteRoot/kvkk/meowoirs.html',
        ).readAsStringSync();
        expect(kvkkHtml, contains('<html lang="tr">'));
        expect(kvkkHtml, contains('limanexsoftware@outlook.com'));
        expect(kvkkHtml, contains('isteğe bağlı'));
        expect(kvkkHtml, contains('varsayılan kapalı'));
        expect(
          kvkkHtml,
          contains(
            'otomatik Firebase başlangıcı ve varsayılan veri toplama kapalıdır',
          ),
        );
        expect(kvkkHtml, contains('anonimlik garantisi verilmez'));

        // User-facing GDPR page checks
        final gdprHtml = File(
          '$websiteRoot/gdpr/meowoirs.html',
        ).readAsStringSync();
        expect(gdprHtml, contains('<html lang="en">'));
        expect(gdprHtml, contains('GDPR Privacy Notice — MEOWOIRS'));
        expect(gdprHtml, contains('Article 3'));
        expect(gdprHtml, contains('Article 9'));
        expect(gdprHtml, contains('Chapter V'));
        expect(gdprHtml, contains('limanexsoftware@outlook.com'));
        expect(gdprHtml, contains(r'$4.99'));
        expect(gdprHtml, contains('3-day'));
        expect(gdprHtml, contains(r'$13.50'));
        expect(gdprHtml, contains(r'$26.00'));
        expect(gdprHtml, contains('upcoming Premium features'));
        expect(
          gdprHtml,
          contains('does not certify full regulatory compliance'),
        );

        final termsHtml = File(
          '$websiteRoot/terms/meowoirs.html',
        ).readAsStringSync();
        expect(termsHtml, contains('Memory Collage'));

        final legalCenter = File(
          '$websiteRoot/src/pages/LegalCenterPage.tsx',
        ).readAsStringSync();
        expect(legalCenter, contains('v1.2 · Dec 2026'));
        expect(legalCenter, isNot(contains('v1.5 · Dec 2026')));
        expect(legalCenter, contains('href="/privacy/meowoirs"'));
        expect(legalCenter, contains('href="/gdpr/meowoirs"'));
        expect(legalCenter, contains('href="/terms/meowoirs"'));
        expect(legalCenter, contains('href="/disclaimer/meowoirs"'));
        expect(legalCenter, contains('href="/kvkk/meowoirs"'));

        final meowoirsPage = File(
          '$websiteRoot/src/pages/MeowoirsPage.tsx',
        ).readAsStringSync();
        expect(meowoirsPage, isNot(contains('Room SQLite')));
        expect(meowoirsPage, isNot(contains('Offline SQLite')));
        expect(meowoirsPage, contains('href="/gdpr/meowoirs"'));
        expect(meowoirsPage, contains('href="/kvkk/meowoirs"'));

        for (final marketingPath in [
          '$websiteRoot/src/pages/AppsPage.tsx',
          '$websiteRoot/src/pages/HomePage.tsx',
          '$websiteRoot/src/pages/SupportPage.tsx',
        ]) {
          final content = File(marketingPath).readAsStringSync();
          expect(
            content,
            isNot(contains('Room SQLite')),
            reason: marketingPath,
          );
          expect(
            content,
            isNot(contains('Offline SQLite')),
            reason: marketingPath,
          );
        }

        for (final marketingPath in [
          '$websiteRoot/src/pages/AppsPage.tsx',
          '$websiteRoot/src/pages/HomePage.tsx',
          '$websiteRoot/src/pages/SupportPage.tsx',
        ]) {
          final content = File(marketingPath).readAsStringSync();
          expect(
            content,
            isNot(contains('Room SQLite')),
            reason: marketingPath,
          );
          expect(
            content,
            isNot(contains('Offline SQLite')),
            reason: marketingPath,
          );
        }

        final studioData = File(
          '$websiteRoot/src/data/studioData.ts',
        ).readAsStringSync();
        expect(studioData, isNot(contains('Room SQLite')));
        expect(studioData, contains("href: '/gdpr/meowoirs'"));
        expect(studioData, contains("href: '/kvkk/meowoirs'"));

        final sitemap = File(
          '$websiteRoot/public/sitemap.xml',
        ).readAsStringSync();
        expect(
          sitemap,
          contains('<loc>https://limanexstudio.com/gdpr/meowoirs</loc>'),
        );
        expect(
          sitemap,
          contains('<loc>https://limanexstudio.com/kvkk/meowoirs</loc>'),
        );
        expect(sitemap, contains('<lastmod>2026-12-09</lastmod>'));
        expect(sitemap, isNot(contains('<lastmod>2026-12-08</lastmod>')));

        final postbuild = File(
          '$websiteRoot/scripts/postbuild.mjs',
        ).readAsStringSync();
        expect(postbuild, contains("'kvkk/meowoirs.html'"));
        expect(postbuild, contains("'gdpr/meowoirs.html'"));
      },
    );

    test(
      '4. Displayed Flutter legal TXT assets and website legal HTML pages contain zero raw filenames or internal technical identifiers',
      () {
        for (final doc in assetDocuments) {
          final text = File(doc.assetPath).readAsStringSync();
          for (final pattern in bannedTechnicalPatterns) {
            expect(
              pattern.hasMatch(text),
              isFalse,
              reason: '${doc.assetPath} exposed technical pattern $pattern',
            );
          }
        }

        const websiteRoot = r'C:\Users\olum3\OneDrive\Masaüstü\website';
        if (Directory(websiteRoot).existsSync()) {
          for (final rel in [
            'privacy/meowoirs.html',
            'gdpr/meowoirs.html',
            'kvkk/meowoirs.html',
            'terms/meowoirs.html',
            'disclaimer/meowoirs.html',
          ]) {
            final html = File('$websiteRoot/$rel').readAsStringSync();
            for (final pattern in bannedTechnicalPatterns) {
              expect(
                pattern.hasMatch(html),
                isFalse,
                reason: '$rel exposed technical pattern $pattern',
              );
            }
          }
        }
      },
    );

    test(
      '5. Key legal and product facts match implementation across app Privacy/Terms/GDPR/KVKK and website disclosures',
      () {
        final privacyText = File(
          LegalDocument.privacyPolicy.assetPath,
        ).readAsStringSync();
        final termsText = File(
          LegalDocument.termsOfService.assetPath,
        ).readAsStringSync();
        final gdprText = File(
          LegalDocument.gdprNotice.assetPath,
        ).readAsStringSync();
        final kvkkText = File(
          LegalDocument.kvkkNotice.assetPath,
        ).readAsStringSync();

        for (final doc in [privacyText, termsText, gdprText, kvkkText]) {
          expect(doc, contains('limanexsoftware@outlook.com'));
          expect(doc, contains('1.2'));
          expect(doc, contains('RevenueCat'));
          expect(doc, contains('AdMob'));
          expect(doc, contains('UMP'));
          expect(doc, contains('Firebase Crashlytics'));
        }

        // Cross-links between global/GDPR and Türkiye KVKK notices
        expect(
          privacyText,
          contains('https://limanexstudio.com/gdpr/meowoirs'),
        );
        expect(
          privacyText,
          contains('https://limanexstudio.com/kvkk/meowoirs'),
        );
        expect(gdprText, contains('https://limanexstudio.com/kvkk/meowoirs'));
        expect(kvkkText, contains('https://limanexstudio.com/gdpr/meowoirs'));

        // Subscription & upcoming Premium feature facts match website Terms/GDPR
        expect(termsText, contains(r'$4.99'));
        expect(termsText, contains('3-day free trial'));
        expect(termsText, contains(r'$13.50'));
        expect(termsText, contains(r'$26.00'));
        expect(termsText, contains('Memory Collage'));
        expect(gdprText, contains(r'$4.99'));
        expect(gdprText, contains('3-day free trial'));
        expect(gdprText, contains(r'$13.50'));
        expect(gdprText, contains(r'$26.00'));
        expect(gdprText, contains('Memory Collage'));
      },
    );

    test(
      '6. All 10 ARB files use cautious diagnostics wording with zero anonymity claims and include legalTitleGdprNotice',
      () {
        const arbLocales = [
          'en',
          'tr',
          'de',
          'es',
          'fr',
          'it',
          'ja',
          'nl',
          'pl',
          'pt',
        ];
        final forbiddenAnonPatterns = [
          RegExp(r'\banonim', caseSensitive: false),
          RegExp(r'\banonymous', caseSensitive: false),
          RegExp(r'\banonym', caseSensitive: false),
          RegExp(r'\banónim', caseSensitive: false),
          RegExp(r'\banônim', caseSensitive: false),
          RegExp(r'匿名'),
        ];

        for (final locale in arbLocales) {
          final map =
              jsonDecode(
                    File(
                      'lib/core/localization/app_$locale.arb',
                    ).readAsStringSync(),
                  )
                  as Map<String, dynamic>;
          final checkbox = map['diagnosticsConsentCheckbox'] as String;
          final toggleTitle = map['settingsDiagnosticsToggleTitle'] as String;
          final toggleDesc =
              map['settingsDiagnosticsToggleDescription'] as String;
          final gdprTitle = map['legalTitleGdprNotice'] as String?;

          expect(checkbox.trim(), isNotEmpty);
          expect(toggleTitle.trim(), isNotEmpty);
          expect(toggleDesc.trim(), isNotEmpty);
          expect(
            gdprTitle?.trim(),
            isNotEmpty,
            reason: '$locale missing legalTitleGdprNotice',
          );

          for (final pattern in forbiddenAnonPatterns) {
            expect(
              pattern.hasMatch(checkbox),
              isFalse,
              reason: '$locale diagnosticsConsentCheckbox matched $pattern',
            );
            expect(
              pattern.hasMatch(toggleTitle),
              isFalse,
              reason: '$locale settingsDiagnosticsToggleTitle matched $pattern',
            );
          }
        }
      },
    );

    testWidgets(
      '7. SettingsScreen Legal section lists all expected documents (including GDPR and KVKK) and cautious diagnostics switch',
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
        expect(find.byKey(const Key('settings_open_gdpr')), findsOneWidget);
        expect(
          find.text('GDPR Gizlilik Bildirimi (AB / AEA / BK)'),
          findsOneWidget,
        );
        expect(find.text('Yasal Uyarı'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byKey(const Key('settings_open_kvkk')),
          200,
        );
        expect(find.text('KVKK Aydınlatma Metni'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('İsteğe Bağlı Teknik Hata ve Çökme Raporları'),
          200,
        );
        expect(find.text('Tanılama ve Çökme Raporları'), findsOneWidget);
        expect(
          find.text('İsteğe Bağlı Teknik Hata ve Çökme Raporları'),
          findsOneWidget,
        );
      },
    );

    test(
      '8. Switching to approved v1.2 from prior versions (e.g. 1.1 or 1.5) requires re-consent, preserves historical acceptance records, and keeps diagnostics false',
      () async {
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'accepted_legal_version': '1.5',
          'accepted_privacy_policy_version': '1.5',
          'accepted_terms_version': '1.5',
          'accepted_legal_at': '2026-12-08T18:00:00.000Z',
        });
        final prefs = await SharedPreferences.getInstance();
        final repo = PreferencesRepository(prefs);
        addTearDown(repo.dispose);

        expect(repo.hasAcceptedRequiredLegalVersion('1.2'), isFalse);
        expect(repo.isDiagnosticsConsentEnabled(), isFalse);

        await repo.acceptLegalConsent(
          version: '1.2',
          acceptedAt: DateTime.utc(2026, 12, 9, 12, 0, 0),
        );
        expect(repo.hasAcceptedRequiredLegalVersion('1.2'), isTrue);
        expect(repo.isDiagnosticsConsentEnabled(), isFalse);
        expect(
          repo.getLegalConsentHistory(),
          contains('1.5|2026-12-08T18:00:00.000Z'),
        );
      },
    );

    test(
      '9. Legal liability protection clauses (Limitation of Liability, User Responsibility, Third-Party Services, Indemnification) preserve Turkish/EU mandatory consumer rights across app and website',
      () {
        const websiteRoot = r'C:\Users\olum3\OneDrive\Masaüstü\website';
        final hasWebsite = Directory(websiteRoot).existsSync();

        final tosTxt = File(
          LegalDocument.termsOfService.assetPath,
        ).readAsStringSync();
        final privacyTxt = File(
          LegalDocument.privacyPolicy.assetPath,
        ).readAsStringSync();
        final disclaimerTxt = File(
          LegalDocument.legalDisclaimer.assetPath,
        ).readAsStringSync();

        final tosSources = <String>[
          tosTxt,
          if (hasWebsite)
            File('$websiteRoot/terms/meowoirs.html').readAsStringSync(),
        ];
        for (final doc in tosSources) {
          final lower = doc.toLowerCase();
          expect(doc, contains('1.2'));
          expect(doc, contains('9 December 2026'));
          expect(lower, contains('user responsibility'));
          expect(lower, contains('third-party services'));
          expect(lower, contains('limitation of liability'));
          expect(lower, contains('indemnification'));
          expect(doc, contains('Law No. 6502'));
          expect(doc, contains('Law No. 6098'));
          expect(doc, contains('Directive 93/13/EEC'));
          expect(doc, contains('Directive (EU) 2019/770'));
          expect(doc, contains('intentional misconduct'));
          expect(doc, contains('gross negligence'));
          expect(doc, contains('death or personal injury'));
          expect(doc, contains('does not apply to consumers'));
          expect(doc, contains('Subject to Legal Review'));
        }

        final privacySources = <String>[
          privacyTxt,
          if (hasWebsite)
            File('$websiteRoot/privacy/meowoirs.html').readAsStringSync(),
        ];
        for (final doc in privacySources) {
          expect(doc, contains('1.2'));
          expect(doc, contains('9 December 2026'));
          expect(doc, contains('proportionate indemnification'));
          expect(doc, contains('limitation of liability'));
          expect(
            doc,
            contains("outside the Publisher's direct operational control"),
          );
        }

        final disclaimerSources = <String>[
          disclaimerTxt,
          if (hasWebsite)
            File('$websiteRoot/disclaimer/meowoirs.html').readAsStringSync(),
        ];
        for (final doc in disclaimerSources) {
          final lower = doc.toLowerCase();
          expect(doc, contains('1.2'));
          expect(doc, contains('9 December 2026'));
          expect(lower, contains('user responsibility'));
          expect(lower, contains('third-party services'));
          expect(lower, contains('limitation of liability'));
          expect(doc, contains('Law No. 6502'));
          expect(doc, contains('Law No. 6098'));
          expect(doc, contains('no claim of immunity'));
        }
      },
    );
  });
}
