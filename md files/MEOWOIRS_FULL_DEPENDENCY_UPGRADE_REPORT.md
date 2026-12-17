# MEOWOIRS — Full Flutter SDK & Dependency Upgrade Report

Date: 2026-12-14  
Repository: `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs` (`azura-38/meowoirs`)  
Flutter Project: `meowoirs_flutter`  
Active Branch: `recovery/pre-ios-sync-merge` (`07140e2f304e26a2d39a94fc45adeea6dcd2f8b3`)

---

## 1. Executive Summary & Upgrade Scope

MEOWOIRS (`com.limanex.meowoirs`, `0.1.8+14`) has been upgraded to **Flutter 3.50.1 (`stable`)** and **Dart 3.14.0**, with all direct, development, iOS native (Swift Package Manager + CocoaPods fallback), and Android Gradle build-chain dependencies modernized and verified end-to-end without altering product behavior, legal/consent architecture, pricing, or release identifiers.

Key outcomes:
- **Flutter / Dart SDK:** Upgraded active SDK to **Flutter 3.50.1** (`ae9b586f34`, Engine `4d35714800`, **Dart 3.14.0**, DevTools `2.61.0`) at `C:\Users\olum3\flutter`.
- **Xcode 27 / `purchases_flutter` iOS Fix:** Upgraded `purchases_flutter` from `9.16.2` to **`12.3.0`** (Swift Package Manager native `purchases-ios 5.110.0` / `purchases-hybrid-common 21.9.0`), resolving Xcode 27 / Swift 6.4 `PaywallColor.swift` and `CustomerCenterConfigData.swift` build failures.
- **Google Mobile Ads, Firebase & Core Stack:** Upgraded `google_mobile_ads` (`5.3.1` -> `9.3.0`), `firebase_core` (`3.15.2` -> `5.3.0`), `firebase_crashlytics` (`4.3.10` -> `6.2.0`), `flutter_riverpod` (`2.6.1` -> `3.5.0`), `go_router` (`14.8.1` -> `18.2.0`), `drift` (`2.28.2` -> `2.36.0`), `gal` (`2.3.3` -> `3.0.1`), and `flutter_lints` (`5.0.0` -> `6.0.0`).
- **Android Build Chain:** Upgraded Gradle Wrapper (`8.14` -> **`9.5.0`**), Android Gradle Plugin (`8.11.1` -> **`9.3.1`**), Kotlin Gradle Plugin (`2.2.20` -> **`2.4.20`**), Google Services (`4.4.2` -> **`4.6.0`**), Firebase Crashlytics Gradle plugin (`3.0.3` -> **`3.0.8`**), Kotlin `compilerOptions` (`JvmTarget.JVM_17`), and local Flutter `--jdk-dir` runtime (`Temurin-25.0.2+10-LTS`) while keeping Java `17` bytecode target and `minSdk = 26` / `compileSdk = 36` / `targetSdk = 36`.
- **Codegen, Analysis & Tests:** `build_runner` (`BUILD_RUNNER_EXIT=0`), `flutter gen-l10n` (`L10N_EXIT=0`), `dart analyze` & `flutter analyze` (**0 errors, 0 warnings**, `220` info-level deprecations/hints), and full `flutter test --no-pub` (**`+1047: All tests passed!`**, exit `0`).
- **Signed Android Release AAB:** Built and verified `build\app\outputs\bundle\release\app-release.aab` (`87,413,201` bytes / `83.36 MB`, version `0.1.8+14`, signed by `CN=Limanex`, `jarsigner` verified exit `0`).
- **Git Safety:** No commits, pushes, branch switches, merges, rebases, stash deletions, or Play Console / TestFlight uploads were performed.

---

## 2. Git Safety & Protected References Baseline

Verified after all edits and builds:
- **Active branch:** `recovery/pre-ios-sync-merge`
- **Local `HEAD`:** `07140e2f304e26a2d39a94fc45adeea6dcd2f8b3`
- **`main`:** `2ac7368ae2f874b3de02ea250f34031a0f14ba21` (untouched)
- **`backup/pre-recovery-main`:** `2ac7368ae2f874b3de02ea250f34031a0f14ba21` (untouched)
- **`stash@{0}`:** `stash@{0}: On main: MEOWOIRS pre-iOS sync backup` (preserved)
- **Prior user work preserved:** All existing uncommitted Collage, Release-Access, 10-language localization, `app_config.dart`, and Android v14 (`0.1.8+14`) modifications and untracked report/collage files remain intact in the working tree. No secrets (`keystore.properties`, `.jks`/keystore binary, `GoogleService-Info.plist`, `.env`, API keys) were committed or printed.

---

## 3. Target Environment & Toolchain Versions

| Component | Before | After | Notes |
|---|---|---|---|
| Flutter SDK | `3.41.0` (`C:\flutter`) | **`3.50.1` (`stable`, `C:\Users\olum3\flutter`)** | Framework `ae9b586f34`, Engine `4d35714800` |
| Dart SDK | `3.11.0` | **`3.14.0`** | DevTools `2.61.0` |
| Pubspec SDK constraint | `< 3.14.0` baseline | **`sdk: ^3.14.0`** | Updated in `meowoirs_flutter/pubspec.yaml` |
| Gradle Wrapper | `8.14-all` | **`9.5.0-all`** | Meets Flutter 3.50.1 `warnGradleVersion` (`9.5.0`) |
| Android Gradle Plugin (AGP) | `8.11.1` | **`9.3.1`** | Meets Flutter 3.50.1 `warnAGPVersion` (`9.3.1`) |
| Kotlin Gradle Plugin (KGP) | `2.2.20` | **`2.4.20`** | Meets Flutter 3.50.1 `warnKGPVersion` (`2.4.20`) |
| Google Services Gradle Plugin | `4.4.2` | **`4.6.0`** | Updated in `android/settings.gradle.kts` |
| Firebase Crashlytics Gradle Plugin | `3.0.3` | **`3.0.8`** | Updated in `android/settings.gradle.kts` |
| Gradle Runtime JDK (`flutter --jdk-dir`) | Temurin `17.0.18+8` | **Temurin `25.0.2+10-LTS`** | Required because AGP `9.3.1` `lintVitalAnalyzeRelease` invokes JDK 21+ `List.removeLast()` |
| Android Java/Kotlin Compile Target | Java `17` | **Java `17`** (`JvmTarget.JVM_17`) | Preserved via `compileOptions` + `kotlin.compilerOptions` |
| Android SDK Levels | `minSdk 26`, `compileSdk 36`, `targetSdk 36` | **Unchanged (`26` / `36` / `36`)** | Android SDK Build-Tools `36.1.0` |

Note on `android/gradle.properties`: `android.builtInKotlin=false` and `android.newDsl=false` were already present from Flutter `3.50.1` migration settings and left in place cleanly. Machine-specific `org.gradle.java.home` was deliberately **not** hardcoded into `android/gradle.properties`; local JDK runtime was configured via `flutter config --jdk-dir`.

---

## 4. Dart & Flutter Package Upgrades (`pubspec.yaml` / `pubspec.lock`)

### 4.1 Direct Dependencies

| Package | Before | After (Locked) |
|---|---|---|
| `drift` | `2.28.2` | **`2.36.0`** |
| `firebase_core` | `3.15.2` | **`5.3.0`** |
| `firebase_crashlytics` | `4.3.10` | **`6.2.0`** |
| `flutter_riverpod` | `2.6.1` | **`3.5.0`** |
| `gal` | `2.3.3` | **`3.0.1`** |
| `go_router` | `14.8.1` | **`18.2.0`** *(note: `18.2.1` subsequently listed by `pub outdated`)* |
| `google_mobile_ads` | `5.3.1` | **`9.3.0`** |
| `intl` | `0.20.2` | **`0.20.3`** |
| `purchases_flutter` | `9.16.2` | **`12.3.0`** |
| `sqlite3_flutter_libs` | `0.5.42` | **`0.6.0+eol`** *(retained: required by `test/phase3/p3_code_quality_regression_test.dart`)* |
| `shared_preferences` | — | **`2.5.6`** |
| `path_provider` | — | **`2.1.6`** |
| `image_picker` | — | **`1.2.4`** |
| `url_launcher` | — | **`6.3.3`** |
| `device_info_plus` | — | **`13.3.0`** |
| `uuid` | — | **`4.7.0`** |
| `collection` | — | **`1.19.1`** |
| `path` | — | **`1.9.1`** |

### 4.2 Dev Dependencies

| Package | Before | After (Locked) |
|---|---|---|
| `build_runner` | `2.4.15` | **`2.17.1`** |
| `drift_dev` | `2.28.0` | **`2.36.0`** |
| `flutter_lints` | `5.0.0` | **`6.0.0`** |
| `flutter_launcher_icons` | `0.14.4` | **`0.14.4`** |

### 4.3 Key Transitive Dependencies

- **Upgraded:** `sqlite3` (`2.9.4` -> `3.9.3`, native assets hook), `riverpod` (`2.6.1` -> `3.5.0`), `firebase_core_platform_interface` (`6.0.3` -> `8.2.0`), `firebase_crashlytics_platform_interface` (`3.8.10` -> `3.10.0`), `_flutterfire_internals` (`1.3.59` -> `1.4.0`), `webview_flutter_wkwebview` (`3.25.1` -> `3.27.2`), `webview_flutter_android` (`4.12.0` -> `4.14.1`), `image_picker_android` (`0.8.13+17` -> `0.8.13+25`), `image_picker_ios` (`0.8.13+10` -> `0.8.13+16`), `shared_preferences_android` (`2.4.23` -> `2.5.5`), `shared_preferences_foundation` (`2.5.7` -> `2.6.2`), `url_launcher_android` (`6.3.30` -> `6.3.35`), `url_launcher_windows` (`3.1.6` -> `3.1.7`), `equatable` (`2.1.0` -> `3.0.0`), `objective_c` (`9.5.0` -> `9.6.4`), `code_assets` (`1.2.1` -> `2.2.0`), `hooks` (`2.0.2` -> `2.2.0`), `meta` (`1.17.0` -> `1.19.0`), `analyzer` (`7.7.1` -> `14.7.0`), `build` (`2.4.2` -> `5.0.0`), `source_gen` (`2.0.0` -> `4.3.1`), `sqlparser` (`0.41.2` -> `0.46.0`), `dart_style` (`3.1.1` -> `3.1.14`), `lints` (`5.1.1` -> `6.1.0`).
- **Added / Replaced in Graph:** `material_ui 1.13.0`, `cupertino_ui 1.1.8`, `listen 1.0.1`, `native_toolchain_c 0.19.6`, `process 5.0.6`, `yaml_edit 2.2.4`.
- **Removed Discontinued Packages:** `build_resolvers`, `build_runner_core`, `code_builder`, `frontend_server_client`, `js`, `timing`.
- **Remaining `flutter pub outdated --no-transitive` items:** Only `go_router` (`*18.2.0 -> 18.2.1`, published after initial lock); `dev_dependencies: all up-to-date`.

---

## 5. Native iOS SDK & Swift Package Manager / CocoaPods Alignment

Inspected directly in pub cache package manifests (`Package.swift` / `.podspec`):
- **RevenueCat (`purchases_flutter 12.3.0`):** Pins `purchases-hybrid-common` exact `21.9.0` -> native **iOS `purchases-ios 5.110.0`** (iOS `13.0+`), which fixes Xcode 27 / Swift 6.4 compilation failures (`PaywallColor.swift`, `CustomerCenterConfigData.swift`). `purchases_flutter 12.x` dropped standalone CocoaPods support in favor of **Swift Package Manager (SPM)**.
- **Firebase (`firebase_core 5.3.0`, `firebase_crashlytics 6.2.0`):** `Package.swift` pins `firebase-ios-sdk` exact `13.3.0` (`.iOS("15.0")`).
- **Google Mobile Ads (`google_mobile_ads 9.3.0`):** `Package.swift` declares `swift-package-manager-google-mobile-ads` from `13.13.0` + local `webview_flutter_wkwebview` (`3.27.2`); `.podspec` specifies `Google-Mobile-Ads-SDK ~> 13.13` & `webview_flutter_wkwebview`, iOS `13.0+`, UMP iOS `3.1.0`.
- **All 10 native iOS plugins** in the dependency graph (`purchases_flutter`, `google_mobile_ads`, `firebase_core`, `firebase_crashlytics`, `gal`, `webview_flutter_wkwebview`, `image_picker_ios`, `url_launcher_ios`, `shared_preferences_foundation`, `device_info_plus`) ship `Package.swift` alongside `.podspec`, allowing Flutter 3.50.1's default **Swift Package Manager** integration to resolve cleanly (`path_provider_foundation` has `native_build=False`).

---

## 6. Native Android SDK Alignment

- **RevenueCat (`purchases_flutter 12.3.0`):** Bundles native Android `11.10.0` (`purchases-hybrid-common:21.9.0`, `billingclient bc8`, `minSdkVersion 24`).
- **Google Mobile Ads (`google_mobile_ads 9.3.0`):** Android module targets `compileSdk 36`, `minSdk 24`, UMP Android `4.0.0`.
- **App Module (`meowoirs_flutter/android/app/build.gradle.kts`):** Preserves `applicationId = "com.limanex.meowoirs"`, `minSdk = 26`, `compileSdk = 36`, `targetSdk = 36`, `versionCode = flutter.versionCode` (`14`), `versionName = flutter.versionName` (`0.1.8`), release signing (`keystore.properties`), R8/resource shrinking, AdMob App ID placeholder (`ca-app-pub-5877011177866406~4355156867`), and updates deprecated `kotlinOptions` to:
  ```kotlin
  kotlin {
      compilerOptions {
          jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
      }
  }
  ```

---

## 7. Application & Test Code Migrations Applied

1. **`gal` 3.0.1 API migration:**
   - [collage_gallery_service.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/collage/collage_gallery_service.dart): Replaced `Gal.hasAccess` -> `Gal.hasPermission`, `Gal.requestAccess` -> `Gal.requestPermission`, `GalExceptionType.accessDenied` -> `GalExceptionType.permissionDenied`.
   - [collage_share_and_gallery_test.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/test/collage/collage_share_and_gallery_test.dart): Updated `GalException.fromCode(...)` -> `GalException.fromPlatformException(...)` with `'PERMISSION_DENIED'`.
2. **Riverpod 3.5.0 API migrations (`flutter_riverpod 3.x`):**
   - [collage_providers.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/data/providers/collage_providers.dart): Replaced `.valueOrNull` -> `.value` (lines 94, 105).
   - [cats_provider.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/cats/cats_provider.dart), [memories_provider.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/memories/memories_provider.dart), [onboarding_provider.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/onboarding/onboarding_provider.dart), [revenuecat_providers.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/purchases/revenuecat_providers.dart): Imported `package:flutter_riverpod/legacy.dart` for `StateNotifier` / `StateNotifierProvider` (and removed unused `flutter_riverpod.dart` import in `onboarding_provider.dart`).
   - [add_memory_view_model.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/memories/add_memory_view_model.dart): Migrated `AutoDisposeFamilyNotifier` -> `Notifier<AddMemoryUiState>` with `AddMemoryViewModel(this.arg)` & `NotifierProvider.autoDispose.family`.
   - [database_provider.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/data/providers/database_provider.dart): Added `retry: _noStreamRetry` on Drift stream providers so Riverpod 3's default exponential-backoff auto-retry does not delay UI error/Retry states.
   - [premium_paywall_screen_test.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/test/premium/premium_paywall_screen_test.dart) & [revenuecat_providers_test.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/test/purchases/revenuecat_providers_test.dart): Added `import 'package:flutter_riverpod/misc.dart' show Override;`.
   - [early_access_domain_test.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/test/domain/early_access/early_access_domain_test.dart): Changed line 566 `overrideWithValue(() => clockNowUtc)` -> `overrideWith((_) => () => clockNowUtc)` so `invalidate(earlyAccessClockProvider)` propagates correctly in Riverpod 3.
   - [add_memory_screen_test.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/test/add_memory/add_memory_screen_test.dart): Added `await tester.pump(const Duration(milliseconds: 300));` after `push('/add_memory?catId=cat-beta')` (line 323).

---

## 8. Code Generation Results (`build_runner` & `gen-l10n`)

- `dart run build_runner build --delete-conflicting-outputs`: **`BUILD_RUNNER_EXIT=0`** (regenerated Drift DAOs and database `.g.dart` under `drift_dev 2.36.0`).
- `flutter gen-l10n`: **`L10N_EXIT=0`** (all 10 locales: `de`, `en`, `es`, `fr`, `it`, `ja`, `nl`, `pl`, `pt`, `tr`).

---

## 9. Codemagic Workflow Updates ([codemagic.yaml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/codemagic.yaml))

Updated **only** the `meowoirs-ios-release` workflow (`meowoirs-android-internal` and `meowoirs-ios-simulator-preview` left untouched; `submit_to_testflight` remains disabled; `MEOWOIRS Codemagic` App Store Connect integration preserved):
1. `environment.flutter: stable` -> **`environment.flutter: 3.50.1`** (line 26).
2. Removed `FLUTTER_SWIFT_PACKAGE_MANAGER: "false"` from `environment.vars`.
3. Removed `flutter config --no-enable-swift-package-manager` from Step 2 (`2. Flutter setup & dependency installation (Flutter pub get)`).
4. Updated Step 7 (`7. CocoaPods installation` -> **`7. iOS SwiftPM & CocoaPods dependency resolution`**, lines 154–165) to resolve SwiftPM packages via `flutter build ios --release --config-only --no-codesign` (passing the four `--dart-define` keys) and run `pod install --repo-update` conditionally only `if [ -f ios/Podfile ]`.
5. Verified complete `codemagic.yaml` via YAML parser: `YAML_VALID=true`, `YAML_EXIT=0`.

---

## 10. Static Analysis Results

Executed after the final edits on `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\meowoirs_flutter`:
- **`dart analyze --no-fatal-warnings lib test`:** `DART_ANALYZE_EXIT=0` — **`ERR_COUNT=0`**, **`WARN_COUNT=0`**, **`INFO_COUNT=220`** (total `220 issues found`, primarily Flutter 3.47+ `deprecated_member_use` notices advising `package:material_ui/material_ui.dart` and minor `unnecessary_underscores` / `prefer_initializing_formals` infos).
- **`flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test`:** `FLUTTER_ANALYZE_EXIT=0` (`220 issues found. (ran in 5.0s)`, 0 errors, 0 warnings).

---

## 11. Test Suite Results

Executed after the final edits on `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\meowoirs_flutter`:
- **Full suite (`flutter test --no-pub`):** **`+1047: All tests passed!`** (`FULL_TEST_EXIT=0`, runtime `02:00`).
- **Targeted release & legal gates (`flutter test --no-pub -r expanded test/release/release_metadata_test.dart test/release/cross_platform_legal_prep_test.dart`):** **`+18: All tests passed!`** (`RELEASE_TESTS_EXIT=0`).
  - Confirms `0.1.8+14`, AdMob App ID (`~`) separation, `MobileAdsInitProvider` removal, iOS IDs never reusing Android IDs, no ATT in `Info.plist`, Legal Version `1.2` (`9 December 2026` / `9 Aralık 2026`), and clean production Crashlytics/main setup.

---

## 12. Signed Android Release AAB (`0.1.8+14`) Build & Verification

### 12.1 Build Artifact & Mapping
- **Command:** `flutter build appbundle --release --no-pub --dart-define=REVENUECAT_ANDROID_API_KEY=***` (verified `goog_` prefix and non-`sk_` prior to build; key never printed) under `Temurin-25.0.2+10-LTS` (`flutter --jdk-dir`).
- **Build exit:** `AAB_BUILD_EXIT=0` (`294,1s`).
- **AAB Path:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\meowoirs_flutter\build\app\outputs\bundle\release\app-release.aab`
  - Size: **`87,413,201` bytes (`83.36 MB`)**
  - Timestamp: `2026-12-14T23:38:12.5710442+03:00`
- **ProGuard / R8 Mapping Path:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\meowoirs_flutter\build\app\outputs\mapping\release\mapping.txt`
  - Size: **`72,311,556` bytes (`68.96 MB`)**
  - Timestamp: `2026-12-14T23:37:54.2352761+03:00`

### 12.2 Signature Verification (`jarsigner` & `keytool`)
- **`jarsigner -verify`:** **`jar verified.`** (`JARSIGNER_EXIT=0`).
- **Certificate (`keytool -printcert -jarfile`):**
  - Owner / Issuer: `C=TR, ST=Kayseri, L=Kayseri, O=Limanex, OU=Limanex, CN=Limanex`
  - Serial Number: `1`
  - Valid: `Fri Sep 04 23:06:27 GMT+03:00 2026` until `Tue Aug 29 23:06:27 GMT+03:00 2051`
  - Algorithm: `SHA256withRSA` (2048-bit RSA)
  - SHA-256: `D1:7F:35:B6:54:F5:69:8C:CE:F3:BF:A3:6C:BE:1D:8D:31:BB:7B:38:FA:DB:EC:74:F4:F1:3B:DF:A6:CE:64:C1` (matches release keystore; non-debug certificate).

### 12.3 Bundle ZIP Structure & ABIs
- `base/manifest/AndroidManifest.xml`: Present (`HAS_MANIFEST=True`)
- Signature metadata: `META-INF/MEOWOIRS.SF`, `META-INF/MEOWOIRS.RSA`, `META-INF/MANIFEST.MF`
- Native ABIs: `arm64-v8a`, `armeabi-v7a`, `x86_64`
- Native SQLite binaries (`sqlite3` native assets): `base/lib/arm64-v8a/libsqlite3.so`, `base/lib/armeabi-v7a/libsqlite3.so`, `base/lib/x86_64/libsqlite3.so`

### 12.4 Release Merged Manifest Checks
Inspected `build\app\intermediates\merged_manifest\release\processReleaseMainManifest\AndroidManifest.xml`:
- `package="com.limanex.meowoirs"`
- `android:versionCode="14"`
- `android:versionName="0.1.8"`
- `com.google.android.gms.ads.APPLICATION_ID` = `"ca-app-pub-5877011177866406~4355156867"`
- `firebase_data_collection_default_enabled` = `"false"`
- `firebase_crashlytics_collection_enabled` = `"false"`
- `FirebaseInitProvider` absent (`HAS_FIREBASE_INIT_PROVIDER=False`)
- `MobileAdsInitProvider` absent (`HAS_MOBILE_ADS_INIT_PROVIDER=False`)

---

## 13. Compliance & Behavioral Guardrail Preservations

Verified unchanged:
- Package / Bundle ID: `com.limanex.meowoirs`
- Version / Build: `0.1.8+14`
- Legal Version: `1.2` (`9 December 2026`)
- RevenueCat: entitlement `premium`, offering `default`, packages `$rc_monthly`, `$rc_three_month`, `$rc_six_month`, 3-day trial, and pricing rules untouched
- Firebase: consent-gated manual initialization and optional `diagnosticsConsentEnabled` default `false` preserved
- AdMob: fail-closed UMP + `PremiumEntitlementState.free` gating and App/Unit IDs untouched
- Play Billing / Keystore / Secrets: zero secret exposure, keystore untouched

---

## 14. Known Warnings & Technical Notes for Future Maintenance

1. **Android Built-in Kotlin Migration (Future Flutter Warning):** AGP 9.3.1 + Flutter 3.50.1 currently build cleanly with `android.builtInKotlin=false`, while Gradle emits an advisory warning that applying `org.jetbrains.kotlin.android` in `app/build.gradle.kts` will be disallowed in a future Flutter version. Migrating to AGP Built-in Kotlin should be scheduled separately after verifying all third-party plugins.
2. **`sqlite3_flutter_libs` (`0.6.0+eol`):** Retained in `pubspec.yaml` because `sqlite3 3.9.3` bundles `libsqlite3.so` via Dart Native Assets AND existing regression test `p3_code_quality_regression_test.dart` explicitly asserts `sqlite3_flutter_libs` presence. Removing `+eol` should wait until both codegen/test assertions and native asset loading on older Android targets are explicitly audited.
3. **Flutter `material_ui` Deprecation Infos (`220` infos):** Flutter 3.47+ deprecated `package:flutter/material.dart` imports in favor of `package:material_ui/material_ui.dart` / `package:cupertino_ui/cupertino_ui.dart`. `dart analyze --no-fatal-warnings lib test` and `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test` pass with 0 errors and 0 warnings; migrating 100+ import statements is purely cosmetic and deferred to avoid polluting this upgrade diff.
4. **`go_router` `18.2.0` vs `18.2.1`:** `flutter pub upgrade` resolved `18.2.0`, after which `18.2.1` appeared in `pub outdated`; upgrade to `18.2.1` is optional before commit if desired.
5. **Local Flutter `--jdk-dir`:** On this Windows machine, `flutter config --jdk-dir` was set to `C:\Program Files\Eclipse Adoptium\jdk-25.0.2.10-hotspot` because AGP `9.3.1` Lint fails on JDK 17 (`NoSuchMethodError: java.util.List.removeLast()`).

---

## 15. Modified & New Files Inventory (Dependency Upgrade Scope)

Modified specifically for this Flutter SDK & dependency upgrade:
- [codemagic.yaml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/codemagic.yaml) (`meowoirs-ios-release` updated to `3.50.1` + SwiftPM)
- [pubspec.yaml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/pubspec.yaml) & [pubspec.lock](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/pubspec.lock)
- [build.gradle.kts](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/app/build.gradle.kts), [settings.gradle.kts](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/settings.gradle.kts), [gradle-wrapper.properties](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/gradle/wrapper/gradle-wrapper.properties)
- Migrated application & generated files: [collage_gallery_service.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/collage/collage_gallery_service.dart), [collage_providers.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/data/providers/collage_providers.dart), [database_provider.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/data/providers/database_provider.dart), [cats_provider.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/cats/cats_provider.dart), [memories_provider.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/memories/memories_provider.dart), [add_memory_view_model.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/memories/add_memory_view_model.dart), [onboarding_provider.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/onboarding/onboarding_provider.dart), [revenuecat_providers.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/purchases/revenuecat_providers.dart), plus regenerated `*.g.dart` / `app_localizations*.dart`
- Migrated tests: [collage_share_and_gallery_test.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/test/collage/collage_share_and_gallery_test.dart), [early_access_domain_test.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/test/domain/early_access/early_access_domain_test.dart), [add_memory_screen_test.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/test/add_memory/add_memory_screen_test.dart), [premium_paywall_screen_test.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/test/premium/premium_paywall_screen_test.dart), [revenuecat_providers_test.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/test/purchases/revenuecat_providers_test.dart)
- New report: [MEOWOIRS_FULL_DEPENDENCY_UPGRADE_REPORT.md](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/MEOWOIRS_FULL_DEPENDENCY_UPGRADE_REPORT.md)

*(Existing user changes in Collage / Release-Access / Localizations / Legal / prior reports remain preserved in the working tree.)*

---

## 16. Next Steps (Requires User Approval)

1. Review `git status` and diffs across both the upgrade files and existing Collage/release-access modifications, then selectively stage and commit to `recovery/pre-ios-sync-merge` and push when ready.
2. Trigger the Codemagic `meowoirs-ios-release` build on `recovery/pre-ios-sync-merge` to verify Flutter `3.50.1` + SwiftPM `purchases-ios 5.110.0` IPA archiving cleanly on Xcode (`submit_to_testflight` remains disabled until explicitly approved).
3. When ready for Android Internal Testing, upload `meowoirs_flutter/build/app/outputs/bundle/release/app-release.aab` (`0.1.8+14`) manually to Google Play Console Internal Testing track along with `mapping.txt`.
