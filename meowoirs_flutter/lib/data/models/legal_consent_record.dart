import 'package:flutter/foundation.dart';

/// Immutable representation of persisted, version-tracked legal consent.
@immutable
class LegalConsentRecord {
  const LegalConsentRecord({
    required this.legalConsentVersion,
    required this.acceptedPrivacyPolicyVersion,
    required this.acceptedTermsVersion,
    required this.acceptedAt,
  });

  const LegalConsentRecord.empty()
      : legalConsentVersion = '',
        acceptedPrivacyPolicyVersion = '',
        acceptedTermsVersion = '',
        acceptedAt = '';

  final String legalConsentVersion;
  final String acceptedPrivacyPolicyVersion;
  final String acceptedTermsVersion;
  final String acceptedAt;

  /// Returns true only when both Privacy Policy and Terms of Service were
  /// explicitly accepted for [requiredVersion] with a recorded timestamp.
  bool isSatisfiedFor(String requiredVersion) {
    if (requiredVersion.isEmpty) return false;
    return legalConsentVersion == requiredVersion &&
        acceptedPrivacyPolicyVersion == requiredVersion &&
        acceptedTermsVersion == requiredVersion &&
        acceptedAt.isNotEmpty;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LegalConsentRecord &&
        other.legalConsentVersion == legalConsentVersion &&
        other.acceptedPrivacyPolicyVersion == acceptedPrivacyPolicyVersion &&
        other.acceptedTermsVersion == acceptedTermsVersion &&
        other.acceptedAt == acceptedAt;
  }

  @override
  int get hashCode => Object.hash(
        legalConsentVersion,
        acceptedPrivacyPolicyVersion,
        acceptedTermsVersion,
        acceptedAt,
      );
}
