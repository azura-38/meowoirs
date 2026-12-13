# MEOWOIRS (`0.1.6+8`) — Cross-Platform Release Readiness & Crashlytics Diagnostic Audit

**Project:** MEOWOIRS  
**Company / Studio Brand:** LIMANEX (Hakkı Burak Özkan, Independent Individual Developer)  
**Package / Bundle Identifier:** `com.limanex.meowoirs`  
**Current App Version:** `0.1.6+8` (`versionName: '0.1.6'`, `versionCode: 8`)  
**Firebase Project:** `meowoirs`  
**Current Legal Version in App & Website:** `1.2` (`24 November 2026`; Planned Target Effective Date: `December 1, 2026`)  
**Platforms Audited:** Android (Google Play) and iOS (Apple App Store)  
**Audit Date:** `2026-11-29`

> **PUBLICATION VERDICT — DO NOT PUBLISH YET**  
> **MEOWOIRS is NOT ready for public production release on Google Play or Apple App Store** until the blocking **P0** items for the target platform and legal effective-date synchronization are resolved.  
> - **No APK, AAB, or IPA was built during this audit**, no device install or test crash trigger was executed, and nothing was uploaded or published.

---

## Executive Summary & Modified Files (Phase 1)

### Files Modified in Phase 1 (Temporary Crashlytics Diagnostic Instrumentation)
1. `meowoirs_flutter/lib/services/crashlytics/crashlytics_service.dart`
   - Added `_logVerification(...)` using prefix `MEOWOIRS_CRASHLYTICS_VERIFY`, injectable `@visibleForTesting verificationLogger`, and `_recordNonFatalWithOutcome(...)` inside `recordTemporaryReleaseVerificationEventIfAuthorized(...)` (lines `333–400`).
   - Emits **zero** logs unless `CRASHLYTICS_VERIFY_TEST=true` (`triggerEnabledOverride ?? releaseVerificationTriggerEnabled`).
   - Logs all 10 stages (`VERIFY_START`, `PLATFORM_CHECK`, `RELEASE_CHECK`, `LEGAL_CONSENT_CHECK`, `CRASHLYTICS_INITIALIZED`, `COLLECTION_ENABLED`, `TEST_EVENT_CALL`, `TEST_EVENT_SUCCESS`, `TEST_EVENT_FAILURE`, `VERIFY_SKIPPED`) using only booleans, fixed reason codes (`NON_ANDROID`, `NON_RELEASE`, `LEGAL_CONSENT_NOT_ACCEPTED`, `CRASHLYTICS_NOT_INITIALIZED`, `COLLECTION_DISABLED`, `ALREADY_SENT_THIS_SESSION`), and sanitized exception runtime type names (`type=...`).
   - Zero PII, zero `SharedPreferences` dumps, zero cat names or journal text, zero raw error messages, zero stack traces, zero fatal crashes, and strict one-shot execution per process.
   - `meowoirs_flutter/lib/main.dart` (`lines 77–92`) required no edits because `initializeStartupCrashlyticsIfLegallyConsented` already gates the temporary trigger behind `if (CrashlyticsService.releaseVerificationTriggerEnabled)` after `enableCollectionIfLegallyConsented`.
2. `meowoirs_flutter/test/services/crashlytics_runtime_privacy_test.dart`
   - Updated Tests `9–10` and added Test `11` verifying: default flag `false` emits zero logs/events; every `VERIFY_SKIPPED` condition logs accurately; successful Android Release + Legal `1.2` + initialized flow logs `TEST_EVENT_CALL` → `TEST_EVENT_SUCCESS` once; failed recording logs only sanitized `TEST_EVENT_FAILURE type=_SensitiveException` with no message/stack/PII and suppresses duplicate attempts.

### Phase 1 Static Analysis & Test Verification
- `flutter analyze`: **`No issues found!`** (`7.6s`)
- Targeted Crashlytics & Legal suites (`crashlytics_runtime_privacy_test.dart`, `crashlytics_service_test.dart`, `p4_1_remediation_test.dart`, `p5_1_remediation_test.dart`): **`39/39 passed`**
- Full automated `flutter test` suite: **`746/746 passed`** (`0` failed, `0` skipped)

---

## Report 1: Android / Google Play Readiness

### A. Build & Configuration Audit
| Item | Status | Evidence & Details |
|---|---|---|
| `applicationId` & `namespace` | **PASS** | `com.limanex.meowoirs` in `android/app/build.gradle.kts` (lines 14, 28). |
| `versionCode` & `versionName` | **PASS** | `0.1.6+8` in `pubspec.yaml` (line 4) and `lib/core/config/app_config.dart` (lines 32–35). |
| `compileSdk` / `targetSdk` / `minSdk` | **PASS** | `compileSdk = 36`, `targetSdk = 36`, `minSdk = 26` in `android/app/build.gradle.kts`. Exceeds current Google Play target API mandates. |
| AGP / Gradle / Kotlin / Flutter | **PASS** | AGP `8.11.1`, Kotlin `2.2.20` (`android/settings.gradle.kts` lines 22–23), Gradle `8.14` (`gradle-wrapper.properties`), Flutter `3.41.0` / Dart `3.11.0`. |
| Release signing & upload key | **PASS** | `android/keystore.properties` and `android/meowoirs-release-key` configured. `build.gradle.kts` (`lines 86–107`) forbids debug fallback and aborts at `:app:preReleaseBuild` with `GradleException` if signing credentials are missing. Previously verified certificate SHA-256: `d17f35b654f5698ccef3bfa36cbe1d8d31bb7b38fadbec74f4f13bdfa6ce64c1` (no APK/AAB rebuilt in this task). |
| ProGuard / R8 & Mapping Upload | **WARNING** | Standard Flutter Release R8 shrinking applies, but no custom `android/app/proguard-rules.pro` file is configured and Crashlytics R8 deobfuscation mapping upload has not been live-verified in Firebase Console. |
| `AndroidManifest.xml`, Permissions & Backups | **PASS** | Uses `INTERNET`, `ACCESS_NETWORK_STATE`, and SDK-merged `AD_ID` / AdServices / Firebase permissions; declares **no** `CAMERA`, `READ_MEDIA_IMAGES`, or `READ_EXTERNAL_STORAGE`; sets `android:allowBackup="false"` and excludes cloud backup & device transfer via `android/app/src/main/res/xml/data_extraction_rules.xml`; removes `MobileAdsInitProvider` (`tools:node="remove"`). |
| Network Security Configuration | **PASS** | No cleartext-traffic exceptions enabled; relies on Android default TLS-required platform behavior (no `network_security_config.xml` permitting HTTP needed or declared). |
| Firebase Configuration | **PASS** | `android/app/google-services.json` present (`project_id: "meowoirs"`, `package_name: "com.limanex.meowoirs"`, `mobilesdk_app_id: "1:327952023374:android:eda1f2b9eb9e6c2bfd681f"`), plugins `com.google.gms.google-services:4.4.2` & `com.google.firebase.crashlytics:3.0.3`, manifest `firebase_crashlytics_collection_enabled = false`. |
| AdMob Configuration | **PASS** | Production App ID `ca-app-pub-5877011177866406~4355156867`, Banner `.../2930394553`, Interstitial `.../2195897382`; Debug & Profile use official Google test ad units (`lib/services/ads/ad_config.dart`). |

### B. Application Functionality Audit
| Item | Status | Evidence & Details |
|---|---|---|
| Onboarding, Legal Gate, Home, Cats, Memories, Story, Deletion, Navigation, Back-Button, Empty/Error States | **PASS** | Core flows covered across `746/746` automated tests (`p5_1_remediation_test.dart`, `ump_release_audit_test.dart`, `settings_screen_test.dart`, etc.). Product design stays strictly a local-first memory journal (zero veterinary, diagnosis, or pet-management checklists). `DebugCenterScreen` is inaccessible in Release/Profile (`AppConfig.isDebugCenterAccessible`). |
| Image Picking & Local Persistence | **WARNING** | `image_picker` stores local path/URI references (`photoUri`) in SQLite without copying selected photos into a dedicated permanent app folder. Disclosed in `PRIVACY_POLICY.txt` §6, but long-term OS picker-cache retention across Android OS upgrades/cleanups is `NOT TESTED`. |
| Database Migration & Schema | **WARNING** | Drift `schemaVersion => 1` (`meowoirs_database.dart:22`) works offline; `onUpgrade` (`lines 28–33`) is currently a no-op comment placeholder (safe only while version remains `1`; requires migration logic and tests before any future `schemaVersion = 2`). |
| Offline Operation & Restart Behavior | **PASS** | Local SQLite + `SharedPreferences` work completely offline; `GoogleFonts.config.allowRuntimeFetching = false` prevents startup font network requests (`main.dart:26`). Persisted Legal `1.2` + onboarding survive restart verified by tests. |
| Localization (10 Languages) | **WARNING** | `en` and `tr` are complete, whereas `meowoirs_flutter/untranslated_messages.json` reports **131 untranslated keys** in each of `de`, `es`, `fr`, `it`, `ja`, `nl`, `pl`, and `pt` (falling back to English UI labels on core Home/Cats/Memories/My Story screens). |
| Accessibility, Compact/Tablet Sizes & `0.1.6+8` Clean Release Smoke Test | **NOT TESTED** (real hardware) / **PASS** (widget tests) | Compact viewports (`320x533` @ `1.3x`/`1.5x`) and semantics tests pass in Flutter test runner; physical Android tablet layout & final clean `0.1.6+8` Release APK smoke test remain `NOT TESTED`. |

### C. Advertising & Consent Audit (Android)
| Item | Status | Evidence & Details |
|---|---|---|
| AdMob SDK, Test vs Prod IDs, Pre-Consent Blocking & Failure Handling (`0dp`) | **PASS** | `AdManager` blocks initialization and banner/interstitial loading until Legal `1.2` is persisted **and** UMP returns `canRequestAds == true`; concurrent init is deduplicated; failed ads collapse to `0dp` with no fake placeholders. |
| EEA/UK Consent Flow & Privacy Options (Emulator Verified) | **PASS** *(Emulator)* / **NOT TESTED** *(Real Device)* | Android Emulator test with `DebugGeography.debugGeographyEea` confirmed `requestConsentInfoUpdate` success, native GDPR dialog presentation, Manage Options + Confirm, `consentStatus=obtained`, `privacyOptions=required`, `canRequestAds=true`, Debug Center sync, and Privacy Options reopening from the Privacy Policy dialog. Explicit live withdrawal on device and non-mocked physical EEA network test remain `NOT TESTED`. |
| Live Production Ad Delivery | **NOT TESTED** | `canRequestAds == true` proves SDK eligibility only, not actual production ad fill/impressions across regions. |

### D. Firebase & Crashlytics Audit (Android)
| Item | Status | Evidence & Details |
|---|---|---|
| Initialization, Legal `1.2` Gate, Release-Only Collection, Sanitization & Repository Safety | **PASS** | `CrashlyticsService.enableCollectionIfLegallyConsented` restricts collection and global fatal handlers strictly to `kReleaseMode` builds after Legal `1.2` acceptance; `SanitizedCrashException` and `LocalDatabaseException` strip user text/paths across `FlutterError.onError`, `PlatformDispatcher.onError`, `recordNonFatal`, and all 6 repository write ops. Verified by `746/746` automated tests. |
| Firebase Console Live Non-Fatal Verification (`0.1.6+8`) & Symbolication | **NOT TESTED** | Diagnostic `MEOWOIRS_CRASHLYTICS_VERIFY` instrumentation is now implemented in source, awaiting user-authorized APK build, run, and Firebase Console confirmation (followed by removal of temporary trigger before production AAB). |

### E. Google Play Publishing Checklist
| Item | Status | Notes |
|---|---|---|
| Upload Key & Final Clean AAB | **PASS** *(config)* / **FAIL** *(current artifact stale)* | Existing `app-release.aab` predates Crashlytics privacy fixes & Phase 1 changes; a **clean Release AAB** (after removing temporary verification trigger) is required before upload. |
| Target API (`36`), Privacy Policy URL (`https://limanexstudio.com/privacy/meowoirs`), Store Listing ASO Package | **PASS** *(local repo)* | `STORE_LISTING_ASO_PACKAGE.md` exists; Play Console fields must be filled manually. |
| Play App Signing, Data Safety Form, App Access Declaration, Ads Declaration (`Contains ads`), Content Rating Questionnaire, Target Audience/Children, App Category, Store Screenshots, Feature Graphic, App Icon, Release Notes, `app-ads.txt`, Internal Testing & Production Rollout | **OWNER INPUT REQUIRED / NOT TESTED** | Must be verified and submitted directly in Google Play Console by the owner. |

---

## Report 2: iOS / Apple App Store Readiness

> **Environment Constraint:** This audit was executed on Windows without macOS or Xcode. No CocoaPods installation, iOS build, Simulator verification, or `.ipa` export could run.

### A. Apple Project Configuration (`ios/`)
| Item | Status | Evidence & Details |
|---|---|---|
| Bundle Identifier & App Name | **PASS** | `PRODUCT_BUNDLE_IDENTIFIER = com.limanex.meowoirs` (`project.pbxproj`), `CFBundleDisplayName = Meowoirs` (`Info.plist`). |
| iOS Deployment Target | **PASS** *(code)* / **NOT TESTED** *(Xcode build)* | `IPHONEOS_DEPLOYMENT_TARGET = 13.0` (`project.pbxproj`), compatible with `firebase_core` (`13.0`), `firebase_crashlytics` (`13.0`), `shared_preferences_foundation` (`13.0`), `google_mobile_ads` (`12.0`). |
| `ios/Podfile` & CocoaPods Dependencies | **FAIL** | `ios/Podfile` does not exist yet in the repository; CocoaPods dependencies (`Firebase/Crashlytics`, `Google-Mobile-Ads-SDK ~> 11.13.0`, static frameworks) have not been generated or installed. |
| Signing, Team ID, Capabilities, Entitlements & Export Config | **FAIL / OWNER INPUT REQUIRED** | `project.pbxproj` sets `CODE_SIGN_STYLE = Automatic` with `"CODE_SIGN_IDENTITY[sdk=iphoneos*]" = "iPhone Developer"` and **no `DEVELOPMENT_TEAM`**; no `.entitlements` or `ExportOptions.plist`; **Apple Developer Program account ($99/year)** membership is not assumed and must be confirmed by owner. |
| App Icons vs Launch Screen | **WARNING** | `Icon-App-1024x1024@1x.png` (`177,777 bytes`) is generated, whereas `LaunchImage.png` (`68 bytes`) is still Flutter's blank default placeholder image. |

### B. Firebase for iOS
| Item | Status | Evidence & Details |
|---|---|---|
| iOS Firebase App Registration & `GoogleService-Info.plist` | **FAIL** | No `ios/Runner/GoogleService-Info.plist` exists in the project, and iOS app registration in Firebase project `meowoirs` is unverified (`NOT TESTED`). |
| Crashlytics Default Collection Disabled on iOS | **FAIL** | `ios/Runner/Info.plist` has **no** `FirebaseCrashlyticsCollectionEnabled = false` boolean entry (whereas Android manifest explicitly disables it until Legal `1.2`). |
| Release-Only & Legal Gate in Dart | **PASS** *(Dart code)* | `CrashlyticsService` checks `!kIsWeb && (Platform.isAndroid || Platform.isIOS)` and enforces Legal `1.2` + `kReleaseMode` identically once `GoogleService-Info.plist` is added. |
| dSYM Upload & Symbolication | **FAIL** | `ios/Runner.xcodeproj/project.pbxproj` contains no Firebase Crashlytics run script build phase to upload Release dSYMs. |

### C. iOS AdMob, Privacy & ATT
| Item | Status | Evidence & Details |
|---|---|---|
| iOS AdMob App ID & Ad Unit IDs | **FAIL** | `ios/Runner/Info.plist:71-72` and `lib/services/ads/ad_config.dart:109-112` reuse the **Android** AdMob IDs (`ca-app-pub-5877011177866406~4355156867`, `.../2930394553`, `.../2195897382`). Separate iOS AdMob App ID + iOS Banner/Interstitial Unit IDs must be created in AdMob Console and wired per `Platform.isIOS`. |
| `SKAdNetworkItems` in `Info.plist` | **FAIL** | Missing from `ios/Runner/Info.plist`. Required by Google Mobile Ads on iOS for ad attribution. |
| Apple Privacy Manifest (`PrivacyInfo.xcprivacy`) & Required Reason APIs | **FAIL** | Runner target lacks `ios/Runner/PrivacyInfo.xcprivacy`. While plugins (`image_picker_ios`, `shared_preferences_foundation`, `url_launcher_ios`) bundle their own privacy manifests, app-level `PrivacyInfo.xcprivacy` + Xcode Privacy Report audit (covering `UserDefaults`, file timestamps, disk APIs, Crashlytics, AdMob) must be completed on macOS before submission. |
| Permission Purpose Strings | **PASS** | `NSPhotoLibraryUsageDescription` is declared (`Info.plist:69-70`). Camera is not used (no `NSCameraUsageDescription` needed). |
| App Tracking Transparency (ATT) & IDFA Analysis | **WARNING (`OWNER INPUT REQUIRED`)** | No ATT prompt (`AppTrackingTransparency` plugin / `NSUserTrackingUsageDescription`) is present. On iOS, without ATT authorization, `IDFA` stays zeroed and Google AdMob/UMP cannot read IDFA for cross-app tracking. **Recommendation:** Do **not** add an unnecessary ATT prompt unless cross-app IDFA personalization revenue is explicitly desired; if ATT is omitted, ensure App Store Privacy Details do **not** declare "Data Used to Track You" and remove "IDFA where applicable/authorized" ambiguity from iOS Privacy disclosures. |

### D. App Store Functionality & Connect Requirements
| Item | Status | Evidence & Details |
|---|---|---|
| Account Deletion Rule (Apple Guideline 5.1.1(v)) | **NOT APPLICABLE** | Verified in codebase: offline-first app with **zero** user accounts, login, registration, or cloud profiles. |
| Decline UX Compliance (no `exit(0)`) | **PASS** | `LegalConsentGateScreen._handleExitApp` (`legal_consent_gate_screen.dart:105-119`) avoids programmatic exit on iOS and keeps the gate locked with an informational SnackBar. |
| iPhone / iPad UI, Safe Areas, PHPicker Photos, Offline Lifecycle, Release Memory/Launch Performance | **NOT TESTED** | Shared Flutter widgets have not yet been executed on a physical iPhone, iPad, or Xcode Simulator. |
| TestFlight & App Store Connect Listing (App Privacy Details, Privacy Policy & Support URLs, Age Rating, Screenshots, Subtitle, Keywords, Promotional Text, Release Notes, Review Notes) | **OWNER INPUT REQUIRED / NOT TESTED** | Support/Privacy URLs exist (`https://limanexstudio.com/privacy/meowoirs`, `limanexsoftware@outlook.com`); all App Store Connect entries, screenshots, and TestFlight runs remain pending macOS + Apple Developer setup. |

### E. Apple Build & Publication Readiness Summary
- **Can the current Windows environment build/sign an iOS archive?** **NO (`FAIL` — macOS & Xcode strictly required).**
- **Is the repository ready for a first iOS build on macOS today?** **NO (`FAIL`)** — must first generate `ios/Podfile`, register Firebase iOS (`GoogleService-Info.plist` + `Info.plist` Crashlytics flag + dSYM script), configure separate iOS AdMob IDs + `SKAdNetworkItems`, decide ATT, add `PrivacyInfo.xcprivacy`, and attach an Apple Developer `DEVELOPMENT_TEAM`.
- **TestFlight Requirement:** **Required** (`NOT TESTED`) on at least one physical iPhone (and iPad if iPad orientation support stays enabled) prior to App Store review submission.

---

## Report 3: Legal, Privacy & Compliance Readiness

### A. Document Package Consistency
Expected 6 files under `meowoirs_flutter/assets/legal/` + web mirrors (`privacy.html`, `terms.html`, `PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md`):

| Document / Config | Version | Effective Date Currently in File | App/Web Sync | Missing / Conflicting Details |
|---|---|---|---|---|
| `assets/legal/PRIVACY_POLICY.txt` | `1.2` | `24 November 2026` | Matches `privacy.html` | Effective Date differs from planned `December 1, 2026`; lists Android AdMob IDs & "IDFA if authorized" without separate iOS IDs / ATT decision (`WARNING`). |
| `assets/legal/TERMS_OF_SERVICE.txt` | `1.2` | `24 November 2026` | Matches `terms.html` | Effective Date differs from planned `December 1, 2026` (`WARNING`). |
| `assets/legal/THIRD_PARTY_SERVICES.txt` | `1.2` | `24 November 2026` | Consistent | Effective Date differs from planned `December 1, 2026` (`WARNING`). |
| `assets/legal/ADVERTISING_AND_CONSENT.txt` | `1.2` | `24 November 2026` | Consistent | Effective Date differs from planned `December 1, 2026` (`WARNING`). |
| `assets/legal/DATA_DELETION_POLICY.txt` | `1.2` | `24 November 2026` | Consistent | Effective Date differs from planned `December 1, 2026` (`WARNING`). |
| `assets/legal/LEGAL_DISCLAIMER.txt` | `1.2` | `24 November 2026` | Consistent | Effective Date differs from planned `December 1, 2026` (`WARNING`). |
| `lib/core/config/app_config.dart` | `'1.2'` | `'24 November 2026'` | Drives UI badges | Must match legal `.txt` and website HTML before release (`WARNING`). |

- All 6 in-app documents are complete (no placeholders, no `"we collect no data"` misstatements) and all public links (`https://limanexstudio.com/privacy/meowoirs`, `https://limanexstudio.com/terms/meowoirs`, `limanexsoftware@outlook.com`) match source strings; **live HTTPS deployment status of updated `privacy.html` / `terms.html` should be re-checked by owner whenever effective date changes**.

### B. Data Inventory & Actual Runtime Verification
- **Exclusively On-Device (SQLite `meowoirs_database.sqlite` + `SharedPreferences`):** Cat profiles (ID, name, type, `photoUri`, note, timestamp), journal memories (ID, cat ID/name snapshot, note, `photoUri`, cat/user moods, timestamp), user profile (nickname, avatar, favorite cat), theme/locale preferences, onboarding flag, Legal `1.2` acceptance version & UTC timestamp. Not sent to publisher, AdMob, UMP, or Crashlytics.
- **Transmitted to Third Parties:**
  1. **Google Mobile Ads (AdMob):** Advertising ID (`AD_ID` on Android; zeroed/no IDFA on iOS without ATT), IP address, device metadata, ad metrics — strictly gated behind Legal `1.2` + UMP `canRequestAds == true`.
  2. **Google UMP SDK:** Consent check requests (`requestConsentInfoUpdate`) and consent form choices — strictly gated behind Legal `1.2` acceptance.
  3. **Firebase Crashlytics (plus Firebase Installations / Sessions):** Enabled **only in Release** builds after Legal `1.2` acceptance; collects stack traces, `SanitizedCrashException` / `LocalDatabaseException` types, OS/device model, app version — with **no** cat names, memory notes, moods, or photo paths. *(Native `FirebaseInitProvider` starts at Android process launch while Crashlytics collection remains disabled via manifest until Legal `1.2`.)*
  4. **User-Initiated Actions:** `mailto:` bug report (device/OS/app/sanitized error diagnostics only; no SQLite data) and external URL launcher (`url_launcher`).
  5. **Not Present:** No user accounts, no cloud sync/remote DB, no Firebase Analytics, no local/push notifications (`0` occurrences).

### C. Legal, Regulatory & Store Consistency Assessment (`Legal Counsel / Owner Review`)
- **Controller Identity (`OWNER / COUNSEL INPUT REQUIRED`):** Accurately identifies publisher as **Hakkı Burak Özkan** (independent individual developer, brand LIMANEX, Türkiye, `limanexsoftware@outlook.com`, explicitly noting no corporate entity). Owner/counsel must confirm whether a physical mailing address is required under KVKK / EU GDPR Art. 13 or local e-commerce/publisher rules in target launch countries.
- **GDPR / UK GDPR:** UMP consent gating + Privacy Options access + cross-border disclosures align well (`NOT VERIFIED` legally — consult counsel on relying on Legal `1.2` vs explicit GDPR toggle for Crashlytics technical reporting if distributing broadly in EEA/UK).
- **KVKK (Türkiye):** Explicitly addressed without overclaiming compliance. **Owner/counsel should confirm** Turkish-language Aydınlatma Metni & cross-border consent rules before promoting publicly inside Türkiye.
- **Google Play Data Safety & Apple App Privacy Consistency:** Both store forms must declare **Diagnostics** (Crash data via Crashlytics), **Device / Advertising IDs** (AdMob), and **App Interactions / Ad Data** (AdMob), encrypted in transit, and confirm no User Content is collected. Do **not** submit `"No data collected"` because third-party SDKs (AdMob/Crashlytics) transmit SDK data.
- **Language Readiness (`WARNING`):** All 6 legal texts & web pages are **English-only**, while the onboarding/gate UI is translated into Turkish (`tr`) and other ARB locales. Turkish legal translations are recommended before broad Turkish distribution (`OWNER INPUT REQUIRED`).

---

## Cross-Platform Consistency Matrix (Phase 5)

| Area | Android Behavior | iOS Behavior (Audited from Source) | Gap / Action Needed |
|---|---|---|---|
| Onboarding & Back Navigation | Full 4-page flow, `PopScope` lock, Exit pops activity | Same 4-page flow, `PopScope`, Exit keeps gate + SnackBar | Intentional platform-safe difference (`PASS`) |
| Legal `1.2` Persistence | `SharedPreferences` (`accepted_legal_version`, UTC timestamp) | Same (`shared_preferences_foundation`) | Identical (`PASS`) |
| Cats / Memories / Story / Deletion | Drift SQLite (`cats`, `memories`), offline-first | Shared Dart/Drift (`sqlite3_flutter_libs`) | Needs iPhone test (`NOT TESTED`) |
| Photos (`image_picker`) | Photo Picker cache URI stored in `photoUri` | `PHPicker` temp/URI + `NSPhotoLibraryUsageDescription` | Cache retention differs by OS (`WARNING`) |
| AdMob IDs & SDK Config | Verified Android IDs in `AdConfig` & Manifest | Reuses Android IDs + lacks `SKAdNetworkItems` | **Critical Gap — fix before iOS build** (`FAIL`) |
| UMP Consent & ATT | EEA emulator verified; uses `AD_ID` per UMP | Untested on iOS; ATT absent (`IDFA` zeroed unless added) | **Critical Gap — decide ATT before iOS build** (`FAIL`) |
| Crashlytics | Manifest off by default; Release + Legal `1.2` gated; Console delivery pending | Missing `GoogleService-Info.plist`, `Info.plist` flag, dSYM upload | **Critical Gap — configure before iOS build** (`FAIL`) |
| Localization | Complete `en`/`tr`; 131 untranslated keys in 8 languages | Same + `CFBundleLocalizations` not listed in `Info.plist` | **Recommended P2 cleanup** (`WARNING`) |

---

## Report 4: Unified Release Roadmap & Launch Checklist

### Android / Google Play Release Gate
- **P0 — Blocking Publication:**
  1. **Run Authorized Temporary Crashlytics Verification APK** (`--dart-define=CRASHLYTICS_VERIFY_TEST=true`) on device/emulator with `adb logcat -s flutter FirebaseCrashlytics`, confirm `MEOWOIRS_CRASHLYTICS_VERIFY TEST_EVENT_SUCCESS`, cold-restart app, and verify receipt in Firebase Console (`Non-fatals`, version `0.1.6 (8)`).
  2. **Remove Temporary Crashlytics Trigger** cleanly once delivery is verified (keep sanitized Crashlytics privacy & build-mode protections).
  3. **Synchronize Legal Effective Date** (`24 November 2026` vs planned `December 1, 2026`) across `AppConfig`, all 6 `assets/legal/*.txt` files, `PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md`, `privacy.html`, `terms.html`, and live web hosting (`limanexstudio.com`).
  4. **Build Final Clean Production `app-release.aab` (`0.1.6+8`)** and verify signature (`d17f35b654f5698ccef3bfa36cbe1d8d31bb7b38fadbec74f4f13bdfa6ce64c1`).
  5. **Complete Google Play Console Setup:** Play App Signing, Data Safety form, Advertising ID declaration, Ads declaration, Content Rating, Target Audience/Children, Store Listing assets (screenshots, feature graphic, icon, descriptions, release notes), `app-ads.txt`, and Internal Testing verification.
- **P1 — Must Resolve Before Public Production:**
  1. Live physical-device smoke test of final clean `0.1.6+8` Release APK (verifying 7-tap Debug Center is inaccessible, UMP EEA consent & withdrawal work live, and ad units load cleanly).
  2. Confirm AdMob Console `com.limanex.meowoirs` ↔ `ca-app-pub-5877011177866406~4355156867`, EEA/UK/Switzerland message coverage, and live `app-ads.txt`.
  3. Legal/counsel confirmation on KVKK / publisher correspondence requirements (`OWNER INPUT REQUIRED`).
- **P2 — Recommended:** Complete the 131 missing translations across `de`/`es`/`fr`/`it`/`ja`/`nl`/`pl`/`pt` (or limit `supportedLocales` to completed languages), publish Turkish Privacy Policy & Terms translations if marketing in Türkiye, add explicit ProGuard rules/mapping upload test.
- **P3 — Post-Launch:** Monitor Firebase Crashlytics stability, add automated Drift `onUpgrade` migration tests before `schemaVersion = 2`, evaluate copying picked photos to persistent app storage if user reports of OS cache eviction appear.

---

### iOS / Apple App Store Release Gate
- **P0 — Blocking First iOS Build / Submission:**
  1. Confirm Apple Developer Program membership + Team ID and switch to **macOS + Xcode** for iOS builds.
  2. Register `com.limanex.meowoirs` iOS app in Firebase `meowoirs`, add `ios/Runner/GoogleService-Info.plist`, set `FirebaseCrashlyticsCollectionEnabled = false` in `Info.plist`, and configure Xcode Release dSYM upload Run Script.
  3. Create dedicated iOS AdMob App ID + iOS Banner/Interstitial Unit IDs in AdMob Console, split `AdConfig` by `Platform.isIOS` vs `Platform.isAndroid`, update `Info.plist` `GADApplicationIdentifier`, and add required Google `SKAdNetworkItems`.
  4. Generate `ios/Podfile` (`pod install` on macOS), create `ios/Runner/PrivacyInfo.xcprivacy` covering Required Reason APIs, and inspect Xcode's generated Privacy Report.
  5. Decide **ATT Strategy** (recommended: omit ATT & avoid IDFA tracking) and align `PRIVACY_POLICY.txt`, `privacy.html`, and App Store Connect App Privacy Details cleanly.
- **P1 — Must Resolve Before App Store Submission:**
  1. Replace `68-byte` default `LaunchImage.png` placeholder with branded iOS launch screen assets.
  2. Run **TestFlight** verification on physical iPhone & iPad (UI/safe areas, `PHPicker` photos, UMP EEA consent + withdrawal, Release Crashlytics symbolication).
  3. Populate App Store Connect listing (App Privacy Details, Screenshots, Age Rating, Privacy & Support URLs, Review Notes) + verify `app-ads.txt`.
- **P2 / P3 — Recommended / Post-Launch:** Complete 8 secondary localizations + `CFBundleLocalizations` / `InfoPlist.strings`; harden iOS `PHPicker` photo persistence across app restarts/OS cleanups.

---

### Combined Launch Checklist (Execution Order)
1. `[ ]` Authorize & run temporary Android Crashlytics verification APK (`--dart-define=CRASHLYTICS_VERIFY_TEST=true`) → confirm `MEOWOIRS_CRASHLYTICS_VERIFY` Logcat + Firebase Console `Non-fatals` receipt.
2. `[ ]` Authorize removal of temporary Crashlytics verification trigger once confirmed.
3. `[ ]` Confirm & synchronize Legal Effective Date (`24 November 2026` vs `December 1, 2026`), website HTML (`privacy.html` / `terms.html`), and KVKK/GDPR/controller review.
4. `[ ]` Decide localization scope for the 8 partially translated ARB languages (`131` untranslated keys each).
5. `[ ]` Run final clean Android `flutter analyze`, `flutter test`, `flutter build appbundle --release`, and physical-device Release APK smoke test.
6. `[ ]` Complete Google Play Console forms, `app-ads.txt`, Internal Testing → Production rollout.
7. `[ ]` *(Separate iOS milestone on macOS)* Configure Apple Developer signing, Firebase iOS + dSYMs, dedicated iOS AdMob IDs + `SKAdNetworkItems`, `Podfile`, `PrivacyInfo.xcprivacy`, ATT decision → TestFlight → App Store submission.
