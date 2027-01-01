0# MEOWOIRS — Child Privacy, Parental Consent, AdMob/UMP & Firebase Technical Audit

**Application:** `com.limanex.meowoirs` (`0.1.6+8`)  
**Legal Version Baseline:** `1.2` (`Effective Date: To be determined before publication`)  
**Confirmed Product Policy:** Family-friendly cat memory journal usable by children under 13, teenagers, and adults; no social network, chat, messaging, user accounts, or cloud sync; children must **not** receive personalized advertising; if compliant advertising cannot be verified, ads must **not** be requested or displayed.  
**Implementation Policy in This Phase:** **Audit and documentation only.** Zero new age-gate, parental-consent, or SDK restriction code was added in this phase (pending explicit owner/counsel approval).

---

## 1. Current Implementation Audit (Verified From Source Code)

### 1.1 Onboarding, Startup, Legal Consent & Preferences
- **Startup flow (`lib/main.dart:21-104`):**
  - `GoogleFonts.config.allowRuntimeFetching = false` (`line 26`) prevents external font fetches to `fonts.gstatic.com`.
  - Reads `PreferencesRepository.hasAcceptedRequiredLegalVersion(AppConfig.currentLegalVersion)` (`line 82`).
  - Only when accepted: calls `CrashlyticsService.instance.enableCollectionIfLegallyConsented(hasAcceptedRequiredLegalVersion: true)` (`lines 83-85`) and `AdManager.instance.initializeAdsIfLegallyConsented(hasAcceptedRequiredLegalVersion: true)` (`lines 96-103`) after first frame.
- **Pre-consent screens (`lib/features/onboarding/pages/onboarding_page_4.dart`, `lib/features/legal/legal_consent_gate_screen.dart`, `lib/features/onboarding/onboarding_provider.dart`):**
  - Displays 2 mandatory unchecked checkboxes (*"I have read and agree to the Privacy Policy"* and *"Terms of Service"*) plus document links (`privacyPolicy`, `termsOfService`, and `kvkkNotice`).
  - `PreferencesRepository.acceptLegalConsent` (`lib/data/repositories/preferences_repository.dart:186-208`) stores only `accepted_legal_version`, `accepted_privacy_policy_version`, `accepted_terms_version`, and UTC `accepted_legal_at`.
- **Pre-consent UMP UI probe (`lib/features/legal/legal_document_viewer.dart:58-70`):**
  - When opening the Privacy Policy inside `LegalDocumentViewerDialog` (including **before** Legal 1.2 consent acceptance on `OnboardingPage4` or `LegalConsentGateScreen`), `_loadPrivacyStatus()` calls `ConsentInformation.instance.getPrivacyOptionsRequirementStatus()`. No consent update (`requestConsentInfoUpdate`) is triggered there, only local SDK state inspection.

### 1.2 AdMob & Google UMP (`lib/services/ads/`)
- **SDK versions (`pubspec.lock`):** `google_mobile_ads: 5.3.1` (`pubspec.yaml: ^5.3.0`), native Android/iOS GMA SDK.
- **`ConsentRequestParameters` (`lib/services/ads/ump_debug_config.dart:98-121`):**
  - Release & Profile always pass `ConsentRequestParameters()` with **no** `tagForUnderAgeOfConsent` set (`tagForUnderAgeOfConsent` defaults to `null` / `false`).
- **`RequestConfiguration` (`lib/services/ads/ad_manager.dart`):**
  - **`MobileAds.instance.updateRequestConfiguration(...)` is NEVER called anywhere in `lib/`.**
  - Consequently:
    - `tagForChildDirectedTreatment` (TFCD) is **never** set.
    - `tagForUnderAgeOfConsent` (TFUA) is **never** set.
    - `maxAdContentRating` (`G` for general/child-directed Play Families) is **never** set.
- **Ad Requests (`lib/services/ads/ad_manager.dart:910, 1023, 1186`):**
  - All `BannerAd` and `InterstitialAd` calls pass `const AdRequest()` with **no** `nonPersonalizedAds: true` flag and **no** child/NPA age gating.
- **Android Manifest & iOS Plist:**
  - `android/app/src/main/AndroidManifest.xml:21-24`: `MobileAdsInitProvider tools:node="remove"` prevents automatic GMA startup before UMP. No `AD_ID` permission is explicitly added in manifest, though `google_mobile_ads` merges `com.google.android.gms.permission.AD_ID` at build time unless explicitly removed.
  - `ios/Runner/Info.plist`: Intentionally omits `NSUserTrackingUsageDescription` (no ATT prompt / no IDFA tracking request), and `PrivacyInfo.xcprivacy` sets `NSPrivacyTracking = false`. `GADApplicationIdentifier` and `SKAdNetworkItems` are intentionally omitted on Windows until iOS AdMob IDs exist.

### 1.3 Firebase Core, Crashlytics & Installations (`lib/services/crashlytics/crashlytics_service.dart`, `AndroidManifest.xml`, `Info.plist`)
- **Versions (`pubspec.lock`):** `firebase_core: 3.15.2`, `firebase_crashlytics: 4.3.10`.
- **Crashlytics gates (`crashlytics_service.dart:144-215`):**
  - Native auto-collection disabled by default (`firebase_crashlytics_collection_enabled="false"` in `AndroidManifest.xml:12-13`, `FirebaseCrashlyticsCollectionEnabled = false` in `Info.plist:71-72`).
  - Runtime activation occurs strictly when `kReleaseMode && !kDebugMode && !kProfileMode && hasAcceptedRequiredLegalVersion == true` on Android/iOS (`crashlytics_service.dart:74-102, 144-160`).
  - Sanitizes errors (`SanitizedCrashException`, `LocalDatabaseException`) and strips raw messages, paths, and SQL arguments (`drift_meowoirs_repository.dart:41-50`, `crashlytics_service.dart:106-129, 250-303`).
- **Dormant temporary verification code:** `CRASHLYTICS_VERIFY_TEST` (`defaultValue: false`) and `MEOWOIRS_CRASHLYTICS_VERIFY` instrumentation remain in `crashlytics_service.dart:34-37, 306-399` and `main.dart:86-91` (**must be removed before final store builds**).

---

## 2. Missing Child Privacy & Age Mechanisms (Task 3 Findings)

| Question | Current Verified Status | Risk Level |
|---|---|---|
| Is age / date-of-birth information collected? | **No.** Zero age screen or age input exists. | **Intentional for minimization, but creates unverified mixed-audience gap** |
| Are age categories stored? | **No.** `PreferencesRepository` and SQLite store zero age category (`child` / `teen` / `adult` / `unknown`). | **CRITICAL** (App cannot distinguish a child from an adult before initializing AdMob/Firebase) |
| Does parental consent exist? | **No.** Neither verifiable parental consent (VPC) nor a parental gate exists. | **CRITICAL** |
| Can users bypass any age/consent gate? | **Yes (trivially for age).** Any child can check the 2 legal checkboxes and tap *Accept & Continue*; UMP only asks consent in EEA/UK/configured regions and assumes unknown age = general user. | **CRITICAL** |
| Is age information unnecessarily retained? | **N/A** (none collected yet — recommended design should store only minimal boolean/tier flag *only if needed*, never full DOB). | **GOOD** (Data Minimization) |
| Can SDKs initialize before child-privacy requirements are satisfied? | **Yes.** Outside EEA/UK (e.g., Türkiye, US, global), once Legal `1.2` checkboxes are tapped by any child, UMP returns `canRequestAds = true`, initializing personalized GMA/GAID ads + Firebase Crashlytics/Installations with zero age or parental check. Furthermore, `FirebaseInitProvider` is not removed in `AndroidManifest.xml`, so native `FirebaseApp` initializes before Dart `main()`. | **CRITICAL** |
| Is existing legal acceptance treated as parental consent? | **Technically yes (by omission).** Legal checkboxes unblock Crashlytics & AdMob for all users regardless of age. | **CRITICAL** |

---

## 3. Parental Consent & Advertising Risks (Tasks 3 & 4 Findings)

1. **Personalized Ads Reach Children in Non-UMP Regions (US, Türkiye, Global):**
   - Outside EEA/UK/US-state UMP messages, UMP immediately permits `canRequestAds = true`, and `AdManager` fires `const AdRequest()` with zero TFCD/TFUA/NPA restrictions and full GAID collection. Under COPPA, Play Families Policy, and user's own confirmed product rules (*"Children must not receive personalized advertising"*), this is a hard violation if children use the app.
2. **Non-Personalized Ads (NPA) Alone Do NOT Establish Child Compliance:**
   - Even with NPA, GMA SDK without `TagForChildDirectedTreatment.yes` / `maxAdContentRating.g` does not enforce Google's child-directed ad pipeline, Families Ads Program certification, or disabling interest-based/disallowed ad formats/SDK telemetry.
   - Under Google Play Families Policy, **any ad SDK used when children are in the target audience must belong to Google Play's Families Self-Certified Ads SDKs** (AdMob itself is certified *only when* configured per Google's Families / `tagForChildDirectedTreatment` / `maxAdContentRating.G` / Families Policy requirements; iOS ATT/tracking restrictions also apply strictly under Apple Guideline 1.3).
3. **Unknown-Age Users Must Default Safely:**
   - Confirmed product decision: *"If compliant advertising cannot be verified, do not request or display advertisements."* Currently, unknown-age users are treated as consenting adults once they tap the two Legal `1.2` checkboxes.
4. **Google Play Target Audience Mismatch Risk:**
   - Selecting "Under 13" / mixed audience in Google Play Console triggers mandatory **Families Policy** review (Kids/Family Ads SDK rules, `AD_ID` / GAID prohibition for children under 13, `maxAdContentRating = G`, strict privacy policy disclosures, neutral age screen rules). Selecting `13+` only while docs state *"Children under 13... may use the application"* creates a **store-policy misrepresentation risk**.

---

## 4. Firebase & Data Privacy Risks (Task 5 Findings)

1. **Native `FirebaseInitProvider` Runs Before Dart Legal Gate (Android):**
   - Unlike `MobileAdsInitProvider` (which is explicitly removed in `AndroidManifest.xml:21-24`), `com.google.firebase.provider.FirebaseInitProvider` is **not** removed. That means FirebaseApp (`firebase_core`) + `FirebaseInstallations` native initialization can register on Android cold start **before** `main()` evaluates Legal 1.2 / age / parental consent. *(Requires Android network/Logcat verification; native Crashlytics upload stays off due to `firebase_crashlytics_collection_enabled="false"`.)*
2. **Firebase Installations ID (FID) for Under-13 Users:**
   - Even with `SanitizedCrashException`, enabling Crashlytics calls `Firebase.initializeApp()` and `setCrashlyticsCollectionEnabled(true)`, causing `FirebaseInstallations` to generate/transmit a persistent installation identifier (FID) and crash/session telemetry to Google LLC. Under COPPA/GDPR Art. 8/UK Children's Code/KVKK, persistent identifiers transmitted off-device for children under the digital consent threshold require statutory exceptions (*internal operations* strictly scoped under COPPA / legitimate interest assessment) OR verifiable parental consent / skipping Crashlytics initialization for child users.
3. **Support Emails From Minors:**
   - Settings bug-report `mailto:` opens the device mail client without verifying adult/guardian status. Although minimized (zero cat/journal data attached), unsolicited child emails contain the child's email address until deleted.
4. **Local Database, Photo & Backup Privacy (Strong Baseline):**
   - Drift SQLite (`meowoirs_database.sqlite`), `LocalPhotoStorage` (`meowoirs_photos/`), `SharedPreferences`, and `LaunchCounterManager` remain strictly on-device (`allowBackup="false"`, `data_extraction_rules.xml` excludes backup & device transfer on Android). Zero user content reaches third-party SDKs.

---

## 5. Recommended Minimal Technical Changes (**PENDING EXPLICIT APPROVAL — NOT IMPLEMENTED**)

1. **Add Neutral Age / Family Compliance Gate (`NeutralAgeGate`):**
   - Collect **minimal** non-PII age-bracket confirmation (e.g., *under applicable child threshold / minor / adult* **without** storing full date of birth), OR adopt a **Zero-Tracking / Strict Child-Safe Mode (`TFCD + TFUA + MaxAdContentRating.g` globally or strict Ad Suppression for children/unknown-age)**.
2. **Enforce Strict Ad Suppression & Child-Directed Configuration in `AdManager` / `AdConfig`:**
   - Prior to calling `MobileAds.instance.initialize()`:
     - If user age is unknown or below applicable threshold AND compliant child-directed ads + verified console settings are not enabled -> **do NOT initialize `MobileAds` or send ad requests**.
     - If child-directed ad serving is explicitly approved by owner & Play/AdMob Console setup -> set `RequestConfiguration(tagForChildDirectedTreatment: TagForChildDirectedTreatment.yes, tagForUnderAgeOfConsent: TagForUnderAgeOfConsent.yes, maxAdContentRating: MaxAdContentRating.g)` + UMP `ConsentRequestParameters(tagForUnderAgeOfConsent: true)` **and** disable GAID (`AD_ID tools:node="remove"` or equivalent child-safe SDK path per Google Play Families Policy).
3. **Evaluate Firebase Gate & `FirebaseInitProvider`:**
   - Gate `CrashlyticsService` activation behind both Legal `1.2` AND child-privacy policy compliance (skip Firebase Crashlytics initialization or confirm COPPA internal-operations exemption with counsel for under-13 users), and verify/suppress pre-consent `FirebaseInitProvider` auto-init if required.
4. **Parental Gate / Verifiable Parental Consent (if regulated SDKs run for children):**
   - Implement either: *(A)* Zero third-party ads/Crashlytics for under-age users (eliminating VPC triggers for SDK collection while still checking UMP/Crashlytics rules with counsel), OR *(B)* Compliant parental gate / VPC workflow per COPPA, GDPR Art. 8, UK Children's Code, Apple Guideline 1.3, and KVKK.
5. **Remove Temporary Crashlytics Test Instrumentation:**
   - Strip `CRASHLYTICS_VERIFY_TEST` / `MEOWOIRS_CRASHLYTICS_VERIFY` from `crashlytics_service.dart` and `main.dart` before release builds.
