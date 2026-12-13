# MEOWOIRS — Google Play Data Safety Worksheet (Internal Draft)

> **Status:** `REQUIRES OWNER INPUT` / `REQUIRES LEGAL COUNSEL` / `REQUIRES LIVE DEVICE VERIFICATION` — Internal preparation worksheet only. Google Play Console has NOT been accessed or modified. Do NOT submit final Play Console declarations until physical Release device traffic verification, independent legal counsel review, and final SDK privacy questionnaires are verified.

**Application:** MEOWOIRS (`com.limanex.meowoirs`)  
**Version:** `0.1.8+13`  
**Firebase Project:** `meowoirs`  
**Legal Version:** `1.2` (`Effective Date: 9 December 2026`, published subject to counsel/release confirmation)

---

## 1. Architectural Baseline

1. **Zero remote account/journal backend:** Cat profiles, memories, notes, mood tags, saved Memory Collage records/exports, and local photo paths/copies (`meowoirs_database.sqlite`, `meowoirs_photos/`, `collages/`, `SharedPreferences`) remain strictly on-device and are **not** transmitted off the device by Meowoirs. Under Google Play Data Safety definitions, data stored solely on the user's device without off-device transmission does **not** trigger off-device "Collected" declarations.
2. **Independent Optional Diagnostics Gate (`diagnostics_consent_enabled`, default `false`):**
   - Mandatory acceptance of Legal Version `1.2` (Privacy Policy & Terms of Service) gates RevenueCat and AdMob/UMP startup flows.
   - Optional crash/diagnostics collection is governed separately by `diagnostics_consent_enabled` (persisted in `SharedPreferences`), **defaults to `false`** for fresh installs and upgrades, and can be toggled at any time in **Settings → Diagnostics & Crash Reports**.
   - **Firebase Crashlytics (`4.3.10`) & Firebase Installations (`firebase_core 3.15.2`):** Android `AndroidManifest.xml` removes `FirebaseInitProvider` (`tools:node="remove"`), sets `firebase_data_collection_default_enabled=false` and `firebase_crashlytics_collection_enabled=false`. `Firebase.initializeApp()` and `setCrashlyticsCollectionEnabled(true)` execute ONLY in **Release** builds AND ONLY when BOTH Legal Version `1.2` acceptance AND `diagnostics_consent_enabled == true` are satisfied. Turning diagnostics off stops app-level error forwarding, restores prior global error handlers, and calls `setCrashlyticsCollectionEnabled(false)` + `deleteUnsentReports()`. *(Real-device network packet verification on Xiaomi 14T remains pending.)*
3. **Fail-Closed Advertising Gate (`google_mobile_ads 5.3.1` + `Google UMP`):**
   - `MobileAds.instance.initialize()` is fail-closed and runs ONLY when Legal Version `1.2` is accepted, UMP `canRequestAds == true`, AdConfig is ready, AND `PremiumEntitlementState == free` (never during `premium`, `unknown`, `loading`, or `error`).
4. **RevenueCat & Google Play Billing (`purchases_flutter 9.16.2`):**
   - Configured after Legal Version `1.2` acceptance on supported platforms with a Public Android SDK Key (`goog_...`). Used solely for optional `premium` entitlement resolution, subscription purchase/restore (`monthly`, `three_month`, `six_month`), and billing synchronization.

---

## 2. Category-by-Category Data Safety Mapping (Unverified Draft)

> **Notice:** All checkboxes below marked `VERIFY` / `REQUIRES OWNER INPUT` MUST NOT be finalized in Play Console without live Android Release network inspection, SDK questionnaire confirmation, and legal review.

| Google Play Data Safety Category | Collected? (Off-Device) | Shared? | Required or Optional? | Purpose | Encrypted in Transit? | User Deletion Behavior | Third-Party SDK / Source |
|---|---|---|---|---|---|---|---|
| **Device or other IDs** (e.g., Android Advertising ID / GAID when AdMob initializes on Free tier; Firebase Installation ID / FID if user enables optional diagnostics; app-scoped RevenueCat customer ID post-Legal 1.2) | **Yes** (conditional on active SDKs — `REQUIRES DEVICE VERIFICATION`) | **Verify with Google Mobile Ads, RevenueCat & Firebase SDK guides & counsel** | Conditional / Optional (`diagnostics_consent_enabled` defaults `false` for FID; GAID/Ads only on `free` + UMP; RevenueCat anonymous/app-scoped ID post-Legal 1.2) | App functionality; Advertising or marketing (Free tier only); Analytics / troubleshooting (optional) | **Yes** (SDK HTTPS/TLS endpoints — verify no cleartext ad/webview traffic on device) | Users can reset/delete Android Advertising ID in Android Settings -> Google -> Ads, update UMP consent, or toggle off diagnostics in Settings; publisher deletion mechanisms beyond Play/provider policies remain **UNKNOWN / REQUIRES LEGAL REVIEW** | Google Mobile Ads, Google UMP, Firebase Installations, RevenueCat (`purchases_flutter`) |
| **App info and performance — Crash logs** | **Optional** (`diagnostics_consent_enabled == true`, Release builds only) | Verify Google processor classification; **No** third-party sale | **Optional** (user-controlled opt-in toggle in Legal Gate/Onboarding and Settings; defaults `false`) | App functionality / Diagnostics | **Yes** (Firebase HTTPS/TLS) | App disables Crashlytics collection & invokes `deleteUnsentReports()` on opt-out; sanitized stack traces & `SanitizedCrashException` / `LocalDatabaseException` strip cat names, notes, and photos; remote retention remains **UNKNOWN / REQUIRES PROVIDER TERMS** | Firebase Crashlytics (`4.3.10`) |
| **App info and performance — Diagnostics** | **Conditional** (optional Crashlytics opt-in; AdMob/UMP technical performance telemetry on Free tier; voluntary `mailto:` bug-report drafts) | Verify Google GMA SDK guide | Crashlytics diagnostics are **Optional**; AdMob/UMP telemetry conditional on Free + UMP; `mailto:` emails strictly user-initiated | App functionality; Troubleshooting / Ad delivery performance | **Yes** (HTTPS/TLS for SDKs; user mail provider TLS for `mailto:`) | Support emails sent to `limanexsoftware@outlook.com` deleted upon user request or once resolved | Firebase Crashlytics, Google Mobile Ads, Google UMP, Settings `mailto:` draft |
| **App activity — App interactions** | **Conditional** (Ad impressions, ad clicks, UMP consent interactions on active AdMob/UMP flows) | Verify Google AdMob "Shared" definition with Play Data Safety SDK guide | Conditional on Legal 1.2 + Free tier (`AdMob`) / Legal 1.2 (`UMP`) | Advertising or marketing; Fraud prevention / Security | **Yes** (HTTPS/TLS) | Managed per Google Ads retention and device Ads ID controls | Google Mobile Ads, Google UMP |
| **Financial info — Purchase history** | **Conditional** (Optional Premium subscription purchase/entitlement status via Google Play Billing & RevenueCat) | Verify RevenueCat processor role (`REQUIRES LEGAL COUNSEL & REVENUECAT DATA SAFETY GUIDE`) | **Optional** (only if user purchases or restores `premium` subscription; card data handled strictly by Google Play) | App functionality (Subscription verification & entitlement management) | **Yes** (Google Play / RevenueCat HTTPS/TLS) | Subscription cancellation managed in Google Play Subscriptions; retention/deletion governed by Google Play & RevenueCat terms (**REQUIRES REVIEW**) | RevenueCat (`purchases_flutter 9.16.2`), Google Play Billing |
| **Health / Precise Location / Messages / Photos & Videos / Personal Account Info** | **No** (Not collected off-device by app) | **No** | N/A | Local-only cat profiles, memories, moods, collages, and local `photoUri` / `meowoirs_photos` / `collages` stay strictly on-device | N/A | Deleted locally in-app, via Android App Info storage clear, or uninstall (`allowBackup="false"`, `data_extraction_rules.xml` excludes backup/transfer) | Drift SQLite (`2.36.0`), `image_picker`, `LocalPhotoStorage`, `CollageRepository` |

---

## 3. Unresolved Questions Requiring Owner, Device & Legal Verification

1. **Google Mobile Ads (`5.3.1`) "Collected vs Shared" & Coarse Location:** Confirm against Google's official *Play Data Safety disclosure guide for Google Mobile Ads SDK* whether IP-derived coarse location, interaction signals, and GAID must be marked **Shared** when UMP allows personalized or non-personalized ads.
2. **RevenueCat (`9.16.2`) Data Safety Mapping:** Confirm against RevenueCat's official Google Play Data Safety documentation whether `Purchase history` and `User IDs` / `Device or other IDs` must be declared as **Collected** (and whether RevenueCat acts strictly as a service provider/processor under Google's definition).
3. **Firebase Crashlytics (`4.3.10`) & Installations (`3.15.2`) Optional Collection Disclosure:** Verify under Google Play Data Safety rules how opt-in crash logs (`diagnostics_consent_enabled`, default `false`) and FID must be marked ("Optional" vs "Collected if user opts in") and verify zero pre-consent Firebase network traffic on a physical Xiaomi 14T Release build.
4. **Target Audience / Age Policy (`13+` / General Audience vs Play Families):** Confirm Play Console Target Audience selection and verify consistency across Legal v1.2, UMP child-consent rules, and AdMob settings (`REQUIRES OWNER INPUT & LEGAL COUNSEL`).
5. **Physical Device Encryption, Retention & Legal Counsel Sign-Off:** Confirm HTTPS-only traffic across all SDK endpoints on a physical Android Release test device, finalize retention schedules/country disclosures (`KVKK Madde 9` / `GDPR` cross-border transfers), and obtain legal counsel approval for publisher contact/correspondence details before public store release.
