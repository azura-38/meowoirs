import '../../core/config/app_config.dart';
import '../../core/localization/app_localizations.dart';

/// Enumeration of available in-app legal documents, their bundled asset paths,
/// and corresponding public authoritative web URLs.
/// Direct parity with LegalDocument.kt.
enum LegalDocument {
  privacyPolicy(
    title: 'Gizlilik Politikası',
    assetPath: 'assets/legal/PRIVACY_POLICY.txt',
    webUrl: AppConfig.privacyPolicyUrl,
  ),
  termsOfService(
    title: 'Kullanım Koşulları',
    assetPath: 'assets/legal/TERMS_OF_SERVICE.txt',
    webUrl: AppConfig.termsOfServiceUrl,
  ),
  gdprNotice(
    title: 'GDPR Gizlilik Bildirimi',
    assetPath: 'assets/legal/GDPR_PRIVACY_NOTICE.txt',
    webUrl: AppConfig.gdprNoticeUrl,
  ),
  dataDeletion(
    title: 'Veri Silme Politikası',
    assetPath: 'assets/legal/DATA_DELETION_POLICY.txt',
    webUrl: AppConfig.privacyPolicyUrl,
  ),
  thirdPartyServices(
    title: 'Üçüncü Taraf Hizmetleri',
    assetPath: 'assets/legal/THIRD_PARTY_SERVICES.txt',
    webUrl: AppConfig.privacyPolicyUrl,
  ),
  advertisingAndConsent(
    title: 'Reklam ve İzin Politikası',
    assetPath: 'assets/legal/ADVERTISING_AND_CONSENT.txt',
    webUrl: AppConfig.privacyPolicyUrl,
  ),
  legalDisclaimer(
    title: 'Yasal Uyarı',
    assetPath: 'assets/legal/LEGAL_DISCLAIMER.txt',
    webUrl: AppConfig.disclaimerUrl,
  ),
  kvkkNotice(
    title: 'KVKK Aydınlatma Metni',
    assetPath: 'assets/legal/KVKK_AYDINLATMA_METNI_TR.txt',
    webUrl: AppConfig.kvkkNoticeUrl,
  );

  const LegalDocument({
    required this.title,
    required this.assetPath,
    required this.webUrl,
  });

  /// The 7 globally user-facing legal documents exposed in Settings and Legal Center.
  /// Turkish KVKK Notice ([kvkkNotice]) is added conditionally via [forSettings]
  /// according to [kvkkNoticeVisibleProvider].
  static const List<LegalDocument> userFacing = [
    privacyPolicy,
    termsOfService,
    gdprNotice,
    legalDisclaimer,
    thirdPartyServices,
    dataDeletion,
    advertisingAndConsent,
  ];

  /// Complete set of all canonical legal documents expected to be bundled as
  /// TXT assets in `pubspec.yaml` (7 global + Turkish KVKK Notice).
  static const Set<LegalDocument> expectedBundledDocuments = {
    privacyPolicy,
    termsOfService,
    gdprNotice,
    dataDeletion,
    thirdPartyServices,
    advertisingAndConsent,
    legalDisclaimer,
    kvkkNotice,
  };

  /// Returns the ordered list of documents shown in Settings / Legal Center.
  static List<LegalDocument> forSettings({required bool includeKvkk}) => [
    ...userFacing,
    if (includeKvkk) kvkkNotice,
  ];

  /// Validates that [LegalDocument.values] matches [expectedBundledDocuments],
  /// all asset paths are distinct `assets/legal/*.txt` files (never `README.txt`),
  /// and all public web URLs use HTTPS.
  static bool get hasCompleteBundledDocumentSet {
    final valuesSet = values.toSet();
    if (valuesSet.length != expectedBundledDocuments.length ||
        !valuesSet.containsAll(expectedBundledDocuments)) {
      return false;
    }
    final paths = values.map((doc) => doc.assetPath).toSet();
    if (paths.length != values.length) return false;
    for (final doc in values) {
      if (!doc.assetPath.startsWith('assets/legal/') ||
          !doc.assetPath.endsWith('.txt') ||
          doc.assetPath.endsWith('README.txt')) {
        return false;
      }
      if (!doc.webUrl.startsWith('https://')) {
        return false;
      }
    }
    return true;
  }

  final String title;
  final String assetPath;
  final String webUrl;

  String localizedTitle(AppLocalizations l10n) {
    switch (this) {
      case LegalDocument.privacyPolicy:
        return l10n.legalTitlePrivacyPolicy;
      case LegalDocument.termsOfService:
        return l10n.legalTitleTermsOfService;
      case LegalDocument.gdprNotice:
        return l10n.legalTitleGdprNotice;
      case LegalDocument.dataDeletion:
        return l10n.legalTitleDataDeletion;
      case LegalDocument.thirdPartyServices:
        return l10n.legalTitleThirdPartyServices;
      case LegalDocument.advertisingAndConsent:
        return l10n.legalTitleAdvertisingAndConsent;
      case LegalDocument.legalDisclaimer:
        return l10n.legalTitleLegalDisclaimer;
      case LegalDocument.kvkkNotice:
        return l10n.legalTitleKvkkNotice;
    }
  }
}
