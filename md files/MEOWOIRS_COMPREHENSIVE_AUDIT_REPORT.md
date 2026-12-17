# MEOWOIRS — Comprehensive Technical, Architecture, Security, Monetization, UX & Release Readiness Audit

- **Project:** MEOWOIRS (LIMANEX) — `com.limanex.meowoirs`
- **Repository:** `https://github.com/azura-38/meowoirs` (`meowoirs_flutter/`)
- **Branch Audited:** `feature/integrate-advanced-collage-editor` (`HEAD: 07140e2f304e26a2d39a94fc45adeea6dcd2f8b3`)
- **Audit Scope:** Strict Read-Only Audit (zero source/config/dependency/legal edits; zero Git writes)
- **Toolchain Verified:** Flutter `3.50.1` (`stable`), Dart `3.14.0`, Gradle `9.5.0`, AGP `9.3.1`, Kotlin `2.4.20`, `compileSdk 36`, `targetSdk 36`, `minSdk 26`, Version `0.1.8+15`

---

## 1. Executive Summary

MEOWOIRS has a strong foundational engineering core around **consent-first privacy** (Firebase/Crashlytics and MobileAds/UMP auto-init disabled in native manifests), **fail-closed monetization** (RevenueCat store-verified pricing, strict `goog_`/`appl_` validation, zero `SharedPreferences` premium spoofing), **SQLite/Drift data persistence**, and an **already-applied ProGuard fix** (`android/app/proguard-rules.pro:8-11`) that resolves the R8 Full Mode `WorkDatabase_Impl` startup crash observed on Xiaomi 14T—proven both in R8 artifacts and on an Android 16 (API 36) Emulator cold-start run.

However, the application is **NOT ready for Google Play Production or iOS TestFlight/App Store release** due to **2 P0 blockers** and **18 unique P1 defects**:
1. **Collage Editor Export & Stability (`COL-1` P0, `COL-2` P1, `COL-4` P1, `COL-5` P1):** Directly exporting a collage bakes the yellow selection border and 4 corner handles onto the final PNG; `TextLayer` outline width `> 0` triggers a Flutter `TextStyle` `AssertionError` crash; Undo/Redo is a no-op across canvas gestures and sliders; and export runs at `resolutionScale: 2.0` with a 3× PNG re-decode cycle and leaked `ui.Picture` allocations.
2. **Android 11+ Collage Sharing (`COL-3 / AND-1` P1):** `MainActivity.kt` checks `sendIntent.resolveActivity(packageManager)` without an `ACTION_SEND` query in `AndroidManifest.xml`, breaking share on Android 11+ devices, while `shareCollageBytes()` races temporary file deletion before the share sheet finishes.
3. **iOS Release & Pre-Consent Risk (`ADS-1 / FB-1` P0, `IOS-1` P1, `IOS-2` P1, `SEC-6` P2):** `ios/Runner/Info.plist` lacks `GADApplicationIdentifier`, `GADDelayAppMeasurementInit`, `LSApplicationQueriesSchemes`, and all 10 `CFBundleLocalizations`; `ios/Podfile.lock` is missing from the repo; and `codemagic.yaml` workflows have drifted (`CI-1` P1).
4. **Localization, Legal & Accessibility Gaps (`LOC-1..3` P1, `LEG-1` P1, `UX-1..3` P1):** ~94 strings inside `lib/collage/**` and a Turkish quote on `OnboardingPage2` are unlocalized; `PRIVACY_POLICY.txt` & `DATA_DELETION_POLICY.txt` do not yet disclose Memory Collage storage, gallery write permissions, or OS share exports; and Light/Dark primary CTA contrast (`2.46:1`–`2.98:1`) plus disabled button text (`1.16:1`) fail WCAG 2.1 AA.
5. **Security & Test Hygiene (`SEC-1` P1, `TST-1` P1, `TST-2` P1):** Historical commits (`15e870c`, `4719841`) exposed `google-services.json` (`AIza*`), `.gitignore` omits `.env` and `*.p8`, and `crashlytics_service_test.dart` passes un-awaited async expectations.

### Executive Scorecard

| Category | Score / 100 | Status | Key Evidence Summary |
|---|---:|---|---|
| Architecture | 70 | Needs Work | Clean core/data split, zero `// TODO` debt, 10 guarded logs; offset by 490 lines dead legacy collage code, 20 unused providers, 1 non-DAO import cycle, `CollageDetailScreen` `FutureBuilder` in `build()`. |
| Code Quality | 74 | Needs Work | `flutter analyze` has **0 errors, 0 warnings** (`234` Flutter 3.47+ deprecation/style `info`s); duplicated collage export/branding stacks. |
| Database | 78 | Fair | Parameterized Drift v3 DAOs, zero SQLi, atomic delete helpers, v1→v3 & v2→v3 tested; lacks WAL/busy/FK pragmas, corruption recovery, collage session cleanup, iOS UUID fallback in canvas, and safe `updateCollage` transaction (`DB-4`). |
| Android Stability | 72 | Conditional | R8 `WorkDatabase_Impl.<init>()` fix proven in `seeds.txt`/`usage.txt`/`mapping.txt` & Android 16 emulator; 16KB ELF aligned; blocked by `COL-3` Android 11+ share bug, edge-to-edge omissions, and **unverified on physical Xiaomi 14T**. |
| iOS Readiness | 42 | Blocked | Bundle ID/deployment target/privacy keys OK, but `Info.plist` lacks `GADDelayAppMeasurementInit`, `GADApplicationIdentifier`, `CFBundleLocalizations`, `LSApplicationQueriesSchemes`; `Podfile.lock` missing; no macOS build verified. |
| Collage Editor | 48 | Broken | Rich layouts/filters/JSON model; broken by `COL-1` (selection border baked in PNG), `COL-2` (broken undo/redo), `COL-4` (`TextStyle` crash on outline), `COL-5` (3× PNG OOM risk), `LOC-2` (unlocalized), `UX-4` (7-tab nav/keyboard squeeze). |
| Monetization | 82 | Good | Strong RevenueCat key/price/trial/fail-closed guarantees and zero `SharedPreferences` spoofing; minor `loading` error-clear race (`REV-1`), disabled init-retry button (`REV-2`), offline expiry retention (`REV-4`). |
| Privacy & Consent | 72 | Needs Work | Android/Flutter Firebase & AdMob gating and `SanitizedCrashException` are strong; offset by `LEG-1` (legal docs omit Collage sharing/gallery permissions), `ADS-1/FB-1` (missing iOS `GADDelayAppMeasurementInit`), `ADS-3` (buried UMP privacy button). |
| Security | 70 | Needs Work | Fail-fast release signing, backup disabled, scoped `FileProvider`, `kDebugMode` debug gate; weakened by `google-services.json` in Git history, missing `.env`/`*.p8` gitignore, native share path check, no `--obfuscate`, Android 8.x cleartext default. |
| Performance | 62 | Needs Work | `cacheWidth: 1440` enforced on `Image.file`; hurt by 60–120Hz `jsonEncode` on canvas drags (`ARCH-5`), unvirtualized `MemoriesScreen` + sync `existsSync()` in `build()` (`ARCH-6`), 3× PNG export decode (`COL-5`), blocking pre-frame Firebase init (`ARCH-9`). |
| Localization | 54 | Needs Work | 520/520 keys across all 10 ARBs; severely undermined by ~94 unlocalized strings in live Collage Editor (`LOC-2`), hardcoded TR quote in onboarding (`LOC-1`), EN possessives (`LOC-3`), missing iOS `CFBundleLocalizations` (`IOS-1`). |
| UI/UX | 64 | Needs Work | Good empty/loading states on core tabs; hurt by WCAG contrast failures (`UX-1`, `UX-2`), missing `PopScope` draft guards (`UX-3`), 7-tab darkroom toolbar & theme clash (`UX-4`), misleading "Coming Soon" (`UX-5`). |
| Test Coverage | 68 | Fair | **1,058/1,058** host tests pass; zero `integration_test/` tests (`TST-1`), broken async tests in `crashlytics_service_test.dart` (`TST-2`), 18 brittle source-scan tests (`TST-3`), 0 direct tests on `RevenueCatClient` & 5 collage panels (`TST-4`). |
| Release Readiness | 45 | **NO-GO** | **NO-GO** for Android Production & iOS Release; **Conditional GO** strictly for private Android Internal Testing on Xiaomi 14T after noting Collage/Share/L10n/Legal defects. |

---

## 2. Overall Project Health

- **Git State (Preserved Untouched):**
  - Active branch: `feature/integrate-advanced-collage-editor`
  - `HEAD`: `07140e2f304e26a2d39a94fc45adeea6dcd2f8b3`
  - Preserved stash: `stash@{0}: On main: MEOWOIRS pre-iOS sync backup`
  - Pre-audit `git status --short`: `84` entries (`0` staged, `71` modified, `13` untracked), including prior uncommitted changes to `meowoirs_flutter/android/app/proguard-rules.pro` and `MEOWOIRS_R8_WORKMANAGER_FIX_REPORT.md`.
- **Codebase Inventory:**
  - `lib/`: `157` Dart files (`36,376` non-generated lines across `collage/`, `core/`, `data/`, `domain/`, `features/`, `services/`, `widgets/`). Zero separate `lib/models/` folder (models live in `lib/data/models/` and `lib/collage/models/`). Zero `// TODO`, `// FIXME`, or `// HACK` markers in Dart code.
  - `test/`: `75` Dart files (`424` `test()` + `613` `testWidgets()` definitions; `1,058` executed test cases including parameterized/group expansion).
  - `assets/legal/` & `legal/`: `8` synchronized `.txt` legal documents.
  - `lib/core/localization/`: `10` `.arb` files (`en`, `tr`, `de`, `es`, `fr`, `it`, `ja`, `nl`, `pl`, `pt`), `520` keys each.
  - Root `src/`, `public/`, `index.html`, `vite.config.ts`: leftover LIMANEX website artifacts in workspace (not bundled into Flutter).
- **Graphify AST & Import Graph Summary** *(executed in external scratch dir)*:
  - AST scan: `157/157` Dart files → `9,009` nodes, `10,423` edges, `113` communities.
  - Top AST hub nodes (`god_nodes`): `services/collage/collage_export_service` (degree `62`), `services/purchases/ad_entitlement_bridge` (`30`), `AppLocalizations` (`16`), `repositoryProvider` (`15`), `features/premium/premium_package_helper` (`15`), `preferencesRepositoryProvider` (`14`), `domain/early_access/collage_release_config` (`12`), `CollageController` (`10`), `_SettingsScreenState` (`10`), `CatDao` (`9`).
  - Dart import graph (`143` non-generated files, `541` edges): **4 cycles** (3 Drift `meowoirs_database.dart <-> *_dao.dart` + **1 architectural cycle** `local_photo_storage.dart <-> drift_meowoirs_repository.dart`). Highest fan-out: `collage_screen.dart` (`26`), `app_router.dart` (`19`), `profile_screen.dart` (`17`), `settings_screen.dart` (`16`), `main.dart` (`15`).

---

## 3. Architecture Assessment

### Module Dependency Map
- `main.dart` → `core/{config,localization,routing,theme}`, `data/{database,providers,repositories}`, `services/{ads,crashlytics,photo_picker,purchases}`
- `core/routing` (`app_router`, `route_ui_policy`) → `data/providers`, `features/*`, `services/ads`, `widgets/main_scaffold`
- `widgets/main_scaffold` → `core/routing/route_ui_policy`, `core/theme`, `services/ads/{ad_manager,meowoirs_banner_ad}`
- `data/database` (`MeowoirsDatabase` v3, 3 tables, 3 DAOs) ↔ `data/database/daos/*` → `data/models/*`
- `data/repositories/drift_meowoirs_repository` ↔ `services/photo_picker/local_photo_storage` (**cycle**)
- `data/repositories/collage_repository` → `data/{database/daos,models}`, `domain/early_access`, `services/photo_picker`
- `data/repositories/preferences_repository` → `data/models`, `features/memories/models/memories_view_mode` (**upward `data -> features` dep**)
- `data/providers/database_provider` → `core/config`, `data/{database,models,repositories}`, `domain/story`, `features/legal/kvkk_visibility_policy` (**upward `data -> features` dep**)
- `data/providers/collage_providers` → `data/{models,providers,repositories}`, `domain/early_access`, `services/collage`
- `domain/early_access` → `services/purchases/revenuecat_providers`
- `services/purchases/ad_entitlement_bridge` → `services/ads/ad_manager`, `services/purchases/{revenuecat_service,revenuecat_providers}`
- `services/ads/ad_manager` → `google_mobile_ads`, `services/crashlytics`
- `services/collage/*` → `data/{models,repositories}`, `domain/early_access`, `gal`, `MainActivity.kt` / `AppDelegate.swift`
- `collage/*` (Darkroom editor module) → `gal`, `image_picker` (standalone UI package integrated by `features/collage/collage_screen.dart`)
- `features/collage` → `collage/*`, `data/*`, `domain/early_access`, `services/{collage,photo_picker,purchases}`
- `features/{home,cats,memories,my_story,profile,settings,onboarding,legal,premium,debug}` → `core/*`, `data/*`, `services/*`, `widgets/*`

### Key Architectural Findings
- **Startup sequence (`lib/main.dart:23-82`):** Pre-frame executes `LocalPhotoStorage.warmUpDocumentsDirectory()`, `SharedPreferences.getInstance()`, **`await initializeStartupCrashlyticsIfLegallyConsented()`** (blocks first frame in consented Release), first-launch locale save, unawaited `recordGenuineLaunch()`, `AdEntitlementBridge.instance.attach()` (sets `AdManager` entitlement to `unknown`), lazy `MeowoirsDatabase()` instantiation, then `runApp(ProviderScope(...))` with post-frame unawaited `RevenueCat` + `AdManager` init.
- **Routing (`lib/core/routing/app_router.dart:60-318`):** Uses `GoRouter` + `StatefulShellRoute.indexedStack` (`/`, `/cats`, `/memories`, `/profile`) plus `/onboarding`, `/legal_consent`, `/collage?collageId=`, `/collage/archive`, `/collage/archive/:collageId`, `/premium`, `/settings`, `/story`, `/other_apps`, `/coming_soon`, CRUD subroutes, and 5 backward-compatible aliases.
- **Confirmed Architectural Defects (`ARCH-1..12`):**
  - `ARCH-1` (P0/cross-ref `COL-1`): `CollageEditor` exports `RepaintBoundary` while selection overlays are visible.
  - `ARCH-2` (P1/cross-ref `COL-2`): Broken gesture/slider Undo/Redo & `TextFormField` desync.
  - `ARCH-3` (P1): `CollageDetailScreen` (`collage_screen.dart:1619-1665`) runs `getCollageById` `FutureBuilder` inside `build()`, conflates DB errors with `memoryNotFoundTitle`, and ignores `editorStateJson` when unexported.
  - `ARCH-4` (P2): `acceptLegalConsent()` / `completeOnboarding()` trigger immediate `GoRouter` redirect before `setDiagnosticsConsentEnabled()` & SnackBar feedback finish (`legal_consent_gate_screen.dart:64-118`, `onboarding_provider.dart:86-124`).
  - `ARCH-5` (P2): `CollageEditor._syncDirtyFlag` runs full `jsonEncode(toJson())` on every 60–120Hz frame, includes `selectedLayerId` (false unsaved prompts on tap), and rebuilds the entire editor `Scaffold`.
  - `ARCH-6` (P2): `MemoriesScreen` + 5 view widgets render unvirtualized `Column`s and call `File.existsSync()` synchronously in `build()` (`memory_thumbnail.dart:47`; `collage_screen.dart:1436,1644`).
  - `ARCH-7` (P2): `AddMemoryViewModel.build()` mutates state via manual stream `.listen` without `onError` and writes `state` after `await` without `ref.mounted` (`add_memory_view_model.dart:90-233`).
  - `ARCH-8` (P2/cross-ref `COL-5`): 3× PNG export decode, un-disposed `ui.Picture`, raw `FileImage` without `ResizeImage` (`collage_screen.dart:1186`).
  - `ARCH-9` (P2): `FlutterError.onError` / `PlatformDispatcher.instance.onError` active only when consented Release, swallow errors without forwarding `_previousFlutterOnError`; blocking `Firebase.initializeApp()` before `runApp()`; unguarded pre-frame `SharedPreferences`.
  - `ARCH-10` (P2): `CollageCanvas` & Archive/Detail skip `LocalPhotoStorage.resolveExistingFileSync` (breaks on iOS sandbox container UUID change); `CollageScreen` ignores `didUpdateWidget` on `collageId` change and swallows load errors into blank canvas.
  - `ARCH-11` (P3): ~490 lines dead legacy collage editor (`useLegacyEditor = false`), duplicate `CollageExportResult` / exporter / branding renderer, unreachable `InMemoryMeowoirsRepository` in `lib/`, **20 unused Riverpod providers** (`selectableMemoryPhotosProvider`, `collageArchiveSnapshotProvider`, `favoriteCatProvider`, `storyMetricsProvider`, `catCountProvider`, `totalMemoryCountProvider`, `shouldSuppressPassiveAdsProvider`, `isAdEligibleByEntitlementProvider`, 7 `revenueCat*Provider` selectors, etc.), 12 dead route policies in `RouteUiPolicy`.
  - `ARCH-12` (P3): `routerProvider` omits `ref.onDispose(router.dispose)`; `PreferencesRepository._initStreams()` drops broadcast events; circular import (`local_photo_storage.dart <-> drift_meowoirs_repository.dart`) & upward `data -> features` imports; `MediaQuery.of` in `SubtleContentEntrance`; 5 unguarded `debugPrint` calls in `revenuecat_service.dart`; `ref.read` inside `collagePremiumBrandingPreferenceProvider`.

---

## 4. Android Startup Investigation

**Status: Original `WorkDatabase` R8 crash is FIXED in the current working tree (`proguard-rules.pro:8-11`), PROVEN in R8 outputs & Android 16 Emulator, and UNVERIFIED on physical Xiaomi 14T (`arm64-v8a`).**

1. **Dependency Chain (`gradlew :app:dependencies --configuration releaseRuntimeClasspath --offline`, `DEP_EXIT=0`, 0 unresolved):**
   - `:google_mobile_ads` → `com.google.android.gms:play-services-ads:25.5.0` → `play-services-ads-api:25.5.0` → **`androidx.work:work-runtime:2.7.0`** → **`androidx.room:room-runtime:2.2.5`** + `room-common:2.2.5` + `sqlite:2.1.0` + `sqlite-framework:2.1.0` + `startup-runtime:1.1.1`. (`work-runtime-ktx` is absent.)
2. **Root Cause of Previous Xiaomi 14T Crash:**
   - `room-runtime:2.2.5` ships `-keep class * extends androidx.room.RoomDatabase` *without* `{ <init>(); }` (`configuration.txt:1079`). Under AGP `9.3.1` / `R8 9.3.16` Full Mode (`isProGuardCompatibilityModeEnabled: false`), R8 stripped `WorkDatabase_Impl.<init>()`, causing `InitializationProvider` → `WorkManagerInitializer` → `Room.getGeneratedImplementation` to fail before Flutter booted.
3. **Verification of Current Fix (`android/app/proguard-rules.pro:8-11`):**
   - Rule `-keep class * extends androidx.room.RoomDatabase { <init>(); }` is present (uncommitted from prior fix).
   - `seeds.txt:576,6629` preserves `androidx.work.impl.WorkDatabase_Impl: WorkDatabase_Impl()` and `WorkDatabase: WorkDatabase()`.
   - `usage.txt:16158-16161` no longer strips `<init>()` or DAO fields.
   - `mapping.txt:57203,57219` maps `0:3:void <init>():42:42 -> <init>` plus `createInvalidationTracker()`, `createOpenHelper()`, and all 7 DAOs.
4. **Manifest Merging & Startup Order (`processReleaseMainManifest/AndroidManifest.xml`):**
   - `android:name="android.app.Application"`.
   - Exactly **1** `androidx.startup.InitializationProvider` containing `CurrentActivityTrackerInitializer` (RevenueCat), `WorkManagerInitializer` (WorkManager), `ProcessLifecycleInitializer` (Lifecycle), `ProfileInstallerInitializer` (ProfileInstaller).
   - `FirebaseInitProvider` and `MobileAdsInitProvider` are removed (`tools:node="remove"`). `firebase_data_collection_default_enabled` and `firebase_crashlytics_collection_enabled` are `false`.
5. **Android 16 Emulator Verification (Current Build `0.1.8+15`):**
   - Clean install of AAB-derived `app-release-universal.apk` on `Medium_Phone_API_36.1` (Android 16 / API 36, `sdk_gphone64_x86_64`) → **PASS**.
   - First launch (`PID=6265`), background/resume (`PID=6265`), force-stop + cold start (`PID=6478`), Onboarding/Legal Gate v1.2, `HomeScreen`, `MemoriesScreen`: **PASS**.
   - Logcat (`9,330` post-nav lines): `D/WM-WrkMgrInitializer(6478): Initializing WorkManager with default configuration.` succeeded; **0** `InitializationProvider`, `WorkDatabase`, `RoomDatabase`, or `FATAL EXCEPTION` errors.

---

## 5. Database & Data Integrity

- **Engine & Schema:** Drift `2.36.0` (`MeowoirsDatabase`, `schemaVersion = 3`), 3 tables (`cats_table`, `memories_table`, `collages_table`), 3 DAOs, 5 explicit indexes in `beforeOpen` (`meowoirs_database.dart:30-69`), and parameterized queries only.
- **Confirmed Gaps:**
  - `DB-1` (P2): `CollageScreen` persists picked device photos & background images immediately without `FormPhotoSessionTracker`, leaking orphans if discarded.
  - `DB-2` (P2): `cleanupOrphanedExportedFiles()` and `clearAllLocalUserData()` are never called in production code paths; no startup sweeper exists for `meowoirs_photos/` or `collages/`.
  - `DB-3` (P2): `CollageCanvas`, Archive, Detail, and `resolveExistingArchiveExport` do not resolve iOS container-UUID relocation (`LocalPhotoStorage.resolveExistingFileSync` / `collages/` equivalent).
  - `DB-4` (P2): `CollageRepository.updateCollage` (`collage_repository.dart:319-332`) performs read-copy-write outside a DB transaction and omits `sourceMemoryIds:` in `copyWith`, which wipes `sourceMemoryIds` whenever `sourcePhotoUris` changes (`collage_project.dart:178-182`).
  - `DB-5` (P3): No `PRAGMA journal_mode = WAL`, `busy_timeout`, or `foreign_keys = ON`; no DB corruption quarantine/recovery; `db.close()` never registered in `databaseProvider`; `sqlite3_flutter_libs: ^0.6.0+eol` is EOL; chained `v1 -> v2 -> v3` migration with populated rows lacks a test (only `v1->v3` and `v2->v3` exist separately).

---

## 6. Advanced Collage Editor

| Feature | Status | Evidence / Audit Note |
|---|---|---|
| Canvas Init & Aspect Ratios | Partial | 5 presets work; `Custom` uses fixed `1200x1500` with no W×H UI (`collage_editor.dart:426-431`). |
| Layouts (Grids + Freeform) | Implemented | 13 templates (`layout_model.dart:65-209`) & photo-preserving `switchLayout`. |
| Photo Pick / Replace / Crop | Implemented | Device & Memory picks, `replacePhoto`, `CropInsets` sliders work (`collage_canvas.dart:595-619`). |
| Photo Swap | Partial | Cycles only `(idx + 1) % len` (`photo_editor_panel.dart:56-68`); no drag-swap or slot picker. |
| Pan / Zoom / Rotate / Guides | Implemented | Multi-touch + center snap guides (`collage_canvas.dart:417-523`), but gesture undo is broken (`COL-2`). |
| Filters / Warmth / Vignette | Implemented | 4×5 matrix + radial gradient (`collage_types.dart:151-185`); `applyFilmAdjustmentsToAll` unexposed. |
| Text Layers | **Broken** | **`outlineWidth > 0` throws `AssertionError`** (`collage_canvas.dart:686-725`); Fraunces/Plus Jakarta Sans fonts unbundled; single-line align no-op; undo leaves stale `TextFormField` text. |
| Backgrounds | Partial | Solid, gradient, pattern (`linen` renders identical to `grid`, `:1123-1129`), image. |
| Stickers & Vector Shapes | Partial | 10 emojis + 7 shapes + fill + 5 blend modes; non-emoji sticker icons hardcoded to `Icons.auto_awesome` (`:739-743`). |
| Borders & Layer Order | Partial | Linked radius/thickness/color/margin work; unlinked corners, opacity, lock/visibility lack UI; photo layer reorder UI absent. |
| Undo / Redo | **Broken** | Bounded 40 steps, but gestures & Photo/Text sliders record *post-change* state (`COL-2`); Border/Bg sliders flood stack per tick. |
| Persistence & Legacy Migration | Partial | JSON roundtrip & malformed fallback work; `DB-4` wipes `sourceMemoryIds`; Save leaves stale `exportedFilePath` (`COL-7`); legacy >4-photo `memoryBoard` drops photos 5–6 & captions (`COL-8`). |
| Export & Branding | **Broken** | **Selection border/handles captured into PNG (`COL-1`)**; `resolutionScale: 2.0` + 3× PNG decode + `ui.Picture` leak (`COL-5`); preview omits Free branding badge (`COL-6`). Service-layer `resolveEffectiveBranding` fails open if `accessEvaluation == null` (`REV-6`). |
| Gallery Save (`gal`) | Implemented | `CollageGalleryService` (`toAlbum: false`) works; dead `CollageExporter` mismatches `toAlbum: false` vs `album: 'MEOWOIRS'`. |
| Share Sheet | **Broken** | Android 11+ `<queries>` omits `ACTION_SEND` (`COL-3`); `MainActivity.kt` leaks `cacheDir` PNGs & `shareCollageBytes` deletes file before chooser closes. |
| Access Gate, Archive, Detail | Partial | Fail-closed 90d+12h engine (`collageReleaseTimestampUtcIso = null`, `COL-9`); `CollageDetailScreen` DB future in `build()` & ignores `editorStateJson` (`COL-10`); Archive shows broken icon for unexported drafts. |

---

## 7. RevenueCat & Monetization

| # | Audit Item | Status | Evidence |
|---|---|---|---|
| 1 | Initialization | WARN | Single-flight, legal-gated (`revenuecat_service.dart:108-268`); `REV-1` error clear race; `REV-2` disabled Paywall retry on init fail. |
| 2 | Platform Key Selection | PASS | `--dart-define` Android `goog_` / iOS `appl_`, rejects `sk_` & wrong platform (`revenuecat_config.dart:18-135`). |
| 3 | Entitlement Validation | PASS | `customerInfo.entitlements.active['premium']?.isActive == true`. |
| 4 | Offering Retrieval | PASS | `offerings.current ?? offerings.getOffering('default')`. |
| 5 | Package Mapping & Pricing | PASS | Maps `$rc_monthly`, `$rc_three_month`, `$rc_six_month`; uses store `priceString` (zero hardcoded prices); monthly-only 3-day trial. |
| 6 | Purchase Flow | PASS | Re-entrancy lock, cache invalidation on pending check, snapshot protection. |
| 7 | Restore Flow | PASS | Re-entrancy locked, differentiates `restoredPremium` vs `noActivePurchases`. |
| 8 | Cancel Handling | PASS | Checkout cancel clears `lastError`; active cancel shows `accessUntil`. |
| 9 | Purchase Failure | PASS | Typed `RevenueCatFailure` for all error codes; `isBusy` cleared in `finally`. |
| 10 | Network Failure | PASS | Maps to `networkError`, keeps last `CustomerInfo`, refreshes on resume. |
| 11 | Expired Subscription | WARN | Bypasses 15s throttle when expired; offline past `expirationDate` keeps `isPremiumActive == true` (`REV-4`). |
| 12 | Grace Period | PASS | Active entitlement + `billingIssueDetectedAt != null` keeps access & shows warning CTA. |
| 13 | Billing Retry | PASS | Same grace behavior; hold/deactivation reverts to Free & preserves saved collages read-only. |
| 14 | Renewal | PASS | `CustomerInfoUpdateListener` with `requestDate` ordering + resume cache invalidation. |
| 15 | Refund / Revocation | PASS | Revocation drops to Free, re-enables ads via `AdEntitlementBridge`, locks new collages. |
| 16 | Account Changes | N/A (WARN) | Anonymous-only (`REV-5`: no `logIn`/`logOut`; device store switches rely on Restore). |
| 17 | Offline Behavior | WARN | Cold offline fails closed (`error`); mid-session offline retains expired cache (`REV-4`). |
| 18 | State Persistence | PASS | Zero `SharedPreferences` premium flags; strictly SDK `CustomerInfo`. |
| 19 | Entitlement Refresh | PASS | Single-flight, listener, 15s throttled resume refresh, Paywall & Collage retries. |
| 20 | Service vs UI Enforcement | WARN | Enforced in `AdManager`, `EarlyAccessEngine`, `CollageBrandingPolicy`, `CollageRepository`, `CollageExportService`; nullable `accessEvaluation` fails open if omitted (`REV-6`). |

**Key Findings:** `REV-1` (P2, parallel `getCurrentOffering` wipes `refreshCustomerInfo` error leaving `loading`), `REV-2` (P2, Paywall Retry disabled when init fails), `REV-3` (P3, `disabledMissingConfig` → `free` instead of fail-closed), `REV-4` (P2, stale offline access past `expirationDate`), `REV-5` (P3, no `logIn`/`logOut`), `REV-6` (P3, optional `accessEvaluation`).

---

## 8. AdMob & Consent

- **Android Gating (PASS):** `MobileAdsInitProvider` removed (`AndroidManifest.xml:36-39`). `AdManager` (`ad_manager.dart`) enforces single-flight `MobileAds.instance.initialize()` strictly behind all 4 gates: Legal Consent + UMP `canRequestAds` + `PremiumEntitlementState.free` + `AdConfig.isConfigured`. Switching to Premium cancels timers and disposes active ads; `AdBannerWidget` disposes `BannerAd` 1:1. Rewarded ads are not implemented (policy stubs only). `ump_debug_config.dart` keeps EEA debug overrides strictly inside `kDebugMode`.
- **Confirmed Issues:**
  - **`ADS-1` (P0):** `ios/Runner/Info.plist` omits `GADApplicationIdentifier`, `GADDelayAppMeasurementInit`, and `SKAdNetworkItems` (hardcodes Codemagic injection only; Debug crashes locally and Release lacks `GADDelayAppMeasurementInit=true` pre-consent protection).
  - **`ADS-2` (P2):** `_hasStartedConsentFlow` is never reset after offline/10s-timeout UMP failure (`ad_manager.dart:948-967`), permanently blocking ads and EEA consent recovery for that session.
  - **`ADS-3` (P2):** UMP Privacy Options entry point is buried solely inside `LegalDocument.privacyPolicy` dialog (`legal_document_viewer.dart:115`) rather than top-level `SettingsScreen` (`ads/privacy`).
  - **`ADS-4` (P3):** `AdManager._premiumEntitlementState` initializes to `free` prior to `AdEntitlementBridge.attach()`.
  - **`ADS-5` (P3):** Disconnected internal test flags (`--dart-define=MEOWOIRS_INTERNAL_TEST` vs `-PmeowoirsInternalTest`).
  - **`ADS-6` (P3):** Interstitial launch counter resets on `onAdDismissedFullScreenContent` rather than `onAdShowedFullScreenContent`.

---

## 9. Firebase & Diagnostics

- **Android & Dart Architecture (PASS):** `FirebaseInitProvider` removed (`AndroidManifest.xml:25-28`), `firebase_data_collection_default_enabled=false` & `firebase_crashlytics_collection_enabled=false` set. `diagnosticsConsentEnabled` defaults to `false` and is independent of mandatory Legal Consent. Init is single-flight and Release-only. All errors wrap `SanitizedCrashException(category, exceptionType)` (`crashlytics_service.dart:10-21`) with zero `setUserIdentifier` / `setCustomKey` / `log` PII calls. Withdrawal disables Crashlytics collection, calls `deleteUnsentReports()`, and restores prior handlers. Pre-consent exceptions cannot initialize Firebase.
- **Confirmed Issues:**
  - **`FB-1` (P1 / cross-ref `ADS-1`):** `ios/Runner/Info.plist` sets `FirebaseDataCollectionDefaultEnabled=false` and `FirebaseCrashlyticsCollectionEnabled=false`, and `AppDelegate.swift` avoids `FirebaseApp.configure()`, *but* omits `GADDelayAppMeasurementInit=true` (so Google App Measurement on iOS can auto-start once `GADApplicationIdentifier` is configured).
  - **`FB-2` (P3):** Missing Firebase Crashlytics dSYM upload build phase/CI step for iOS Release symbolication.
  - **`FB-3` (P3):** `FlutterError.onError` forwards non-fatal Flutter UI/image decode errors with `fatal: true`.
  - **`FB-4` (P4):** `settings_screen.dart:431-438` queries `ConsentInformation.instance.getConsentStatus()` directly instead of `AdManager.instance`.
  - **`FB-5` (P4):** Offline unsent Crashlytics reports remain dormant on disk across a Legal version bump until diagnostics consent is re-enabled (never transmitted while disabled).

---

## 10. Permissions & Storage

- **Positive Baseline:** Uses system Android Photo Picker (`ModuleDependencies` in manifest) and iOS `PHPickerViewController` (`image_picker: 1.2.4`); declares zero Camera or `READ_MEDIA_IMAGES` permissions; sets Android `WRITE_EXTERNAL_STORAGE` `maxSdkVersion="28"` cleanly for legacy API 26–28 saves; isolates temp share files under `<cacheDir>/meowoirs_collage_share/`.
- **Confirmed Issues (`PERM-1`, `PERM-2`, `PERM-3`):**
  - `PERM-1` (P2): No "Open App Settings" CTA when gallery permission is permanently denied; unused `CollageExporter` passes mismatched `toAlbum: false` + `album: 'MEOWOIRS'` and leaks temp files; Android 10 (API 29) has a **SUSPECTED** `gal 3.0.1` `MediaStore.MediaColumns.DATA` / `maxSdkVersion="28"` `SecurityException` conflict requiring API 29 runtime verification.
  - `PERM-2` (P2): `AddCatScreen` & `AddMemoryScreen` swallow picker errors silently (`catch (_) {}`); `CollageScreen` mislabels every `Exception` as `collagePermissionDenied`; `pickImage`/`pickMultiImage` copy unbounded full-MP photos (`maxWidth`/`maxHeight` omitted on collage); unsaved collage picks orphan in `meowoirs_photos/`; `CollageCanvas` skips iOS container-UUID relocation (`LocalPhotoStorage.resolveExistingFileSync`).
  - `PERM-3` (P3): Transitive `play-services-ads` / `work-runtime` merge `FOREGROUND_SERVICE`, `WAKE_LOCK`, `AD_ID`, and `ACCESS_ADSERVICES_*` (Play Data Safety / FGS policy declarations required for `targetSdk 36`).

---

## 11. UI/UX Assessment

- Core tabs (`Home`, `Cats`, `Memories`, `CatDetail`, `MyStory`, `PremiumPaywall`) provide solid empty/loading/error handling and 0 dead static `onPressed: null` buttons.
- **Confirmed Issues (`UX-1..6`):**
  - `UX-1` (P1): Disabled `MeowoirsPrimaryButton` hardcodes `Colors.white` text on `#F3EAE1` cream (`1.16:1` contrast) on `LegalConsentGateScreen`.
  - `UX-2` (P1): WCAG 2.1 AA failures across primary CTAs (`#FFFFFF` on `#E8753D` = `2.98:1`; `#FFFFFF` on Dark `#F08B57` = `2.46:1` despite Dark `onPrimary` `#321408` existing in `MeowoirsTheme`), DatePicker selected day (`2.17:1` Dark / `2.84:1` Light), and tertiary/link text (`2.40:1`–`2.85:1`).
  - `UX-3` (P1): `AddCatScreen` & `AddMemoryScreen` omit `PopScope` discard confirmation and swallow picker errors; `AddMemoryScreen` misses `ScrollViewKeyboardDismissBehavior.onDrag` and has a `40x40` back button (`<48dp`).
  - `UX-4` (P2): `CollageEditor` stuffs 7 tabs into a single `NavigationBar`, squeezes canvas under soft keyboard (`210dp` panel + `62dp` bar + `56dp` app bar), and `CollageScreen` opens bright Cream dialogs over the Darkroom UI.
  - `UX-5` (P2): `ComingSoonScreen` lists `Memory Collage` as "Coming Soon" while Home permanently promotes `Collage` and Premium unlocks it immediately.
  - `UX-6` (P2): `ProfileScreen` skips loading/error states (`.value ?? []` flash); `MemoryDetailScreen` omits `hasError` retry state.
- **Suspected (`UX-7` P3):** 0 `textScaler` guards and unwrapped `Row` / fixed heights (`118dp`–`140dp` cards) risk overflow at `320dp` width or `>=1.5x` font scale for long FR/IT/DE/PL strings.

---

## 12. Localization

All 10 `.arb` files contain `520/520` keys with 0 missing/extra keys and empty `untranslated_messages.json` (`l10n.yaml:7` sets `suppress-warnings: true`).

| Lang | Keys | Missing | Non-Brand Identical-to-EN | Placeholder Mismatch | Notes |
| --- | ---: | ---: | ---: | ---: | --- |
| `en` | 520 | 0 | 0 | 0 | 6 valid ICU plurals |
| `tr` | 520 | 0 | 2 | 0 | `vitaCaseTagline`, `profileCollageTitle` EN; 2 plurals omit `{count, plural,...}` wrapper |
| `de` | 520 | 0 | 9 (7 valid cognates) | 0 | 2 untranslated (`vitaCaseTagline`, `profileCollageTitle`) |
| `es` | 520 | 0 | 4 (2 cognates) | 0 | 2 untranslated |
| `fr` | 520 | 0 | 14 (12 cognates) | 0 | 2 untranslated |
| `it` | 520 | 0 | 5 (3 cognates) | 0 | 2 untranslated |
| `ja` | 520 | 0 | 2 | 0 | 2 untranslated |
| `nl` | 520 | 0 | 6 (3 cognates) | 0 | 3 untranslated (`onboardingStep1IntroSub: "OPENING"` + 2) |
| `pl` | 520 | 0 | 2 | 0 | 2 untranslated; valid 4-form Polish plurals |
| `pt` | 520 | 0 | 2 | 0 | 2 untranslated |

- **Confirmed Findings:**
  - `LOC-1` (P1): Hardcoded Turkish quote on `onboarding_page_2.dart:268-269` rendered to all 10 locales.
  - `LOC-2` (P1): Live `CollageEditor` (`lib/collage/**` + `collage_screen.dart:161,240`) contains **~94 hardcoded English UI strings** with zero `AppLocalizations` imports.
  - `LOC-3` (P1): Hardcoded EN/TR-only fallbacks (`cat_detail_screen.dart:176` `"${cat.name}'s Story"`, `memories_screen.dart:290-292`, `mood_helper.dart:88` semantics, `legal_document_viewer.dart:216,319`).
  - `LOC-4` (P2): Untranslated `vitaCaseTagline`/`profileCollageTitle` + NL `OPENING`; hardcoded `'9 December 2026'` string injected into localized badges.
  - `LOC-5` (P2): `DateFormat('d MMMM yyyy', locale)` in 6 files yields unnatural Japanese dates (`15 12月 2026`); `SettingsScreen` falls back to Turkish instead of English on unrecognized codes. Currency uses store `priceString` cleanly.
  - `LOC-6` (P3): 0 `EdgeInsetsDirectional` usages (RTL unprepared) and `suppress-warnings: true` hides l10n issues.

---

## 13. Legal & Privacy

*(Note: Engineering consistency audit only—not formal legal advice or compliance certification.)*

- **Verified Alignment:** All 8 documents in `legal/` match `meowoirs_flutter/assets/legal/` **byte-for-byte** (SHA-256 identical) with Version `1.2` / Effective Date `9 December 2026` matching `AppConfig`. Legal re-consent gate works when version increments (`app_router.dart:70-104`), preserves `legal_consent_history` (`preferences_repository.dart:242-277`), and gates Firebase/AdMob/RevenueCat. `allowBackup="false"`, zero AI features, and non-guaranteed-anonymity caveats for FID/RevenueCat IDs are consistent.
- **Confirmed Contradictions & Gaps:**
  - `LEG-1` (P1): `PRIVACY_POLICY.txt`, `DATA_DELETION_POLICY.txt`, `GDPR_PRIVACY_NOTICE.txt`, and `KVKK_AYDINLATMA_METNI_TR.txt` omit: (a) **iOS gallery write (`NSPhotoLibraryAddUsageDescription`)** & Android API ≤28 write permission (Privacy Policy claims read-only selection access), (b) external OS share exports (`FileProvider` / `UIActivityViewController`), (c) `collages` DB table / `<docsDir>/collages/` / `collage_branding_enabled` storage & deletion, and (d) active Premium availability of Memory Collage (Privacy Policy `:84` & Terms `:75` still call it *"upcoming"*).
  - `LEG-2` (P2): Global legal documents (except Turkish KVKK) are English-only; `GDPR_PRIVACY_NOTICE` link is missing from `LegalConsentGateScreen` and `OnboardingPage4` (only in Settings).
  - `LEG-3` (P3): Working `clearAllLocalUserData()` exists in repo but is unreachable outside `kDebugMode` Debug Center; `AndroidManifest.xml:16,24` comments still say `"Legal Version 1.4"`.

---

## 14. Security

| ID | Level / Priority | Summary & Redacted Location |
|---|---|---|
| `SEC-1` | **High / P1** (CONFIRMED) | `google-services.json` (`AIza*`) committed in Git history (`15e870c`, `4719841`); `.gitignore` does not ignore `.env` or `*.p8`; duplicate release keystores stored inside OneDrive-synced directory. Current tracked tree has **0 secrets** (`codemagic.yaml`, Dart, reports clean). |
| `SEC-2` | **Medium / P2** (CONFIRMED) | Unvalidated arbitrary `filePath` accepted by `com.limanex.meowoirs/collage_share` native MethodChannels (`MainActivity.kt:40-60`, `AppDelegate.swift:42-55`) without canonical allowlist; Android leaks staged PNGs in `cacheDir/meowoirs_collage_share/`. |
| `SEC-3` | **Medium / P2** (CONFIRMED) | Neither `codemagic.yaml` nor local release builds pass `--obfuscate --split-debug-info`, leaving Dart symbol/entitlement/paywall logic unobfuscated in `libapp.so`/`App.framework`. |
| `SEC-4` | **Medium / P2** (CONFIRMED) | `minSdk = 26` omits `android:usesCleartextTraffic="false"` (cleartext allowed on Android 8.0–8.1); `LimanexAppsShowcaseScreen._tryLaunchUri` skips URL scheme allowlist; 9 photo widgets allow `http(s)://` `Image.network` fetches. |
| `SEC-5` | **Medium / P2** (CONFIRMED) | `sqlite3_flutter_libs: ^0.6.0+eol` is EOL; `work-runtime:2.7.0` / `room-runtime:2.2.5` are 2020–2021 builds; `purchases_flutter` pulls `amazon-appstore-sdk:3.0.5` exporting `com.amazon.device.iap.ResponseReceiver` with an undefined custom permission on Play devices. |
| `SEC-6` | **Medium / P2** (CONFIRMED) | `PrivacyInfo.xcprivacy` declares only `UserDefaults` (`CA92.1`), omitting `FileTimestamp` (`C617.1`) and third-party SDK data collection declarations; `Info.plist` omits `LSApplicationQueriesSchemes` (`mailto`, `https`) & local `GADApplicationIdentifier`. |

*Verified Positives:* Fail-fast release signing, disabled backup (`allowBackup="false"`, `dataExtractionRules`), parameterized Drift queries (0 SQLi), `kDebugMode`-gated `DebugCenterScreen`, zero PII logs (`debugPrint` only x10), zero WebViews/deep-link schemas.

---

## 15. Performance

- **OOM Risk in Collage Export (`COL-5` / `ARCH-8`):** Capturing `RepaintBoundary` at `resolutionScale: 2.0` (`2160×3840`), running 3 separate full-resolution PNG decode passes (`validate` → `CollageBrandingRenderer` → `validate`), re-reading bytes in `collage_screen.dart:423`, and failing to call `ui.Picture.dispose()` in both renderers creates >100MB transient spikes on 2–3GB devices.
- **Frame Drops During Dragging (`ARCH-5`):** `_syncDirtyFlag` runs full `jsonEncode(toJson())` on every 60–120Hz `onScaleUpdate` / `Slider` tick and rebuilds the whole `CollageEditor` tree via root `AnimatedBuilder`.
- **Unvirtualized Lists & Sync Disk I/O (`ARCH-6`):** `MemoriesScreen` builds all memory cards eagerly inside `Column`, calling `File.existsSync()` synchronously inside `build()` (`MemoryThumbnail`, `CollageArchiveScreen`, `CollageDetailScreen`).
- **Startup Latency (`ARCH-9`):** `await initializeStartupCrashlyticsIfLegallyConsented()` calls `Firebase.initializeApp()` synchronously *before* `runApp()`, delaying first frame for opted-in Release users.
- **Decoded Memory Guard (PASS):** All `Image.file(...)` calls across `lib/` (including `CollageCanvas`) enforce `cacheWidth: 1440`, verified by `local_photo_storage_test.dart`. (Only legacy unused preview line `collage_screen.dart:1186` uses raw `FileImage`.)

---

## 16. Automated Testing

- **Latest Verified Execution (`feature/integrate-advanced-collage-editor`):**
  - `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test`: `exit 0` (`0` errors, `0` warnings, `234` pre-existing `info` items: `127x deprecated_member_use`, `92x unnecessary_underscores`, `11x prefer_initializing_formals`, `4x use_null_aware_elements`).
  - `flutter test --no-pub`: `exit 0`, **`+1058: All tests passed!`** (`0` failures, `0` skips across `75` files).
- **Test Classification (`75` files):** UI/Navigation (`17`), Collage (`9`), Ads/UMP (`9`), Legal (`9`), Database/Storage (`7`), Firebase/Diagnostics (`6`), Release Metadata/Guards (`5`), Purchases/Premium (`4`), Domain/Phase Regression (`9`).
- **Confirmed Gaps (`TST-1..4`):**
  - `TST-1` (P1): Zero `integration_test/` suites (host VM tests missed R8 `WorkDatabase_Impl`, Android 11+ `resolveActivity` share failure, and MethodChannel temp cleanup race).
  - `TST-2` (P1): `test/services/crashlytics_service_test.dart:9-50` passes un-awaited async lambdas to `expect(..., returnsNormally)` and asserts `expect(true, isTrue)`.
  - `TST-3` (P2): 18 tests grep source files (`File.readAsStringSync()`); `legal_v1_5_sync_audit_test.dart` hardcodes `C:\Users\olum3\OneDrive\Masaüstü\website`; `android_release_r8_test.dart` checks `proguard-rules.pro` without asserting the Room `<init>()` rule.
  - `TST-4` (P2): `RevenueCatClient`, `CollageCanvas`, all 5 `lib/collage/editors/*` panels, `MainActivity.kt` / `AppDelegate.swift`, DB corruption recovery, chained v1→v2→v3 migrations with data, and multi-locale overflow tests have zero direct unit/widget coverage.

---

## 17. Android Release Readiness

- **Build Capability:** Verified PASS — current signed `app-release.aab` (`0.1.8+15`, `88,533,039` bytes / `84.43 MB`, `SHA256: CBFFE1EF84B8C5F7205B0CAE48D5F04DE3021F2E56522A9E5BFA8B6788E1F1C9`) is R8-minified, resource-shrunk, fail-fast signed (`jarsigner -verify`: `jar verified.`, non-debug `CN=Limanex` RSA 2048 cert), 16KB ELF-aligned (`p_align >= 0x4000` across `arm64-v8a`, `armeabi-v7a`, `x86_64`), and embeds `proguard.map` + `33.88 MB` `.so.sym` native debug symbols.
- **Remaining Android Blockers / Risks:**
  - `COL-1` (P0): Broken Collage PNG export framing.
  - `COL-3 / AND-1` (P1): Android 11+ Collage share broken (`<queries>` missing `ACTION_SEND`) + cache leak.
  - `AND-2` (P2): Missing Android 15/16 `targetSdk 36` `SystemUiMode.edgeToEdge` setup.
  - `AND-3 / PERM-3` (P2/P3): Unused `FOREGROUND_SERVICE`, `WAKE_LOCK`, and exported Amazon `ResponseReceiver` merged from SDKs.
  - `AND-4` (P2): Deprecated `android.builtInKotlin=false` / `android.newDsl=false` flags in `gradle.properties`.
  - **Device Gap:** Current fixed AAB has passed Android 16 emulator startup, but has **NOT** yet been installed/tested on physical **Xiaomi 14T (`arm64-v8a`)**.

---

## 18. iOS Release Readiness

**Status: BLOCKED (P0 + P1 issues; never built or run on macOS/iOS hardware).**
- **Verified Baseline:** Bundle ID `com.limanex.meowoirs`, `IPHONEOS_DEPLOYMENT_TARGET = 15.0`, version `0.1.8+15`, `FirebaseDataCollectionDefaultEnabled=false`, `FirebaseCrashlyticsCollectionEnabled=false`, `ITSAppUsesNonExemptEncryption=false`, `PrivacyInfo.xcprivacy` linked in `project.pbxproj`, `--dart-define=REVENUECAT_IOS_API_KEY` (`appl_`) configured cleanly.
- **Blocking & High Gaps:**
  - `ADS-1 / FB-1` (P0/P1): Missing `GADDelayAppMeasurementInit=true` and `GADApplicationIdentifier` in `Info.plist`.
  - `IOS-1` (P1): Missing `CFBundleLocalizations` for the 10 supported languages (`knownRegions` only `en, Base`).
  - `IOS-2` (P1): Missing `ios/Podfile.lock` & hybrid CocoaPods vs Flutter SwiftPM ambiguity.
  - `SEC-6` (P2): Incomplete `PrivacyInfo.xcprivacy` (`FileTimestamp` `C617.1` omitted) & missing `LSApplicationQueriesSchemes` (`mailto`, `https`).
  - `IOS-3` (P2): No Firebase Crashlytics dSYM upload script phase.
  - `IOS-4` (P2): `CODE_SIGN_IDENTITY` = `"iPhone Developer"` & invalid `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = AppIcon`.
  - `DB-3` (P2): `CollageCanvas` / Archive / Detail skip iOS container-UUID relocation.

---

## 19. CI/CD (`codemagic.yaml`)

- **Structure:** Valid 403-line YAML with 3 workflows (`meowoirs-ios-release`, `meowoirs-android-internal`, `meowoirs-ios-simulator-preview`), `app_store_connect: MEOWOIRS Codemagic`, encrypted env groups, secret prefix guards, and auto-publishing disabled (`submit_to_testflight` / Google Play blocks commented out).
- **Confirmed Gaps (`CI-1..4`):**
  - `CI-1` (P1): Workflow drift — `meowoirs-android-internal` & `meowoirs-ios-simulator-preview` still use floating `flutter: stable` (vs pinned `3.50.1`), omit `--no-fatal-warnings`, and simulator preview omits `--config-only` before `pod install`.
  - `CI-2` (P2): `xcode: latest`, `pod install --repo-update` without `Podfile.lock`, no `cache:` / `instance_type:` / PR `triggering:`.
  - `CI-3` (P2): `meowoirs-android-internal` uses production AdMob IDs (no `-PmeowoirsInternalTest`) and omits `seeds.txt`/`usage.txt` artifacts despite Android builds moving local.
  - `CI-4` / `SEC-3` (P2/P3): Missing `--obfuscate --split-debug-info` and Crashlytics iOS dSYM upload step.

---

## 20. Product Completeness

| # | User Journey Step | Status | Audit Evidence |
|---|---|---|---|
| 1–2 | Fresh Install & First Launch | **Partial** | Verified on Android 16 emulator (`0` WorkDatabase errors); **not verified on physical Xiaomi 14T**. |
| 3–4 | Onboarding & Legal Consent | **Partial** | Consent gate & v1.2 persistence work; fails light/dark contrast (`UX-1/2`) & hardcoded TR quote (`LOC-1`). |
| 5 | Home Screen | **Implemented** | Renders cleanly on emulator; shows Collage entry pill while Coming Soon contradicts it (`UX-5`). |
| 6–8 | Create / View / Edit Memories | **Partial** | Drift CRUD & persistence solid; `AddMemory` misses `PopScope` draft confirmation (`UX-3`), `MemoryDetail` hides errors (`UX-6`), unvirtualized list (`ARCH-6`). |
| 9 | Photo Selection | **Partial** | Works on Device & Memories; silently drops picker errors (`PERM-2`), leaks discarded collage copies (`DB-1`). |
| 10 | Collage Creation & Editing | **Broken** | Text Outline `>0` crashes (`COL-4`); Undo/Redo broken (`COL-2`); unlocalized UI (`LOC-2`); cramped 7-tab toolbar (`UX-4`). |
| 11–12 | Save & Reopen Collage | **Partial** | `editorStateJson` roundtrip works; `DB-4` wipes `sourceMemoryIds`; Save leaves stale `exportedFilePath` (`COL-7`); `CollageDetailScreen` rebuilds `FutureBuilder` & drops `editorStateJson` (`ARCH-3`); broken iOS UUID relocation (`DB-3`). |
| 13 | Exporting Collage PNG | **Broken** | **Selection border/handles captured into PNG (`COL-1`)**; 3× decode OOM risk (`COL-5`); Free preview lacks branding (`COL-6`). |
| 14 | Sharing Collage | **Broken** | Fails on Android 11+ (`ACTION_SEND` omitted in `<queries>`, `COL-3`), temp file race, cache leaks. |
| 15–17 | RevenueCat Purchase / Restore / Expiry | **Not Verifiable (Runtime)** | Logic strong in unit tests (`19/20` checks pass); offline past expiry retains access (`REV-4`); untested against live Play Billing / StoreKit. |
| 18–20 | Restart, Offline & Update | **Implemented (Local) / Partial (Update)** | Local DB/prefs survive restart (`PID=6478` verified) & work offline (`REV-4` caveat); iOS update sandbox relocation broken for Collages (`DB-3`); `v1→v2→v3` chained test absent. |

---

## 21. Confirmed Findings (Master Registry & Detailed Cards)

### Complete Master Table of Confirmed Findings (`58` Unique Deduplicated IDs)

| ID | Cross-Ref | Sev | Category | Short Title | File / Location |
|---|---|---|---|---|---|
| `COL-1` | `ARCH-1` | **P0** | Collage / Export | Selection border & corner handles captured in exported PNG | `lib/collage/widgets/collage_editor.dart:186-205` |
| `ADS-1` | `FB-1`, `SEC-6` | **P0** | iOS Ads / Privacy | Missing `GADDelayAppMeasurementInit` & `GADApplicationIdentifier` in iOS `Info.plist` | `ios/Runner/Info.plist:73-85` |
| `COL-2` | `ARCH-2` | **P1** | Collage / UX | Broken Undo/Redo across gestures & sliders + stale `TextFormField` | `lib/collage/canvas/collage_canvas.dart:448-523` |
| `COL-3` | `AND-1`, `SEC-2` | **P1** | Collage / Android | Android 11+ Share blocked (`ACTION_SEND` missing in `<queries>`) & temp delete race | `MainActivity.kt:53-89`, `AndroidManifest.xml:84-89` |
| `COL-4` | — | **P1** | Collage / Stability | Text outline `> 0` throws `TextStyle` `AssertionError` crash | `lib/collage/canvas/collage_canvas.dart:686-725` |
| `COL-5` | `ARCH-8` | **P1** | Collage / Perf | Export ignores 1440px cap (`resolutionScale: 2.0`), 3× PNG decode, `ui.Picture` leak | `collage_screen.dart:395-425`, `collage_exporter.dart:77,245` |
| `ARCH-3` | `COL-10` | **P1** | Architecture / Collage | `CollageDetailScreen` runs DB future in `build()` & drops `editorStateJson` | `lib/features/collage/collage_screen.dart:1619-1665` |
| `SEC-1` | — | **P1** | Security | `google-services.json` (`AIza*`) in Git history; missing `.env`/`*.p8` gitignore | Git `15e870c`/`4719841`, `.gitignore` |
| `LOC-1` | — | **P1** | Localization | Hardcoded Turkish journal quote rendered to all 10 languages | `onboarding_page_2.dart:268-269` |
| `LOC-2` | — | **P1** | Localization | Live Advanced Collage Editor unlocalized (~94 hardcoded EN strings) | `lib/collage/**`, `collage_screen.dart:161,240` |
| `LOC-3` | — | **P1** | Localization | Hardcoded EN possessives & fallback labels for 8 non-TR/EN locales | `cat_detail_screen.dart:176`, `memories_screen.dart:290` |
| `LEG-1` | — | **P1** | Legal / Privacy | Legal notices omit Collage storage, gallery write, OS share & live Premium access | `legal/*.txt` vs native/Dart |
| `UX-1` | — | **P1** | UI / A11y | Disabled `MeowoirsPrimaryButton` white-on-cream `1.16:1` contrast | `lib/widgets/meowoirs_button.dart:48-51` |
| `UX-2` | — | **P1** | UI / A11y | WCAG 2.1 AA contrast failures (`2.17:1`–`2.98:1`) on CTAs & DatePicker | `meowoirs_colors.dart:10-149`, `add_memory_screen.dart:144` |
| `UX-3` | — | **P1** | UI / Data Loss | `AddCat`/`AddMemory` miss `PopScope` draft confirm, swallow errors, `<48dp` target | `add_cat_screen.dart:73`, `add_memory_screen.dart:69,284` |
| `IOS-1` | — | **P1** | iOS Release | Missing `CFBundleLocalizations` & localized `knownRegions` for 10 languages | `ios/Runner/Info.plist`, `project.pbxproj:197-200` |
| `IOS-2` | — | **P1** | iOS Release | Missing `ios/Podfile.lock` & CocoaPods vs SwiftPM hybrid config | `ios/Podfile`, `Generated.xcconfig:4` |
| `CI-1` | — | **P1** | CI/CD | Workflow drift in `codemagic.yaml` (`flutter: stable`, strict analyzer, missing `--config-only`) | `codemagic.yaml:209,253,315,383` |
| `TST-1` | — | **P1** | Testing | Zero `integration_test/` suites (real R8/MethodChannel/storage untested) | `meowoirs_flutter/integration_test/` (absent) |
| `TST-2` | — | **P1** | Testing | Un-awaited async `expect(..., returnsNormally)` & tautology in `crashlytics_service_test.dart` | `test/services/crashlytics_service_test.dart:9-50` |
| `DB-1` | `PERM-2` | **P2** | Database / Storage | `CollageScreen` orphans picked photos in `meowoirs_photos/` on discard | `collage_screen.dart:232-235,310-314` |
| `DB-2` | `LEG-3` | **P2** | Database / Storage | `cleanupOrphanedExportedFiles` & `clearAllLocalUserData` unused in prod | `collage_repository.dart:501`, `drift_meowoirs_repository.dart:262` |
| `DB-3` | `ARCH-10` | **P2** | Database / iOS | `CollageCanvas` / Archive / Detail skip iOS container-UUID relocation | `collage_canvas.dart:589,1070`, `collage_screen.dart:1430` |
| `DB-4` | — | **P2** | Database | `updateCollage` wipes `sourceMemoryIds` & lacks transaction wrapper | `collage_repository.dart:319-332`, `collage_project.dart:178` |
| `COL-6` | — | **P2** | Collage / Branding | Preview omits Free branding corner badge; nullable `accessEvaluation` fails open | `collage_screen.dart:951`, `collage_export_service.dart:176` |
| `COL-7` | — | **P2** | Collage / Data | `_saveAdvancedState` leaves stale `exportedFilePath` after edit | `collage_screen.dart:349-358` |
| `COL-8` | — | **P2** | Collage / Migration | Legacy >4-photo `memoryBoard` drops photos 5–6 & captions; unguarded `fromJson` | `collage_screen.dart:144-183`, `collage_layer.dart:285` |
| `COL-9` | — | **P2** | Collage / Release | `collageReleaseTimestampUtcIso = null` (release gate placeholder unset) | `collage_release_config.dart:29` |
| `REV-1` | — | **P2** | RevenueCat | Parallel `getCurrentOffering` wipes `refreshCustomerInfo` error (`loading` stall) | `revenuecat_service.dart:248-251,500` |
| `REV-2` | — | **P2** | RevenueCat | Paywall Retry button disabled when `RevenueCatService.initialize()` fails | `premium_paywall_screen.dart:984-993` |
| `REV-4` | — | **P2** | RevenueCat | Offline past `expirationDate` retains `isPremiumActive == true` indefinitely | `revenuecat_models.dart:190-197`, `revenuecat_service.dart:417` |
| `ADS-2` | — | **P2** | AdMob / UMP | Failed/timed-out initial UMP consent flow never retries in-session | `ad_manager.dart:948-967` |
| `ADS-3` | — | **P2** | Privacy / UMP | UMP Privacy Options button hidden inside Privacy Policy modal | `legal_document_viewer.dart:115`, `settings_screen.dart:635` |
| `PERM-1` | — | **P2** | Permissions | No Settings CTA on permanent gallery deny; dead `CollageExporter` album mismatch | `collage_gallery_service.dart`, `collage_exporter.dart:114` |
| `SEC-2` | — | **P2** | Security | Unvalidated native share path allowlist & Android cache PNG leak | `MainActivity.kt:40-60`, `AppDelegate.swift:42-55` |
| `SEC-3` | — | **P2** | Security | No Dart `--obfuscate --split-debug-info` in CI or local release builds | `codemagic.yaml:175,287` |
| `SEC-4` | — | **P2** | Security | Missing `usesCleartextTraffic="false"` (Android 8.x); unvalidated `http` image/URL loads | `AndroidManifest.xml`, `limanex_apps_showcase_screen.dart:153` |
| `SEC-5` | — | **P2** | Security / Deps | EOL `sqlite3_flutter_libs`, legacy `work-runtime:2.7.0`/`room:2.2.5`, exported Amazon receiver | `pubspec.yaml:23`, `merged_manifest:253` |
| `SEC-6` | `IOS-5` | **P2** | Security / iOS | `PrivacyInfo.xcprivacy` omits `FileTimestamp` (`C617.1`); `Info.plist` omits `LSApplicationQueriesSchemes` | `ios/Runner/PrivacyInfo.xcprivacy`, `Info.plist` |
| `AND-2` | — | **P2** | Android 15/16 | Missing `SystemUiMode.edgeToEdge` & transparent nav bar for `targetSdk 36` | `MainActivity.kt`, `meowoirs_theme.dart:101,179` |
| `AND-3` | `PERM-3` | **P2** | Android / Play | SDK-merged `FOREGROUND_SERVICE` & exported Amazon `ResponseReceiver` | `merged_manifest:75-76,253,305` |
| `AND-4` | — | **P2** | Android Build | Deprecated `android.builtInKotlin=false` & `android.newDsl=false` in `gradle.properties` | `android/gradle.properties:5,7` |
| `IOS-3` | `FB-2`, `CI-4` | **P2** | iOS Release | No Crashlytics dSYM upload script phase or CI upload step | `ios/Runner.xcodeproj/project.pbxproj` |
| `IOS-4` | — | **P2** | iOS Release | Legacy `"iPhone Developer"` signing identity & invalid `ASSETCATALOG... = AppIcon` typo | `project.pbxproj:361,457,514` |
| `CI-2` | — | **P2** | CI/CD | Non-pinned `xcode: latest`, no `cache:`, no `instance_type`, manual-only triggers | `codemagic.yaml:27,164,316` |
| `CI-3` | — | **P2** | CI/CD | `meowoirs-android-internal` duplicates local build with prod AdMob IDs & lacks `seeds.txt` | `codemagic.yaml:204-308` |
| `ARCH-4` | — | **P2** | Architecture | `GoRouter` redirect unmounts consent/onboarding before diagnostics save & UI feedback | `legal_consent_gate_screen.dart:64`, `app_router.dart:70` |
| `ARCH-5` | — | **P2** | Performance | 60–120Hz `jsonEncode` on canvas drags & false dirty flag on layer tap | `collage_editor.dart:110,122` |
| `ARCH-6` | — | **P2** | Performance | Unvirtualized `MemoriesScreen` & synchronous `existsSync()` inside `build()` | `memories_screen.dart:102`, `memory_thumbnail.dart:47` |
| `ARCH-7` | — | **P2** | State Mgmt | `AddMemoryViewModel.build()` manual stream subscribe without `onError`/`ref.mounted` | `add_memory_view_model.dart:90-233` |
| `ARCH-9` | — | **P2** | Startup / Errors | Blocking pre-frame Firebase init; Release error handlers swallow errors when opted in | `main.dart:28-39`, `crashlytics_service.dart:304-334` |
| `LOC-4` | — | **P2** | Localization | Untranslated `vitaCaseTagline`/`profileCollageTitle`/NL `OPENING` & hardcoded EN legal date | `app_*.arb`, `app_config.dart:46` |
| `LOC-5` | — | **P2** | Localization | `DateFormat('d MMMM yyyy')` breaks `ja`; `SettingsScreen` falls back to Turkish | `add_memory_screen.dart:253`, `settings_screen.dart:554` |
| `LEG-2` | — | **P2** | Legal / UX | Mandatory global docs English-only; GDPR notice link absent on initial consent gate | `legal_consent_gate_screen.dart:315` |
| `UX-4` | — | **P2** | UI / Collage | 7-tab `NavigationBar`, `210dp` panel keyboard squeeze, light dialogs over darkroom | `collage_editor.dart:320,338`, `collage_screen.dart:850` |
| `UX-5` | — | **P2** | UX / Product | `ComingSoonScreen` marks `Memory Collage` "Coming Soon" while active for Premium | `coming_soon_screen.dart:53-60` |
| `UX-6` | — | **P2** | UI / State | `ProfileScreen` skips loading/error states; `MemoryDetailScreen` hides DB errors | `profile_screen.dart:157`, `memory_detail_screen.dart:98` |
| `TST-3` | — | **P2** | Testing | 18 brittle source-scan tests, hardcoded `C:\Users\olum3` path, misses Room rule check | `test/legal/legal_v1_5_sync_audit_test.dart`, `android_release_r8_test.dart` |
| `TST-4` | — | **P2** | Testing | Zero direct unit/widget tests for `RevenueCatClient`, `CollageCanvas`, & 5 editor panels | `lib/collage/editors/*`, `revenuecat_client.dart` |
| **P3/P4** | — | **P3–P4** | Misc Debt | `DB-5`, `REV-3`, `REV-5`, `REV-6`, `ADS-4`, `ADS-5`, `ADS-6`, `FB-3`, `FB-4`, `FB-5`, `LOC-6`, `AND-5`, `AND-6`, `ARCH-11`, `ARCH-12` | *(see domain sections above)* |

---

### Full 12-Field Audit Cards for All P0 & P1 Findings

#### `COL-1` (cross-ref `ARCH-1`) — Exported Collage PNGs Bake In Selection Border & Corner Handles
- **Category:** Collage / Export
- **Severity:** **P0 — Critical** (`CONFIRMED`)
- **Affected File/Module:** `lib/collage/widgets/collage_editor.dart`, `lib/collage/canvas/collage_canvas.dart`
- **Exact Location:** `collage_editor.dart:186-205, 308-317`; `collage_canvas.dart:180-226, 335-386, 550-573`; `collage_controller.dart:83`
- **Evidence:** `layers[1]` starts selected (`selectedLayerId != null`), and `_exportCollage()` passes `_boundaryKey` to `onExportBoundary` while `_isPreview == false`. Selection box (`2px` `#F5C451`) and 4 corner circles render inside `RepaintBoundary`.
- **Reproduction Conditions:** Open Collage Editor → pick/leave default layout → tap Export button without first tapping Preview toggle.
- **User Impact:** Exported, saved-to-gallery, and shared PNG images permanently contain a bright yellow editing wireframe and corner circles.
- **Technical Explanation:** `RepaintBoundary` wraps `_CollageCanvasState` which only hides selection chrome when `widget.isPreviewMode == true` (`collage_canvas.dart:335-386`), and `_exportCollage` never flips preview mode or awaits a repaint frame before `toImage()`.
- **Recommended Fix:** Set export/preview state (hiding selection borders, guides, spring lift, and empty-slot text), await `WidgetsBinding.instance.endOfFrame`, capture `toImage()`, then restore previous mode in `finally`.
- **Regression Risk:** Low — state change is visual and scoped to export execution.
- **Verification Method:** Widget + pixel inspection test asserting no selection chrome pixels appear in exported PNG bytes even when a layer is selected.

#### `ADS-1` (cross-ref `FB-1`, `SEC-6`) — Missing `GADApplicationIdentifier` & `GADDelayAppMeasurementInit` in iOS `Info.plist`
- **Category:** iOS Ads / Privacy / Consent
- **Severity:** **P0 — Critical** (`CONFIRMED`)
- **Affected File/Module:** `ios/Runner/Info.plist`, `lib/services/ads/ad_config.dart`, `codemagic.yaml`
- **Exact Location:** `ios/Runner/Info.plist:73-85`; `ad_config.dart:125-139`; `codemagic.yaml:95-96,376-377`
- **Evidence:** `Info.plist` has neither `GADApplicationIdentifier`, `GADDelayAppMeasurementInit`, nor `SKAdNetworkItems`. Meanwhile `google_mobile_ads: ^9.3.0` is bundled via CocoaPods and `AdConfig.iosDebugConfig` returns `isConfigured == true`.
- **Reproduction Conditions:** (a) Run local iOS Debug/Profile build and reach AdMob/UMP init; or (b) run Codemagic Release build injecting `GADApplicationIdentifier` without `GADDelayAppMeasurementInit`.
- **User Impact:** Immediate native crash (`NSInvalidArgumentException`) on local iOS builds; silent pre-consent Google App Measurement initialization on Release iOS builds prior to Legal/UMP acceptance.
- **Technical Explanation:** Google Mobile Ads iOS SDK validates `GADApplicationIdentifier` at startup/UMP call and enables App Measurement on launch unless `<key>GADDelayAppMeasurementInit</key><true/>` is explicitly declared in `Info.plist`.
- **Recommended Fix:** Add `<key>GADDelayAppMeasurementInit</key><true/>` and xcconfig-parameterized `GADApplicationIdentifier` (test ID in Debug/Profile, production ID in Release via env/xcconfig) + `SKAdNetworkItems` to `Info.plist`.
- **Regression Risk:** Low — strictly aligns iOS consent gating with Android `MobileAdsInitProvider` removal.
- **Verification Method:** macOS Xcode Simulator Debug + Codemagic Release archive verification checking native logs before and after consent acceptance.

#### `COL-2` (cross-ref `ARCH-2`) — Broken Undo/Redo Across Gestures & Sliders + Stale `TextFormField`
- **Category:** Collage Editor / UX
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `lib/collage/canvas/collage_canvas.dart`, `lib/collage/editors/*`, `lib/collage/controllers/collage_controller.dart`
- **Exact Location:** `collage_canvas.dart:448-523`; `photo_editor_panel.dart:99-275`; `text_editor_panel.dart:66-78, 210-262`; `border_editor_panel.dart:28-60`; `background_editor_panel.dart:131-133`
- **Evidence:** `onScaleUpdate` / `Slider.onChanged` mutate `_state` with `recordHistory: false`; `onScaleEnd` / `onChangeEnd` then commit `(p) => p, recordHistory: true`, pushing the already-modified state into `_past`. Border sliders push every drag tick, exhausting the 40-step stack.
- **Reproduction Conditions:** Drag/zoom any photo or sticker, drag Crop/Warmth/Vignette/Text Size slider, then tap Undo.
- **User Impact:** Undo fails to revert changes (appears broken) or wipes earlier history steps in one border drag; Undo on text edits leaves wrong text in input box.
- **Technical Explanation:** Undo stacks must snapshot the *pre-gesture* state at `onScaleStart` / `onChangeStart` rather than re-committing the mutated state on end.
- **Recommended Fix:** Add `beginHistoryBatch()` / `commitHistoryBatch()` to `CollageController` and sync `TextEditorPanel` via a `TextEditingController`.
- **Regression Risk:** Medium — touches gesture/slider callbacks across 4 panels and canvas; requires thorough widget gesture tests.
- **Verification Method:** Widget drag + slider tests verifying `canUndo == true`, `undo()` restores pre-drag coordinates/values, and `_past.length` increments by 1 per gesture.

#### `COL-3` (cross-ref `AND-1`, `SEC-2`) — Android 11+ Share Blocked (`ACTION_SEND` Missing in `<queries>`) & Temp Deletion Race
- **Category:** Collage Sharing / Android Compatibility
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `android/app/src/main/kotlin/com/limanex/meowoirs/MainActivity.kt`, `AndroidManifest.xml`, `lib/services/collage/collage_share_service.dart`
- **Exact Location:** `MainActivity.kt:53-89`; `AndroidManifest.xml:84-89`; `collage_share_service.dart:168-172`
- **Evidence:** `MainActivity.kt:78` rejects sharing with `"unavailable"` if `sendIntent.resolveActivity(packageManager) == null`, while `AndroidManifest.xml` `<queries>` has no `ACTION_SEND` `image/png` intent. `startActivity(chooser)` returns immediately so `shareCollageBytes`'s `finally` deletes the temp PNG before the target app reads it; archive shares copy into `cacheDir` and never clean up.
- **Reproduction Conditions:** Tap Share on a collage on Android 11–16 (API 30–36) or call `shareCollageBytes()`.
- **User Impact:** Sharing collages fails completely on modern Android phones or hands targets a deleted file.
- **Technical Explanation:** API 30 package visibility hides Implicit `ACTION_SEND` targets from `resolveActivity()` unless declared in `<queries>`. Synchronously returning from `startActivity()` triggers Flutter `finally` file cleanup while chooser is still open.
- **Recommended Fix:** Declare `ACTION_SEND` (`image/png`) in `<queries>` (and catch `ActivityNotFoundException` directly), validate canonical source paths, and sweep aged temp share PNGs (>10m–24h) on subsequent launch/share instead of in `finally`.
- **Regression Risk:** Low — isolated to native share bridge and `<queries>`.
- **Verification Method:** Real Android 11–16 emulator/device instrumentation test tapping Share and verifying chooser opens with intact PNG URI.

#### `COL-4` — Text Outline Width > 0 Throws `TextStyle` `AssertionError` Crash
- **Category:** Collage Editor / Stability
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `lib/collage/canvas/collage_canvas.dart`
- **Exact Location:** `collage_canvas.dart:686-725`
- **Evidence:** `textStyle` has `color: layer.color`, and outline rendering calls `textStyle.copyWith(foreground: Paint()..style = PaintingStyle.stroke ...)`, keeping both `color` and `foreground` non-null and violating Flutter's `TextStyle` constructor assertion.
- **Reproduction Conditions:** Add or select a text layer → move Outline slider `> 0`.
- **User Impact:** Immediate crash in Debug/Profile tests and undefined/broken text stroke rendering in Release.
- **Technical Explanation:** Flutter's `TextStyle` forbids setting both `color` and `foreground`; `copyWith` does not clear `color` when `foreground` is supplied.
- **Recommended Fix:** Build a dedicated outline `TextStyle` without `color` (passing `foreground` only, and without `shadows`).
- **Regression Risk:** Low — localized to `_buildTextContent`.
- **Verification Method:** Widget test pumping `CollageCanvas` with `outlineWidth: 3.0` and confirming 0 FlutterError assertions.

#### `COL-5` (cross-ref `ARCH-8`) — Advanced Collage Export Bypasses 1440px Cap, 3× PNG Decode & `ui.Picture` Leak
- **Category:** Collage Export / Memory & OOM Stability
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `lib/features/collage/collage_screen.dart`, `lib/collage/export/collage_exporter.dart`, `lib/services/collage/collage_branding_renderer.dart`, `lib/services/collage/collage_export_service.dart`
- **Exact Location:** `collage_screen.dart:395-425`; `collage_exporter.dart:77-84, 245-246`; `collage_branding_renderer.dart:122-246`; `collage_export_service.dart:355-387`
- **Evidence:** Exports at `resolutionScale: 2.0` (e.g. `2160×3840`), runs 3 separate full-image PNG decode passes, re-reads exported bytes into Dart RAM (`line 423`), leaves `ui.Picture` un-disposed in both renderers, and lacks a `_isExporting`/`_isSaving` re-entrancy lock.
- **Reproduction Conditions:** Export a multi-photo `story916` or `custom` collage on a 2–3GB RAM phone.
- **User Impact:** High likelihood of native OOM crash on low/mid-tier Android/iOS devices and duplicate DB rows if Save + Export are tapped together.
- **Technical Explanation:** Unbounded `toImage(pixelRatio: 2.0)` + 3 full RGBA allocations + un-disposed Skia/Impeller `Picture` objects exhaust mobile graphics heap.
- **Recommended Fix:** Route capture through `CollageExportService.captureBoundaryPng` enforcing `1440px` max edge, composite branding once on `ui.Image`, always call `picture.dispose()` in `finally`, drop redundant `readAsBytes()`, and lock concurrent Save/Export actions.
- **Regression Risk:** Low-Medium — changes export path scaling; verify exact PNG dimensions in tests.
- **Verification Method:** Export resolution unit tests (`<= 1440px` edge check) + memory profiling on physical device with 9 high-MP JPEGs.

#### `ARCH-3` (cross-ref `COL-10`) — `CollageDetailScreen` Fires DB Query in `build()` & Drops `editorStateJson`
- **Category:** Architecture / Collage Detail
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `lib/features/collage/collage_screen.dart`
- **Exact Location:** `collage_screen.dart:1619-1665`
- **Evidence:** Runs `FutureBuilder(future: ref.read(...).getCollageById(collageId))` inside `build()`, swallows DB errors into `memoryNotFoundTitle`, and renders legacy `CollageCanvasPreview` when `exportedFilePath == null`, ignoring `editorStateJson`.
- **Reproduction Conditions:** Save an advanced collage as draft (without exporting) and open it in Detail, or return to Detail after editing.
- **User Impact:** Re-queries DB on every frame/rebuild, loses text/stickers/filters in unexported draft previews, and misreports DB read errors.
- **Technical Explanation:** Placing an un-memoized Future inside `build()` recreates the Future per rebuild; legacy fallback ignores `editorStateJson`.
- **Recommended Fix:** Introduce a `watchCollageByIdProvider` (`StreamProvider.family`), render a distinct error retry widget on error, and render read-only `CollageCanvas` when `editorStateJson != null`.
- **Regression Risk:** Low — isolated to `CollageDetailScreen`.
- **Verification Method:** Widget test reopening a saved unexported advanced draft in `CollageDetailScreen` and verifying text/stickers render without DB re-fetch loop.

#### `SEC-1` — Firebase Config in Git History & Missing `.env` / `*.p8` Gitignore + OneDrive Keystores
- **Category:** Security / Secret Hygiene
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** Git history, `.gitignore`, `meowoirs_flutter/.gitignore`, local keystore files
- **Exact Location:** Commits `15e870c`, `4719841` (later deleted); `.gitignore:1-32`; `meowoirs_flutter/.gitignore:1-51`; duplicate `keystore.properties` & `meowoirs-release-key` in OneDrive workspace root & `android/`
- **Evidence:** `git show` shows historical `google-services.json` blobs containing `AIza*` API keys. `git check-ignore -v` shows `.env`, `.env.*`, and `*.p8` are unignored.
- **Reproduction Conditions:** Anyone with repo clone/history access inspecting commit `15e870c`, or accidental placement of `.p8` / `.env` before `git add`.
- **User Impact:** Exposure of historical Firebase project API key; risk of accidental `.p8` App Store Connect key commit or OneDrive keystore compromise.
- **Technical Explanation:** Deleting a file in later commits leaves blobs permanently in Git history; missing ignore globs fail to block new secret file extensions.
- **Recommended Fix:** Restrict Firebase Android key to package + signing SHA digests in GCP (or purge Git history if shared), add `.env*`, `*.p8`, `*.mobileprovision`, `*.cer` to `.gitignore`, and move release keystore/passwords out of OneDrive into an encrypted vault.
- **Regression Risk:** Low (if key is restricted in GCP rather than rewriting shared branches; rewriting history requires force-push coordination).
- **Verification Method:** `git check-ignore -v` on dummy `.env` / `.p8` names + GCP Console API key restriction verification.

#### `LOC-1` — Hardcoded Turkish Journal Quote Rendered to All 10 Languages
- **Category:** Localization
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `lib/features/onboarding/pages/onboarding_page_2.dart`
- **Exact Location:** `onboarding_page_2.dart:268-269`
- **Evidence:** `Text('"Koltukta kıvrılmış, güneşin sıcaklığıyla uykuya dalmıştı..."')` renders regardless of selected locale.
- **Reproduction Conditions:** Open app in English, Japanese, German, Spanish, French, Italian, Dutch, Polish, or Portuguese and view Onboarding Page 2.
- **User Impact:** Every non-Turkish user sees an untranslated Turkish quote on onboarding.
- **Technical Explanation:** String literal was never extracted into the 10 `.arb` localization files.
- **Recommended Fix:** Add `onboardingStep2Quote` to all 10 ARBs and replace literal with `l10n.onboardingStep2Quote`.
- **Regression Risk:** Low.
- **Verification Method:** Widget test pumping `OnboardingPage2` under `en` / `de` / `ja` locales and asserting non-Turkish text.

#### `LOC-2` — Live Advanced Collage Editor Unlocalized (~94 Hardcoded English Strings)
- **Category:** Localization
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `lib/collage/**`, `lib/features/collage/collage_screen.dart`
- **Exact Location:** `collage_editor.dart` (16 strings), `photo_editor_panel.dart` (19), `text_editor_panel.dart` (17), `sticker_editor_panel.dart` (11), `background_editor_panel.dart` (7), `border_editor_panel.dart` (5), `collage_canvas.dart:566`, `collage_controller.dart:526`, `collage_types.dart:11,43-47`, `layout_model.dart:68-204`, `collage_screen.dart:161,240`
- **Evidence:** `lib/collage/**` has zero imports of `AppLocalizations`; `CollageScreen` embeds `CollageEditor` by default (`useLegacyEditor = false`).
- **Reproduction Conditions:** Switch language to TR/DE/ES/FR/IT/JA/NL/PL/PT and open Collage Editor.
- **User Impact:** Core flagship Premium feature renders entirely in English across toolbars, blend modes, layout names, and export/save messages.
- **Technical Explanation:** Source module was transferred from an English-only repo without wiring MEOWOIRS `AppLocalizations` keys.
- **Recommended Fix:** Extract all ~94 strings into all 10 ARBs and pass a localized strings model or `AppLocalizations` into `CollageEditor`.
- **Regression Risk:** Low-Medium (check button/tab width truncation for DE/FR/PL strings after translating).
- **Verification Method:** Test scanning `lib/collage/` for hardcoded `Text('...')` + widget test across TR/DE/JA locales.

#### `LOC-3` — Hardcoded English Possessives & Accessibility Fallback Labels for 8 Locales
- **Category:** Localization / Accessibility
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `cat_detail_screen.dart`, `memories_screen.dart`, `mood_helper.dart`, `legal_document_viewer.dart`
- **Exact Location:** `cat_detail_screen.dart:173-176`; `memories_screen.dart:289-292`; `mood_helper.dart:88`; `legal_document_viewer.dart:215-216, 318-319`
- **Evidence:** Hardcoded ternary `isTurkish ? ... : "${cat.name}'s Story"` and English `'This cat'`, `'Cat mood: $localized'`, `'Web'`, `'LIMANEX Studio Legal'`.
- **Reproduction Conditions:** Open Cat Detail, Memories filter, or Legal Viewer in DE/ES/FR/IT/JA/NL/PL/PT.
- **User Impact:** Mixed-language UI titles and English screen-reader announcements across 8 languages.
- **Technical Explanation:** Binary TR/EN branching left behind instead of proper ARB parameterization.
- **Recommended Fix:** Add ARB keys (`catStoryTitle(name)`, `thisCatFallback`, `catMoodSemantics(mood)`, `actionOpenWeb`).
- **Regression Risk:** Low.
- **Verification Method:** Widget test verifying localized headers/semantics under `fr`, `de`, `ja`.

#### `LEG-1` — Legal Documents Omit Memory Collage Storage, Gallery Write Permissions & OS Sharing
- **Category:** Legal & Privacy Consistency
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `legal/` & `meowoirs_flutter/assets/legal/` (`PRIVACY_POLICY.txt`, `DATA_DELETION_POLICY.txt`, `GDPR_PRIVACY_NOTICE.txt`, `KVKK_AYDINLATMA_METNI_TR.txt`, `TERMS_OF_SERVICE.txt`)
- **Exact Location:** `PRIVACY_POLICY.txt:29-42,55-66,84`; `DATA_DELETION_POLICY.txt:17-18`; `GDPR_PRIVACY_NOTICE.txt:42-46`; `KVKK_AYDINLATMA_METNI_TR.txt:25,48-58,94`; `TERMS_OF_SERVICE.txt:75`
- **Evidence:** Policy claims iOS only requests photo access when selecting images, omits `NSPhotoLibraryAddUsageDescription` / Android API ≤28 write, omits `FileProvider` external sharing, omits the `collages` DB table & `collages/` files, and still refers to Memory Collage as "upcoming" while `MeowoirsFeatureRegistry` unlocks it now for Premium.
- **Reproduction Conditions:** Compare published legal text with live permissions/features in v0.1.8+15.
- **User Impact:** Material mismatch between privacy disclosures / Play Data Safety / App Store Privacy labels and actual behavior.
- **Technical Explanation:** Legal v1.2 text predated full Phase 3.1/Advanced Collage permission & storage wiring.
- **Recommended Fix:** Update legal documents (plus website `/privacy`, `/terms`, `/gdpr`, `/kvkk` & store disclosures, bumping `currentLegalVersion` if needed post-review).
- **Regression Risk:** Low (ensure `legal/` == `assets/legal/` sync + consent version bump test).
- **Verification Method:** Automated hash parity test + human legal/store-listing review before publication.

#### `UX-1` — Disabled `MeowoirsPrimaryButton` Text Renders White-on-Cream (`1.16:1` Contrast)
- **Category:** UI/UX / Accessibility
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `lib/widgets/meowoirs_button.dart`
- **Exact Location:** `meowoirs_button.dart:48-51, 61-66`; `meowoirs_colors.dart:20,107`
- **Evidence:** Button sets `disabledForegroundColor: colors.textTertiary`, but child `Text` forces `color: Colors.white` over `#F3EAE1` cream (`1.16:1` contrast).
- **Reproduction Conditions:** View `LegalConsentGateScreen` in Light Mode before checking both mandatory boxes.
- **User Impact:** Primary CTA label is nearly invisible in disabled state.
- **Technical Explanation:** Explicit `TextStyle.color` overrides `ElevatedButton`'s `WidgetStateProperty` foreground color.
- **Recommended Fix:** Remove explicit `color: Colors.white` from child `Text` (let `ElevatedButton` theme resolve enabled vs disabled colors).
- **Regression Risk:** Low.
- **Verification Method:** Widget/contrast check in Light & Dark modes when `onPressed == null`.

#### `UX-2` — Widespread WCAG 2.1 AA Contrast Failures on CTAs, DatePicker & Tertiary Text
- **Category:** UI/UX / Accessibility
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `lib/core/theme/meowoirs_colors.dart`, `lib/core/theme/meowoirs_theme.dart`, `lib/features/memories/add_memory_screen.dart`
- **Exact Location:** `meowoirs_colors.dart:10,11,23,39,99-149`; `meowoirs_theme.dart:48-51`; `add_memory_screen.dart:143-144`
- **Evidence:** White on `kOrangePrimary` = `2.98:1`; white on Dark `kDarkOrangePrimary` = `2.46:1`; `DatePicker` `onPrimary: colors.textPrimary` = `2.17:1` Dark / `2.84:1` Light; `kTextTertiary` on `kCream` = `2.40:1`; white on `kSage` = `2.70:1`.
- **Reproduction Conditions:** Any primary button, `DatePicker` in Add Memory, or caption/link in Light or Dark mode.
- **User Impact:** Poor readability outdoors and fails WCAG 2.1 AA (`>= 4.5:1`).
- **Technical Explanation:** Light theme enforces white text over warm light orange/sage tokens, and `MeowoirsPrimaryButton` ignores Dark `colorScheme.onPrimary` (`#321408`).
- **Recommended Fix:** Respect `colorScheme.onPrimary` on dark orange; darken Light orange/sage CTA tokens or switch ink to high-contrast espresso `#2D1B12`; fix `DatePicker` `onPrimary`.
- **Regression Risk:** Low-Medium (visual palette adjustment across screens).
- **Verification Method:** Programmatic WCAG luminance contrast ratio test across all `MeowoirsColors` pairs.

#### `UX-3` — `AddCatScreen` & `AddMemoryScreen` Miss Unsaved-Draft Guard, Swallow Picker Errors & Have `<48dp` Target
- **Category:** UI/UX / Data Protection & Accessibility
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `lib/features/cats/add_cat_screen.dart`, `lib/features/memories/add_memory_screen.dart`
- **Exact Location:** `add_cat_screen.dart:73-82,128-130,291`; `add_memory_screen.dart:69-78,120-122,263-287`
- **Evidence:** No `PopScope` confirmation when dirty; empty `catch (_) {}` around photo picker; `add_memory_screen.dart:266` lacks `keyboardDismissBehavior: onDrag` and uses `40x40` back button (`< 48dp`).
- **Reproduction Conditions:** Type a long memory note, accidentally swipe back or tap back; or reject photo permission.
- **User Impact:** Silent loss of unsaved memories/cat profiles; silent confusion when photo picking fails.
- **Technical Explanation:** Draft guard implemented in `CollageScreen` was not applied to `AddCat` / `AddMemory`.
- **Recommended Fix:** Add dirty tracking + `PopScope` discard dialog, localized picker error SnackBar, `ScrollViewKeyboardDismissBehavior.onDrag`, and `>=48x48dp` back target.
- **Regression Risk:** Low.
- **Verification Method:** Widget tests for back-press confirm dialog & SnackBar on simulated `PlatformException`.

#### `IOS-1` — Missing `CFBundleLocalizations` & Localized `knownRegions` for 10 Languages on iOS
- **Category:** iOS Release / Localization
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `ios/Runner/Info.plist`, `ios/Runner.xcodeproj/project.pbxproj`
- **Exact Location:** `Info.plist:1-87`; `project.pbxproj:197-200`
- **Evidence:** `Info.plist` omits `CFBundleLocalizations`; `project.pbxproj` sets `knownRegions = (en, Base);`.
- **Reproduction Conditions:** Install iOS app on Turkish/German/Japanese iPhone or inspect App Store Connect metadata.
- **User Impact:** App Store Connect lists English only; native iOS photo picker, share sheet, StoreKit pay sheet, and permission alerts stay English.
- **Technical Explanation:** iOS reads bundle-level localization keys independently of Flutter's ARB bundles.
- **Recommended Fix:** Add `<key>CFBundleLocalizations</key>` with all 10 codes + `InfoPlist.strings` permission translations.
- **Regression Risk:** Low.
- **Verification Method:** `Info.plist` key check + iOS simulator verification in non-English system locale.

#### `IOS-2` — Missing `ios/Podfile.lock` & CocoaPods vs SwiftPM Config Mismatch
- **Category:** iOS Release / Build Reproducibility
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `ios/Podfile`, `ios/Podfile.lock` (absent), `ios/Flutter/Generated.xcconfig`
- **Exact Location:** `ios/Podfile:1-48`; `Generated.xcconfig:4`
- **Evidence:** No `ios/Podfile.lock` exists in Git; `Generated.xcconfig` points to SwiftPM `FlutterFramework` while `Podfile` drives CocoaPods (`codemagic.yaml` uses `pod install --repo-update`).
- **Reproduction Conditions:** Run iOS CI builds over time or when upstream Firebase/AdMob/RevenueCat pods release minor/major updates.
- **User Impact:** Non-reproducible pod resolution and risk of sudden iOS CI build failures without code changes.
- **Technical Explanation:** Without a lockfile, CocoaPods resolves latest compatible semvers on every clean CI runner.
- **Recommended Fix:** Run clean macOS `pod install`, verify `Flutter`/`Xcode` build, and commit `ios/Podfile.lock` (or explicitly standardize SwiftPM vs CocoaPods).
- **Regression Risk:** Low.
- **Verification Method:** Clean CI archive with `pod install` (removing `--repo-update` once locked).

#### `CI-1` — Workflow Drift in `codemagic.yaml` (`flutter: stable`, Analyzer Flags, Missing `--config-only`)
- **Category:** CI/CD Reliability
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `codemagic.yaml`
- **Exact Location:** `codemagic.yaml:26,70-71,157-165` vs `:209,253-254` & `:315,353-354,379-384`
- **Evidence:** Secondary workflows (`meowoirs-android-internal`, `meowoirs-ios-simulator-preview`) still use `flutter: stable` (vs `3.50.1`), strict `dart analyze`/`flutter analyze`, and simulator preview skips `--config-only` before `pod install`.
- **Reproduction Conditions:** Trigger `meowoirs-ios-simulator-preview` or `meowoirs-android-internal` in Codemagic.
- **User Impact:** Secondary workflows fail CI or build against unintended Flutter SDK versions.
- **Technical Explanation:** Fixes `07140e2` & `472cbc5` updated only `meowoirs-ios-release`.
- **Recommended Fix:** Align Flutter version (`3.50.1`), analyzer behavior (resolve warnings cleanly), and iOS pod prep across workflows (or retire `meowoirs-android-internal` if local-only).
- **Regression Risk:** Low.
- **Verification Method:** Trigger all active workflows in Codemagic and verify green runs.

#### `TST-1` — Zero On-Device `integration_test/` Coverage
- **Category:** Automated Testing
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `meowoirs_flutter/integration_test/` (absent)
- **Exact Location:** Repository root of `meowoirs_flutter/`
- **Evidence:** Only host VM unit/widget tests exist across `75` files; zero `integration_test/` suites.
- **Reproduction Conditions:** Relying on `flutter test` before Release AAB/IPA generation.
- **User Impact:** Platform-specific release blockers (`WorkDatabase` R8 crash, Android 11+ share failure, native permissions/MethodChannels, SQLite loading) go undetected until real device crash reports.
- **Technical Explanation:** Host VM tests mock platform channels and never exercise compiled Android/iOS binaries.
- **Recommended Fix:** Create `integration_test/smoke_test.dart` covering startup, consent → Home → CRUD → Collage open/save/share MethodChannel handoff.
- **Regression Risk:** None (additive test suite).
- **Verification Method:** Run `flutter test integration_test` on CI/emulator in profile/release configuration.

#### `TST-2` — Non-Awaited Async `expect(..., returnsNormally)` & Tautology in `crashlytics_service_test.dart`
- **Category:** Automated Testing / Privacy Assurance
- **Severity:** **P1 — High** (`CONFIRMED`)
- **Affected File/Module:** `test/services/crashlytics_service_test.dart`
- **Exact Location:** `test/services/crashlytics_service_test.dart:9-50`
- **Evidence:** Lines `10-13, 23-30, 34-40` pass `() async => await ...` to `returnsNormally` without `await expectLater(..., completes)`; line `19` checks `expect(true, isTrue)`.
- **Reproduction Conditions:** Running `flutter test test/services/crashlytics_service_test.dart`.
- **User Impact:** Async exceptions inside those tested `CrashlyticsService` calls would fail *after* the test returns or go unasserted, creating false privacy confidence.
- **Technical Explanation:** Synchronous `returnsNormally` returns as soon as the `Future` object is created, ignoring async rejections.
- **Recommended Fix:** Switch to `await expectLater(..., completes)` and assert actual service state and sanitized output.
- **Regression Risk:** Low (may surface hidden async bugs if any exist in legacy assertions).
- **Verification Method:** Run updated `crashlytics_service_test.dart` and verify failure when injecting an async throw.

---

## 22. Suspected Findings (Not Yet Proven Runtime Failures)

1. **`PERM-1b` (P2 — SUSPECTED):** Android 10 (API 29) Gallery Save `SecurityException` Risk — `AndroidManifest.xml:6-8` sets `WRITE_EXTERNAL_STORAGE` `maxSdkVersion="28"`, whereas `gal 3.0.1` (`GalPlugin.java:55,212-221`) sets `USE_EXTERNAL_STORAGE = Build.VERSION.SDK_INT <= 29` and uses legacy `DATA` column on API 29. *Needs API 29 emulator/device test.*
2. **`UX-7` (P3 — SUSPECTED):** Small-Screen (`320dp`) & Large `textScaler` (`>=1.5x`) Overflow Risks — `OnboardingPage2:356` unwrapped footer `Row`, `CatPreviewCard` fixed `SizedBox(height: 140)`, `CollageLockedPreview` fixed `SizedBox(height: 118)`, and fixed `height: 48` buttons under up to `2.2x` FR/DE/IT/PL text expansions.
3. **Physical Xiaomi 14T HyperOS / MIUI Behaviors (SUSPECTED / UNVERIFIED):** MIUI/HyperOS custom battery/autostart, Photo Picker backport behavior, MediaStore gallery save latency, `CollageScreen` native gallery picker + multi-MP HEIC/JPEG export under device thermal/RAM pressure, real Play Billing purchases, UMP EEA consent prompt, and live AdMob ads have **not** been tested on physical Xiaomi 14T.
4. **iOS Simulator/Device Runtime & Xcode Privacy Report (UNVERIFIED):** No macOS Xcode archive, CocoaPods resolution, StoreKit sandbox flow, or Apple aggregated Privacy Report has been executed.

---

## 23. Missing Test Coverage

1. **`integration_test/` end-to-end suite:** Cold-start release launch, MethodChannel `collage_share` on Android/iOS, SQLite `.so` loading, and permission flows.
2. **Real `RevenueCatClient` adapter mapping** (`lib/services/purchases/revenuecat_client.dart` has 0 test imports).
3. **`CollageCanvas` & 5 `lib/collage/editors/*` panels:** Gesture/slider Undo/Redo (`beginHistoryBatch`/`commitHistoryBatch`), Text Outline `>0`, shape layers, blend modes, export **without** selection chrome.
4. **Chained Drift Migration (`v1 → v2 → v3`) with populated rows** + `DB-4` (`updateCollage` preserving `sourceMemoryIds`) + corrupt SQLite DB recovery test.
5. **Localization runtime/UI checks:** Verifying `AppLocalizations` covers all `lib/collage/**` widgets + multi-locale (`de`, `fr`, `pl`, `ja`) layout tests at `320dp` width and `1.5x` `textScaler` + contrast verification for `MeowoirsColors`.
6. **Large-image export & permission denial UX tests:** Multi-9-photo 4K JPEG/HEIC export peak memory and permanent permission denial recovery.

---

## 24. Prioritized Remediation Roadmap *(Plan Only — Not Executed)*

### PHASE 0 — Critical Startup & Release Blockers
1. **Fix Collage PNG Export Selection Chrome Leak (`COL-1`)**
   - *Priority:* P0 | *Complexity:* Low | *Files:* `lib/collage/widgets/collage_editor.dart`, `collage_canvas.dart` | *Deps:* None | *Risk:* Low | *Tests:* Export PNG pixel assertion test with selected layer | *Acceptance:* Exported PNG has zero selection borders, handles, or placeholder prompts.
2. **Add iOS Pre-Consent AdMob & Plumb `Info.plist` Safety (`ADS-1` / `FB-1`)**
   - *Priority:* P0 | *Complexity:* Low | *Files:* `ios/Runner/Info.plist`, `ios/Flutter/*.xcconfig`, `codemagic.yaml` | *Deps:* None | *Risk:* Low | *Tests:* Codemagic archive + Xcode iOS check | *Acceptance:* `GADDelayAppMeasurementInit=true` & valid `GADApplicationIdentifier` set cleanly without breaking local Debug builds or pre-consent isolation.
3. **Commit Pending `proguard-rules.pro` Fix & Verify on Physical Xiaomi 14T**
   - *Priority:* P0 | *Complexity:* Low | *Files:* `android/app/proguard-rules.pro`, `android_release_r8_test.dart` | *Deps:* User commit approval & Xiaomi 14T device | *Risk:* Low | *Tests:* `seeds.txt`/`mapping.txt` R8 assertion + physical Xiaomi 14T cold start | *Acceptance:* Zero `InitializationProvider`/`WorkDatabase` crashes on physical Xiaomi 14T.

### PHASE 1 — Data Integrity & Core App Stability
1. **Fix `TextStyle` Outline Crash (`COL-4`) & Broken Collage Undo/Redo (`COL-2`)** — *P1, Medium; Files:* `collage_canvas.dart`, `collage_controller.dart`, `editors/*`; *Risk:* Medium (gesture behavior); *Tests:* Widget gesture/slider/outline tests.
2. **Fix Android 11+ Collage Share & Temp Race (`COL-3`) + Native Path Allowlist (`SEC-2`)** — *P1, Low-Medium; Files:* `MainActivity.kt`, `AppDelegate.swift`, `AndroidManifest.xml`, `collage_share_service.dart`; *Risk:* Low; *Tests:* Native unit/instrumentation share check.
3. **Fix `CollageRepository.updateCollage` `sourceMemoryIds` Wipe (`DB-4`), Session Photo Cleanup (`DB-1`), & Startup Orphan Sweep (`DB-2`)** — *P2, Medium; Files:* `collage_repository.dart`, `collage_screen.dart`, `drift_meowoirs_repository.dart`; *Tests:* Repository transaction + session discard tests.
4. **Fix `CollageDetailScreen` `build()` Future & `editorStateJson` Preview (`ARCH-3`) + Stale Export Clear (`COL-7`) + iOS Container Relocation (`DB-3`)** — *P1/P2, Medium; Files:* `collage_screen.dart`, `collage_canvas.dart`, `collage_export_service.dart`, `local_photo_storage.dart`.
5. **Fix `AddCat`/`AddMemory` `PopScope` Draft Guard (`UX-3`) & `AddMemoryViewModel` Async Safety (`ARCH-7`)** — *P1/P2, Low; Files:* `add_cat_screen.dart`, `add_memory_screen.dart`, `add_memory_view_model.dart`.
6. **Add SQLite WAL/FK/Busy Pragmas, Corrupt-DB Recovery, Chained Migration Test (`DB-5`) & Remove EOL `sqlite3_flutter_libs` (`AND-6`)** — *P3, Medium; Files:* `meowoirs_database.dart`, `pubspec.yaml`.

### PHASE 2 — RevenueCat, AdMob & Privacy Compliance
1. **Update Legal v1.2 Disclosures for Memory Collage, Gallery Permissions & OS Share (`LEG-1`, `LEG-2`)** — *P1, Low (code) + Legal Review; Files:* `legal/*.txt`, `assets/legal/*.txt`, website legal pages, `legal_consent_gate_screen.dart`, `onboarding_page_4.dart`; *Deps:* Legal approval & consent version decision.
2. **Fix RevenueCat `REV-1` (Parallel Error Race), `REV-2` (Paywall Init Retry), `REV-4` (Offline Expiry Cap), `REV-3` & `REV-6` (Fail-Closed Services)** — *P2, Medium; Files:* `revenuecat_service.dart`, `revenuecat_models.dart`, `premium_paywall_screen.dart`, `collage_export_service.dart`, `collage_repository.dart`.
3. **Fix AdMob UMP In-Session Retry (`ADS-2`), Settings Privacy Options Entry (`ADS-3`), GoRouter Redirect Order (`ARCH-4`), & Default Entitlement (`ADS-4`)** — *P2, Low-Medium; Files:* `ad_manager.dart`, `settings_screen.dart`, `legal_consent_gate_screen.dart`, `onboarding_provider.dart`.

### PHASE 3 — Advanced Collage Editor Reliability & Performance
1. **Enforce `1440px` Export Cap, Single-Pass Branding & `ui.Picture.dispose()` (`COL-5` / `ARCH-8`)** — *P1, Medium; Files:* `collage_screen.dart`, `collage_exporter.dart`, `collage_branding_renderer.dart`, `collage_export_service.dart`.
2. **Replace 60–120Hz `jsonEncode` Dirty Check with Revision Counter (`ARCH-5`) + Preview Branding Indicator (`COL-6`) + Legacy 6-Photo Migration (`COL-8`) + Font Bundling (`COL-10`)** — *P2, Medium; Files:* `collage_controller.dart`, `collage_editor.dart`, `collage_canvas.dart`, `pubspec.yaml`.
3. **Prune Dead Legacy Collage Editor, Duplicate Exporter & 20 Unused Providers (`ARCH-11`)** — *P3, Medium; Files:* `collage_screen.dart`, `providers/`, `route_ui_policy.dart`.
4. **Set Official `CollageReleaseConfig.collageReleaseTimestampUtcIso` When Approved (`COL-9`)** — *P2, Trivial; Files:* `collage_release_config.dart`, `coming_soon_screen.dart` (`UX-5`).

### PHASE 4 — UI/UX, Localization & Accessibility
1. **Localize All 94 Collage Editor Strings (`LOC-2`), Onboarding Quote (`LOC-1`), Cat/Fallback Strings (`LOC-3`), & Remaining ARB Keys (`LOC-4`, `LOC-5`)** — *P1, High effort (10 languages); Files:* `app_*.arb`, `lib/collage/**`, `onboarding_page_2.dart`, `cat_detail_screen.dart`, `memories_screen.dart`, `settings_screen.dart`.
2. **Fix WCAG 2.1 AA Button, CTA & DatePicker Contrast (`UX-1`, `UX-2`)** — *P1, Medium; Files:* `meowoirs_button.dart`, `meowoirs_colors.dart`, `add_memory_screen.dart`.
3. **Redesign 7-Tab Collage Bar & Keyboard Layout + Darkroom Dialogs (`UX-4`), Virtualize `MemoriesScreen` (`ARCH-6`), Fix `ProfileScreen`/`MemoryDetail` States (`UX-6`), & Verify `320dp`/1.5x Scales (`UX-7`)** — *P2, Medium; Files:* `collage_editor.dart`, `memories_screen.dart`, `profile_screen.dart`, `memory_detail_screen.dart`.

### PHASE 5 — Performance, Security & CI/CD Hardening
1. **Secret Hygiene & GCP Key Restriction (`SEC-1`)** — *P1, Low; Files:* `.gitignore`, GCP Console, external vault for keystore.
2. **Enable `--obfuscate --split-debug-info` (`SEC-3`), Disallow Android 8.x Cleartext (`SEC-4`), Upgrade `work-runtime`/`room` & Strip Unused Amazon IAP (`SEC-5` / `AND-3`)** — *P2, Medium; Files:* `AndroidManifest.xml`, `build.gradle.kts`, `codemagic.yaml`, photo widgets.
3. **Android 15/16 Edge-to-Edge (`AND-2`), `MemoriesScreen` Async File Check (`ARCH-6`), & Non-Blocking Post-Frame Firebase Init (`ARCH-9`)** — *P2, Medium; Files:* `MainActivity.kt`, `meowoirs_theme.dart`, `main.dart`.
4. **Fix `crashlytics_service_test.dart` (`TST-2`), Clean Source-Scan Tests (`TST-3`), Add `integration_test/` (`TST-1`), & Cover Untested Modules (`TST-4`)** — *P1/P2, Medium-High; Files:* `test/**`, `integration_test/`.

### PHASE 6 — Final Android & iOS Release Validation
1. **iOS Localizations (`IOS-1`), `Podfile.lock` (`IOS-2`), `PrivacyInfo.xcprivacy` + `LSApplicationQueriesSchemes` (`SEC-6`), Signing & Crashlytics dSYM (`IOS-3`, `IOS-4`), and Codemagic Workflow Sync (`CI-1`, `CI-2`)** — *P1/P2, Medium (requires macOS runner)*.
2. **Real Hardware QA Gate:** Execute physical **Xiaomi 14T** (Android 14/15/16) + Android API 29 gallery test + **iPhone** TestFlight build verifying cold start, Play Billing/StoreKit sandbox, UMP EEA, AdMob, Crashlytics, and full Collage pick/edit/export/share cycle.

---

## 25. Final Release Recommendation

- **Google Play Production:** **NO-GO.** Shipping with `COL-1` (P0: yellow selection border baked into exported PNGs), `COL-4` (P1: crash on Text Outline), `COL-2` (P1: broken Undo), `COL-3` (P1: Android 11+ Share broken), `LOC-1`/`LOC-2` (P1: Turkish quote & unlocalized Collage editor), `LEG-1` (P1: legal disclosures mismatch), and `UX-1`/`UX-2` (P1: accessibility contrast) will cause immediate 1-star reviews, failed features, and Play policy/Data Safety risk.
- **Apple App Store / TestFlight:** **NO-GO.** Blocked by `ADS-1 / FB-1` (P0/P1: missing `GADApplicationIdentifier` & `GADDelayAppMeasurementInit`), `IOS-1` (P1: no `CFBundleLocalizations`), `IOS-2` (P1: no `Podfile.lock`), `SEC-6` (`PrivacyInfo.xcprivacy` & `LSApplicationQueriesSchemes`), and zero macOS build verification.
- **Android Private Internal Testing (Xiaomi 14T Crash Verification Only):** **CONDITIONAL GO** — acceptable *solely* for developer/internal smoke-testing on your physical Xiaomi 14T to confirm that the applied `proguard-rules.pro` fix resolves the `WorkDatabase_Impl` cold-start crash in hardware, **not** for external tester distribution until Phase 0–2 defects (`COL-1..5`, `LEG-1`, `UX-1..3`, `LOC-1..2`) are fixed.
