# Meowoirs — Android Internal Testing AAB Final Report

**Date:** 20 December 2026
**Purpose:** Release AAB for Google Play Console Internal Testing (real-device testing)
**Build script:** `build_android_release.bat` (all fixes from `MEOWOIRS_AAB_BUILD_FAILURES_REPORT_2026-12-20.md` applied)
**Branch:** `2026-12-18` (no commits made, no branch changes, user working-tree changes preserved)

---

## Result: BUILD SUCCESSFUL ✅

The AAB was built, and all verification checks below passed.

> **Note on the script's exit code:** the script itself exited with code 255 *after* the AAB was
> already built and reported `[OK] Release AAB built.` A sixth latent bat bug (unescaped
> parentheses in an `echo` inside the step-10 `if` block) crashed only the post-build
> signature-report section. It has been fixed in `build_android_release.bat:164` — same class of
> bug as the report's item #3. The AAB was unaffected; all post-build verification was performed
> manually and is documented below.

---

## Build Configuration

| Item | Value |
|------|-------|
| Flutter SDK | 3.50.1 stable (`C:\Users\olum3\flutter`) |
| Dart SDK | 3.14.0 |
| Version Name | `0.1.10` |
| Version Code | `18` |
| Build type | Release, minify + resource shrinking enabled |
| RevenueCat key | `MEOWOIRS_REVENUECAT_ANDROID_KEY` (Windows User env var, `goog_` public SDK key) — injected via `--dart-define`, never printed |
| Pre-checks | Project dir, Flutter version, RevenueCat key format, google-services.json, AdMob placeholder, keystore.properties — all `[OK]` |
| `flutter analyze` | Passed with `--no-fatal-infos` (0 errors, 0 warnings; 256 info-level lints from the newer SDK, dominated by the `material_ui` deprecation) |
| `flutter test` | **1094 / 1094 passed** (full suite, not skipped) |
| Gradle `bundleRelease` | Completed in 397.5 s |

## AAB Artifact

| Item | Value |
|------|-------|
| Path | `meowoirs_flutter/build/app/outputs/bundle/release/app-release.aab` |
| Size | 90,519,774 bytes (~86.3 MB) |
| SHA256 | `D4D1DA7348F2AE96BBC4FBA4A96DC86646B9520179652BC36D904341D0D95A32` |

## Verification Results

### 1. Identity & Version (merged release manifest)
- Package ID: `com.limanex.meowoirs` ✅
- `versionCode="18"` ✅
- `versionName="0.1.10"` ✅

### 2. Release Signature
- `jarsigner -verify`: **`jar verified.`** ✅ (JDK 17.0.18, Eclipse Adoptium)
- Signer certificate:
  - Owner/Issuer: `C=TR, ST=Kayseri, L=Kayseri, O=Limanex, OU=Limanex, CN=Limanex`
  - Valid: 4 Sep 2026 → 29 Aug 2051
- The Gradle fail-fast guard confirms release keystore signing (no debug-key fallback is possible).

### 3. Manifest AdMob App ID
- `ca-app-pub-5877011177866406~4355156867` (production App ID, `~` format — an App ID, not an ad unit ID) ✅
- Note: the production AdMob App ID is used; the optional test-AdMob internal-test mode
  (`-PmeowoirsInternalTest=true`) was not requested and was not used.

### 4. Firebase Defaults
Release-generated `values.xml` (from `android/app/google-services.json`) contains all expected
keys: `google_app_id`, `google_api_key`, `gcm_defaultSenderId`,
`google_crash_reporting_api_key`, `google_storage_bucket`, `project_id` ✅

### 5. RevenueCat Dart Define Transfer
Verified inside the compiled release snapshot (`base/lib/arm64-v8a/libapp.so`): the embedded
`goog_…` token's SHA-256 exactly matches the SHA-256 of the `MEOWOIRS_REVENUECAT_ANDROID_KEY`
user environment variable (**MATCH**, key value redacted — never printed to terminal or logs). ✅

### 6. Binary Contents
- Native libraries present for `arm64-v8a`, `armeabi-v7a`, `x86_64` (`libapp.so`, `libflutter.so`, `libsqlite3.so`, …)
- Icon font tree-shaking active (`MaterialIcons-Regular.otf` reduced 98.7 %)

## Build Warnings (non-blocking, for follow-up)

1. **Kotlin Gradle Plugin deprecation** — Flutter warns that applying the Kotlin Gradle Plugin
   will fail in future Flutter versions; migrate to built-in Kotlin
   (https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers).
2. **Java source/target 8 obsolete** warnings from an Android dependency.
3. **256 info-level analyzer lints** — schedule the `package:material_ui` migration.

## Manual Next Steps

1. Upload `app-release.aab` to Play Console → **Internal Testing** (upload is manual by design; nothing was uploaded automatically).
2. versionCode 18 > 17 (previous highest), so Play Console will accept it.
3. Roll out to the internal testers list and install on the real test device.

## Security & Constraints Compliance

- VersionCode/Name untouched after initial setup (0.1.10 / 18). ✅
- No git commit, push, or branch change. ✅
- User's uncommitted working-tree changes preserved. ✅
- No automated Play Console upload. ✅
- RevenueCat key value never printed (format checks and hash comparison only). ✅
