# MEOWOIRS — CANONICAL LEGAL DOCUMENTATION PACKAGE

> **DOCUMENT NOTICE:**  
> This canonical documentation package covers the **Meowoirs** mobile application (`com.limanex.meowoirs`) published by **Hakkı Burak Özkan** (Independent Individual Developer operating under the **LIMANEX** studio/brand name; no registered company).  
> Effective Date: 9 December 2026  
> Last Updated: 9 December 2026  
> Legal Version: 1.2  
> Core Four-Document Structure: `PRIVACY_POLICY.txt`, `TERMS_OF_SERVICE.txt`, `LEGAL_DISCLAIMER.txt`, and `KVKK_AYDINLATMA_METNI_TR.txt` (in-app and at `https://limanexstudio.com/kvkk/meowoirs`), accompanied by detailed `THIRD_PARTY_SERVICES.txt` and Legal 1.2 compatibility notices (`DATA_DELETION_POLICY.txt`, `ADVERTISING_AND_CONSENT.txt`).  
> Public Privacy Policy: `https://limanexstudio.com/privacy/meowoirs`  
> Public Terms of Service: `https://limanexstudio.com/terms/meowoirs`  
> Public Legal & Veterinary Disclaimer: `https://limanexstudio.com/disclaimer/meowoirs`  
> Public KVKK Notice (TR): `https://limanexstudio.com/kvkk/meowoirs`  
> Official Support Contact: `limanexsoftware@outlook.com`

---

## PART I — PRIVACY POLICY (CONSOLIDATED)

# MEOWOIRS PRIVACY POLICY

**Effective Date:** 9 December 2026  
**Last Updated:** 9 December 2026  
**Legal Version:** 1.2

---

### 1. Introduction & Architectural Principle
Welcome to **Meowoirs** (the "Application"). Meowoirs is a local-first, privacy-first personal cat memory and life-story journal for supported Android and iOS devices (`com.limanex.meowoirs`). It is not a veterinary, medical, social networking, or pet-management platform.

Meowoirs is published by **Hakkı Burak Özkan**, an independent individual developer using the **LIMANEX** brand/studio name (there is no registered company or corporate legal entity at this time).

Meowoirs cleanly separates **locally stored user content** (kept strictly on your Device; never sent to publisher servers, Firebase, AdMob, or RevenueCat) from **third-party SDK technical and subscription data** (processed only when enabled according to build mode, legal consent gates, and subscription status) and **voluntary support emails** sent by you.

---

### 2. What Meowoirs Stores Locally on Your Device
Meowoirs stores records locally using SQLite managed via **Drift** (`meowoirs_database.sqlite`), stores local photo copies inside private app storage (`meowoirs_photos`), and stores preferences in platform **SharedPreferences**:
1. **Cat Profiles (SQLite / Drift):** Cat ID, cat name, classification (`HOME` or `STREET`), optional local photo reference (`photoUri`), optional profile note, and creation timestamp.
2. **Memories / Journal Entries (SQLite / Drift):** Memory ID, associated cat ID, cat name snapshot (`catName`), journal note text, optional local photo reference (`photoUri`), cat mood selection, user mood reflection, and creation timestamp.
3. **Preferences, Ad Pacing, Optional Diagnostics & Legal Consent (`SharedPreferences`):** Nickname, avatar choice, favorite cat ID, theme mode, language code, memories view mode, local integer interstitial launch pacing counters (`key_launch_count`, `key_current_threshold`, `key_total_launches` used strictly on-device for a 5-to-7 launch cycle; never shown on launches 1–4), optional diagnostics preference (`diagnostics_consent_enabled`, defaulting to `false`), onboarding completion status, active versioned legal consent acceptance records, and prior accepted-version history (`legal_consent_history`).

---

### 3. What We Do Not Collect or Operate Remotely
Meowoirs does not provide user accounts, logins, passwords, publisher-operated cloud synchronization, a remote journal database, social networking, chat, messaging, or cloud backups of your journal. Your cat profiles, journal text, mood selections, photos, and payment card details are never stored on publisher servers.

---

### 4. Photos & Device Photo Picker
Meowoirs invokes your operating system's photo selector (`image_picker`) when you choose to attach photos. Meowoirs declares no `CAMERA` permission and no broad Android external storage media permissions; on iOS, the system prompts for `NSPhotoLibraryUsageDescription` only when selecting photos. Meowoirs stores `photoUri` in SQLite and may copy newly selected images into private local storage (`meowoirs_photos`) so attachments survive temporary OS picker cache cleanup without uploading photos to publisher servers, Firebase, AdMob, or RevenueCat. Deleting a memory never deletes the original photo from your device gallery.

---

### 5. Data Deletion, Backups & Retention (Consolidated)
- **In-App Deletion & No Cloud Account Deletion:** Deleting a memory removes its local SQLite row (and cleans up unreferenced app-private copies) without overwriting physical storage sectors or deleting gallery originals. Deleting a cat profile removes the cat record (and clears your favorite cat preference if it matched) while preserving associated memories with the recorded cat name snapshot. Ending or canceling a Premium subscription never deletes saved memories or photos. Because Meowoirs has no user accounts or cloud journal storage, no remote journal account deletion mechanism exists.
- **Clearing Storage & Platform Backups:** Uninstalling or clearing app storage removes local data per OS rules. On Android, Android Auto Backup and device-to-device data transfer are disabled (`allowBackup="false"`, `fullBackupContent="false"`, `data_extraction_rules.xml`). On iOS, local sandbox files follow user-controlled OS backup settings. You remain solely responsible for independent backups.
- **Retention:** Local content stays on-device until deleted, cleared, or uninstalled. Voluntary support emails sent to `limanexsoftware@outlook.com` are retained only as needed to respond and deleted upon request. Store transaction/subscription records and Google/Firebase/RevenueCat SDK data follow those providers' retention policies.

---

### 6. Third-Party Services, Subscriptions, Diagnostics & Support (Consolidated)
- **RevenueCat & Store Billing (Google Play Billing / Apple In-App Purchase):** Synchronizes optional Meowoirs Premium subscription offerings (`default` offering), purchases, restores, and `premium` entitlement status after required legal acceptance. Processes technical app-scoped customer identifiers (no guarantee of legal anonymity; classification remains subject to legal review), receipt/entitlement verification metadata, and platform/app metadata (no cat profiles, notes, or photos; payment cards are processed strictly by Google Play or Apple). See `https://www.revenuecat.com/privacy`.
- **Google Mobile Ads (AdMob):** For confirmed free-tier users only, displays banner and occasional interstitial ads using Google test IDs in development/profile builds and platform-separated production AdMob IDs configured independently for Android and iOS Release builds (rewarded video ads are not implemented). Active `premium` entitlement skips AdMob initialization and suppresses all ad requests; unresolved/errored startup states stay fail-closed. May process Android Advertising ID (subject to consent and system settings), IP address, general device information, and ad interaction metrics. On iOS, Meowoirs does not request Apple ATT (`NSUserTrackingUsageDescription` is absent, `NSPrivacyTracking` is `false`) and does not access the iOS IDFA for cross-app tracking.
- **Google User Messaging Platform (UMP):** Requests consent updates (`requestConsentInfoUpdate`) and enforces `canRequestAds` before initializing free-tier Mobile Ads or sending ad requests. Where Privacy Options are required in your region/session, you may adjust preferences from the Privacy Policy viewer (accessible via Settings -> Privacy Policy).
- **Firebase Crashlytics & Firebase Installations:** On Android, automatic `FirebaseInitProvider` startup is disabled alongside `firebase_data_collection_default_enabled = false` and `firebase_crashlytics_collection_enabled = false` (and `FirebaseCrashlyticsCollectionEnabled = false` on iOS). Crashlytics is managed separately and activates at runtime strictly in Release builds ONLY after BOTH required legal acceptance AND optional diagnostics opt-in (`diagnostics_consent_enabled == true`, defaulting to `false` and changeable anytime in Settings -> Diagnostics & Crash Reports). Turning it off halts new app-level error forwarding, restores prior error handlers, and calls `setCrashlyticsCollectionEnabled(false)` and `deleteUnsentReports()` (though an active `FirebaseApp` cannot be torn down mid-process and live-device network cancellation is not guaranteed without hardware verification). Processes crash reports and sanitized non-fatal technical errors (`SanitizedCrashException` / `LocalDatabaseException`), Firebase Installation IDs (FID—not guaranteed legally anonymous; classification subject to legal review), stack traces, OS version, device model, and app version—intentionally excluding cat names, notes, moods, and photo references.
- **Voluntary Support & Bug-Report Emails:** Using the optional "Report a Bug / Support" button in Settings drafts an email in your mail client to `limanexsoftware@outlook.com` with technical diagnostics only (app version, device model/OS version, sanitized last error summary, AdMob/UMP diagnostic state—zero cat profiles, notes, or photos). Nothing is sent unless you send it.
- **External Links:** Optional links to `https://limanexstudio.com`, subscription management, and other LIMANEX apps (such as VitaCase) open outside Meowoirs under their own policies.

---

### 7. Advertising Controls & Offline Connectivity
Banner ads appear only on designated browsing views for free-tier users (hidden on onboarding, forms, Settings, Paywall, and consent screens). Interstitial ads are paced strictly on-device via 5-to-7 launch counters (never on launches 1–4) and safe browsing routes only. Active Premium subscribers receive an ad-free experience; rewarded video ads are not used. Core local journaling remains usable offline, whereas subscription offerings/purchases/restores, UMP updates, AdMob ads, and Crashlytics uploads require internet connectivity. You can reset/limit advertising identifiers in Android Settings (Google -> Ads) or manage Apple Advertising settings on iOS.

---

### 8. General Audience & Factual Age Policy
Meowoirs is a general-audience, family-friendly cat memory journaling application and is not specifically designed for children under 13. The current Application does not implement an in-app age verification screen, technical blocking of users under 13, a verifiable parental consent flow, or child-specific automated advertising controls. Use by minors should be supervised by a parent or legal guardian where required by applicable law. Parents or guardians with privacy inquiries or support-email deletion requests may contact `limanexsoftware@outlook.com`.

---

### 9. International Processing, KVKK & Rights
Local journal records stay on your Device, while external SDKs (RevenueCat, Google Play / Apple billing, AdMob, UMP, Crashlytics, Firebase Installations) may process technical, subscription, diagnostic, or advertising data outside Türkiye. No international transfer certification, fixed provider retention schedule, or completed regulatory audit is claimed; cross-border transfer mechanisms, provider retention durations, FID/customer-identifier classifications, and KVKK m.5/m.9 compliance remain subject to legal evaluation alongside each provider's service terms (see `KVKK_AYDINLATMA_METNI_TR.txt` in-app or at `https://limanexstudio.com/kvkk/meowoirs`). Users may view, edit, and delete local records in-app, toggle optional diagnostics in Settings -> Diagnostics & Crash Reports, manage subscriptions in store settings, manage UMP/OS ad preferences, and email `limanexsoftware@outlook.com`.

---

## PART II — TERMS OF SERVICE (CONSOLIDATED)

# MEOWOIRS TERMS OF SERVICE

**Effective Date:** 9 December 2026  
**Last Updated:** 9 December 2026  
**Legal Version:** 1.2

---

### 1. Acceptance & Publisher
By downloading, installing, or accepting updated legal terms for Meowoirs ("Application"), you agree to these Terms with **Hakkı Burak Özkan** (Independent Individual Developer; studio/brand name **LIMANEX**, not a registered company). If you do not agree, do not use the Application and uninstall or exit it.

---

### 2. Audience, Eligibility & Service Scope
Meowoirs is a local-first, general-audience, family-friendly cat memory and life-story journal (not a veterinary, medical, social networking, chat, or pet-management platform), and is not specifically designed for children under 13. The Application has no in-app age verification, under-13 blocking, or parental consent system; minors should use it with parent or legal guardian supervision and consent where required by applicable law. Meowoirs stores records locally on your Device without accounts or cloud sync; free-tier usage is supported by Google AdMob advertising, and an optional auto-renewing Meowoirs Premium subscription removes ads.

---

### 3. Premium Subscriptions, Trials & Billing
- **Plans (USD Reference Baseline):** Monthly ($4.99/month, 3-day free trial only when eligible), 3 Months ($13.50/3 months, no free trial), and 6 Months ($26.00/6 months, no free trial). Localized pricing is displayed by your app store before purchase.
- **Renewal, Cancellation & Restore:** Payments are processed solely by Google Play (or Apple App Store on supported iOS builds). Subscriptions renew automatically unless canceled in your store account settings according to that store's rules before renewal. "Restore Purchases" re-syncs active subscriptions on the same store account.
- **Entitlement & Local Data:** Active `premium` entitlement suppresses banner and interstitial ads. Canceling or letting Premium expire never deletes local cat profiles, memories, or photos; standard UMP-gated free-tier ads resume.

---

### 4. User Content, Backups & Acceptable Use
You retain full ownership of your User Content (`meowoirs_database.sqlite`, `meowoirs_photos`, `SharedPreferences`). Deleting a memory removes its SQLite row (and cleans up unreferenced app-private copies) without deleting gallery originals; deleting a cat removes the cat profile while preserving associated memories. Android Auto Backup and device transfer are disabled (`allowBackup="false"`, `data_extraction_rules.xml`), while iOS backups follow device settings. You are responsible for your own backups.

Hakkı Burak Özkan grants you a personal, revocable, non-exclusive, non-transferable license for personal, non-commercial use. You may not reverse engineer the Application (except as allowed by mandatory law), bypass legal consent gates, subscription checks, or ads, generate invalid ad clicks, or use the Application unlawfully. All rights in the code, UI, and "Meowoirs" / "LIMANEX" marks belong to Hakkı Burak Özkan and applicable licensors.

---

### 5. External Services, No Veterinary Advice & Updates
Integrations with RevenueCat, store billing, Google AdMob, UMP, and Firebase Crashlytics / Installations (Release-only after legal acceptance and separate optional diagnostics opt-in, default off and manageable in Settings), plus optional links to `https://limanexstudio.com`, `https://limanexstudio.com/disclaimer/meowoirs`, `https://limanexstudio.com/kvkk/meowoirs`, or VitaCase, are governed by their respective third-party policies. Meowoirs is NOT a veterinary or medical service—consult a licensed veterinarian for animal health concerns. Updates distributed through Google Play or Apple App Store may modify features or require acceptance of updated Legal Versions.

---

### 6. Warranty Disclaimer, Liability & Governing Law
TO THE MAXIMUM EXTENT PERMITTED BY APPLICABLE LAW, THE APPLICATION IS PROVIDED ON AN "AS IS" AND "AS AVAILABLE" BASIS WITHOUT WARRANTIES OF ANY KIND.

To the maximum extent permitted by applicable law, the Publisher is not liable for indirect, incidental, consequential, or punitive damages or local data loss. Nothing in these Terms limits mandatory statutory consumer rights or non-waivable liabilities under applicable law (including mandatory provisions of the laws of the Republic of Türkiye for intent, gross negligence, fraud, death, or personal injury).

These Terms are governed by the laws of the Republic of Türkiye, subject to non-waivable local consumer dispute forums. Contact: `limanexsoftware@outlook.com` | `https://limanexstudio.com`.
