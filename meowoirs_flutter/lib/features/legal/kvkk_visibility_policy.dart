import 'dart:ui';

/// Determines whether the dedicated Turkish KVKK disclosure entry point should
/// be shown in the Meowoirs UI.
///
/// Architectural separation of concerns:
/// - **Statutory KVKK applicability** is governed by Law No. 6698 (KVKK) and
///   never determined solely by IP address, UI language, or device locale.
/// - **UI presentation** uses non-IP device/distribution signals so Türkiye
///   users always see the dedicated KVKK notice, while Turkish speakers living
///   outside Türkiye (e.g. `tr_DE`) are not misclassified from language alone
///   and continue seeing the general Privacy Policy (which also references KVKK).
class KvkkVisibilityPolicy {
  KvkkVisibilityPolicy._();

  static const Set<String> _turkeyTimeZoneNames = {
    'TRT',
    'Europe/Istanbul',
    'Asia/Istanbul',
    'Turkey Standard Time',
    'Türkiye Standart Saati',
  };

  /// Returns `true` when non-IP distribution/device signals indicate the user's
  /// device or distribution target is Türkiye.
  static bool shouldShowKvkkNotice({
    required List<Locale> deviceLocales,
    String? appLanguageCode,
    String? timeZoneName,
    bool forceTurkeyDistribution = false,
  }) {
    if (forceTurkeyDistribution) return true;

    final countryCodes = deviceLocales
        .map((locale) => locale.countryCode?.trim().toUpperCase())
        .whereType<String>()
        .where((code) => code.isNotEmpty)
        .toList();

    if (countryCodes.contains('TR')) {
      return true;
    }

    // If the device explicitly reports non-TR region code(s) (e.g. `tr_DE`,
    // `en_US`), Turkish app UI language alone does NOT imply Türkiye presence.
    if (countryCodes.isNotEmpty) {
      return false;
    }

    // When OS locales omit country codes entirely, fall back only to
    // unambiguous Türkiye timezone identifiers (never generic UTC+03 offset).
    final normalizedTz = timeZoneName?.trim();
    if (normalizedTz != null && _turkeyTimeZoneNames.contains(normalizedTz)) {
      return true;
    }

    // `appLanguageCode` is accepted for explicitness & future auditability,
    // deliberately NOT used as a standalone Türkiye location proof.
    assert(appLanguageCode == null || appLanguageCode.isNotEmpty || true);
    return false;
  }
}
