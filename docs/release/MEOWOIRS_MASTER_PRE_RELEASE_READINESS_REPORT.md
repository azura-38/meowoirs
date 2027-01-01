# MEOWOIRS — Master Pre-Release Readiness Report (Phase 2)

**Project:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\meowoirs_flutter`  
**Website / Root Docs:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs`  
**Application:** MEOWOIRS (`Every cat has a story.`)  
**Package / Bundle ID:** `com.limanex.meowoirs`  
**Version / Build Number:** `0.1.6+8`  
**Firebase Project:** `meowoirs`  
**Legal Version:** `1.2`  
**Effective Date Status:** `To be determined before publication`  
**Audit Host Environment:** Windows (no macOS/Xcode environment, no Apple Developer account)

---

## Status Labels Used Throughout This Report

- **`COMPLETED AND VERIFIED`** — Implemented and verified on Windows via source inspection, `flutter analyze`, `flutter test`, and static validation.
- **`IMPLEMENTED BUT NOT PLATFORM-VERIFIED`** — Authored/configured cleanly on Windows, cannot compile/execute natively until macOS/Xcode (or live device/store verification).
- **`REQUIRES OWNER INPUT`** — Requires owner identity/address facts, external console IDs/registrations, or publication-day selections.
- **`REQUIRES LEGAL COUNSEL`** — Requires review/sign-off by qualified Turkish/EU/UK privacy & consumer counsel.
- **`REQUIRES APPLE DEVELOPER ACCOUNT`** — Requires enrolled Apple Developer Program membership / App Store Connect access.
- **`REQUIRES MACOS/XCODE`** — Requires macOS hardware, Xcode, CocoaPods, and iOS Archive/Privacy Report checks.
- **`BLOCKED`** — Currently blocked for final production build/submission until prerequisite owner, legal, Apple, or macOS/Xcode items are resolved.

---

## 1. Executive Summary

- **Technical codebase & Windows-side cross-platform preparation:** Complete and clean (`flutter analyze`: `0` issues; `flutter test`: `759/759` passed). Android release configuration, Drift v1 local database, UMP + AdMob platform separation, Release-only Legal-1.2-gated Crashlytics, non-destructive `LocalPhotoStorage`, Turkish KVKK draft + 10-locale UI access, `PrivacyInfo.xcprivacy` Runner target integration, `Info.plist`, and `Podfile` are in place.
- **Release readiness reality:** MEOWOIRS is **NOT yet ready for store upload/publication** without completing remaining owner inputs (physical address, final effective/release dates, iOS AdMob IDs, iOS Firebase registration, `app-ads.txt`, temporary Crashlytics verification removal), legal counsel sign-off (KVKK Art. 5/6/9/10/11, GDPR/UMP, Data Safety/App Privacy), Apple Developer enrollment, and macOS/Xcode verification & archiving.

---

## 2. Overall Readiness Verdict

| Track | Overall Verdict | Summary |
|---|---|---|
| **Flutter Application Logic & Tests (Windows)** | **`COMPLETED AND VERIFIED`** | `759/759` tests passed; `flutter analyze` clean; local-first architecture, consent gates, AdMob separation, Crashlytics privacy isolation verified in tests. |
| **Turkish KVKK & Legal Documentation Drafts** | **`COMPLETED AND VERIFIED`** (Technical Draft) / **`REQUIRES LEGAL COUNSEL`** & **`REQUIRES OWNER INPUT`** (Sign-off) | All 10 legal sources synchronized (`1.2` / `To be determined before publication`), Turkish `KVKK_AYDINLATMA_METNI_TR.txt` drafted and accessible pre-consent & in Settings; awaits controller address, counsel sign-off, and launch-day date finalization. |
| **Android Google Play Release** | **`REQUIRES OWNER INPUT`** + **`REQUIRES LEGAL COUNSEL`** (then buildable AAB on Windows) | Code/manifest/signing ready; blocked before store upload by temporary `CRASHLYTICS_VERIFY_TEST` cleanup authorization, finalized effective date, counsel/Data Safety sign-off, and `app-ads.txt`. |
| **iOS Apple App Store Release** | **`BLOCKED`** (on Windows — **`REQUIRES APPLE DEVELOPER ACCOUNT`** + **`REQUIRES MACOS/XCODE`** + **`REQUIRES OWNER INPUT`**) | `Podfile`, `Info.plist`, `PrivacyInfo.xcprivacy`, `project.pbxproj` wiring, and `AdConfig`/`AdManager` guards are prepared (`IMPLEMENTED BUT NOT PLATFORM-VERIFIED`), but native build, `GoogleService-Info.plist`, iOS AdMob IDs, dSYM Run Script, and Xcode Privacy Report remain pending. |

---

## 3. Exact Files Changed (Current Phase 2 + Continuity Baseline)

### Created in Phase 2
1. `meowoirs_flutter/assets/legal/KVKK_AYDINLATMA_METNI_TR.txt` — Formal Turkish KVKK Law No. 6698 Aydınlatma Metni draft (**`COMPLETED AND VERIFIED`** as draft / **`REQUIRES LEGAL COUNSEL`** + **`REQUIRES OWNER INPUT`**).
2. `meowoirs_flutter/lib/services/photo_picker/local_photo_storage.dart` — Non-destructive photo persistence helper (`meowoirs_photos/`) protecting picked photos against OS picker cache eviction (**`COMPLETED AND VERIFIED`** on unit tests; native OS picker round-trip **`IMPLEMENTED BUT NOT PLATFORM-VERIFIED`** on real iOS hardware).
3. `meowoirs_flutter/test/services/local_photo_storage_test.dart` — Unit tests for `LocalPhotoStorage` (**`COMPLETED AND VERIFIED`**).
4. `docs/release/GOOGLE_PLAY_DATA_SAFETY_WORKSHEET.md` — Play Console Data Safety internal worksheet (**`REQUIRES OWNER INPUT`** + **`REQUIRES LEGAL COUNSEL`**).
5. `docs/release/APP_STORE_PRIVACY_WORKSHEET.md` — App Store Connect App Privacy internal worksheet (**`REQUIRES MACOS/XCODE`** + **`REQUIRES LEGAL COUNSEL`**).
6. `docs/release/OWNER_INPUT_REGISTER.md` — Structured owner-input register (**`REQUIRES OWNER INPUT`**).
7. `docs/release/LEGAL_COUNSEL_REVIEW.md` — Legal counsel review register (**`REQUIRES LEGAL COUNSEL`**).
8. `docs/release/MEOWOIRS_MASTER_PRE_RELEASE_READINESS_REPORT.md` — This master report (**`COMPLETED AND VERIFIED`**).

### Updated in Phase 2
1. `meowoirs_flutter/lib/core/localization/app_{en,tr,de,es,fr,it,ja,nl,pl,pt}.arb` & generated `app_localizations*.dart` — Added `legalTitleKvkkNotice` across all 10 supported locales (**`COMPLETED AND VERIFIED`**).
2. `meowoirs_flutter/lib/features/legal/legal_document.dart` & `legal_document_viewer.dart` — Added `LegalDocument.kvkkNotice` pointing to `assets/legal/KVKK_AYDINLATMA_METNI_TR.txt` (**`COMPLETED AND VERIFIED`**).
3. `meowoirs_flutter/lib/features/legal/legal_consent_gate_screen.dart` — Added `legal_consent_open_kvkk` tile before acceptance checkboxes (**`COMPLETED AND VERIFIED`**).
4. `meowoirs_flutter/lib/features/onboarding/pages/onboarding_page_4.dart` — Added `onboarding_open_kvkk` link row before onboarding completion (**`COMPLETED AND VERIFIED`**).
5. `meowoirs_flutter/lib/features/settings/settings_screen.dart` — Added `settings_open_kvkk` row in Privacy & Legal section + `super.key` on `_SettingsRow` (**`COMPLETED AND VERIFIED`**).
6. `meowoirs_flutter/lib/features/cats/add_cat_screen.dart` & `lib/features/memories/add_memory_screen.dart` — Wired `_pickPhoto()` through `LocalPhotoStorage.persistPickedPhoto(...)` (**`COMPLETED AND VERIFIED`**).
7. `meowoirs_flutter/assets/legal/PRIVACY_POLICY.txt`, `PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md`, `privacy.html` — Factual 1-sentence alignment describing on-device `meowoirs_photos` persistence (**`COMPLETED AND VERIFIED`**).
8. `meowoirs_flutter/test/legal/phase1_cleanup_test.dart`, `test/legal/legal_consent_gate_test.dart`, `test/release/cross_platform_legal_prep_test.dart` — Added KVKK enum/locale/pre-consent UI/document guards (**`COMPLETED AND VERIFIED`**).

*(Baseline from prior cross-platform & Phases 1.1–1.2 steps preserved: `ad_config.dart`, `ad_manager.dart`, `app_config.dart`, `ios/Podfile`, `ios/Runner/Info.plist`, `ios/Runner/PrivacyInfo.xcprivacy`, `ios/Runner.xcodeproj/project.pbxproj`, all 6 existing `assets/legal/*.txt`, `PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md`, `privacy.html`, `terms.html`.)*

---

## 4. Turkish KVKK Draft Status

- **File:** `meowoirs_flutter/assets/legal/KVKK_AYDINLATMA_METNI_TR.txt`
- **Status:** **`COMPLETED AND VERIFIED`** (technical draft synchronized with code) / **`REQUIRES OWNER INPUT`** (physical correspondence address, publication date) / **`REQUIRES LEGAL COUNSEL`** (Art. 5/6 legal basis validation, Art. 9 cross-border transfer regime, Art. 10/11 Tebliğ application mechanism).
- **Verified contents:**
  - Strictly distinguishes device-local SQLite/SharedPreferences/`meowoirs_photos` processing from Google SDK off-device processing (AdMob, UMP, Firebase Crashlytics, Firebase Installations) and voluntary `mailto:limanexsoftware@outlook.com` support emails.
  - Covers all 12 required processing activities in structured tabular form without assuming everything rests on explicit consent.
  - Refuses to fabricate an Art. 9 transfer mechanism, postal address, or tax/MERSIS registration; marks missing items with `[SAHİP GİRDİSİ GEREKLİ]` and `[HUKUK DANIŞMANI İNCELEMESİ]`.
  - Accessible in-app **before** legal acceptance on both `OnboardingPage4` (`onboarding_open_kvkk`) and `LegalConsentGateScreen` (`legal_consent_open_kvkk`), plus `SettingsScreen` (`settings_open_kvkk`), with non-empty localized titles in all 10 ARB locales.

---

## 5. Legal Document Consistency (`COMPLETED AND VERIFIED` Technical Sync / Pending Publication Date)

All **10** legal & website sources (`7` bundled `assets/legal/*.txt` including `KVKK_AYDINLATMA_METNI_TR.txt`, `PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md`, `privacy.html`, and `terms.html`) + `AppConfig`:
- **Legal Version:** `1.2` across every source (**`COMPLETED AND VERIFIED`**).
- **Effective Date Placeholder:** `To be determined before publication` across every source (**`COMPLETED AND VERIFIED`**). Zero occurrences of `24 November 2026` or `December 1, 2026` remain in `lib/` or any of the 10 legal/HTML files.
- **UI Representation:** `LegalConsentGateScreen` and `OnboardingPage4` use `AppConfig.hasFinalizedLegalEffectiveDate` + `legalConsentVersionBadgePending(...)` across all 10 locales, rendering `"Legal Version 1.2 · Effective date: To be determined before publication"` rather than misrepresenting it as already effective (**`COMPLETED AND VERIFIED`**).
- **Consent Versioning Invariant:** `LegalConsentRecord.isSatisfiedFor('1.2')` stores accepted Legal/Privacy/Terms version `'1.2'` + UTC timestamp, so setting the publication date later does not corrupt consent persistence or force a version bump (**`COMPLETED AND VERIFIED`**).

---

## 6. Complete Data Inventory (Verified From Source Code)

| # | Data Category | Origin / Trigger | Stays On-Device? | Transmitted Off-Device? | Receiving Service | Optional? | Consent Required? | Retention & Deletion | Code Location |
|---|---|---|---|---|---|---|---|---|---|
| 1 | **Cat Profiles** (`id`, `name`, `type` HOME/STREET, `photoUri`, `note`, `createdAt`) | User adds/edits cat in `AddCatScreen` | **Yes** (`meowoirs_database.sqlite`, `cats`) | **No** | None (device only) | `name`/`type` required to create cat; `photoUri`/`note` optional | Local-only storage disclosed in Legal `1.2` | Deleted row-by-row via `deleteCat` (memories retained with `catName` snapshot); uninstall/clear data removes DB | `lib/data/database/tables/cats_table.dart`, `drift_meowoirs_repository.dart` |
| 2 | **Memories / Journal Entries** (`id`, `catId`, `catName`, `note`, `photoUri`, `catMood`, `userMood`, `createdAt`) | User adds/edits memory in `AddMemoryScreen` | **Yes** (`meowoirs_database.sqlite`, `memories`) | **No** | None (device only) | Note & cat required; photo & moods optional | Local-only storage disclosed in Legal `1.2` | Deleted via `deleteMemory`; never deletes original gallery photo | `lib/data/database/tables/memories_table.dart`, `drift_meowoirs_repository.dart` |
| 3 | **Selected Photos & App Copies** | `ImagePicker.pickImage(source: ImageSource.gallery)` + `LocalPhotoStorage.persistPickedPhoto` | **Yes** (`<AppDocs>/meowoirs_photos/<uuid>.<ext>`) | **No** | None (never sent to Firebase/AdMob/LIMANEX) | Optional | iOS prompts `NSPhotoLibraryUsageDescription`; Android uses system picker with no broad storage permission | Sandbox copy stays on device until storage cleared/uninstalled; original gallery image untouched | `lib/services/photo_picker/local_photo_storage.dart`, `add_cat_screen.dart`, `add_memory_screen.dart` |
| 4 | **User Preferences** (`nickname` max 30 chars, `avatarId`, `favoriteCatId`, `themeMode`, `languageCode`, `memoriesViewMode`, `onboardingCompleted`) | Onboarding & Settings | **Yes** (`SharedPreferences`) | **No** | None | Optional | Local app functionality | Overwritten/cleared on app storage clear or uninstall | `lib/data/repositories/preferences_repository.dart` |
| 5 | **Legal Consent Records** (`accepted_legal_version`, `accepted_privacy_policy_version`, `accepted_terms_version`, `accepted_legal_at`) | User taps Accept in `OnboardingPage4` or `LegalConsentGateScreen` | **Yes** (`SharedPreferences`) | **No** | None | Mandatory gate to use app | Explicit unchecked checkboxes required | Persisted locally until app storage cleared or uninstall | `lib/data/models/legal_consent_record.dart`, `preferences_repository.dart` |
| 6 | **Interstitial Launch Counters** (`key_launch_count`, `key_current_threshold`, `key_total_launches`) | App cold start (`main.dart`) via `LaunchCounterManager` | **Yes** (`SharedPreferences`) | **No** | None | Automatic local pacing (5–7 launch cycle; never shown 1–4) | Not transmitted; paces ads triggered after UMP | Reset per cycle (`key_launch_count = 0`); deleted on app clear/uninstall | `lib/services/ads/launch_counter_manager.dart`, `main.dart` |
| 7 | **Voluntary Support / Bug-Report Emails** (`appVersion`, `build`, `platform`, `manufacturer`, `model`, `osVersion`, sanitized `lastErrorType`/`Msg`/`Time`, AdMob init/UMP state, user's text + email address) | User taps Reach Us -> Report Bug in `SettingsScreen` | Mail client opened on device | **Only if user sends** email in their mail app | `limanexsoftware@outlook.com` (via mail provider) | **Strictly optional** (zero cat/journal/photo data attached) | User initiates and sends | Retained only while troubleshooting or until deleted on request | `lib/features/settings/settings_screen.dart:292-392` |
| 8 | **Firebase Crashlytics Diagnostics** (stack traces, `SanitizedCrashException` / `LocalDatabaseException`, OS, device model, app version) | Fatal/non-fatal errors in Release builds | Managed by Crashlytics SDK cache until upload | **Yes (Release + Legal `1.2` only)** | Google LLC (Firebase Crashlytics) | Automatic in Release **only after Legal 1.2** | **Gated behind Legal `1.2` + `kReleaseMode`** (disabled natively by default on Android & iOS) | Governed by Google/Firebase retention schedules; raw paths/SQL args stripped | `lib/services/crashlytics/crashlytics_service.dart`, `AndroidManifest.xml`, `Info.plist` |
| 9 | **Firebase Installations Technical Metadata** (Firebase Installation ID / FID, session routing metadata) | Initialized when `Firebase.initializeApp()` runs for Crashlytics | Cached locally by Firebase SDK | **Yes (Release + Legal `1.2` only)** | Google LLC (Firebase Installations) | Automatic dependency of Crashlytics once initialized | **Gated behind Legal `1.2` + `kReleaseMode`** | Governed by Google/Firebase retention | `firebase_core` / `firebase_crashlytics` triggered via `CrashlyticsService` |
| 10 | **Google AdMob Advertising Data** (GAID on Android where permitted, IP address, device specs, impressions/clicks) | Banner / Interstitial requests via `AdManager` | No remote journal access | **Yes (after Legal `1.2` + UMP `canRequestAds`)** | Google LLC / Google Ireland Ltd. (AdMob) | Non-Debug Release ads; iOS unconfigured IDs currently skip safely | **Gated behind Legal `1.2` + UMP `canRequestAds`**; no ATT/IDFA on iOS | Governed by Google Ads retention & OS ad ID reset controls | `lib/services/ads/ad_manager.dart`, `ad_config.dart` |
| 11 | **Google UMP Consent Signals** (`requestConsentInfoUpdate`, `canRequestAds`, `ConsentStatus`, `PrivacyOptionsRequirementStatus`) | `AdManager.initializeAdsIfLegallyConsented` | Cached by UMP SDK | **Yes (after Legal `1.2`)** | Google LLC (UMP) | Required when UMP form applies | Pre-ad consent gate (`canRequestAds`) | Reviewable in Settings -> Privacy Policy Viewer when required | `lib/services/ads/ad_manager.dart`, `legal_document_viewer.dart` |
| 12 | **External Studio Links** (`limanexstudio.com`, Google Play `com.limanex.vitacase`, web fallback) | User taps "Try Our Other Apps" / VitaCase CTA or Privacy Web link | No app data sent automatically | Opens external browser/Play Store | External OS browser / Play Store / `limanexstudio.com` | **Strictly optional** | User tap required | Governed by destination site/store policies | `lib/features/profile/limanex_apps_showcase_screen.dart`, `legal_document_viewer.dart` |

*(Font audit note: `GoogleFonts.config.allowRuntimeFetching = false` verified in `lib/main.dart:26` — no pre-consent requests to `fonts.gstatic.com`.)*

### Drift Database Migration Assessment (**`COMPLETED AND VERIFIED`**)
- `MeowoirsDatabase` (`schemaVersion => 1`) uses `LazyDatabase` pointing to `<getApplicationDocumentsDirectory()>/meowoirs_database.sqlite` with `MigrationStrategy(onCreate: createAll, onUpgrade: ...)` (`meowoirs_database.dart:21-41`).
- No destructive `destructiveFallback` exists; schema remains untouched at version `1`. When v2 is ever needed, additive `onUpgrade` steps (`from < 2`) will preserve existing user data safely.

### Backup & Platform Storage Assessment (**`COMPLETED AND VERIFIED`** for Android / **`IMPLEMENTED BUT NOT PLATFORM-VERIFIED`** for iOS)
- **Android:** `AndroidManifest.xml` sets `android:allowBackup="false"`, `android:fullBackupContent="false"`, and `android:dataExtractionRules="@xml/data_extraction_rules"`, and `data_extraction_rules.xml` explicitly excludes `root`, `file`, `database`, `sharedpref`, and `external` from both `<cloud-backup>` and `<device-transfer>`. Local data cannot silently leak to Android Auto Backup.
- **iOS:** Data lives inside the iOS Application Sandbox (`Documents/meowoirs_database.sqlite`, `Documents/meowoirs_photos/`, `NSUserDefaults`). Apple iCloud / encrypted Finder backups follow user-controlled OS device backup settings unless excluded via OS resource values; legal documents (`PRIVACY_POLICY.txt`, `TERMS_OF_SERVICE.txt`, `DATA_DELETION_POLICY.txt`, `KVKK_AYDINLATMA_METNI_TR.txt`, `privacy.html`, `terms.html`) accurately state this platform distinction.

---

## 7. Photo Persistence Findings (**`COMPLETED AND VERIFIED`** on Unit Tests / **`IMPLEMENTED BUT NOT PLATFORM-VERIFIED`** on Physical iOS)

- **Root Risk Identified Before Fix:** Previously, `_pickPhoto()` in `add_cat_screen.dart` and `add_memory_screen.dart` stored `xfile.path` directly. On Android/iOS, `image_picker` copies picked gallery images into temporary cache paths (`cache/image_picker...` or `tmp/`), which the OS can evict across reboots/storage pressure, causing `File(uri).existsSync()` in `MemoryThumbnail` to fall back to the placeholder icon!
- **Non-Destructive Fix Implemented:** Added `LocalPhotoStorage.persistPickedPhoto(...)` (`lib/services/photo_picker/local_photo_storage.dart`), which copies picked files into `<ApplicationDocumentsDirectory>/meowoirs_photos/<uuid>.<ext>` while leaving gallery originals intact, keeping non-existent mock paths unchanged for tests, and providing `resolveExistingFileSync(...)` to handle iOS container UUID path rotation without touching SQLite schema v1.
- **Note for Existing Users (pre-`0.1.6+8`):** Photos attached prior to this change whose cached `xfile.path` has not yet been evicted continue rendering if still present on disk; newly selected photos from this build onward are copied into `meowoirs_photos/`. Gallery backup responsibility remains user-managed.

---

## 8. Google Play Data Safety Worksheet Status

- **Document:** `docs/release/GOOGLE_PLAY_DATA_SAFETY_WORKSHEET.md`
- **Status:** **`REQUIRES OWNER INPUT`** + **`REQUIRES LEGAL COUNSEL`** (worksheet drafted against verified SDK usage; Play Console untouched).
- Key unresolved verifications before Play Console submission: AdMob "Collected vs Shared" classification under `google_mobile_ads` `5.3.1`, IP-derived coarse location checkbox, Firebase Crashlytics/Installations FID `Required` flag.

---

## 9. Apple App Store Privacy Worksheet Status

- **Document:** `docs/release/APP_STORE_PRIVACY_WORKSHEET.md`
- **Status:** **`REQUIRES APPLE DEVELOPER ACCOUNT`** + **`REQUIRES MACOS/XCODE`** + **`REQUIRES LEGAL COUNSEL`** (worksheet drafted; App Store Connect untouched).
- Explicitly warns that `NSPrivacyTracking = false` in `PrivacyInfo.xcprivacy` alone does **not** prove non-tracking for the whole app without running **Xcode Privacy Report** and verifying GMA/UMP no-ATT behavior.

---

## 10. iOS Technical Readiness Final Audit

| Item | Status | Observed Verification / Notes |
|---|---|---|
| Bundle ID (`com.limanex.meowoirs`) & Deployment Target (`13.0`) | **`COMPLETED AND VERIFIED`** (static) / **`REQUIRES MACOS/XCODE`** (build) | Present in `ios/Runner.xcodeproj/project.pbxproj` (`PRODUCT_BUNDLE_IDENTIFIER = com.limanex.meowoirs`, `IPHONEOS_DEPLOYMENT_TARGET = 13.0`). |
| `ios/Podfile` (`platform :ios, '13.0'`, `use_frameworks!`, `use_modular_headers!`) | **`IMPLEMENTED BUT NOT PLATFORM-VERIFIED`** | Created on Windows; requires `cd ios && pod install` on macOS. |
| `ios/Runner/Info.plist` | **`COMPLETED AND VERIFIED`** (static) / **`REQUIRES OWNER INPUT`** + **`REQUIRES MACOS/XCODE`** | `FirebaseCrashlyticsCollectionEnabled = false`; `NSPhotoLibraryUsageDescription` present; Android `GADApplicationIdentifier` (`5877011177866406`) removed (`0` occurrences); `NSUserTrackingUsageDescription` omitted (no ATT); zero fabricated `SKAdNetworkItems`. |
| `ios/Runner/PrivacyInfo.xcprivacy` + `project.pbxproj` target wiring | **`IMPLEMENTED BUT NOT PLATFORM-VERIFIED`** | Declares `NSPrivacyTracking = false` and `NSPrivacyAccessedAPICategoryUserDefaults` (`CA92.1`); wired once (`A7C147012F900001007C117D` / `A7C147022F900001007C117D`) into `Runner` Resources phase (excluded from `RunnerTests`); Xcode parse + Privacy Report unverified until macOS. |
| `ios/Runner/GoogleService-Info.plist` | **`REQUIRES OWNER INPUT`** + **`REQUIRES MACOS/XCODE`** | Confirmed absent (`False`); never fabricated. Must be downloaded from Firebase Console (`meowoirs`) and added to `Runner` in Xcode. |
| Crashlytics dSYM upload Run Script | **`REQUIRES MACOS/XCODE`** | Must be added in Xcode Build Phases (`"${PODS_ROOT}/FirebaseCrashlytics/run"`). |
| `AdConfig` & `AdManager` iOS separation | **`COMPLETED AND VERIFIED`** | `iosProductionAppId`/`BannerId`/`InterstitialId` empty `''`; `AdConfig.resolve(..., isIOS: true).isConfigured` is `false` in Release, `true` in Debug/Profile (Google official iOS test IDs); `AdManager` unit-tested to skip unconfigured init/UMP/requests safely. |
| `AppDelegate.swift` & `SceneDelegate.swift` | **`COMPLETED AND VERIFIED`** (static) / **`REQUIRES MACOS/XCODE`** | Standard Flutter implicit engine / scene delegates; no custom native APIs requiring extra privacy declarations. |
| App Icons & `LaunchImage.png` | **`REQUIRES OWNER INPUT`** / **`REQUIRES MACOS/XCODE`** | `LaunchImage.png` is still a 68-byte white placeholder; `flutter_launcher_icons` iOS config in `pubspec.yaml` requires Xcode visual verification. |
| Code Signing / `DEVELOPMENT_TEAM` / Apple Developer Program | **`REQUIRES APPLE DEVELOPER ACCOUNT`** + **`REQUIRES MACOS/XCODE`** | Currently `CODE_SIGN_STYLE = Automatic` with no `DEVELOPMENT_TEAM`. |

*(Native iOS build readiness is explicitly **NOT** verified without macOS/Xcode.)*

---

## 11. Android Release Readiness Audit (No Android Functionality Altered)

| Item | Status | Observed Details |
|---|---|---|
| Package ID & Version | **`COMPLETED AND VERIFIED`** | `namespace = "com.limanex.meowoirs"`, `applicationId = "com.limanex.meowoirs"`, `version: 0.1.6+8` (`pubspec.yaml`, `build.gradle.kts`, `AppConfig`). |
| Target / Compile / Min SDK | **`COMPLETED AND VERIFIED`** | `compileSdk = 36`, `targetSdk = 36`, `minSdk = 26` (`build.gradle.kts:15,29-30`). |
| Release Signing Safeguard | **`COMPLETED AND VERIFIED`** | Fail-fast `preReleaseBuild` check in `build.gradle.kts:98-109` aborts Release if keystore properties/env vars are missing; never falls back to debug signing. |
| AdMob Production IDs & UMP | **`COMPLETED AND VERIFIED`** | `AndroidManifest.xml` (`~4355156867`), `MobileAdsInitProvider` removed (`tools:node="remove"`), `AdConfig` Android IDs unchanged, UMP `canRequestAds` + Legal `1.2` gate intact. |
| Firebase & Crashlytics Gate | **`COMPLETED AND VERIFIED`** | `google-services.json` present (`project_id: "meowoirs"`, `package_name: "com.limanex.meowoirs"`); manifest sets `firebase_crashlytics_collection_enabled = false`; Release + Legal `1.2` runtime gating intact. |
| **Temporary Crashlytics Verification Instrumentation** | **`REQUIRES OWNER INPUT`** (cleanup before final build) | **Still present (dormant by default):** `CrashlyticsService.releaseVerificationTriggerEnabled` (`CRASHLYTICS_VERIFY_TEST`, `defaultValue: false` at `crashlytics_service.dart:34-37`), `_logVerification` (`lines 306-317`), `recordTemporaryReleaseVerificationEventIfAuthorized` (`lines 331-399`), `_verificationLoggerOverride` (`line 57`), and caller block in `main.dart:86-91`. **Must be removed before final store AAB/IPA production builds.** |
| Android Backup Exclusions & Permissions | **`COMPLETED AND VERIFIED`** | `allowBackup="false"`, `fullBackupContent="false"`, `data_extraction_rules.xml`; zero camera/broad storage permissions declared. |
| `app-ads.txt` & Play Console Declarations | **`REQUIRES OWNER INPUT`** + **`REQUIRES LEGAL COUNSEL`** | `app-ads.txt` not yet present in repo root (`Test-Path "app-ads.txt"` -> `False`); needs hosting at `https://limanexstudio.com/app-ads.txt`. Audience / Content Rating (`13+`, lifestyle memory journal) & Data Safety form pending. |

---

## 12. Website Legal Readiness

- **Inspected files:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\privacy.html` & `terms.html`.
- **Verified aligned:** Responsive `@media (max-width: 640px)` layout, publisher/app identity (`Hakkı Burak Özkan (LIMANEX)`, `Meowoirs`), Legal Version `1.2`, pending Effective Date `To be determined before publication`, zero Android AdMob IDs (`0` matches), zero contradictory `"no data collected"` claims, footer navigation links to `https://limanexstudio.com`, `/privacy/meowoirs`, `/terms/meowoirs`.
- **Remaining website gaps (`REQUIRES OWNER INPUT` + `REQUIRES LEGAL COUNSEL`):**
  1. Add Turkish KVKK Aydınlatma Metni (`KVKK_AYDINLATMA_METNI_TR.txt` content) on `limanexstudio.com` (and/or link it from `privacy.html` header/navigation so Turkish web users have equivalent pre-download access).
  2. Insert finalized correspondence address and finalized Effective Date on publication day.
  3. Host `app-ads.txt` at `https://limanexstudio.com/app-ads.txt` and deploy final `privacy.html`, `terms.html`, and KVKK page to production web hosting (**not deployed in this phase**).

---

## 13. Owner Input Register

Completed and maintained in: `docs/release/OWNER_INPUT_REGISTER.md` (**`REQUIRES OWNER INPUT`** — 17 explicit items mapped with purpose, file locations, publication blockers, and legal review flags).

---

## 14. Legal Counsel Review Register

Completed and maintained in: `docs/release/LEGAL_COUNSEL_REVIEW.md` (**`REQUIRES LEGAL COUNSEL`** — 10 legal workstreams covering KVKK Art. 5/6/9/10/11, GDPR/UK GDPR, Google international transfers, AdMob/UMP consent, children's privacy/age, controller identity/address, store worksheets, Terms/indemnification, and consumer/DSA law; zero false legal sign-off).

---

## 15. `flutter analyze` Result (**`COMPLETED AND VERIFIED`**)

- Command: `C:\flutter\bin\flutter.bat analyze` (executed after final edits)
- Result: **`No issues found! (ran in 7.7s)`** — exit code `0`.

---

## 16. Full `flutter test` Result (**`COMPLETED AND VERIFIED`**)

- Command: `C:\flutter\bin\flutter.bat test` (executed after final edits)
- Result: **`759/759` passed (`All tests passed!`)**, exit code `0`, `0` skipped, `0` failed.
- Verified coverage includes: `local_photo_storage_test.dart`, `phase1_cleanup_test.dart`, `legal_consent_gate_test.dart` (including `legal_consent_open_kvkk` pre-acceptance access & all 10 locales), `cross_platform_legal_prep_test.dart` (iOS config, `AdConfig`/`AdManager`, `project.pbxproj` `PrivacyInfo.xcprivacy` target wiring, 10 legal sources consistency + KVKK content), `release_metadata_test.dart`, `ump_release_audit_test.dart`, `p4_1_remediation_test.dart`, `ad_config_separation_test.dart`, `crashlytics_runtime_privacy_test.dart`, and full UI/repository regression suites.

---

## 17. Static Validation Results (**`COMPLETED AND VERIFIED`**)

- `flutter gen-l10n`: exited `0` (all 10 locales up to date).
- Stale `24 November 2026` / `December 1, 2026` matches in `lib/` + all `10` legal/HTML sources: **`0`**.
- Android AdMob ID (`5877011177866406`) matches in `ios/` + all `10` legal/HTML sources: **`0`**.
- `ios/Runner/GoogleService-Info.plist` exists: **`False`** (not fabricated).
- Secret / placeholder credential / disallowed iOS plist key matches in `ios/` XML (stripped comments): **`0`**.
- Legal/HTML files containing `To be determined before publication` & `1.2`: **`10 / 10`**.
- `ios/Runner.xcodeproj/project.pbxproj` `PrivacyInfo.xcprivacy` occurrences: **`6`** (single `PBXFileReference`, single `PBXBuildFile`, single `Runner` group entry, single `Runner` Resources build-phase entry, excluded from `RunnerTests`); brace balance **`76 / 76`**.

---

## 18. Unverified Items (`IMPLEMENTED BUT NOT PLATFORM-VERIFIED` / `BLOCKED`)

1. Real macOS `flutter pub get` + `cd ios && pod install` resolution of [Podfile](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Podfile).
2. Xcode parsing of [project.pbxproj](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Runner.xcodeproj/project.pbxproj) and **Xcode Privacy Report** aggregation across `Google-Mobile-Ads-SDK`, `GoogleUserMessagingPlatform`, `FirebaseCore`, `FirebaseCrashlytics`, `FirebaseInstallations`, `sqlite3`, and `Flutter.xcframework`.
3. Real iOS runtime testing on physical hardware: `LocalPhotoStorage` picker + container persistence across iOS upgrades, UMP consent form, iOS AdMob test & production fill, and Crashlytics iOS dSYM symbolication.
4. Production Android AAB / iOS IPA builds (not authorized or executed in this phase).

---

## 19. Items Requiring Apple Developer Account (`REQUIRES APPLE DEVELOPER ACCOUNT`)

1. Enroll in Apple Developer Program (`Hakkı Burak Özkan`).
2. Obtain Apple Team ID (`DEVELOPMENT_TEAM`).
3. Register App ID `com.limanex.meowoirs` and create signing certificates/provisioning profiles.
4. Create the App Store Connect record, age rating, trader/DSA compliance info, and App Privacy questionnaire.

---

## 20. Items Requiring macOS / Xcode (`REQUIRES MACOS/XCODE`)

1. Pull repository on macOS and run `flutter pub get` -> `cd ios && pod install`.
2. Open `ios/Runner.xcworkspace` in Xcode and set **Signing & Capabilities** (`DEVELOPMENT_TEAM`).
3. Download real `GoogleService-Info.plist` for `com.limanex.meowoirs` from Firebase (`meowoirs`) and add to `Runner` target (**Copy items if needed**).
4. Add Firebase Crashlytics dSYM `upload-symbols` Run Script build phase (`"${PODS_ROOT}/FirebaseCrashlytics/run"`) and verify `DWARF with dSYM File` for Release.
5. Register iOS app in Google AdMob Console (and UMP privacy message), insert real iOS App/Banner/Interstitial IDs into `AdConfig` & `Info.plist` (`GADApplicationIdentifier` + official Google `SKAdNetworkItems`).
6. Confirm `PrivacyInfo.xcprivacy` in `Runner` **Copy Bundle Resources**, polish `LaunchImage` / `LaunchScreen` & `AppIcon`, and run **Xcode Privacy Report**.
7. Test on a physical iOS device and build/validate Release Archive for TestFlight / App Store.

---

## 21. Publication-Day Checklist

1. **Legal Counsel & Owner Completion:** Finalize physical correspondence address + Turkish KVKK review (`LEGAL_COUNSEL_REVIEW.md` & `OWNER_INPUT_REGISTER.md`), and obtain sign-off on all English & Turkish `1.2` documents.
2. **Synchronize Final Effective Date:** Replace `To be determined before publication` simultaneously across `AppConfig.currentLegalEffectiveDate`, all `7` files in `assets/legal/*.txt` (including `KVKK_AYDINLATMA_METNI_TR.txt`), `PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md`, `privacy.html`, `terms.html`, and test assertions (keep Legal Version `1.2`).
3. **Remove Temporary Crashlytics Verification Instrumentation:** Strip `CRASHLYTICS_VERIFY_TEST` / `MEOWOIRS_CRASHLYTICS_VERIFY` lines in `crashlytics_service.dart` (`lines 34-37, 57, 306-317, 331-399`) and `main.dart` (`lines 86-91`), plus verification tests referencing them.
4. **Deploy Website Legal Pages & `app-ads.txt`:** Publish finalized `privacy.html`, `terms.html`, Turkish KVKK page, and `app-ads.txt` to `limanexstudio.com`; verify HTTP `200` HTTPS responses.
5. **Complete iOS Native Setup on macOS/Xcode:** Populate real iOS AdMob IDs, `SKAdNetworkItems`, `GoogleService-Info.plist`, Crashlytics dSYM Run Script, Team ID signing, and verify Xcode Privacy Report.
6. **Final Pre-Submit Verification:** Re-run `flutter analyze` and full `flutter test`, build & verify signed Android AAB and signed iOS IPA/Archive on physical Android & iOS devices (Legal `1.2` gate, UMP, non-fatal Crashlytics & dSYM symbolication, banner/interstitial ads, `LocalPhotoStorage` photo persistence).
7. **Submit Coordinated Release:** Complete Play Data Safety & App Store App Privacy questionnaires using verified Xcode Privacy Report & Play SDK guides, then release Android & iOS together when ready.
