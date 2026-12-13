MEOWOIRS — LEGAL v1.2 TXT PACKAGE
Developer-only reference notes for the eight canonical Legal Version 1.2 TXT files.
NOTE: This README.txt file is developer-only documentation and is intentionally excluded from pubspec.yaml application asset bundling.

CANONICAL BUNDLED ASSETS (8 TXT FILES)
- PRIVACY_POLICY.txt
- TERMS_OF_SERVICE.txt
- GDPR_PRIVACY_NOTICE.txt
- THIRD_PARTY_SERVICES.txt
- ADVERTISING_AND_CONSENT.txt
- DATA_DELETION_POLICY.txt
- LEGAL_DISCLAIMER.txt
- KVKK_AYDINLATMA_METNI_TR.txt

VERSION & SYNCHRONIZATION
- Legal Version: 1.2
- Effective Date: 9 December 2026 (KVKK Aydınlatma Metni: 9 Aralık 2026)
- Synchronized verbatim copies live in the repository root `legal/` directory and on the website under `website/{privacy,terms,disclaimer,kvkk,gdpr}/meowoirs.html`.
- Diagnostics consent (`diagnostics_consent_enabled`) defaults to `false`, is optional and independent from mandatory Legal Version 1.2 acceptance, and gates Firebase Crashlytics/Installations activation in Release builds alongside manifest/plist defaults (`FirebaseInitProvider` disabled on Android, `firebase_data_collection_default_enabled=false`, `firebase_crashlytics_collection_enabled=false`).

PUBLISHER REMINDERS
- These notes are internal documentation only and are not an independent legal opinion or a certification of KVKK/GDPR/consumer-law compliance.
- Before claiming live website availability, verify that the `website/` build has been deployed to production (`https://limanexstudio.com`).
- Keep the current implementation claims only while they remain true in the shipped build. If cloud sync, user accounts, or new SDK data flows are added later, review and update all legal documents before release.
