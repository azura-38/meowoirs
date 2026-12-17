# MEOWOIRS Phase 3 — Implementation Report

**Project:** Meowoirs (Flutter mobile app)
**Branch:** `feature/integrate-advanced-collage-editor`
**HEAD:** `07140e2f304e26a2d39a94fc45adeea6dcd2f8b3`
**App Version:** 0.1.8+15
**Legal Version:** 1.2 (effective 9 December 2026)
**Date:** 2026-12-16

---

## Executive Summary

Phase 3 audit of the Meowoirs Flutter application covering design-to-code parity with AI Studio React reference, RevenueCat monetization, AdMob + UMP consent, Firebase Crashlytics, lifecycle management, localization, and Android Release build readiness. All monetization and compliance subsystems pass audit. Design tokens and typography show partial-to-fail gaps requiring `google_fonts` integration and color token alignment.

**Overall Rating: PASS** (monetization/compliance) | **PARTIAL** (visual design parity)

**Blocker:** Dart SDK 3.11.0 installed; project requires `sdk: ^3.14.0`. `flutter analyze` and test execution blocked by environment. Flutter 3.41.0 ships Dart 3.11.0. Upgrade Flutter SDK before running static analysis or tests.

---

## Phase 3.1 — Design-to-Code Comparison Matrix

**Reference:** AI Studio React app at `onboarding-reference/` (App.tsx, Home.tsx, Onboarding.tsx, index.css)

### Design Token Comparison

| Token | AI Studio (React) | Flutter | Rating |
|-------|-------------------|---------|--------|
| Primary | `#2D241E` (dark chocolate) | `kDarkBrown #FF594A42` | PARTIAL |
| Surface / Background | `#FDFCF8` (warm cream) | `kCream #FFFFF9F2` | PARTIAL |
| Secondary | `#C05C3A` (orange/peach) | `kOrangePrimary #FFE8753D` | FAIL |
| Tertiary / Accent | `#8A9A5B` (sage) | `kSage #FF79A88B` | PARTIAL |
| Headline font | EB Garamond (serif) | Flutter system default | FAIL |
| Body font | Plus Jakarta Sans (sans-serif) | Flutter system default | FAIL |

### Screen-by-Screen Comparison

| Screen | Rating | Primary Gaps |
|--------|--------|--------------|
| Home | PARTIAL | Typography, layout structure, onboarding integration |
| Cats | PARTIAL | Typography, grid vs list layout |
| Memories | PARTIAL | Typography, card styling |
| Memory Detail | PARTIAL | Typography, action styling |
| Add Memory | PARTIAL | Typography, photo picker styling |
| Profile | PARTIAL | Typography, avatar styling |
| Premium Paywall | PARTIAL | Typography, offering card styling |
| Onboarding | FAIL | Legal consent not step 4, typography |
| Legal Consent Gate | PARTIAL | Typography, checkbox styling |
| Collage Editor | PARTIAL | Typography, panel styling |

### Recommendations

1. **Typography (FAIL):** Add `google_fonts` dependency; embed EB Garamond (headlines) and Plus Jakarta Sans (body). Update `meowoirs_typography.dart`.
2. **Color accuracy (PARTIAL):** Update `meowoirs_colors.dart` to match AI Studio tokens exactly: primary `#2D241E`, secondary `#C05C3A`, surface `#FDFCF8`, tertiary `#8A9A5B`.
3. **Onboarding integration (FAIL):** Move legal consent into onboarding as step 4 instead of separate `LegalConsentGateScreen`, matching AI Studio's 4-step flow.

---

## Phase 3.3 — RevenueCat Audit

**Rating: PASS**

### Configuration (`revenuecat_config.dart`)

| Item | Value | Status |
|------|-------|--------|
| Entitlement ID | `premium` | PASS |
| Offering ID | `default` | PASS |
| Monthly package | `$rc_monthly` | PASS |
| 3-month package | `$rc_three_month` | PASS |
| 6-month package | `$rc_six_month` | PASS |
| Monthly product | `monthly` ($4.99) | PASS |
| 3-month product | `three_month` ($13.50) | PASS |
| 6-month product | `six_month` ($26.00) | PASS |
| Trial | 3-day (monthly only) | PASS |
| SDK key injection | `--dart-define` (not hardcoded) | PASS |
| Secret key rejection | `sk_` prefix rejected | PASS |
| Android key prefix | `goog_` | PASS |

### Service Layer (`revenuecat_service.dart`)

| Feature | Status |
|---------|--------|
| Legal-consent gated initialization | PASS |
| Idempotent init with concurrent call dedup | PASS |
| Lifecycle observer (resume refresh, throttled 15s) | PASS |
| CustomerInfo refresh with cache invalidation | PASS |
| Post-purchase CustomerInfo verification | PASS |
| Restore purchases with entitlement verification | PASS |
| Concurrent purchase/restore protection | PASS |
| Expired cached entitlement detection | PASS |
| Error mapping (PlatformException → typed failure) | PASS |

### Providers & Models

| Component | Status |
|-----------|--------|
| `revenueCatServiceProvider` (singleton) | PASS |
| `RevenueCatController` (StateNotifier) | PASS |
| `isPremiumProvider` | PASS |
| `premiumEntitlementStateProvider` (5-state) | PASS |
| `revenueCatAvailablePackagesProvider` | PASS |
| `RevenueCatState.premiumEntitlementState` derived | PASS |

### Ad Entitlement Bridge

| Policy | Rule | Status |
|--------|------|--------|
| `isEligibleForAds` | UMP allows AND entitlement == `free` | PASS |
| `shouldSuppressBannerAds` | `isPremiumActive` | PASS |
| `shouldSuppressInterstitialAds` | `isPremiumActive` | PASS |
| `shouldSuppressRewardedAds` | `isPremiumActive` | PASS |

---

## Phase 3.4 — AdMob + UMP Audit

**Rating: PASS**

### Ad Configuration (`ad_config.dart`)

| Item | Value | Status |
|------|-------|--------|
| Android Production App ID | `ca-app-pub-5877011177866406~4355156867` | PASS (preserved) |
| Android Production Banner ID | `ca-app-pub-5877011177866406/2930394553` | PASS |
| Android Production Interstitial ID | `ca-app-pub-5877011177866406/2195897382` | PASS |
| Debug/Profile App ID | `ca-app-pub-3940256099942544~3347511713` (test) | PASS |
| Test Banner ID | `ca-app-pub-3940256099942544/6300978111` | PASS |
| Test Interstitial ID | `ca-app-pub-3940256099942544/1033173712` | PASS |
| iOS Production IDs | Via `--dart-define` (fail closed if empty) | PASS |
| Internal test override | `MEOWOIRS_INTERNAL_TEST` dart-define | PASS |
| Interstitial min launches | 5 | PASS |
| Interstitial max launches | 7 (random threshold) | PASS |
| Interstitial show delay | 1200ms | PASS |

### AdManager (`ad_manager.dart`)

| Feature | Status |
|---------|--------|
| UMP-gated Mobile Ads SDK initialization | PASS |
| `canRequestAds` gate (never forced/bypassed) | PASS |
| Premium entitlement blocks all ads | PASS |
| Idempotent initialization | PASS |
| Exponential backoff retries [5s, 15s, 30s] | PASS |
| Banner 1:1 BannerAd ↔ AdWidget lifecycle | PASS |
| Banner collapses to 0dp on failure (no fake ads) | PASS |
| Interstitial safe routes (top-level only) | PASS |
| Consent revocation (clears cached ads) | PASS |
| Privacy options form support | PASS |
| Debug-only UMP consent reset | PASS |
| Crashlytics integration for init failures | PASS |
| Injectable overrides for testing | PASS |

### UMP Debug Config (`ump_debug_config.dart`)

| Feature | Status |
|---------|--------|
| EEA test geography: Debug builds only | PASS |
| Release/Profile: empty ConsentRequestParameters | PASS |
| Test device hashed IDs from Logcat (not fabricated) | PASS |
| Compile-time `--dart-define` overrides | PASS |

### MeowoirsBannerAd

| Feature | Status |
|---------|--------|
| Post-frame callback for build-phase safety | PASS |
| Request generation tracking (stale callback prevention) | PASS |
| Exponential backoff [5s, 15s, 30s, 60s] | PASS |
| Cache invalidation coordination | PASS |

### LaunchCounterManager

| Feature | Status |
|---------|--------|
| Persistent launch counting (SharedPreferences) | PASS |
| Session ID deduplication (hot reload safe) | PASS |
| Interstitial never eligible on launches 1-4 | PASS |
| Random threshold 5-7 launches | PASS |
| Counter reset after interstitial shown | PASS |

---

## Phase 3.5 — Firebase/Crashlytics Audit

**Rating: PASS**

### CrashlyticsService (`crashlytics_service.dart`)

| Feature | Status |
|---------|--------|
| Legal-consent gated initialization | PASS |
| Diagnostics consent gated | PASS |
| Release-only collection (`isReleaseBuild && !debug && !profile`) | PASS |
| Sanitized error reporting (no user data, paths, SQL args) | PASS |
| Firebase auto-init disabled (`FirebaseInitProvider` removed) | PASS |
| Crashlytics auto-collection disabled by default | PASS |
| Global error handlers (`FlutterError.onError`, `PlatformDispatcher.onError`) | PASS |
| Fatal error recording (`recordError` with `fatal: true`) | PASS |
| Non-fatal error recording (`recordNonFatal`) | PASS |
| Unsent reports deletion on disable | PASS |
| Error handler restoration on disable | PASS |
| Single-flight reconcile loop | PASS |
| Injectable overrides for testing | PASS |
| Debug Center integration (`errorCount`, `lastError`, `lastStackTrace`) | PASS |

### main.dart Initialization Order

| Step | Component | Gating |
|------|-----------|--------|
| 1 | `WidgetsFlutterBinding.ensureInitialized()` | — |
| 2 | `LocalPhotoStorage.warmUpDocumentsDirectory()` | — |
| 3 | `SharedPreferences.getInstance()` | — |
| 4 | Crashlytics init | Legal + diagnostics consent |
| 5 | Locale auto-detection | First launch only |
| 6 | Launch counter | Session ID dedup |
| 7 | RevenueCat→AdManager bridge | Before ad init |
| 8 | Database init | After provider overrides |
| 9 | RevenueCat + Ads init | Post-frame, legal consent |

---

## Phase 3.6 — Lifecycle Fixes

**Rating: PASS**

| Component | Lifecycle Handling | Status |
|-----------|-------------------|--------|
| AdManager | `WidgetsBindingObserver`, interstitial timer cancel on pause | PASS |
| RevenueCat | Resume refresh throttled 15s, expired entitlement detection | PASS |
| Crashlytics | Reconcile loop, handler install/remove by consent state | PASS |
| Banner slots | `registerBannerWidget()`/`unregisterBannerWidget()` | PASS |
| App router | Route change → `AdManager.updateActiveRoute()` | PASS |
| Redirect logic | onboarding → legal_consent → home | PASS |

---

## Phase 3.7 — Localization & Regression

**Rating: PASS**

### Supported Locales (10)

de, en, es, fr, it, ja, nl, pl, pt, tr — matches `supported_languages.dart` and all 10 ARB files present.

### Locale Resolution

| Scenario | Behavior | Status |
|----------|----------|--------|
| First launch, supported system locale | Use system locale | PASS |
| First launch, unsupported system locale | Fallback to `en` | PASS |
| Explicit user override | Stored in SharedPreferences, takes precedence | PASS |
| `resolveAppLocale()` | Saved → device → fallback `en` | PASS |

### ARB Files

All 10 present: `app_de.arb`, `app_en.arb`, `app_es.arb`, `app_fr.arb`, `app_it.arb`, `app_ja.arb`, `app_nl.arb`, `app_pl.arb`, `app_pt.arb`, `app_tr.arb`.

---

## Phase 3.8 — Android Release Build Verification

**Rating: PASS**

### AndroidManifest.xml

| Setting | Value | Status |
|---------|-------|--------|
| `allowBackup` | `false` | PASS |
| `fullBackupContent` | `false` | PASS |
| Firebase data collection | `false` (default disabled) | PASS |
| Crashlytics collection | `false` (default disabled) | PASS |
| FirebaseInitProvider | Removed (manual init) | PASS |
| AdMob App ID | `ca-app-pub-5877011177866406~4355156867` | PASS |
| MobileAdsInitProvider | Removed (manual init) | PASS |
| FileProvider | Non-exported, cacheDir only | PASS |
| INTERNET permission | Declared | PASS |
| WRITE_EXTERNAL_STORAGE | maxSdkVersion 28 | PASS |

### build.gradle.kts

| Setting | Value | Status |
|---------|-------|--------|
| compileSdk / targetSdk | 36 | PASS |
| minSdk | 26 | PASS |
| Java / Kotlin target | 17 | PASS |
| Gradle wrapper | 9.5.0 | PASS |
| Release signing | Fail-fast if keystore missing | PASS |
| Release minifyEnabled | `true` | PASS |
| Release shrinkResources | `true` | PASS |
| ProGuard | `proguard-android-optimize.txt` + custom rules | PASS |
| Internal test build | `meowoirsInternalTest=true` → test AdMob IDs | PASS |

### ProGuard Rules

| Rule | Purpose | Status |
|------|---------|--------|
| SourceFile/LineNumberTable kept | Crashlytics stack traces | PASS |
| MainActivity kept | Flutter entry point | PASS |
| RoomDatabase constructors kept | R8 Full Mode compatibility | PASS |

---

## Build Environment Blocker

| Item | Installed | Required | Status |
|------|-----------|----------|--------|
| Flutter | 3.41.0 | — | PASS |
| Dart SDK | 3.11.0 | ^3.14.0 | FAIL |

`flutter analyze` and `flutter test` cannot run in this environment. Upgrade Flutter SDK to a version shipping Dart >= 3.14.0 before CI/static analysis.

---

## Test Files Present

| Test File | Coverage |
|-----------|----------|
| `test/phase3/phase3_final_release_qa_test.dart` | Phase 3 final QA |
| `test/release/ump_release_audit_test.dart` | UMP release audit |
| `test/release/release_metadata_test.dart` | Release metadata |
| `test/release/cross_platform_legal_prep_test.dart` | Cross-platform legal prep |
| `test/purchases/revenuecat_providers_test.dart` | RevenueCat providers |
| `test/premium/premium_paywall_screen_test.dart` | Premium paywall UI |
| `test/collage/*` | Collage editor (7 test files) |
| `test/database/*` | Data layer + Phase 2 integrity |
| `test/domain/early_access/*` | Early access domain |
| `test/add_memory/*` | Add memory screen |

---

## Final Recommendations

### High Priority

1. **Upgrade Flutter SDK** — Dart 3.11.0 < required ^3.14.0. Blocks `flutter analyze` and tests.
2. **Typography** — Add `google_fonts`, embed EB Garamond + Plus Jakarta Sans.
3. **Color tokens** — Align `meowoirs_colors.dart` with AI Studio design tokens (#2D241E, #C05C3A, #FDFCF8, #8A9A5B).
4. **Onboarding integration** — Move legal consent into onboarding step 4 (AI Studio parity).

### Medium Priority

5. **Release keystore** — Configure `keystore.properties` or env vars for AAB signing.
6. **Run test suite** — After SDK upgrade, execute all Phase 3 test files.
7. **AAB build** — `flutter build appbundle --release` with release signing configured.

### Already Passing (No Action Required)

- RevenueCat entitlement/offering/products/restore
- AdMob production App ID preserved
- UMP consent gating (never bypassed)
- Premium ad suppression (banner/interstitial/rewarded)
- Firebase/Crashlytics legal-consent gating (Release-only)
- Sanitized crash reporting (no user data)
- 10-locale localization with fallback chain
- Android release build config (minify, shrink, ProGuard, fail-fast signing)
