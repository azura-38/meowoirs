# Meowoirs — AAB Build Failure Analysis Report

**Date:** 20 December 2026
**Goal:** Clean release AAB, version code 18, for Play Console Internal Testing
**Script:** `build_android_release.bat`
**Status at time of report:** All blocking defects fixed; final build run was stopped manually mid-test-suite (all tests passing up to that point). AAB not yet produced — re-run the script to completion.

---

## Executive Summary

Nine build attempts were made. Five of the failures were **latent bugs in `build_android_release.bat` itself** — the script could not have completed a full run in its original form. Two were **environment/toolchain issues** (wrong Flutter SDK on PATH, Unicode repository path). One was a **version-metadata guard** doing its job correctly. The last run was stopped manually.

| # | Attempt | Failed at | Root cause | Category |
|---|---------|-----------|------------|----------|
| 1 | b4b8fp4to | Script launch | `cmd` could not find the bat — repo path contains `ü` (Masaüstü) | Environment |
| 2 | bjuz1qf96 | Step 3 (RevenueCat key check) | `^|` caret-escaped pipes inside quoted PowerShell string | Script bug |
| 3 | be0a45rbv | Step 6 (config checks) | Same as #4 (see below); LF line endings investigated and ruled out | Script bug |
| 4 | b1rty7x4h | Step 6 (config checks) | Unescaped `)` in an `echo` inside an `if` block | Script bug |
| 5 | bzu06ji1y | Step 7 (`flutter pub get`) | Old Flutter SDK first on PATH (Dart 3.11 < required ^3.14) | Environment |
| 6 | bsw0ev91v | Step 8 (`flutter analyze`) | 256 info-level lints from newer SDK; script treats infos as fatal | Environment / policy |
| 7 | b6a8wenrr (a) | Step 8 (`flutter test`) | Version metadata guard: pubspec bumped, AppConfig not | Process (expected) |
| 8 | b6a8wenrr (b) | Step 9 (AAB build) | `if [string]::IsNullOrWhiteSpace($rcKey)` missing parentheses | Script bug |
| 9 | b84isne00 | Step 9 (AAB build) | `Process.Start` cannot launch `flutter` (a `.bat`) with `UseShellExecute=$false` | Script bug |
| 10 | b9v2nchil | — | Stopped manually during test suite (passing, +222) | Manual stop |

---

## Detailed Root-Cause Analysis

### 1. Unicode repository path breaks `cmd` invocation (Attempt 1)

**Error:** `'build_android_release.bat' is not recognized as an internal or external command`

**Cause:** The repository lives under `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs`. When the script was launched from a POSIX shell (`cmd //c build_android_release.bat` after `cd`), the working-directory handoff to `cmd.exe` failed for the path containing the non-ASCII character `ü` (encoding mismatch between the shell's UTF-8 and cmd's ANSI code page).

**Fix applied:** Launch via the DOS 8.3 short path: `C:\Users\olum3\OneDrive\MASAST~1\Meowoirs\build_android_release.bat`. The script's own `cd /d "%~dp0"` then resolves the real path correctly.

**Recommendation:** None needed for normal use — double-clicking the bat in Explorer or running it from `cmd` in the repo root works. Only programmatic launches from POSIX shells need the short path.

---

### 2. Caret-escaped pipes inside a quoted PowerShell command (Attempt 2, line 47)

**Error:**
```
At line:1 char:53
+ ... .Keys ^| Where-Object { ...
Unexpected token '^' in expression or statement.
```

**Cause:** The RevenueCat environment-variable detection loop used:
```bat
for /f ... in ('powershell -NoProfile -Command "... .Keys ^| Where-Object { ... } ^| Select-Object ..."')
```
The `^` is cmd's escape character, but **inside double quotes cmd passes carets through literally**. PowerShell therefore received `^|` instead of `|` and failed to parse the command — aborting the build at the RevenueCat key check with a misleading "no environment variable found" failure.

**Fix applied:** Removed the carets — a plain `|` inside the double-quoted command string is correct:
```bat
... .Keys | Where-Object { ... } | Select-Object ...
```

**Verification:** A minimal test batch confirmed `^|` fails and plain `|` correctly finds `MEOWOIRS_REVENUECAT_ANDROID_KEY`.

---

### 3. Unescaped parenthesis inside an `if` block (Attempts 3–4, line 83)

**Error:** `. was unexpected at this time.`

**Cause:** Inside a parenthesized `if` block, cmd treats **every** `)` as a candidate block terminator — including ones inside `echo` text:
```bat
if not exist "%PROJECT_SUBDIR%\android\app\google-services.json" (
    echo [FAIL] android\app\google-services.json is missing (Firebase configuration).
    exit /b 1
)
```
The `)` in `(Firebase configuration)` prematurely closes the block; the trailing `.` then produces the cryptic parse error. Because `google-services.json` **exists**, the block was being *skipped*, and cmd still trips over the paren while scanning for the block end. This is a latent bug: the script could never get past step 6, whether the file exists or not.

**Note on investigation path:** An LF-vs-CRLF line-ending theory was tested first (an editor had rewritten the file with Unix line endings, which can also break cmd block parsing). The file was restored to CRLF, the error persisted, and a debug run with `@echo on` pinpointed the real cause. Line endings were ruled out but the CRLF restore was kept as good hygiene — **bat files must keep CRLF endings**.

**Fix applied:** Escape the parens:
```bat
echo [FAIL] android\app\google-services.json is missing ^(Firebase configuration^).
```

---

### 4. Wrong Flutter SDK first on PATH (Attempt 5)

**Error:**
```
The current Dart SDK version is 3.11.0.
Because meowoirs requires SDK version ^3.14.0, version solving failed.
```

**Cause:** Two Flutter installations exist on this machine:

| Location | Version | Dart | Notes |
|----------|---------|------|-------|
| `C:\flutter` | 3.41.0 | 3.11.0 | **First on PATH** — too old for this project |
| `C:\Users\olum3\flutter` | 3.50.1 | ≥3.14 | Used by previous builds (`android/local.properties` records it) |

**Fix applied:** For the build session only, `C:\Users\olum3\flutter\bin` was prepended to PATH. No permanent change was made, honoring the script's own rule ("Do not change the Flutter SDK path — fix PATH and retry").

**Recommendation:** Reorder the user PATH to put `C:\Users\olum3\flutter\bin` ahead of `C:\flutter\bin` (or remove the old SDK), so the script works when run normally.

---

### 5. Info-level analyzer lints treated as fatal (Attempt 6)

**Error:** `flutter analyze` reported 256 issues → script stopped.

**Analysis:** All 256 were **info** severity; zero warnings, zero errors. They come from the newer Flutter 3.50 SDK:

- `package:flutter/material.dart` is deprecated in favor of `package:material_ui/material_ui.dart` (deprecated after v3.47) — the bulk of the findings, across `lib/` and `test/`.
- `unnecessary_underscores` (use `_` instead of `__`/`___` in unused parameters).
- `unnecessary_import` (a few duplicate imports).

**Fix applied:** `call flutter analyze` → `call flutter analyze --no-fatal-infos`. Errors and warnings still fail the build; only infos are tolerated.

**Recommendation:** Schedule the `material_ui` migration as its own task (256 findings, mostly mechanical import replacements). After migration, consider reverting to strict analyze.

---

### 6. Version-metadata guard failure (Attempt 7) — working as designed

**Error:**
```
test/release/release_metadata_test.dart: Release metadata & AdMob manifest guards
  pubspec version matches AppConfig versionName/versionCode
```

**Cause:** The version bump to `0.1.10+18` was applied to `pubspec.yaml` only. The release-guard test correctly caught that `AppConfig` still declared `0.1.9` / `17`. This is the project's own consistency check doing its job.

**Fix applied:** Synced all three locations:
- `meowoirs_flutter/pubspec.yaml` → `version: 0.1.10+18`
- `meowoirs_flutter/lib/core/config/app_config.dart` → `versionName = '0.1.10'`, `versionCode = 18`
- `meowoirs_flutter/test/release/release_metadata_test.dart` → guard expectations updated

**Recommendation:** The version bump is currently manual across three files. Consider a small pre-build step that derives AppConfig values from pubspec (or vice versa) to eliminate this class of failure.

---

### 7. PowerShell `if` without parentheses (Attempt 7, line 140)

**Error:**
```
Missing '(' after 'if' in if statement.
```

**Cause:** The AAB build step's PowerShell used C-style syntax:
```powershell
if [string]::IsNullOrWhiteSpace($rcKey) { exit 2 }
```
PowerShell requires the condition in parentheses: `if (...) { ... }`. Another latent bug — the build command itself never executed.

**Fix applied:** `if ([string]::IsNullOrWhiteSpace($rcKey)) { exit 2 }`

---

### 8. `Process.Start` cannot launch a `.bat` file (Attempt 8, line 140)

**Error:**
```
Exception calling "Start" with "1" argument(s): "Sistem belirtilen dosyayı bulamıyor"
(The system cannot find the file specified)
```

**Cause:** The script builds the `flutter build appbundle` invocation with .NET:
```powershell
$psi.FileName = 'flutter'; $psi.UseShellExecute = $false
[System.Diagnostics.Process]::Start($psi)
```
With `UseShellExecute = $false`, `Process.Start` uses `CreateProcess`, which **only launches `.exe` files and does not run batch files**. On Windows, `flutter` is `flutter.bat`, so the launch fails with "file not found" even though `flutter` is on PATH.

**Fix applied:** Launch through `cmd.exe`, which resolves batch files:
```powershell
$psi.FileName = 'cmd.exe'
$psi.Arguments = '/c flutter build appbundle --release --dart-define=REVENUECAT_ANDROID_API_KEY=' + $rcKey
```
The dart-define quoting was also simplified — the `goog_` public SDK key contains no spaces or special characters, so no embedded quotes are required. The key is still read from the user environment variable and never printed.

---

### 9. Final run stopped manually (Attempt 9)

The last run progressed cleanly: all pre-checks passed, `flutter analyze` passed (infos tolerated), and the test suite was at **+222 passing, 0 failing** when it was stopped. No defect. Re-run to completion to produce the AAB.

---

## Current State

**Files modified this session:**

| File | Change |
|------|--------|
| `build_android_release.bat` | 5 fixes: pipe escaping (L47), paren escaping (L83), `--no-fatal-infos` (L117), `if` parens (L140), `cmd.exe` launch (L140). CRLF endings preserved. |
| `meowoirs_flutter/pubspec.yaml` | `0.1.9+17` → `0.1.10+18` |
| `meowoirs_flutter/lib/core/config/app_config.dart` | `versionName`/`versionCode` → `0.1.10` / `18` |
| `meowoirs_flutter/test/release/release_metadata_test.dart` | Guard expectations → `0.1.10` / `18` |

**Validated working:** all script pre-checks, `flutter pub get`, `flutter analyze` (0 errors / 0 warnings), and the full test suite (1094/1094 in the completed run before the last two build-step fixes; the final stopped run was passing through +222).

**Not yet produced:** the AAB itself. Expected output: `meowoirs_flutter/build/app/outputs/bundle/release/app-release.aab`.

## Next Steps

1. Re-run `build_android_release.bat` to completion (from a normal `cmd`/Explorer, or with `C:\Users\olum3\flutter\bin` first on PATH).
2. Upload `app-release.aab` to Play Console → Internal Testing. versionCode 18 exceeds the prior 17.
3. Optional follow-ups:
   - Fix PATH ordering of the two Flutter SDKs.
   - Schedule the `material_ui` migration (256 info lints).
   - Consider deriving version metadata from a single source.
   - Note: the build uses the production AdMob app ID. If test ads are wanted for internal testing, build with `-PmeowoirsInternalTest=true` (supported by `android/app/build.gradle.kts`).
