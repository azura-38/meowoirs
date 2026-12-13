import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/services/ads/ad_config.dart';
import 'package:meowoirs/services/ads/ump_debug_config.dart';

void main() {
  group('Android Release & R8/ProGuard Hardening', () {
    test(
      'build.gradle.kts enables R8 minification, resource shrinking, and proguard-rules.pro',
      () {
        final gradle = File('android/app/build.gradle.kts').readAsStringSync();
        expect(gradle, contains('isMinifyEnabled = true'));
        expect(gradle, contains('isShrinkResources = true'));
        expect(gradle, contains('"proguard-rules.pro"'));
        expect(gradle, contains('proguard-android-optimize.txt'));
      },
    );

    test(
      'proguard-rules.pro preserves Crashlytics stack info and MainActivity without blanket keep rules',
      () {
        final rulesFile = File('android/app/proguard-rules.pro');
        expect(rulesFile.existsSync(), isTrue);
        final rules = rulesFile.readAsStringSync();
        expect(rules, contains('-keepattributes SourceFile,LineNumberTable'));
        expect(
          rules,
          contains('-keep class com.limanex.meowoirs.MainActivity'),
        );
        expect(rules, isNot(contains('-keep class **')));
        expect(rules, isNot(contains('-dontobfuscate')));
      },
    );

    test(
      'Release mode never exposes Debug Center, test AdMob IDs, or EEA UMP debug geography',
      () {
        expect(
          AppConfig.isDebugCenterAccessibleFor(isDebugBuild: false),
          isFalse,
        );

        final releaseAds = AdConfig.resolve(
          isRelease: true,
          isProfile: false,
          isIOS: false,
        );
        expect(releaseAds.isTestAds, isFalse);
        expect(releaseAds.environmentName, 'PRODUCTION');
        expect(releaseAds.appId, 'ca-app-pub-5877011177866406~4355156867');
        expect(releaseAds.bannerAdUnitId, isNot(contains('3940256099942544')));
        expect(
          releaseAds.interstitialAdUnitId,
          isNot(contains('3940256099942544')),
        );

        final releaseUmpParams = UmpDebugConfig.buildConsentRequestParameters(
          isDebugBuild: false,
          enableOverride: true,
          testDeviceIdsOverride: const ['B3EEABB8EE11C2BE770B684D95219ECB'],
        );
        expect(releaseUmpParams.consentDebugSettings, isNull);
      },
    );
  });
}
