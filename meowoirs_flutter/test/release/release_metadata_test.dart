import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/services/ads/ad_config.dart';

/// Release-preparation guards: version metadata consistency and
/// AdMob manifest configuration (App ID vs. ad unit IDs, no auto-init provider).
// Shared P2-1 guard regexes: raw Dart strings with SINGLE backslashes so
// '\\.' matches a literal dot in the provider class name.
final RegExp firebaseInitProviderRemovalEntryPattern = RegExp(
  r'<provider[^>]*android:name="com\.google\.firebase\.provider\.FirebaseInitProvider"[^>]*tools:node="remove"',
  dotAll: true,
);

void main() {
  group('Release 0.2.0 metadata & AdMob manifest guards', () {
    test('pubspec version matches AppConfig versionName/versionCode', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final match = RegExp(
        r'^version:\s*([0-9.]+)\+([0-9]+)\s*$',
        multiLine: true,
      ).firstMatch(pubspec);
      expect(match, isNotNull, reason: 'pubspec.yaml must declare name+code');
      expect(match!.group(1), AppConfig.versionName);
      expect(int.parse(match.group(2)!), AppConfig.versionCode);
    });

    test(
      'version metadata matches 0.2.0 and build code exceeds prior 1-18 builds',
      () {
        expect(AppConfig.versionName, '0.2.0');
        expect(AppConfig.versionCode, 19);
        expect(AppConfig.versionCode, greaterThan(18));
        expect(AppConfig.currentLegalVersion, '1.2');
        expect(AppConfig.currentLegalEffectiveDate, '9 December 2026');
        expect(
          AppConfig.currentLegalEffectiveDate,
          isNot(AppConfig.pendingLegalEffectiveDatePlaceholder),
        );
        expect(AppConfig.hasFinalizedLegalEffectiveDate, isTrue);
        expect(
          AppConfig.isFinalizedLegalEffectiveDate(
            AppConfig.pendingLegalEffectiveDatePlaceholder,
          ),
          isFalse,
        );
        expect(
          AppConfig.isFinalizedLegalEffectiveDate('9 December 2026'),
          isTrue,
        );
      },
    );

    test('source AndroidManifest uses App ID (~), not an ad unit ID (/)', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(manifest, contains(r'${admobAppId}'));
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(gradle, contains(AdConfig.productionAppId));
      expect(gradle, contains(AdConfig.androidTestAppId));
      expect(AdConfig.productionAppId, contains('~'));
      expect(manifest, isNot(contains(AdConfig.productionBannerId)));
      expect(manifest, isNot(contains(AdConfig.productionInterstitialId)));
      expect(manifest, isNot(contains(AdConfig.testBannerId)));
      expect(manifest, isNot(contains(AdConfig.testInterstitialId)));
    });

    test('MobileAdsInitProvider stays removed (manual init after UMP)', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      final provider = RegExp(
        r'<provider[^>]*MobileAdsInitProvider[^>]*tools:node="remove"',
        dotAll: true,
      );
      expect(provider.hasMatch(manifest), isTrue);
    });

    test(
      'FirebaseInitProvider stays removed and Firebase collection defaults stay disabled (consent-gated init)',
      () {
        final manifest = File(
          'android/app/src/main/AndroidManifest.xml',
        ).readAsStringSync();

        // 1. The automatic Firebase init provider must stay removed so
        //    FirebaseApp cannot exist before user consent.
        expect(
          manifest,
          contains(firebaseInitProviderRemovalEntryPattern),
          reason:
              'FirebaseInitProvider removal must be preserved: Firebase may '
              'only initialize from Dart after Legal + diagnostics consent.',
        );

        // 2. Default data collection and Crashlytics collection stay OFF
        //    until explicit consent.
        expect(
          RegExp(
            r'android:name="firebase_data_collection_default_enabled"\s+android:value="false"',
          ).hasMatch(manifest),
          isTrue,
          reason: 'firebase_data_collection_default_enabled must be false',
        );
        expect(
          RegExp(
            r'android:name="firebase_crashlytics_collection_enabled"\s+android:value="false"',
          ).hasMatch(manifest),
          isTrue,
          reason: 'firebase_crashlytics_collection_enabled must be false',
        );
      },
    );

    test(
      'verified 16-digit AdMob publisher ID is used and old incorrect prefix is absent from active config',
      () {
        const legacyWrongPrefix =
            'ca-app-pub-587701117'
            '866406';
        expect(
          AdConfig.productionAppId,
          'ca-app-pub-5877011177866406~4355156867',
        );
        expect(
          AdConfig.productionBannerId,
          'ca-app-pub-5877011177866406/2930394553',
        );
        expect(
          AdConfig.productionInterstitialId,
          'ca-app-pub-5877011177866406/2195897382',
        );
        expect(
          RegExp(
            r'^ca-app-pub-[0-9]{16}~[0-9]{10}$',
          ).hasMatch(AdConfig.productionAppId),
          isTrue,
        );

        final activeConfigFiles = [
          'lib/services/ads/ad_config.dart',
          'android/app/src/main/AndroidManifest.xml',
          'ios/Runner/Info.plist',
          'assets/legal/PRIVACY_POLICY.txt',
        ];
        for (final relativePath in activeConfigFiles) {
          final content = File(relativePath).readAsStringSync();
          expect(
            content.contains(legacyWrongPrefix),
            isFalse,
            reason: '$relativePath must not contain $legacyWrongPrefix',
          );
        }
      },
    );
  });

  group('P2-1 — FirebaseInitProvider removal guard regex', () {
    // Realistic multi-line source-manifest entry, exactly as written in
    // android/app/src/main/AndroidManifest.xml (dots in the class name are
    // escaped with a SINGLE backslash inside the Dart raw string so the
    // regex matches a literal '.', not any character).
    const removalEntry = r'''
        <provider
            android:name="com.google.firebase.provider.FirebaseInitProvider"
            android:authorities="${applicationId}.firebaseinitprovider"
            tools:node="remove" />
    ''';

    const plainProviderEntry = r'''
        <provider
            android:name="com.google.firebase.provider.FirebaseInitProvider"
            android:authorities="${applicationId}.firebaseinitprovider" />
    ''';

    test('positive: matches the real Android manifest removal entry', () {
      expect(
        firebaseInitProviderRemovalEntryPattern.hasMatch(removalEntry),
        isTrue,
      );
      // Also the single-line variant.
      expect(
        firebaseInitProviderRemovalEntryPattern.hasMatch(
          '<provider android:name="com.google.firebase.provider.FirebaseInitProvider" '
          'android:authorities="x.firebaseinitprovider" tools:node="remove" />',
        ),
        isTrue,
      );
    });

    test('negative: a plain provider entry without tools:node="remove" is rejected', () {
      expect(
        firebaseInitProviderRemovalEntryPattern.hasMatch(plainProviderEntry),
        isFalse,
      );
    });

    test('negative: an unrelated provider removal entry does not match', () {
      expect(
        firebaseInitProviderRemovalEntryPattern.hasMatch(
          '<provider android:name="com.google.android.gms.ads.MobileAdsInitProvider" '
          'android:authorities="x.mobileadsinitprovider" tools:node="remove" />',
        ),
        isFalse,
      );
    });

    test('a manifest with the provider fully absent is treated as clean (no raw provider entry)', () {
      final cleanManifest = '''
        <manifest xmlns:android="http://schemas.android.com/apk/res/android">
            <application android:label="Meowoirs">
                <meta-data android:name="firebase_data_collection_default_enabled" android:value="false" />
            </application>
        </manifest>
      ''';
      expect(
        firebaseInitProviderRemovalEntryPattern.hasMatch(cleanManifest),
        isFalse,
        reason: 'no removal entry to guard when the provider is absent',
      );
      expect(cleanManifest.contains('FirebaseInitProvider'), isFalse);
    });

    test('the compiled pattern uses single backslashes (no double-escaped dots)', () {
      final pattern = firebaseInitProviderRemovalEntryPattern.pattern;
      // Single-backslash dots match a literal '.', as required.
      expect(
        pattern,
        contains(r'com\.google\.firebase\.provider\.FirebaseInitProvider'),
      );
      // Double backslashes would match a literal backslash — must not occur.
      expect(pattern.contains(r'com\\.google'), isFalse);
    });
  });
}
