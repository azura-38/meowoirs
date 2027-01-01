# MEOWOIRS — Apple App Store App Privacy Worksheet (Internal Draft)

> **Status:** `REQUIRES APPLE DEVELOPER ACCOUNT` / `REQUIRES MACOS/XCODE` / `REQUIRES LEGAL COUNSEL` — Internal working draft only. Do **NOT** finalize App Store Connect App Privacy nutrition labels until `pod install`, the **Xcode Privacy Report**, live iOS device network verification, and independent legal review have been completed.

**Application:** MEOWOIRS (`com.limanex.meowoirs`)  
**Version:** `0.1.8+13`  
**Firebase Project:** `meowoirs`  
**Legal Version:** `1.2` (`Effective Date: 9 December 2026` · Turkish KVKK: `9 Aralık 2026`)  

---

## 1. Consent-Gated & Local-First Architecture Summary

1. **Mandatory Legal Acceptance vs. Optional Diagnostics (`diagnostics_consent_enabled`):**
   - Required acceptance of Legal Version `1.2` (Privacy Policy & Terms of Service) gates RevenueCat and AdMob/UMP startup flows.
   - Optional diagnostics/crash reporting is controlled separately via `diagnostics_consent_enabled` (persisted in `SharedPreferences`), which **defaults to `false`** for both fresh installs and upgraded users, is **independent** from mandatory Legal Version `1.2` acceptance, and can be toggled at any time in **Settings → Diagnostics & Crash Reports**.
   - **Firebase Crashlytics & Firebase Installations** initialize in production **Release builds ONLY** when BOTH Legal Version `1.2` acceptance AND `diagnostics_consent_enabled == true` are present. Native manifest/plist controls set `firebase_data_collection_default_enabled = false`, `firebase_crashlytics_collection_enabled = false` (Android), `FirebaseCrashlyticsCollectionEnabled = false` (iOS), and disable Android `FirebaseInitProvider`. Turning diagnostics off stops app-level error forwarding, restores prior error handlers, and invokes `setCrashlyticsCollectionEnabled(false)` and `deleteUnsentReports()` (while mid-process `FirebaseApp` teardown and in-flight OS socket cancellation remain `UNKNOWN` without live-device verification).
2. **Fail-Closed Advertising Gate (`AdManager` + `Google UMP`):**
   - `MobileAds.instance.initialize()` is strictly gated on Legal Version `1.2` acceptance, UMP `canRequestAds == true`, valid AdMob config, AND confirmed `PremiumEntitlementState.free`. It does **not** initialize when entitlement state is `premium`, `unknown`, `loading`, or `error`. UMP privacy option checks remain available for Premium users.
3. **Strict On-Device Local User Content:**
   - Cat profiles, memories, journal notes, mood tags, local preferences, and local photo copies/references (`meowoirs_database.sqlite` / `meowoirs_photos`) stay strictly on the user's device and are **never** uploaded to publisher servers, Firebase, Google AdMob, or RevenueCat.

---

## 2. Critical Caveat on `NSPrivacyTracking = false`

`ios/Runner/PrivacyInfo.xcprivacy` sets `NSPrivacyTracking = false` for the first-party Runner target, and `ios/Runner/Info.plist` intentionally omits `NSUserTrackingUsageDescription` (no ATT prompt, no IDFA access).

**IMPORTANT:** Declaring `NSPrivacyTracking = false` in `PrivacyInfo.xcprivacy` alone does **not** prove the entire compiled app never triggers Apple's "Tracking" definition or SDK data collection. Before submitting to App Store Connect:
1. Run `cd ios && pod install` on macOS and inspect the generated **Xcode Privacy Report** covering `Google-Mobile-Ads-SDK`, `GoogleUserMessagingPlatform`, `FirebaseCore`, `FirebaseCrashlytics`, `FirebaseInstallations`, `RevenueCat` / `purchases_flutter`, and `Flutter`.
2. Verify live iOS runtime behavior for AdMob / UMP / Firebase / RevenueCat on a physical device so no unverified cross-app tracking or undocumented network transmission occurs.

---

## 3. Separate Service-by-Service Evaluation (Draft)

| Service / SDK | Gate / Activation Condition | Data Categories Processed (Code-Verified Scope) | Country / Retention / Transfer Status | App Privacy Verification Required |
|---|---|---|---|---|
| **Firebase Crashlytics** | Release builds ONLY + Legal `1.2` + `diagnostics_consent_enabled == true` (default `false`) | Crash stack traces, sanitized exception types (`SanitizedCrashException` / `LocalDatabaseException` stripping raw messages, file paths, and SQL args), device model, OS/app version. Never receives cat names, notes, moods, or photos. | **UNKNOWN** (provider countries, fixed retention schedules, and KVKK m.9 / cross-border transfer mechanisms are NOT fixed by Publisher; requires provider terms + legal review). | Confirm exact Apple App Privacy declarations (`Crash Data`, `Other Diagnostic Data`, optional-collection vs. baseline declaration rules in Apple guidelines). |
| **Firebase Installations** | Invoked when Crashlytics / `FirebaseApp` activates post-opt-in | Technical Firebase Installation ID (**FID**) metadata required by Firebase runtime. **No guarantee of legal anonymity**; classification as personal or pseudonymous data requires legal review. | **UNKNOWN** (provider processing countries, retention period, and international transfer mechanism require legal review). | Verify whether Apple App Privacy requires `Identifiers -> Device ID` (and `Linked to User?`) under `FirebaseInstallations 11.x / 4.3.10` CocoaPod manifest (`VERIFY WITH XCODE PRIVACY REPORT`). |
| **Google Mobile Ads (AdMob)** | Free-tier ONLY: Legal `1.2` + `PremiumEntitlementState.free` + UMP `canRequestAds == true` + valid AdMob config | Ad request/impression/click signals, device/OS technical metadata, SDK diagnostics, and ad-related identifiers governed by platform/UMP consent state. Never receives cat profiles, memories, or photos. | **UNKNOWN** (provider processing countries, retention durations, and cross-border transfer mechanisms governed by Google terms; unverified on live iOS build). | Confirm `Coarse Location` (IP-derived), `Advertising Data`, `Product Interaction`, `Performance/Diagnostic Data`, `Device ID`, and `Used for Tracking?` against Google GMA iOS SDK privacy guide and real device inspection (**DO NOT** assume `No` without verification). |
| **Google UMP** | Legal `1.2` acceptance (runs consent check / privacy options flow for Free & Premium users) | Consent status/form interaction signals and platform/network metadata necessary to query regional consent requirements and apply choices. | **UNKNOWN** (provider countries, retention, and cross-border transfer mechanism require Google UMP docs & legal review). | Verify `GoogleUserMessagingPlatform` CocoaPod Privacy Manifest entries in Xcode Privacy Report. |
| **RevenueCat & Store Billing** (`purchases_flutter`, Apple IAP / StoreKit, Google Play Billing) | Legal `1.2` acceptance | Technical app-scoped RevenueCat customer/user identifier (**no guarantee of legal anonymity**; classification subject to legal review), store purchase/receipt verification tokens, `premium` entitlement status, product ID, platform/app version. Payment cards handled strictly by Apple/Google; no cat/journal/photo data shared. | **UNKNOWN** (RevenueCat/Apple/Google retention schedules, processing countries, and transfer mechanisms require provider terms & legal review). | Verify `Purchase History` / `User ID` / `Device ID` disclosures in Apple App Store Connect guidance for `purchases_flutter` + StoreKit (`VERIFY WITH XCODE PRIVACY REPORT` and legal counsel). |

---

## 4. Category-by-Category App Store Connect Mapping Matrix (Unverified Draft)

> **Notice:** All cells marked `VERIFY` below MUST NOT be finalized in App Store Connect without macOS Xcode Privacy Report output, live SDK traffic inspection, and legal sign-off.

| App Store Privacy Category | Data Type | Collected? (Draft) | Linked to User? | Used for Tracking? | Purpose | Verification Status |
|---|---|---|---|---|---|---|
| **Diagnostics** | **Crash Data** | **VERIFY** (optional `diagnostics_consent_enabled == true` in Release only; defaults `false`) | **VERIFY** (not linked to a Meowoirs account — no accounts exist; verify FID linkage under Apple rules) | **VERIFY (Intended: No)** | App Functionality | `REQUIRES XCODE REPORT + LEGAL REVIEW` |
| **Diagnostics** | **Performance Data** & **Other Diagnostic Data** | **VERIFY** (Crashlytics opt-in + GMA/UMP SDK telemetry when active) | **VERIFY** | **VERIFY** (verify AdMob/UMP Xcode Privacy Report) | App Functionality; Third-Party Advertising | `REQUIRES XCODE REPORT + DEVICE CHECK` |
| **Identifiers** | **Device ID** / **User ID** (FID when opted in; app-scoped RevenueCat ID; vendor/SDK IDs; no IDFA requested) | **Yes (post-Legal 1.2 / post-opt-in)** | **VERIFY** against Firebase, RevenueCat & GMA iOS Apple Privacy guides | **VERIFY (Intended: No)** | App Functionality; Third-Party Advertising | `REQUIRES XCODE REPORT + LEGAL REVIEW` |
| **Purchases** | **Purchase History** (StoreKit / RevenueCat entitlement & receipt metadata) | **Yes (post-Legal 1.2, optional Premium)** | **VERIFY** (app-scoped RevenueCat ID; verify Apple IAP / RevenueCat mapping) | **No (VERIFY)** | App Functionality (Subscription verification) | `REQUIRES REVENUECAT PRIVACY GUIDE + LEGAL REVIEW` |
| **Usage Data** | **Advertising Data** & **Product Interaction** | **Yes (Free-tier only when UMP allows)** | **VERIFY** (GMA iOS SDK guide) | **VERIFY (ATT omitted; confirm GMA config)** | Third-Party Advertising | `REQUIRES XCODE REPORT + DEVICE CHECK` |
| **Location** | **Coarse Location** (IP-derived by AdMob / UMP / Firebase / RevenueCat network requests) | **VERIFY** (depends on Apple IP exemption vs. GMA IP geo-targeting rules) | **VERIFY** | **VERIFY** | Third-Party Advertising / Consent geography | `REQUIRES GMA GUIDE + LEGAL REVIEW` |
| **User Content / Photos / Contact Info (In-App)** | Cat names, memories, journal notes, mood tags, local photo copies (`meowoirs_database.sqlite`, `meowoirs_photos`), `diagnostics_consent_enabled`, `legal_consent_history` | **No** (Stored strictly on-device; never sent to Publisher servers, Firebase, AdMob, or RevenueCat) | N/A | **No** | Local-only on-device journaling | `CODE-VERIFIED` (Android/Flutter repo; real iOS check pending) |

---

## 5. Unresolved Items (`UNKNOWN` / Pending Verification)

1. **Xcode Privacy Report Output (`UNKNOWN`):** Pending macOS `pod install` and Xcode App Privacy Report PDF inspection across `Google-Mobile-Ads-SDK`, `GoogleUserMessagingPlatform`, `FirebaseCrashlytics`, `FirebaseInstallations`, `RevenueCat`, `sqlite3`, and `Flutter.xcframework`.
2. **Real iOS & Android Device Network Verification (`UNKNOWN`):** Physical device packet capture (including Xiaomi 14T Android Release and physical iOS Release) has not yet been executed to confirm zero pre-consent Firebase/AdMob/RevenueCat traffic and opt-out cancellation behavior.
3. **Countries, Retention & Cross-Border Transfers (`UNKNOWN`):** Provider processing countries, fixed retention schedules, and KVKK Madde 9 / GDPR international transfer mechanisms remain `UNKNOWN` pending provider DPA verification and independent legal counsel review.
4. **FID & RevenueCat Customer ID Legal Classification (`LEGAL REVIEW REQUIRED`):** Whether FID or app-scoped RevenueCat customer IDs are treated as pseudonymous or personal data linked to a user under KVKK, GDPR, and Apple App Privacy definitions requires legal sign-off.
5. **No-ATT iOS Ads (`Coarse Location` & `Used for Tracking?`) (`UNKNOWN`):** Must be verified with Google Mobile Ads iOS App Privacy documentation, real iOS build testing, `Info.plist` `GADApplicationIdentifier` + `SKAdNetworkItems`, and legal counsel before App Store submission.
6. **Voluntary Support Email (`mailto:limanexsoftware@outlook.com`) (`LEGAL REVIEW REQUIRED`):** Confirm whether opening the user's native mail client with a technical draft template (containing no journal data) requires an App Store Contact Info disclosure.
