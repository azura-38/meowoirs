import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/data/models/legal_consent_record.dart';
import 'package:meowoirs/services/ads/ad_config.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';

void main() {
  group('Cross-Platform AdConfig Separation', () {
    test('Android production IDs remain unchanged and configured', () {
      expect(
        AdConfig.androidProductionAppId,
        'ca-app-pub-5877011177866406~4355156867',
      );
      expect(
        AdConfig.androidProductionBannerId,
        'ca-app-pub-5877011177866406/2930394553',
      );
      expect(
        AdConfig.androidProductionInterstitialId,
        'ca-app-pub-5877011177866406/2195897382',
      );
      expect(
        AdConfig.resolve(
          isRelease: true,
          isProfile: false,
          isIOS: false,
        ).isConfigured,
        isTrue,
      );
      expect(
        AdConfig.resolve(
          isRelease: false,
          isProfile: false,
          isIOS: false,
        ).isConfigured,
        isTrue,
      );
      expect(
        AdConfig.resolve(
          isRelease: false,
          isProfile: true,
          isIOS: false,
        ).isConfigured,
        isTrue,
      );
    });

    test(
      'iOS production IDs are separate, empty until registered, and never reuse Android IDs',
      () {
        expect(AdConfig.iosProductionAppId, isEmpty);
        expect(AdConfig.iosProductionBannerId, isEmpty);
        expect(AdConfig.iosProductionInterstitialId, isEmpty);
        expect(AdConfig.iosBannerAdUnitId, isEmpty);
        expect(AdConfig.iosInterstitialAdUnitId, isEmpty);

        final iosRelease = AdConfig.resolve(
          isRelease: true,
          isProfile: false,
          isIOS: true,
        );
        expect(iosRelease.isTestAds, isFalse);
        expect(iosRelease.environmentName, 'PRODUCTION');
        expect(iosRelease.isConfigured, isFalse);
        expect(
          AdConfig.isConfiguredFor(
            isRelease: true,
            isProfile: false,
            isIOS: true,
          ),
          isFalse,
        );
      },
    );

    test(
      'iOS Debug and Profile builds use Google official iOS test unit IDs',
      () {
        final iosDebug = AdConfig.resolve(
          isRelease: false,
          isProfile: false,
          isIOS: true,
        );
        final iosProfile = AdConfig.resolve(
          isRelease: false,
          isProfile: true,
          isIOS: true,
        );

        for (final config in [iosDebug, iosProfile]) {
          expect(config.isTestAds, isTrue);
          expect(config.environmentName, 'TEST');
          expect(config.appId, 'ca-app-pub-3940256099942544~1458002511');
          expect(
            config.bannerAdUnitId,
            'ca-app-pub-3940256099942544/2934735716',
          );
          expect(
            config.interstitialAdUnitId,
            'ca-app-pub-3940256099942544/4411468910',
          );
          expect(config.isConfigured, isTrue);
        }
      },
    );
  });

  group('AdManager Unconfigured Platform Guard', () {
    setUp(() {
      AdManager.instance.resetForTesting();
    });

    tearDown(() {
      AdManager.instance.resetForTesting();
    });

    test(
      'Skips UMP and MobileAds safely when current platform config is unconfigured',
      () async {
        var umpCalled = false;
        var mobileAdsCalled = false;
        var completedCallback = false;

        AdManager.instance.configureForTesting(
          isSupportedPlatform: true,
          isAdConfigReady: false,
          requestConsentInfoUpdateRunner: (_, __, ___) {
            umpCalled = true;
          },
          mobileAdsInitializer: () async {
            mobileAdsCalled = true;
            throw StateError('Should not initialize MobileAds');
          },
        );

        await AdManager.instance.requestConsentAndInitialize(
          onComplete: () => completedCallback = true,
        );
        await AdManager.instance.initialize();
        AdManager.instance.preloadBanner();
        AdManager.instance.preloadInterstitial();

        expect(completedCallback, isTrue);
        expect(umpCalled, isFalse);
        expect(mobileAdsCalled, isFalse);
        expect(AdManager.instance.isMobileAdsInitialized, isFalse);
        expect(AdManager.instance.bannerNetworkRequestSent, isFalse);
      },
    );
  });

  group('iOS Technical Preparation Static Checks', () {
    test(
      'Info.plist keeps Crashlytics disabled by default, removes Android AdMob ID, and omits ATT',
      () {
        final rawPlist = File('ios/Runner/Info.plist').readAsStringSync();
        final plistWithoutComments = rawPlist.replaceAll(
          RegExp(r'<!--[\s\S]*?-->'),
          '',
        );
        expect(
          RegExp(
            r'<key>FirebaseCrashlyticsCollectionEnabled</key>\s*<false/>',
          ).hasMatch(plistWithoutComments),
          isTrue,
        );
        expect(
          plistWithoutComments,
          contains('NSPhotoLibraryUsageDescription'),
        );
        expect(
          plistWithoutComments,
          isNot(contains('GADApplicationIdentifier')),
        );
        expect(plistWithoutComments, isNot(contains('5877011177866406')));
        expect(
          plistWithoutComments,
          isNot(contains('NSUserTrackingUsageDescription')),
        );
      },
    );

    test('Podfile and PrivacyInfo.xcprivacy exist with required iOS settings', () {
      final podfile = File('ios/Podfile');
      final privacyManifest = File('ios/Runner/PrivacyInfo.xcprivacy');
      final googleServicePlist = File('ios/Runner/GoogleService-Info.plist');

      expect(podfile.existsSync(), isTrue);
      // Aligned to iOS 15.0 because resolved image_picker_ios (0.8.13+16) requires iOS 15.0+.
      expect(podfile.readAsStringSync(), contains("platform :ios, '15.0'"));

      expect(privacyManifest.existsSync(), isTrue);
      final rawManifest = privacyManifest.readAsStringSync();
      final manifestWithoutComments = rawManifest.replaceAll(
        RegExp(r'<!--[\s\S]*?-->'),
        '',
      );
      expect(
        RegExp(
          r'<key>NSPrivacyTracking</key>\s*<false/>',
        ).hasMatch(manifestWithoutComments),
        isTrue,
      );
      expect(
        manifestWithoutComments,
        contains('NSPrivacyAccessedAPICategoryUserDefaults'),
      );
      expect(manifestWithoutComments, contains('CA92.1'));
      expect(
        manifestWithoutComments,
        isNot(contains('NSPrivacyAccessedAPICategoryFileTimestamp')),
      );
      expect(manifestWithoutComments, isNot(contains('C617.1')));

      // Keep GoogleService-Info.plist ignored from Git; when present locally
      // (real Firebase iOS config), verify it targets com.limanex.meowoirs
      // without printing secrets or using placeholder markers.
      final flutterGitignore = File('.gitignore').readAsStringSync();
      expect(
        flutterGitignore,
        contains('/ios/Runner/GoogleService-Info.plist'),
      );
      if (googleServicePlist.existsSync()) {
        final plistContent = googleServicePlist.readAsStringSync();
        expect(plistContent, contains('com.limanex.meowoirs'));
        expect(plistContent, isNot(contains('PLACEHOLDER')));
      }
    });

    test(
      'PrivacyInfo.xcprivacy is wired cleanly into Runner target without duplicates',
      () {
        expect(File('ios/Runner/PrivacyInfo.xcprivacy').existsSync(), isTrue);

        final pbxproj = File(
          'ios/Runner.xcodeproj/project.pbxproj',
        ).readAsStringSync();

        // Verify exactly one PBXFileReference pointing to PrivacyInfo.xcprivacy inside Runner group
        final fileRefMatches = RegExp(
          r'([A-F0-9]{24})\s*/\*\s*PrivacyInfo\.xcprivacy\s*\*/\s*=\s*\{\s*isa\s*=\s*PBXFileReference;\s*lastKnownFileType\s*=\s*text\.xml;\s*path\s*=\s*PrivacyInfo\.xcprivacy;\s*sourceTree\s*=\s*"<group>";\s*\};',
        ).allMatches(pbxproj).toList();
        expect(fileRefMatches, hasLength(1));
        final fileRefId = fileRefMatches.single.group(1)!;

        // Verify exactly one PBXBuildFile referencing that PBXFileReference
        final buildFileMatches = RegExp(
          '([A-F0-9]{24})\\s*/\\*\\s*PrivacyInfo\\.xcprivacy in Resources\\s*\\*/\\s*=\\s*\\{\\s*isa\\s*=\\s*PBXBuildFile;\\s*fileRef\\s*=\\s*$fileRefId',
        ).allMatches(pbxproj).toList();
        expect(buildFileMatches, hasLength(1));
        final buildFileId = buildFileMatches.single.group(1)!;

        // Verify Runner PBXGroup includes the fileRef once
        final runnerGroupMatch = RegExp(
          r'97C146F01CF9000F007C117D /\* Runner \*/ = \{[\s\S]*?children = \(([\s\S]*?)\);\s*path = Runner;',
        ).firstMatch(pbxproj);
        expect(runnerGroupMatch, isNotNull);
        expect(
          RegExp(fileRefId).allMatches(runnerGroupMatch!.group(1)!).toList(),
          hasLength(1),
        );

        // Verify Runner PBXResourcesBuildPhase includes buildFileId once, RunnerTests excludes it
        final runnerResourcesMatch = RegExp(
          r'97C146EC1CF9000F007C117D /\* Resources \*/ = \{[\s\S]*?files = \(([\s\S]*?)\);',
        ).firstMatch(pbxproj);
        expect(runnerResourcesMatch, isNotNull);
        expect(
          RegExp(
            buildFileId,
          ).allMatches(runnerResourcesMatch!.group(1)!).toList(),
          hasLength(1),
        );

        final testsResourcesMatch = RegExp(
          r'331C807F294A63A400263BE5 /\* Resources \*/ = \{[\s\S]*?files = \(([\s\S]*?)\);',
        ).firstMatch(pbxproj);
        expect(testsResourcesMatch, isNotNull);
        expect(testsResourcesMatch!.group(1)!, isNot(contains(buildFileId)));

        // Structural balance and unchanged bundle ID / deployment target
        expect('{'.allMatches(pbxproj).length, '}'.allMatches(pbxproj).length);
        expect('('.allMatches(pbxproj).length, ')'.allMatches(pbxproj).length);
        expect(
          pbxproj,
          contains('PRODUCT_BUNDLE_IDENTIFIER = com.limanex.meowoirs;'),
        );
        expect(pbxproj, contains('IPHONEOS_DEPLOYMENT_TARGET = 15.0;'));
        expect(
          pbxproj,
          contains('CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;'),
        );
      },
    );

    test(
      'Runner.entitlements and Codemagic meowoirs-ios-release workflow exist without hardcoded secrets',
      () {
        final entitlements = File('ios/Runner/Runner.entitlements');
        expect(entitlements.existsSync(), isTrue);
        final entitlementsXml = entitlements.readAsStringSync();
        expect(entitlementsXml, contains('<plist version="1.0">'));
        expect(entitlementsXml, contains('<dict>'));

        final codemagic = File('../codemagic.yaml');
        expect(codemagic.existsSync(), isTrue);
        final yaml = codemagic.readAsStringSync();
        expect(yaml, contains('meowoirs-ios-release:'));
        expect(yaml, contains('com.limanex.meowoirs'));
        expect(yaml, contains('REVENUECAT_IOS_API_KEY'));
        expect(yaml, contains('FIREBASE_IOS_CONFIG'));
        expect(yaml, contains('ADMOB_IOS_APP_ID'));
        expect(yaml, contains('SKAdNetworkItems'));
        expect(yaml, isNot(contains('sk_')));
        expect(yaml, isNot(contains('BEGIN PRIVATE KEY')));
      },
    );
  });

  group('Legal & Website Document Cross-Platform Consistency', () {
    final allLegalFiles = <String>[
      'assets/legal/PRIVACY_POLICY.txt',
      'assets/legal/TERMS_OF_SERVICE.txt',
      'assets/legal/GDPR_PRIVACY_NOTICE.txt',
      'assets/legal/LEGAL_DISCLAIMER.txt',
      'assets/legal/DATA_DELETION_POLICY.txt',
      'assets/legal/THIRD_PARTY_SERVICES.txt',
      'assets/legal/ADVERTISING_AND_CONSENT.txt',
      'assets/legal/KVKK_AYDINLATMA_METNI_TR.txt',
      '../PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md',
      '../privacy.html',
      '../terms.html',
    ];

    test(
      'All 11 legal and HTML files maintain Version 1.2, finalized 9 December 2026 date (9 Aralık 2026 for KVKK), zero stale dates, and zero hardcoded AdMob IDs',
      () {
        expect(AppConfig.currentLegalVersion, '1.2');
        expect(AppConfig.currentLegalEffectiveDate, '9 December 2026');
        expect(AppConfig.hasFinalizedLegalEffectiveDate, isTrue);
        expect(
          AppConfig.isFinalizedLegalEffectiveDate('9 December 2026'),
          isTrue,
        );

        for (final path in allLegalFiles) {
          final content = File(path).readAsStringSync();
          expect(
            content,
            contains('1.2'),
            reason: '$path must keep Version 1.2',
          );
          expect(
            content,
            isNot(contains('Version: 1.5')),
            reason: '$path must not retain outdated Legal 1.5 header',
          );
          expect(
            content,
            isNot(contains('Legal Version: 1.5')),
            reason: '$path must not retain outdated Legal 1.5 header',
          );
          expect(
            content,
            isNot(contains('Yasal Sürüm: 1.5')),
            reason: '$path must not retain outdated Legal 1.5 header',
          );
          expect(
            content,
            isNot(contains('Version: 1.3')),
            reason: '$path must not retain outdated Legal 1.3 header',
          );
          expect(
            content,
            isNot(contains('Legal Version: 1.3')),
            reason: '$path must not retain outdated Legal 1.3 header',
          );
          expect(
            content,
            isNot(contains('Yasal Sürüm: 1.3')),
            reason: '$path must not retain outdated Legal 1.3 header',
          );
          final expectedDate = path.endsWith('KVKK_AYDINLATMA_METNI_TR.txt')
              ? '9 Aralık 2026'
              : '9 December 2026';
          expect(
            content,
            contains(expectedDate),
            reason: '$path must use finalized effective date $expectedDate',
          );
          expect(
            content,
            isNot(contains('8 December 2026')),
            reason: '$path must not retain outdated 8 December 2026 date',
          );
          expect(
            content,
            isNot(contains('To be determined before publication')),
            reason: '$path must not retain pending placeholder date',
          );
          expect(
            content,
            isNot(contains('24 November 2026')),
            reason: '$path must not retain stale 24 November 2026 date',
          );
          expect(
            content,
            isNot(contains('December 1, 2026')),
            reason: '$path must not contain unapproved future date',
          );
          expect(
            content,
            isNot(contains('5877011177866406')),
            reason: '$path must not hardcode Android AdMob IDs',
          );
        }

        final kvkkContent = File(
          'assets/legal/KVKK_AYDINLATMA_METNI_TR.txt',
        ).readAsStringSync();
        expect(kvkkContent, contains('6698'));
        expect(kvkkContent, contains('Hakkı Burak Özkan'));
        expect(kvkkContent, contains('KVKK Madde 9'));
        expect(kvkkContent, contains('KVKK Madde 11'));
        expect(kvkkContent, isNot(contains('SAHİP GİRDİSİ GEREKLİ')));
        expect(kvkkContent, isNot(contains('HUKUK DANIŞMANI İNCELEMESİ')));
        expect(kvkkContent, isNot(contains('EDİTORYAL VE HUKUKİ UYARI NOTU')));
        expect(kvkkContent, isNot(contains('taslak aydınlatma metnidir')));
        expect(
          kvkkContent,
          isNot(contains('YAYIN ÖNCESİ TAMAMLANMASI GEREKEN HUSUSLAR')),
        );
      },
    );

    test(
      'Prior Legal 1.5 / 1.4 acceptance is not treated as 1.2 and effective-date helper distinguishes finalized vs placeholder dates',
      () {
        final consent = LegalConsentRecord(
          legalConsentVersion: AppConfig.currentLegalVersion,
          acceptedPrivacyPolicyVersion: AppConfig.currentLegalVersion,
          acceptedTermsVersion: AppConfig.currentLegalVersion,
          acceptedAt: '2026-12-09T16:00:00.000Z',
        );
        expect(consent.isSatisfiedFor('1.2'), isTrue);
        expect(consent.isSatisfiedFor('1.5'), isFalse);
        expect(consent.isSatisfiedFor('1.4'), isFalse);
        expect(consent.isSatisfiedFor('1.3'), isFalse);
        expect(
          AppConfig.isFinalizedLegalEffectiveDate(
            'To be determined before publication',
          ),
          isFalse,
        );
        expect(
          AppConfig.isFinalizedLegalEffectiveDate('9 December 2026'),
          isTrue,
        );
      },
    );

    test(
      'Privacy docs disclose support emails, launch counters, Android backup exclusions, sanitized Crashlytics, VitaCase links, and no-ATT',
      () {
        final bundledPrivacy = File(
          'assets/legal/PRIVACY_POLICY.txt',
        ).readAsStringSync();
        expect(bundledPrivacy, contains('limanexsoftware@outlook.com'));
        expect(bundledPrivacy, contains('launch counters'));
        expect(bundledPrivacy, contains('5-to-7'));
        expect(bundledPrivacy, contains('Android Auto Backup'));
        expect(
          bundledPrivacy,
          contains('sanitized non-fatal technical error summaries'),
        );
        expect(bundledPrivacy, contains('Firebase Installations'));
        expect(bundledPrivacy, contains('VitaCase'));
        expect(
          bundledPrivacy,
          contains('does not request Apple App Tracking Transparency (ATT)'),
        );
        expect(
          bundledPrivacy,
          contains('from the Privacy Policy viewer (accessible via Settings'),
        );

        final legacyReferenceDocs = <String>[
          '../PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md',
          '../privacy.html',
        ];
        for (final path in legacyReferenceDocs) {
          final content = File(path).readAsStringSync();
          expect(
            content,
            contains('limanexsoftware@outlook.com'),
            reason: path,
          );
          expect(content, contains('key_launch_count'), reason: path);
          expect(content, contains('5-to-7'), reason: path);
          expect(content, contains('allowBackup="false"'), reason: path);
          expect(content, contains('data_extraction_rules.xml'), reason: path);
          expect(content, contains('SanitizedCrashException'), reason: path);
          expect(content, contains('Firebase Installations'), reason: path);
          expect(content, contains('VitaCase'), reason: path);
          expect(content, contains('NSPrivacyTracking'), reason: path);
          expect(
            content,
            contains('from the Privacy Policy viewer (accessible via Settings'),
            reason: path,
          );
        }
      },
    );

    test(
      'All 11 legal and HTML sources reflect general-audience age policy without outdated under-13 exclusions',
      () {
        const outdatedPhrases = <String>[
          'not specifically directed at children under the age of 13',
          'not directed at children under 13',
          '13 yaşın altındaki çocuklara',
          'genel kitleye yönelik kişisel bir anı günlüğüdür',
          'intended for families, including children under 13',
          '13 yaşın altındaki çocuklar, gençler',
        ];

        for (final path in allLegalFiles) {
          final content = File(path).readAsStringSync();
          for (final phrase in outdatedPhrases) {
            expect(
              content,
              isNot(contains(phrase)),
              reason: '$path must not retain outdated age phrase "$phrase"',
            );
          }
        }

        final kvkk = File(
          'assets/legal/KVKK_AYDINLATMA_METNI_TR.txt',
        ).readAsStringSync();
        expect(kvkk, contains('5. GENEL KİTLE VE YAŞ POLİTİKASI'));
        expect(
          kvkk,
          contains(
            'özel olarak 13 yaş altındaki çocuklara yönelik tasarlanmamıştır',
          ),
        );
        expect(kvkk, contains('yaş doğrulama ekranı'));
        expect(kvkk, contains('limanexsoftware@outlook.com'));

        final privacy = File(
          'assets/legal/PRIVACY_POLICY.txt',
        ).readAsStringSync();
        expect(privacy, contains('general-audience, family-friendly'));
        expect(
          privacy,
          contains('not specifically designed for children under 13'),
        );
        expect(
          privacy,
          contains(
            'does not currently include an in-app age verification screen',
          ),
        );
      },
    );

    test(
      'Production Crashlytics and main entrypoint have zero temporary verification code',
      () {
        final crashlyticsSrc = File(
          'lib/services/crashlytics/crashlytics_service.dart',
        ).readAsStringSync();
        final mainSrc = File('lib/main.dart').readAsStringSync();
        expect(crashlyticsSrc, isNot(contains('CRASHLYTICS_VERIFY_TEST')));
        expect(crashlyticsSrc, isNot(contains('MEOWOIRS_CRASHLYTICS_VERIFY')));
        expect(mainSrc, isNot(contains('releaseVerificationTriggerEnabled')));
      },
    );
  });
}
