# MEOWOIRS Controlled Recovery & Functional Audit Report

**Repository:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs` (`https://github.com/azura-38/meowoirs.git`)  
**Audit Date:** 2026-12-13  
**Active Recovery Branch:** `recovery/pre-ios-sync-merge` (branched cleanly from `2ac7368ae2f874b3de02ea250f34031a0f14ba21`, zero commits created)  
**Untouched Main / Backup Branches:** `main` (`2ac7368`), `backup/pre-recovery-main` (`2ac7368`)  
**Preserved Stash:** `stash@{0}: On main: MEOWOIRS pre-iOS sync backup` (`7efff01f4f5d9475649b260953c81a15fa12092f`)

---

## 1. Current Git State & Safety Invariants

| Check | Verified Value | Status |
|---|---|---|
| Current branch | `recovery/pre-ios-sync-merge` | PASS |
| `HEAD` commit | `2ac7368ae2f874b3de02ea250f34031a0f14ba21` (`docs: update legal documents to version 1.3`) | PASS (zero new commits) |
| `main` branch pointer | `2ac7368ae2f874b3de02ea250f34031a0f14ba21` (`[origin/main]`) | PASS (untouched) |
| `backup/pre-recovery-main` | `2ac7368ae2f874b3de02ea250f34031a0f14ba21` | PASS (created before edits) |
| `stash@{0}` | `stash@{0}: On main: MEOWOIRS pre-iOS sync backup` (parent `stash@{0}^1 = e7249469beea9d63fc56da230b2ff928bd5afbd3`, untracked tree `stash@{0}^3 = 7ca7f8398164c11edcc8c7692379f871d20b4e19`, timestamp `2026-12-13 22:23:26 +0300`) | PASS (intact, never popped/dropped) |
| Staged changes (`git diff --cached`) | `0` files staged | PASS |
| `google-services.json` | Not present on disk (`Test-Path == False`), not restored, ignored via `meowoirs_flutter/.gitignore` | PASS |
| `GoogleService-Info.plist` | Not present on disk (`Test-Path == False`), ignored via `meowoirs_flutter/.gitignore` | PASS |
| Keystores / `keystore.properties` | Local `keystore.properties` and `meowoirs_flutter/android/keystore.properties` remain ignored and untracked | PASS |
| `meowoirs_flutter/android/build/` | Untracked build directory ignored after restoring `meowoirs_flutter/android/.gitignore` | PASS |
| Root web preview (`2ac7368`) | All 43 upstream root web files (`index.html`, `package.json`, `src/*`, `public/assets/*`, etc.) preserved untouched (`0` dirty) | PASS |
| Working tree summary (`git status --porcelain -uall`) | `227` entries: `113` Modified, `10` Deleted, `104` Untracked (`103` recovered + `1` pre-existing unintended file `tash show --name-status ...`), `0` Staged | PASS |

---

## 2. Timeline & Complete Stash Inventory (`stash@{0}` vs `2ac7368`)

Although `origin/main` (`2ac7368`, dated `2026-12-06 16:42:19 +0300`) sat ahead of the stash's base commit `e724946` (`2026-11-23`), commit `2ac7368` contained an **older** intermediate snapshot (Legal v1.3 draft, legacy `SupporterMembershipService`, SharedPreferences Collage v1 prototype, deleted `google-services.json`, and a root React/Vite preview). By contrast, `stash@{0}` (`2026-12-13 22:23:26 +0300`) contained **7 days of newer Phase 1–6 production work** (RevenueCat `^9.9.0`, fail-closed AdMob + UMP, consent-gated Firebase + optional Diagnostics consent, Legal v1.2 aligned with `limanexstudio.com` + KVKK + GDPR + liability clauses, Drift v2 Collage database + 9 templates + real PNG export/share/gallery + Profile Collage Card + 90-day global UTC early access, Apple Developer / Codemagic setup, and `1035` tests).

### Exact Inventory Counts
- **Stashed Tracked Changes (`stash@{0}^1..stash@{0}`):** `109` files (`107` Modified, `2` Deleted).
- **Stashed Untracked Files (`stash@{0}^3`):** `126` files.
- **Total Stashed Files:** `235` files.
- **Upstream Delta (`e724946..2ac7368`):** `95` files (`41` overlap with `stash@{0}`, `54` upstream-only).
  - Overlapping tracked: `36` files (`0` byte-identical).
  - Overlapping untracked: `5` files (`0` byte-identical).
  - Upstream-only root web preview: `43` files (`index.html`, `metadata.json`, `package.json`, `tsconfig.json`, `vite.config.ts`, `src/*` [4], `public/assets/*` [34]).
  - Upstream-only `google-services.json` deletion: `1` file (`D meowoirs_flutter/android/app/google-services.json`).
  - Upstream-only legacy Flutter files conflicting with RevenueCat/Drift Collage: `10` files (`home_screen.dart`, `coming_soon_screen.dart` modified + `8` legacy `supporter/*`, `collage/*`, `supporter_and_early_access_regression_test.dart` added).

---

## 3. Change Classification & File-by-File Recovery Decisions

### Group A — Safe to Restore (Restored to `recovery/pre-ios-sync-merge`)
Total restored cleanly in Group A (excluding `.vscode/settings.json` and the `41` Group C overlapping files): **175 files** (`70` non-overlapping tracked modifications from `stash@{0}`, `2` intentional tracked deletions from `stash@{0}`, and `103` non-overlapping untracked files from `stash@{0}^3`):

1. **Core Theme, Story, Routing Helpers, Config & Analysis:**
   - `meowoirs_flutter/.metadata`, `meowoirs_flutter/analysis_options.yaml`, `meowoirs_flutter/android/.gitignore`, `meowoirs_flutter/android/gradle.properties`, `meowoirs_flutter/android/app/proguard-rules.pro`
   - `meowoirs_flutter/lib/core/theme/meowoirs_typography.dart`, `meowoirs_flutter/lib/domain/story/story_metrics_calculator.dart`
2. **Drift v2 Database, DAOs, Providers & Repositories:**
   - `meowoirs_flutter/lib/data/database/meowoirs_database.dart` & `.g.dart`
   - `meowoirs_flutter/lib/data/database/daos/{cat_dao,memory_dao,collage_dao}.dart` & `.g.dart`
   - `meowoirs_flutter/lib/data/database/tables/collages_table.dart`
   - `meowoirs_flutter/lib/data/providers/{database_provider,collage_providers}.dart`
   - `meowoirs_flutter/lib/data/models/{collage_project,collage_template,legal_consent_record,memory_photo_source}.dart`
   - `meowoirs_flutter/lib/data/repositories/{collage_repository,drift_meowoirs_repository,preferences_repository}.dart`
3. **Domain Early Access & Collage Services / Widgets:**
   - `meowoirs_flutter/lib/domain/early_access/{early_access,early_access_providers}.dart`
   - `meowoirs_flutter/lib/features/collage/widgets/profile_collage_card.dart`
   - `meowoirs_flutter/lib/services/collage/{collage_export_service,collage_gallery_service,collage_share_service}.dart`
   - `meowoirs_flutter/lib/services/photo_picker/local_photo_storage.dart`
   - `meowoirs_flutter/android/app/src/main/kotlin/com/limanex/meowoirs/MainActivity.kt` & `android/app/src/main/res/xml/{collage_share_paths,data_extraction_rules}.xml`
4. **RevenueCat v9.9.0, AdMob Fail-Closed Helpers, Crashlytics & Core UI Flows:**
   - `meowoirs_flutter/lib/services/purchases/{ad_entitlement_bridge,revenuecat_client,revenuecat_config,revenuecat_models,revenuecat_providers,revenuecat_service}.dart`
   - `meowoirs_flutter/lib/features/premium/{premium_package_helper,premium_paywall_screen,premium_subscription_details}.dart`
   - `meowoirs_flutter/lib/services/ads/{ad_config,ad_entitlement_state,ump_debug_config}.dart`
   - `meowoirs_flutter/lib/services/crashlytics/crashlytics_service.dart`
   - `meowoirs_flutter/lib/features/legal/{kvkk_visibility_policy,legal_consent_gate_screen,legal_document,legal_document_viewer}.dart`
   - `meowoirs_flutter/lib/features/{cats/add_cat_screen,cats/cat_detail_screen,debug/debug_center_screen,memories/add_memory_screen,memories/add_memory_view_model,memories/memories_provider,memories/memories_screen,memories/memory_detail_screen,memories/widgets/memory_thumbnail,my_story/my_story_screen,onboarding/onboarding_provider,onboarding/onboarding_screen,onboarding/onboarding_state,onboarding/pages/onboarding_page_1,onboarding/pages/onboarding_page_4,onboarding/widgets/onboarding_header,settings/settings_screen}.dart`
   - `meowoirs_flutter/lib/widgets/{cat_card,cat_preview_card,main_scaffold,memory_card,meowoirs_card}.dart`
   - **Intentional Stash Deletions Applied:** `lib/core/constants/ad_config.dart`, `lib/features/memories/widgets/cat_selection_row.dart`
5. **Legal v1.2 Assets, Root Legal Mirrors, Docs, iOS Config & Codemagic:**
   - `PRIVACY_POLICY_AND_TERMS_OF_SERVICE.md`, `privacy.html`, `terms.html`
   - `legal/*.txt` (`8` canonical TXT files), `meowoirs_flutter/assets/legal/{GDPR_PRIVACY_NOTICE,KVKK_AYDINLATMA_METNI_TR,README}.txt`
   - `docs/release/*.md` (`9` release/privacy worksheets) and `docs/revenuecat-integration.md`
   - Root audit reports (`MEOWOIRS_CROSS_PLATFORM_RELEASE_READINESS_AUDIT.md`, `PHASE_2_3_LEGAL_RELEASE_CLOSURE_REPORT.md`, `PHASE_2_3_MINOR_FIX_REPORT.md`, `PHASE_2_4_AAB_BUILD_REPORT.md`)
   - `codemagic.yaml`, `meowoirs_flutter/ios/Podfile`, `meowoirs_flutter/ios/Runner/{AppDelegate.swift,PrivacyInfo.xcprivacy,Runner.entitlements}`, `meowoirs_flutter/ios/Runner.xcodeproj/project.pbxproj`
6. **Recovered Tests (`59` non-overlapping restored test files across `test/`, plus `release_metadata_test.dart` in Group C = `60` total):**
   - `17` non-overlapping tracked test updates (`add_cat`, `add_memory`, `ad_config_separation`, `cat_detail`, `cats`, `home`, `legal_document_viewer`, `phase1_cleanup`, `memories`, `memory_detail`, `my_story`, `onboarding`, `phase18_1`, `phase3`, `profile`, `routing`, `settings`) + `42` new untracked test files from `stash@{0}^3`.

### Group B — Already Included Upstream (Preserved Untouched at `2ac7368`)
- `43` root React/Vite web preview files added in `2ac7368` (`index.html`, `metadata.json`, `package.json`, `tsconfig.json`, `vite.config.ts`, `src/*`, `public/assets/*`): **left 100% untouched** (`0` modified).
- `meowoirs_flutter/android/app/google-services.json` deletion in `2ac7368`: **preserved** (kept deleted and excluded from Git).

### Group C — Requires Manual Merge / Conflict Resolution (`43` files reconciled)
1. **36 Overlapping Tracked Files (`2ac7368` ∩ `stash@{0}` tracked):** Resolved in favor of newer Phase 1–6 implementation in `stash@{0}`:
   - `assets/legal/{ADVERTISING_AND_CONSENT,DATA_DELETION_POLICY,LEGAL_DISCLAIMER,PRIVACY_POLICY,TERMS_OF_SERVICE,THIRD_PARTY_SERVICES}.txt` (`1.2` / `9 December 2026`, replacing `2ac7368`'s intermediate `1.3` drafts and aligning with live `limanexstudio.com` Legal v1.2).
   - `lib/core/config/app_config.dart` (v1.2 URLs including `/kvkk/meowoirs` and `/gdpr/meowoirs`, `0.1.8+13`, Release/Profile debug gate).
   - `lib/core/localization/app_*.arb` (`10` ARB files) & `lib/core/localization/app_localizations*.dart` (`11` Dart l10n files), plus `untranslated_messages.json` (`{}`).
   - `lib/core/routing/app_router.dart` & `route_ui_policy.dart` (wires `/legal_consent`, `/premium`, `/collage`, and legal gate redirect).
   - `lib/features/profile/profile_screen.dart` (integrates `ProfileCollageEntrySection` via `premiumEntitlementStateProvider`).
   - `lib/main.dart` (consent-gated Firebase, AdMob/UMP, and RevenueCat startup).
   - `lib/services/ads/{ad_manager,meowoirs_banner_ad}.dart` (fail-closed entitlement + UMP).
   - `meowoirs_flutter/pubspec.yaml` (`0.1.8+13`, `purchases_flutter: ^9.9.0`, `gal: ^2.3.2`, explicit 8 legal asset paths) + `pubspec.lock` (refreshed cleanly via `flutter pub get`).
   - `meowoirs_flutter/test/release/release_metadata_test.dart`.
2. **5 Overlapping Untracked Files (`2ac7368` ∩ `stash@{0}^3`):** Restored newer stash implementation over `2ac7368`'s legacy SharedPreferences/Supporter versions:
   - `meowoirs_flutter/lib/domain/early_access/{early_access_engine,feature_access_metadata,feature_registry}.dart`
   - `meowoirs_flutter/lib/features/collage/{collage_screen.dart,widgets/collage_canvas_preview.dart}`
3. **2 Upstream-Only Modified Files Breaking Compilation (`home_screen.dart`, `coming_soon_screen.dart`):**
   - Upstream `2ac7368` injected `SupporterMembershipService` / `SupporterPaywallScreen` imports into both files. Reconciled by restoring `stash@{0}^1` versions cleanly on `recovery/pre-ios-sync-merge`.

### Group D — Obsolete or Superseded (`26` files excluded or removed)
1. **8 Legacy `2ac7368` Files Removed from Working Tree on Recovery Branch** (still safely preserved in `main` and `backup/pre-recovery-main`):
   - `meowoirs_flutter/lib/features/supporter/supporter_paywall_screen.dart`
   - `meowoirs_flutter/lib/services/subscription/{supporter_membership_models,supporter_membership_provider,supporter_membership_service}.dart`
   - `meowoirs_flutter/lib/features/collage/models/{collage_project,collage_template}.dart`
   - `meowoirs_flutter/lib/features/collage/repositories/collage_repository.dart`
   - `meowoirs_flutter/test/supporter/supporter_and_early_access_regression_test.dart`
2. **18 Non-App / Tooling / Web Scaffold Files in `stash@{0}^3` Not Restored:**
   - `.agents/skills/*/SKILL.md` (`9` files) & `skills-lock.json` (`1` file)
   - `meowoirs_flutter/.vscode/settings.json` (`1` file)
   - `meowoirs_flutter/web/{favicon.png,index.html,manifest.json,icons/*}` (`7` files — app targets Android & iOS only)

### Group E — Sensitive / Configuration Files Requiring Special Handling
- **`meowoirs_flutter/.gitignore`:** Restored from `stash@{0}` and appended explicit ignores for `/android/app/google-services.json` and `/ios/Runner/GoogleService-Info.plist`.
- **`meowoirs_flutter/android/app/google-services.json`:** **Not restored** (`Test-Path == False`). Kept out of Git per safety rules.
- **`meowoirs_flutter/android/app/build.gradle.kts` & `AndroidManifest.xml`:** Restored with `admobAppId` manifest placeholder, fail-fast release signing guard, R8 shrinking/proguard, `FirebaseInitProvider` removal, and `MobileAdsInitProvider` removal.
- **`meowoirs_flutter/ios/Runner/Info.plist`:** Restored with `NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription`, `FirebaseCrashlyticsCollectionEnabled = false`, and intentional omission of Android AdMob IDs & ATT prompt (`GADApplicationIdentifier` & `SKAdNetworkItems` are injected at CI time by `codemagic.yaml`).
- **`.vscode/settings.json`:** Left untouched (skipped from stash restoration).
- **Local Keystore Files:** `keystore.properties` and `meowoirs_flutter/android/keystore.properties` remain local-only and gitignored.

---

## 4. Phase 4 Functional Audit Summary

| Area | Verified Implementation Status | Evidence / Symbols Inspected |
|---|---|---|
| **Pubspec & Dependencies** | Verified `version: 0.1.8+13`, `purchases_flutter: ^9.9.0` (locked `9.16.2`), `google_mobile_ads: ^5.3.0` (`5.3.1`), `firebase_core: ^3.12.1` (`3.15.2`), `firebase_crashlytics: ^4.3.3` (`4.3.10`), `gal: ^2.3.2` (`2.3.3`), `drift: ^2.25.0` (`2.28.2`). Notice `assets/avatars/` and `assets/fonts/` directories declared in `pubspec.yaml` are empty/missing on disk (inherited pre-existing warning). | [pubspec.yaml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/pubspec.yaml), [pubspec.lock](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/pubspec.lock) |
| **Android & iOS Build Config** | Android `compileSdk = 36`, `targetSdk = 36`, `minSdk = 26`, R8 minify/shrink enabled, release signing fail-fast guard. iOS `Podfile` aligned to `platform :ios, '15.0'`, `PrivacyInfo.xcprivacy` declares `NSPrivacyTracking = false` & `CA92.1` UserDefaults reason, `Runner.entitlements` ready for StoreKit capability, `codemagic.yaml` configures CI Base64 plist decoding, AdMob/SKAdNetwork injection, and `flutter build ipa --release`. | [build.gradle.kts](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/app/build.gradle.kts), [AndroidManifest.xml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/app/src/main/AndroidManifest.xml), [Podfile](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Podfile), [PrivacyInfo.xcprivacy](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Runner/PrivacyInfo.xcprivacy), [codemagic.yaml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/codemagic.yaml) |
| **RevenueCat & Paywall** | `RevenueCatConfig`: entitlement `premium`, offering `default`, package IDs `$rc_monthly`, `$rc_three_month`, `$rc_six_month` (`monthly`, `three_month`, `six_month`), Platform-strict Public SDK Keys (`goog_` / `appl_`), `sk_` secret keys rejected. `PremiumPackageHelper.eligibleFreeTrialDays` restricts free trials strictly to Monthly (`freePhase` / `0.0` `introductoryPrice`). `PremiumPaywallScreen` handles offerings, purchases, restore, billing issues, expiration, and platform management URLs. | [revenuecat_config.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/purchases/revenuecat_config.dart), [revenuecat_service.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/purchases/revenuecat_service.dart), [premium_package_helper.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/premium/premium_package_helper.dart), [premium_paywall_screen.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/premium/premium_paywall_screen.dart) |
| **Collage & 90-Day Early Access** | `MeowoirsFeatureRegistry.collageLaunchDateUtc` remains `null` (`isCollageActivatedInRelease = false`). `EarlyAccessEngine` handles `comingSoon`, `availableToEveryone`, `availableViaPremiumEarlyAccess`, `premiumEarlyAccessLocked`, `entitlementUnknown` (`defaultEarlyAccessDurationDays = 90`, UTC calendar-day math). `CollageTemplateId` provides 9 templates; `ProfileCollageEntrySection` shows card + UTC countdown strictly for `free` users and hides for `premium`. `CollageExportService` renders PNGs cleanly; `CollageShareService` uses MethodChannel `com.limanex.meowoirs/collage_share` (`MainActivity.kt` FileProvider & `AppDelegate.swift` `UIActivityViewController`); `CollageGalleryService` saves via `gal`. | [feature_registry.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/domain/early_access/feature_registry.dart), [collage_template.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/data/models/collage_template.dart), [profile_collage_card.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/collage/widgets/profile_collage_card.dart), [collage_screen.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/collage/collage_screen.dart), [collage_share_service.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/collage/collage_share_service.dart) |
| **Ads Fail-Closed, UMP & Crashlytics** | `AdManager.initialize()` gates on mobile platform + `AdConfig` readiness + `isEntitlementPermittingAds` (strictly `PremiumEntitlementState.free` only) + UMP `canRequestAds == true`, with single-flight `_initializationFuture`. `CrashlyticsService` requires Release build + supported platform + required Legal Version + `diagnosticsConsentEnabled == true`, supporting withdrawal (`setCrashlyticsCollectionEnabled(false)`, `deleteUnsentReports()`, handler restore). | [ad_manager.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/ads/ad_manager.dart), [crashlytics_service.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/crashlytics/crashlytics_service.dart), [main.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/main.dart) |
| **Drift Migrations & `.g.dart`** | `MeowoirsDatabase` `currentSchemaVersion = 2` creates `CollagesTable` via `onUpgrade (from < 2)` plus 5 SQLite indexes; generated `.g.dart` files match DAOs (`CatDao`, `MemoryDao`, `CollageDao`). | [meowoirs_database.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/data/database/meowoirs_database.dart) |
| **Localization (10 ARB Languages)** | `untranslated_messages.json` is `{}` (0 untranslated keys across `en`, `tr`, `de`, `es`, `fr`, `it`, `ja`, `nl`, `pl`, `pt`). Automated `localization_completeness_test.dart` passed. | [untranslated_messages.json](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/untranslated_messages.json) |
| **Legal v1.2 Sync** | All 8 canonical documents in `meowoirs_flutter/assets/legal/*.txt` are byte-for-byte identical (SHA-256 verified) with `legal/*.txt`, matching `AppConfig.currentLegalVersion = '1.2'` and `currentLegalEffectiveDate = '9 December 2026'`. | [app_config.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/core/config/app_config.dart), [PRIVACY_POLICY.txt](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/assets/legal/PRIVACY_POLICY.txt) |
| **Onboarding, Profile, Memories, Cats** | Full UI flows, `LocalPhotoStorage`, `LegalConsentGateScreen`, and orphan cleanup validated cleanly across all widget/regression suites. | Tested across `test/` suites |

---

## 5. Phase 5 Validation & Test Results

| Check | Outcome | Exact Output Details |
|---|---|---|
| `flutter pub get` (proxy vars cleared) | **PASS** (`exit 0`) | `PUB_GET_EXIT=0` (note: an earlier run without clearing `http_proxy`/`https_proxy` failed TLS with `exit 69`; clearing proxy vars allowed clean resolution against `pub.dev` and refreshed `pubspec.lock`). |
| `dart analyze lib test` | **PASS** (`exit 0`) | `Analyzing lib, test... No issues found!` |
| `flutter analyze --no-pub lib test` | **PASS** (`exit 0`) | `Analyzing 2 items... No issues found! (ran in 26.1s)` |
| `flutter test --no-pub` | **1032 PASSED / 3 FAILED** (`exit 1`) | Total `1035` tests executed: `1032` passed (`0` compilation or logic errors). Only `3` tests failed, all inside `test/services/firebase_configuration_test.dart` (`tests 1, 2, 3`) solely because `android/app/google-services.json` is intentionally omitted from Git and absent from disk. Two pre-existing `pubspec.yaml` asset warnings emitted: `unable to find directory entry ... assets\avatars\` and `assets\fonts\`. |

### Unresolved Issues Found
1. **`test/services/firebase_configuration_test.dart` (3/6 tests fail when `google-services.json` is absent):** Tests `1–3` hard-require `android/app/google-services.json` on disk (`PathNotFoundException` / `existsSync == false`). Keeping `google-services.json` out of Git prevents accidental commit of Firebase Android config, so local runs without placing that untracked file on disk fail those 3 assertions (same applies in CI like `codemagic.yaml` unless injected from encrypted secrets).
2. **`pubspec.yaml` empty/missing asset directory warnings (`assets/avatars/`, `assets/fonts/`):** Carried over from both `HEAD` (`2ac7368`) and `stash@{0}`; non-fatal for tests, should be cleaned up or populated before release builds.
3. **`pubspec.lock` drift vs `stash@{0}`:** `flutter pub get` refreshed `pubspec.lock` on this environment (`538`-line diff vs `stash@{0}`), e.g., `purchases_flutter` `9.16.2`, `drift` `2.28.2`, `firebase_core` `3.15.2`, `firebase_crashlytics` `4.3.10`.
4. **Pre-existing root untracked file:** `tash show --name-status stash@{0}` remains in repo root untouched.

---

## 6. Remaining App Store & Play Store Preparation Tasks

1. **Git / Branch / Stash Next Step (Awaiting Explicit User Approval):**
   - Review `recovery/pre-ios-sync-merge` changes; remove `tash show --name-status ...` manually if desired; decide how `google-services.json` is provided locally vs CI for `firebase_configuration_test.dart`; obtain explicit approval before committing, merging/updating `main`, pushing to GitHub, or dropping `stash@{0}`.
2. **iOS / Apple App Store / Codemagic (Requires macOS/Xcode & App Store Connect):**
   - Configure Codemagic secrets: `GOOGLE_SERVICE_INFO_PLIST_BASE64`, `REVENUECAT_IOS_API_KEY` (`appl_...`), `ADMOB_IOS_APP_ID`, `ADMOB_IOS_BANNER_ID`, `ADMOB_IOS_INTERSTITIAL_ID`, and App Store Connect API signing integration (`codemagic.yaml`).
   - Run CocoaPods + `flutter build ipa --release` on macOS runner; verify `PrivacyInfo.xcprivacy` target membership (`Runner` Copy Bundle Resources) and inspect Xcode Privacy Report.
   - Verify StoreKit / RevenueCat sandbox purchases (Monthly w/ 3-day free trial eligibility, 3-month, 6-month, Restore, expiration) and UMP/AdMob on physical iOS hardware / TestFlight.
3. **Android Google Play & Product Readiness:**
   - Supply untracked `meowoirs_flutter/android/app/google-services.json` & `keystore.properties` on the release build machine; confirm `versionCode` vs Play Console.
   - Perform physical-device (e.g., Xiaomi 14T) cold-start network inspection verifying zero Firebase/AdMob pre-consent traffic.
   - Finalize `MeowoirsFeatureRegistry.collageLaunchDateUtc` and `isCollageActivatedInRelease` only when Memory Collage global 90-day early access is ready to go live.
   - Complete legal counsel sign-off & owner inputs in `docs/release/` (physical address, KVKK Art. 5/9, Data Safety & App Privacy declarations, `app-ads.txt`).
