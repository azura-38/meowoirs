import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meowoirs/core/config/app_config.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/data/repositories/preferences_repository.dart';
import 'package:meowoirs/features/legal/legal_document.dart';
import 'package:meowoirs/features/legal/legal_document_viewer.dart';
import 'package:meowoirs/features/premium/premium_paywall_screen.dart';
import 'package:meowoirs/services/ads/ad_manager.dart';
import 'package:meowoirs/services/crashlytics/crashlytics_service.dart';
import 'package:meowoirs/services/purchases/revenuecat_providers.dart';
import 'package:meowoirs/services/purchases/revenuecat_service.dart';

class _FakeRevenueCatClient implements RevenueCatClient {
  int configureCalls = 0;

  @override
  Future<void> configure(PurchasesConfiguration configuration) async {
    configureCalls++;
  }

  @override
  Future<bool> isConfigured() async => configureCalls > 0;

  @override
  Future<CustomerInfo> getCustomerInfo() async {
    return CustomerInfo(
      const EntitlementInfos(
        <String, EntitlementInfo>{},
        <String, EntitlementInfo>{},
      ),
      const <String, String?>{},
      const <String>[],
      const <String>[],
      const <StoreTransaction>[],
      '2026-12-07T00:00:00.000Z',
      r'$RCAnonymousID:phase22_legal_test',
      const <String, String?>{},
      '2026-12-07T00:00:00.000Z',
    );
  }

  @override
  Future<Offerings> getOfferings() async =>
      const Offerings(<String, Offering>{});

  @override
  Future<void> invalidateCustomerInfoCache() async {}

  @override
  Future<PurchaseResult> purchasePackage(Package package) {
    throw UnimplementedError();
  }

  @override
  Future<CustomerInfo> restorePurchases() async => getCustomerInfo();

  @override
  Future<void> setLogLevel(LogLevel level) async {}

  @override
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) {}

  @override
  void removeCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) {}
}

class _FakeAssetBundle extends Fake implements AssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return File(key).readAsStringSync();
  }
}

class _FakeInitStatus implements InitializationStatus {
  @override
  Map<String, AdapterStatus> get adapterStatuses =>
      const <String, AdapterStatus>{};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 2.2 — Legal Documentation, Subscriptions & Privacy Compliance', () {
    test(
      '1. Legal version (1.2) and finalized effective date (9 December 2026) match across AppConfig and all legal assets/website files',
      () {
        expect(AppConfig.currentLegalVersion, '1.2');
        expect(AppConfig.currentLegalEffectiveDate, '9 December 2026');
        expect(AppConfig.hasFinalizedLegalEffectiveDate, isTrue);

        const files = <String>[
          'assets/legal/PRIVACY_POLICY.txt',
          'assets/legal/TERMS_OF_SERVICE.txt',
          'assets/legal/GDPR_PRIVACY_NOTICE.txt',
          'assets/legal/THIRD_PARTY_SERVICES.txt',
          'assets/legal/ADVERTISING_AND_CONSENT.txt',
          'assets/legal/DATA_DELETION_POLICY.txt',
          'assets/legal/LEGAL_DISCLAIMER.txt',
          'assets/legal/KVKK_AYDINLATMA_METNI_TR.txt',
          '../PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md',
          '../privacy.html',
          '../terms.html',
        ];

        for (final path in files) {
          final content = File(path).readAsStringSync();
          expect(content, contains('1.2'), reason: path);
          expect(
            content,
            isNot(contains('To be determined before publication')),
            reason: path,
          );
          expect(
            content,
            isNot(contains('no subscriptions, in-app purchases')),
            reason: path,
          );
          expect(content, isNot(contains('DataStore')), reason: path);
          final expectedDate = path.endsWith('KVKK_AYDINLATMA_METNI_TR.txt')
              ? '9 Aralık 2026'
              : '9 December 2026';
          expect(content, contains(expectedDate), reason: path);
        }
      },
    );

    test(
      '2. Subscription disclosures accurately reflect \$4.99 / \$13.50 / \$26.00 plans, trial eligibility, auto-renewal & local data safety',
      () {
        final tos = File(
          'assets/legal/TERMS_OF_SERVICE.txt',
        ).readAsStringSync();
        final termsHtml = File('../terms.html').readAsStringSync();
        final canonical = File(
          '../PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md',
        ).readAsStringSync();

        for (final doc in [tos, termsHtml, canonical]) {
          expect(doc, contains(r'$4.99'));
          expect(doc, contains('3-day free trial'));
          expect(doc, contains('eligible'));
          expect(doc, contains(r'$13.50'));
          expect(doc, contains('3 months'));
          expect(doc, contains(r'$26.00'));
          expect(doc, contains('6 months'));
          expect(doc, contains('no free trial'));
          expect(doc, contains('Google Play'));
          expect(doc, contains('Restore Purchases'));
          expect(doc, contains('premium'));
          expect(doc, contains('renew automatically'));
          expect(doc, isNot(contains('24 hours')));
        }
      },
    );

    test(
      '3. Third-party services disclosures cover all actual SDKs with consent requirements & official privacy URLs',
      () {
        final thirdParty = File(
          'assets/legal/THIRD_PARTY_SERVICES.txt',
        ).readAsStringSync();
        final privacy = File(
          'assets/legal/PRIVACY_POLICY.txt',
        ).readAsStringSync();

        for (final doc in [thirdParty, privacy]) {
          final lower = doc.toLowerCase();
          expect(lower, contains('revenuecat'));
          expect(lower, contains('google play billing'));
          expect(lower, contains('google mobile ads'));
          expect(lower, contains('google user messaging platform'));
          expect(lower, contains('firebase crashlytics'));
          expect(lower, contains('firebase installations'));
          expect(doc, contains('https://www.revenuecat.com/privacy'));
          expect(doc, contains('https://policies.google.com/privacy'));
          expect(doc, contains('https://policies.google.com/technologies/ads'));
          expect(doc, contains('https://firebase.google.com/support/privacy'));
          expect(lower, contains('rewarded video ads'));
          expect(lower, contains('not implemented'));
        }
      },
    );

    test(
      '4. Legal consent version alignment to 1.2 invalidates prior versions (e.g. 1.5), preserves acceptance history, and avoids re-prompting unchanged 1.2',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'onboarding_completed': true,
          'accepted_legal_version': '1.5',
          'accepted_privacy_policy_version': '1.5',
          'accepted_terms_version': '1.5',
          'accepted_legal_at': '2026-12-08T12:00:00.000Z',
        });
        final prefs = await SharedPreferences.getInstance();
        final repo = PreferencesRepository(prefs);
        addTearDown(repo.dispose);

        expect(repo.hasAcceptedRequiredLegalVersion('1.5'), isTrue);
        expect(repo.hasAcceptedRequiredLegalVersion('1.2'), isFalse);

        final accepted12At = DateTime.utc(2026, 12, 9, 18, 0, 0);
        await repo.acceptLegalConsent(version: '1.2', acceptedAt: accepted12At);

        expect(repo.hasAcceptedRequiredLegalVersion('1.2'), isTrue);
        expect(repo.getAcceptedLegalVersion(), '1.2');
        expect(
          repo.getLegalConsentHistory(),
          contains('1.5|2026-12-08T12:00:00.000Z'),
        );

        // Re-accepting unchanged 1.2 neither prompts nor duplicates history.
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await repo.acceptLegalConsent(version: '1.2');
        expect(
          repo.getAcceptedLegalAt(),
          accepted12At.toUtc().toIso8601String(),
        );
        expect(repo.getLegalConsentHistory(), hasLength(1));
      },
    );

    test(
      '5. Privacy-first startup blocks Crashlytics, UMP/AdMob, and RevenueCat for unaccepted v1.2 until v1.2 consent is granted',
      () async {
        CrashlyticsService.instance.resetForTesting();
        AdManager.instance.resetForTesting();
        addTearDown(() {
          CrashlyticsService.instance.resetForTesting();
          AdManager.instance.resetForTesting();
        });

        SharedPreferences.setMockInitialValues(<String, Object>{
          'onboarding_completed': true,
          'accepted_legal_version': '1.3',
          'accepted_privacy_policy_version': '1.3',
          'accepted_terms_version': '1.3',
          'accepted_legal_at': '2026-11-24T12:00:00.000Z',
        });
        final prefs = await SharedPreferences.getInstance();
        final repo = PreferencesRepository(prefs);
        addTearDown(repo.dispose);

        var firebaseInits = 0;
        var umpChecks = 0;
        var mobileAdsInits = 0;
        final fakeRcClient = _FakeRevenueCatClient();
        final rcService = RevenueCatService(
          client: fakeRcClient,
          platformResolver: () => RevenueCatPlatform.android,
          androidApiKeyOverride: 'goog_phase22_legal_key',
        );
        addTearDown(rcService.dispose);

        CrashlyticsService.instance.configureForTesting(
          isSupportedPlatform: true,
          isDebugMode: false,
          installErrorHandlers: false,
          firebaseInitializer: () async => firebaseInits++,
          collectionEnabledSetter: (_) async {},
        );
        AdManager.instance.configureForTesting(
          isSupportedPlatform: true,
          isAdConfigReady: true,
          canRequestAdsFetcher: () async => true,
          consentStatusFetcher: () async => ConsentStatus.obtained,
          privacyOptionsStatusFetcher: () async =>
              PrivacyOptionsRequirementStatus.notRequired,
          requestConsentInfoUpdateRunner: (_, onSuccess, __) {
            umpChecks++;
            onSuccess();
          },
          loadAndShowConsentFormRunner: (onDismissed) async =>
              onDismissed(null),
          mobileAdsInitializer: () async {
            mobileAdsInits++;
            return _FakeInitStatus();
          },
          bannerLoadExecutor: () {},
          interstitialLoadExecutor: () {},
        );

        final consentedBefore = repo.hasAcceptedRequiredLegalVersion(
          AppConfig.currentLegalVersion,
        );
        expect(consentedBefore, isFalse);

        await CrashlyticsService.instance.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: consentedBefore,
        );
        await AdManager.instance.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: consentedBefore,
        );
        await rcService.initializeIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: consentedBefore,
        );

        expect(firebaseInits, 0);
        expect(umpChecks, 0);
        expect(mobileAdsInits, 0);
        expect(fakeRcClient.configureCalls, 0);

        await repo.acceptLegalConsent(version: AppConfig.currentLegalVersion);
        final consentedAfter = repo.hasAcceptedRequiredLegalVersion(
          AppConfig.currentLegalVersion,
        );
        expect(consentedAfter, isTrue);

        await CrashlyticsService.instance.enableCollectionIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: consentedAfter,
          diagnosticsConsentEnabled: true,
        );
        await AdManager.instance.initializeAdsIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: consentedAfter,
        );
        await rcService.initializeIfLegallyConsented(
          hasAcceptedRequiredLegalVersion: consentedAfter,
        );

        expect(firebaseInits, 1);
        expect(umpChecks, 1);
        expect(mobileAdsInits, 1);
        expect(fakeRcClient.configureCalls, 1);
      },
    );

    testWidgets(
      '6. Paywall Terms and Privacy links open Version 1.2 LegalDocumentViewerDialog content',
      (tester) async {
        final fakeClient = _FakeRevenueCatClient();
        final rcService = RevenueCatService(
          client: fakeClient,
          platformResolver: () => RevenueCatPlatform.android,
          androidApiKeyOverride: 'goog_phase22_paywall_key',
        );
        addTearDown(rcService.dispose);
        await rcService.initialize();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [revenueCatServiceProvider.overrideWithValue(rcService)],
            child: MaterialApp(
              theme: MeowoirsTheme.lightTheme,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => DefaultAssetBundle(
                bundle: _FakeAssetBundle(),
                child: child ?? const SizedBox.shrink(),
              ),
              home: const PremiumPaywallScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final termsBtn = find.byKey(const Key('premium_terms_link_button'));
        await tester.scrollUntilVisible(
          termsBtn,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(termsBtn);
        await tester.pumpAndSettle();

        expect(find.byType(LegalDocumentViewerDialog), findsOneWidget);
        expect(
          find.textContaining('9 December 2026', findRichText: true),
          findsAtLeastNWidgets(1),
        );
        expect(
          find.textContaining('1.2', findRichText: true),
          findsAtLeastNWidgets(1),
        );
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        final privacyBtn = find.byKey(const Key('premium_privacy_link_button'));
        await tester.scrollUntilVisible(
          privacyBtn,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(privacyBtn);
        await tester.pumpAndSettle();

        expect(find.byType(LegalDocumentViewerDialog), findsOneWidget);
        expect(find.textContaining('RevenueCat'), findsAtLeastNWidgets(1));
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      '7. All 10 supported locales resolve Paywall renewal notice (without 24h deadline) & Legal 1.2 strings',
      (tester) async {
        for (final locale in AppLocalizations.supportedLocales) {
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  expect(l10n.premiumRenewalNotice.trim(), isNotEmpty);
                  expect(l10n.premiumRenewalNotice, isNot(contains('24')));
                  expect(l10n.premiumTransparencyNotice.trim(), isNotEmpty);
                  expect(
                    l10n.legalConsentVersionBadge(
                      AppConfig.currentLegalVersion,
                      AppConfig.currentLegalEffectiveDate,
                    ),
                    contains('1.2'),
                  );
                  for (final doc in LegalDocument.values) {
                    expect(doc.localizedTitle(l10n).trim(), isNotEmpty);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          );
          await tester.pump();
        }
      },
    );
  });
}
