# MEOWOIRS – PHASE 2: DATABASE INTEGRITY, DRIFT MIGRATIONS, PHOTO STORAGE & DATA LOSS PREVENTION REPORT

- **Project:** MEOWOIRS (`com.limanex.meowoirs`)
- **Flutter Project Directory:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\meowoirs_flutter`
- **Repository Root:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs` (`https://github.com/azura-38/meowoirs`)
- **Active Branch:** `feature/integrate-advanced-collage-editor`
- **Base HEAD Commit:** `07140e2f304e26a2d39a94fc45adeea6dcd2f8b3`
- **Target Version:** `0.1.8+15`
- **Database Schema Version:** `3` (`MeowoirsDatabase.schemaVersion => 3`)
- **Report Date:** 15 December 2026

---

## 1. Executive Summary & Overall Verdict

Phase 2 hardened MEOWOIRS' local-first Drift/SQLite persistence layer, Advanced Collage state serialization, and filesystem media management against data loss, partial-write corruption, orphaned storage growth, cross-table reference gaps, concurrency races, and iOS sandbox container UUID relocation.

| Verification Gate | Status | Evidence Summary |
|---|---|---|
| **Git & Branch Safety** | **PASS** | Active branch `feature/integrate-advanced-collage-editor`, HEAD `07140e2f304e26a2d39a94fc45adeea6dcd2f8b3`, `stash@{0}` intact; 0 commits, 0 pushes, 0 resets |
| **Formatting (`dart format`)** | **PASS** | All 13 modified/new Phase 2 Dart files formatted cleanly |
| **Static Analysis (`flutter analyze`)** | **PASS** | `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test`: `247 issues found` (**0 errors**, **0 warnings**; all 247 are Flutter 3.47 `deprecated_member_use` `info` notices) |
| **Phase 2 Database Integrity Suite** | **PASS** | `test/database/phase2_database_integrity_test.dart`: **13 / 13 passed** |
| **Full Flutter Test Suite** | **PASS** | `flutter test --no-pub --reporter=compact`: **1086 / 1086 passed**, 0 failed, 0 skipped |
| **Signed Android Release AAB (`0.1.8+15`)** | **PASS** | `88,619,197` bytes (`84.5 MB`), `jarsigner`: `jar verified.`, Limanex cert valid until `2051-08-29`, SHA-256 identical before & after universal APK packaging |
| **R8 Full Mode & Merged Manifest** | **PASS** | `WorkDatabase_Impl.<init>()` kept (`seeds.txt` lines 595/9880, `configuration.txt` lines 119-121); `versionCode="15"`, `versionName="0.1.8"`, `allowBackup="false"`, `dataExtractionRules="@xml/data_extraction_rules"`, Firebase collection defaults `false`, `FirebaseInitProvider` absent |
| **Emulator Cold-Restart Persistence (`Medium_Phone_API_36.1`)** | **PASS** | Clean install on API 36 -> Legal v1.2 accepted -> `Phase2Cat` + `Phase2MemoryNote` created -> `am force-stop com.limanex.meowoirs` -> cold relaunch (`RELAUNCH_PID=6709`) -> both records persisted in UI; **0** `SQLITE_BUSY`/`SQLITE_CORRUPT`/`WorkDatabase`/`FATAL EXCEPTION` hits across 65,673 Logcat lines |
| **Live Emulator Interactive `CollageEditor` Export** | **BLOCKED / NOT VERIFIED** | Tapping `Collage` card hit `uiautomator dump` root-node bridge timeout (`ERROR: null root node returned by UiTestAutomationBridge`) and interactive `CollageEditor` stays behind Release entitlement lock without Play Billing; covered in Flutter widget/repository tests |
| **iOS Native Runtime / Hardware Photo Picker** | **NOT VERIFIED** | Windows host environment; path relocation & canvas resolution verified cross-platform in automated tests |

**Phase 2 Release Readiness:** **PASS** for Local Storage, Schema v3 Migrations, Crash-Safe Photo Handling, Signed Android Release AAB (`0.1.8+15`), and Android Emulator Persistence. Live Play Billing Collage Editor & iOS hardware builds remain subject to store/macOS validation.

---

## 2. Pre/Post Phase 2 Git Safety & Inventory

No commits, pushes, stashes, resets, cleanups, or branch checkouts were performed.

| Check | Before Phase 2 | After Phase 2 |
|---|---|---|
| **Branch** | `feature/integrate-advanced-collage-editor` | `feature/integrate-advanced-collage-editor` |
| **HEAD** | `07140e2f304e26a2d39a94fc45adeea6dcd2f8b3` | `07140e2f304e26a2d39a94fc45adeea6dcd2f8b3` |
| **Protected Stash** | `stash@{0}: On main: MEOWOIRS pre-iOS sync backup` | `stash@{0}: On main: MEOWOIRS pre-iOS sync backup` |
| **`git status --short` Entries** | 99 status lines (`MODIFIED=78`, `UNTRACKED=19` prior to new files; snapshot header lines brought total to 104 lines) | 101 status lines (`STAGED=0`, `MODIFIED=80`, `UNTRACKED=21`) |
| **Net New Git Status Entries** | — | +2 modified (`drift_meowoirs_repository.dart`, `local_photo_storage.dart`), +2 untracked (`lib/services/storage/`, `test/database/phase2_database_integrity_test.dart`) plus updates to already-dirty Phase 1 files |

---

## 3. Drift Schema v3 & Migration Audit

Schema version remains locked at **`3`** (`meowoirs_flutter/lib/data/database/meowoirs_database.dart`):

| Table | Columns | Purpose |
|---|---|---|
| **`cats`** | `id` (PK), `name`, `type`, `photo_uri` (nullable), `note` (nullable), `created_at` | Cat profiles (Home / Street) |
| **`memories`** | `id` (PK), `cat_id`, `cat_name`, `note`, `photo_uri` (nullable), `cat_mood` (nullable), `user_mood` (nullable), `created_at` | Memory journal entries |
| **`collages`** | `id` (PK), `template_id`, `source_photo_uris_json`, `source_memory_ids_json`, `include_text_overlay`, `preset_quote`, `custom_caption`, `cat_id` (nullable), `cat_name` (nullable), `memory_date_iso` (nullable), `include_app_branding`, `exported_file_path` (nullable), `editor_state_json` (nullable), `created_at`, `updated_at` | Saved & exported Collage projects + serialized Advanced Editor JSON state |

**Migration Hardening (`onUpgrade`):**
- Schema `v1 -> v3`: Checks `_tableExists('collages')` before calling `m.createTable(collagesTable)` and `_columnExists('collages', 'editor_state_json')` before adding `editor_state_json`.
- Schema `v2 -> v3`: Checks `_columnExists('collages', 'editor_state_json')` before executing `m.addColumn(collagesTable, collagesTable.editorStateJson)`.
- Re-running `onUpgrade(Migrator(db), 1, 3)` on an already-upgraded v3 database is **idempotent** (no `table collages already exists` or `duplicate column name: editor_state_json` failures).

---

## 4. SQLite Connection Configuration, Pragmas, WAL & Indexing

In `beforeOpen` (`meowoirs_flutter/lib/data/database/meowoirs_database.dart`):
1. `PRAGMA busy_timeout = 5000;` — prevents immediate `SQLITE_BUSY` failures under overlapping read/write tasks.
2. `PRAGMA journal_mode = WAL;` — enables crash-safe Write-Ahead Logging and concurrent readers/writers on file-backed SQLite.
3. `PRAGMA synchronous = NORMAL;` — standard durable WAL balance pairing safe durability with mobile flash performance.
4. **All 6 Verified Indexes Created Idempotently (`CREATE INDEX IF NOT EXISTS`):**
   - `idx_memories_cat_id` ON `memories (cat_id)`
   - `idx_memories_created_at` ON `memories (created_at DESC)`
   - `idx_memories_cat_created_at` ON `memories (cat_id, created_at DESC)` *(added in Phase 2 for cat-detail sorted timelines)*
   - `idx_cats_created_at` ON `cats (created_at DESC)`
   - `idx_collages_updated_at` ON `collages (updated_at DESC)`
   - `idx_collages_cat_id` ON `collages (cat_id)`

Verified via live SQLite `sqlite_master` and `PRAGMA` queries on disk-backed DB in `phase2_database_integrity_test.dart`.

---

## 5. Atomic Photo Storage & Lifecycle (`LocalPhotoStorage`)

File: `meowoirs_flutter/lib/services/photo_picker/local_photo_storage.dart`
- **Atomic Copy-Then-Rename:** `persistPickedPhoto` validates source existence and rejects empty (`lengthSync() <= 0`) sources without creating artifacts inside `<docsDir>/meowoirs_photos/`. Valid picks are copied first to `<photosDir>/.tmp_<fileId>.part` and atomically moved via `File.rename(...)` into `<photosDir>/<fileId><ext>`. A `finally` block cleans up any `.tmp_*.part` if copy or rename fails.
- **Original Gallery Preservation:** Original user gallery/picker files are never deleted or mutated.
- **Relocated Sandbox Resolution:** Added `managedPhotoBasename(...)` and `pathsReferToSamePhoto(...)` so paths matching `<old-iOS-container>/Documents/meowoirs_photos/<file>` and `<currentDocs>/meowoirs_photos/<file>` are treated as equivalent without breaking older records.
- **Synchronous UI Resolution:** `LocalPhotoStorage.resolveExistingFileSync(path)` checks direct existence first and falls back to `cachedDocumentsDir` (`warmUpDocumentsDirectory()` called during startup in `main.dart`) under `meowoirs_photos/`.

---

## 6. Cross-Table & Editor-State Photo Reference Protection

- **`CollageProject.extractEditorStatePhotoUris(String? editorStateJson)` & `allReferencedPhotoUris`** (`meowoirs_flutter/lib/data/models/collage_project.dart`):
  Defensively decodes `editorStateJson` and extracts every non-empty `PhotoLayer` (`imageUri`) and `BackgroundLayer` (`imagePath`, even when `BackgroundLayer.kind` is temporarily switched to `solid`/`gradient`/`pattern`).
- **`CollageDao.getAllSourcePhotoUris()`** (`meowoirs_flutter/lib/data/database/daos/collage_dao.dart`):
  Queries both `source_photo_uris_json` AND `editor_state_json`, merging both lists into the canonical protected URI set.
- **`DriftMeowoirsRepository.isPhotoUriReferenced` & `CollageRepository.isPhotoUriReferencedAcrossApp`**:
  Check all Cats (`photo_uri`), Memories (`photo_uri`), Collages (`source_photo_uris_json`, `editor_state_json`, `exported_file_path`) using `LocalPhotoStorage.pathsReferToSamePhoto(...)` with `docsDir`, failing closed (`true` = do not delete) if any DAO lookup throws.
- **`CollageScreen._collectSourceMedia`**:
  Collects `BackgroundLayer.imagePath` regardless of active `BackgroundKind`, ensuring a temporarily hidden background image stays referenced until actually removed.

---

## 7. Unified Orphan Media Detection & Cleanup Service (`LocalMediaOrphanService`)

File: `meowoirs_flutter/lib/services/storage/local_media_orphan_service.dart`
- **Strict Directory Scoping:** Scans ONLY `<docsDir>/meowoirs_photos/` and `<docsDir>/collages/`. External paths and user gallery directories are never scanned or touched.
- **Fail-Closed Reference Inventory:** Collects all Cat, Memory, Collage (`sourcePhotoUrisJson`, `editorStateJson`), and Collage export paths before touching disk. If any DAO query or directory resolution fails, immediately aborts (`abortedOnError: true`, `deletedCount: 0`).
- **Age Grace Window & Staging Protection:** Defaults to `dryRun: true` and `minAge: const Duration(minutes: 10)`. Skips newly created files within the grace window (`skippedTooYoungCount`), tracks active recent `.tmp_*.part` staging files separately (`skippedStagingCount`), and safely reclaims stale abandoned `.tmp_*.part` leftovers past the grace window.
- **`CollageRepository.cleanupOrphanedExportedFiles` Hardening:** Supports `dryRun`, `minAge` (defaulting to `Duration.zero` for explicit immediate sweeps after crash/export), and `nowProvider`, matching canonical + direct paths cleanly.

---

## 8. Collage State Schema Versioning, Bounds Clamping & Corrupt Recovery

Files:
- `meowoirs_flutter/lib/collage/core/collage_types.dart`
- `meowoirs_flutter/lib/collage/models/collage_layer.dart`
- `meowoirs_flutter/lib/collage/models/collage_state.dart`

Key improvements:
- **Explicit Schema Version:** Added `CollageState.currentSchemaVersion = 1` and `'schemaVersion'` in `CollageState.toJson()`.
- **Non-Destructive `CollageState.tryDeserialize(String? raw)`:** Returns `CollageStateLoadResult(state, wasRecovered, skippedCorruptLayers, isCorrupt)`. Valid layers remain intact while non-Map or fatally malformed individual layer entries are skipped cleanly (`wasRecovered = true`, `skippedCorruptLayers > 0`) without altering SQLite rows. Totally invalid JSON returns `state: null, isCorrupt: true`.
- **Safe Parsing & Bounds Clamping (`CollageJsonParser`):** Protects `CornerRadii.fromJson`, `PhotoAdjustments.fromJson`, `CropInsets.fromJson`, `BorderConfig.fromJson`, `BackgroundLayer.fromJson`, `PhotoLayer.fromJson`, `TextLayer.fromJson`, `StickerLayer.fromJson`, and `ShapeLayer.fromJson` against `NaN`, `Infinity`, out-of-range values, wrong JSON types, and missing IDs (assigning deterministic fallback IDs).

---

## 9. Concurrency Serialization & Atomic Rollback Guarantees

File: `meowoirs_flutter/lib/data/repositories/collage_repository.dart`
- **Per-ID Mutex Serialization (`_runSerialized`):** `createCollage`, `updateCollage`, and `deleteCollage` serialize concurrent mutations targeting the same collage ID, eliminating out-of-order read-modify-write races.
- **Transactional Boundaries & Post-Commit Cleanup:** Temporary picker photos inside `sourcePhotoUris` and `editorStateJson` are persisted to `meowoirs_photos/` *before* entering `attachedDatabase.transaction(...)`. Old unreferenced photos/exports are deleted *only after* the SQLite transaction commits.
- **Failed Write Rollback Safety:** Verified in `phase2_database_integrity_test.dart` (`_FailingUpdateCollageDao`): when SQLite update throws inside a transaction, the previous collage row and previous disk photo survive intact, and `LocalDatabaseException` is surfaced with sanitized diagnostics (`CrashlyticsService.instance.recordNonFatal` without leaking user paths or text) while preserving domain exceptions (`CollageAccessDeniedException`, `CollageNotFoundException`, `ArgumentError`).

---

## 10. Collage UI Load & Recovery Integration (`CollageScreen` & `CollageCanvas`)

- **`CollageCanvas`** (`meowoirs_flutter/lib/collage/canvas/collage_canvas.dart`): Resolves `PhotoLayer.imageUri` and `BackgroundLayer.imagePath` via `LocalPhotoStorage.resolveExistingFileSync(...)` so relocated iOS sandbox container paths render properly instead of showing broken-image fallbacks.
- **`CollageScreen._loadSavedProject`** (`meowoirs_flutter/lib/features/collage/collage_screen.dart`): Catches DB read errors instead of leaving `_advancedController == null`, initializes an empty fallback controller, and schedules a localized post-frame snackbar (`AppLocalizations.of(context).errorGenericOperation`).
- **`CollageScreen._buildControllerForProject`**: Uses `CollageState.tryDeserialize(rawJson)`. If partially recovered or corrupt, surfaces a non-destructive snackbar notice without overwriting the SQLite row and falls back cleanly to `sourcePhotoUris` + `templateId` when needed.
- **`CollageScreen._collectSourceMedia`**: Retains `BackgroundLayer.imagePath` regardless of `BackgroundKind`.

---

## 11. Android vs iOS Backup, Restore & Container Relocation Analysis

| Aspect | Android (`android/`) | iOS (`ios/`) |
|---|---|---|
| **Auto-Backup / Device Transfer Policy** | `android:allowBackup="false"`, `android:fullBackupContent="false"`, and `android:dataExtractionRules="@xml/data_extraction_rules"` excluding `root`, `file`, `database`, `sharedpref`, `external` | `Info.plist` omits custom backup-exclusion overrides; SQLite + `meowoirs_photos/` + `collages/` reside under `getApplicationDocumentsDirectory()` (eligible for OS app container restore/iTunes/iCloud device backup per iOS default) |
| **Container UUID Relocation on App Update / Restore** | Android app internal data dir (`/data/user/0/com.limanex.meowoirs/app_flutter/`) remains path-stable across updates | iOS changes `/var/mobile/Containers/Data/Application/<UUID>/Documents/...` on app reinstall/restore. Phase 2 handles this across **rendering** (`LocalPhotoStorage.resolveExistingFileSync`), **orphan protection** (`LocalPhotoStorage.pathsReferToSamePhoto`), and **cleanup** (`LocalMediaOrphanService` basename matching inside `meowoirs_photos/`). |
| **Diagnostics & Photo Permissions** | Verified clean in Release merged manifest (`FirebaseInitProvider` absent, `FileProvider` scoped) | `NSPhotoLibraryUsageDescription` & `NSPhotoLibraryAddUsageDescription` present in `Info.plist`; `FirebaseDataCollectionDefaultEnabled=false`, `FirebaseCrashlyticsCollectionEnabled=false`, `GADDelayAppMeasurementInit=true` verified |

---

## 12. Local Storage Footprint Estimate (100 Memories, 300 Photos, 50 Collages)

Estimated local storage footprint on device (assuming local SQLite UTF-8 rows + compressed mobile JPEG/PNG photo copies in `meowoirs_photos/` and high-res PNG exports in `collages/`):

| Data Category | Assumption / Unit Size | Estimated Footprint |
|---|---|---|
| **100 Memory + Cat SQLite Rows** | ~1 KB avg row metadata + 6 B-tree indexes + WAL headroom | **~0.25 MB – 0.5 MB** |
| **300 Copied Photos (`meowoirs_photos/`)** | ~1.5 MB – 3.5 MB typical phone JPEG/HEIC per photo (no duplicate copy when reused from existing Memories) | **~450 MB – 1,050 MB** *(shared references do not duplicate files)* |
| **50 Collage SQLite Rows (`editor_state_json`)** | ~4 KB – 15 KB per `CollageState` JSON (no inline raw image blobs stored in JSON) | **~0.25 MB – 0.75 MB** |
| **50 Exported Collage PNGs (`collages/`)** | ~2.5 MB – 6.0 MB per PNG at export resolution | **~125 MB – 300 MB** |
| **Total Typical Footprint** | — | **~575 MB – 1.35 GB** *(strictly bounded by user photo resolution and orphan cleanup)* |

Note: Reused memory photos inside collages do not duplicate files in `meowoirs_photos/`; reference-counting ensures shared files stay on disk until the final Cat, Memory, or Collage reference is deleted.

---

## 13. Detailed Phase 2 Findings, Severity & Remediation Table

| ID | Severity | Finding | Root Cause Before Fix | Remediation & Evidence |
|---|---|---|---|---|
| **P2-01** | **High** | Photos referenced only in `editorStateJson` (`PhotoLayer.imageUri` or `BackgroundLayer.imagePath`) were omitted from DB reference checks | `CollageDao.getAllSourcePhotoUris()` parsed only `source_photo_uris_json`; `CollageScreen._collectSourceMedia` skipped `BackgroundLayer.imagePath` unless `kind == image` | Added `CollageProject.extractEditorStatePhotoUris`, updated `CollageDao.getAllSourcePhotoUris()`, updated `CollageRepository._ensurePersistedEditorStateJson` & `CollageScreen._collectSourceMedia`; covered in `phase2_database_integrity_test.dart` |
| **P2-02** | **High** | iOS container UUID path relocation could fail reference equality and orphan/canvas resolution | Strict string normalization in `DriftMeowoirsRepository.isPhotoUriReferenced` / `CollageRepository.isPhotoUriReferencedAcrossApp`, plus raw `File(...)` in `CollageCanvas` | Added `LocalPhotoStorage.managedPhotoBasename` & `pathsReferToSamePhoto`, integrated across repositories & `CollageCanvas`; covered in unit + widget tests |
| **P2-03** | **High** | Concurrent `updateCollage` / `deleteCollage` or partial DB failures lacked per-ID locking and transactional boundaries | Async awaits between file persistence and DAO writes ran unlocked without `attachedDatabase.transaction(...)` | Added `_runSerialized(collageId, ...)`, pre-transaction photo copy, atomic `transaction(...)`, post-commit unreferenced cleanup, and `LocalDatabaseException` wrapping |
| **P2-04** | **Medium** | Single corrupt layer or `NaN`/out-of-range numeric value in `editorStateJson` broke whole collage deserialization | Unchecked `num.toDouble()` casts, missing `schemaVersion`, throwing layer loop, and uncaught DB error in `_loadSavedProject` | Added `CollageJsonParser`, `CollageState.currentSchemaVersion = 1`, `CollageState.tryDeserialize`, and `CollageScreen` non-destructive fallback + localized snackbar |
| **P2-05** | **Medium** | Non-atomic `persistPickedPhoto` write and lack of unified safe orphan sweep | Direct destination write risked partial files on crash; no unified cross-table scanner across `meowoirs_photos/` + `collages/` | Added `.tmp_<id>.part` + `rename` + `finally` cleanup + 0-byte guard + `LocalMediaOrphanService` (fail-closed DAO guard, `dryRun`, 10m age grace window) |
| **P2-06** | **Low** | Missing WAL/busy_timeout tuning and composite `(cat_id, created_at DESC)` index | Default journal/timeout settings and separate single-column indexes | Enabled `PRAGMA busy_timeout = 5000`, `WAL`, `NORMAL`, idempotent `v1/v2->v3` guards, and `idx_memories_cat_created_at` |

---

## 14. Complete Modified & Added File Inventory

Phase 2 touched **12** files under `lib/` and added **1** comprehensive test file under `test/`:

| Status | File Path | Line Count | Role |
|---|---|---|---|
| `M` | `lib/data/database/meowoirs_database.dart` | 107 | WAL, `busy_timeout=5000`, `synchronous=NORMAL`, idempotent `onUpgrade`, 6 indexes |
| `M` | `lib/data/database/daos/collage_dao.dart` | 184 | Extracts photo URIs from both `sourcePhotoUrisJson` and `editorStateJson` |
| `M` | `lib/data/models/collage_project.dart` | 379 | `extractEditorStatePhotoUris`, `allReferencedPhotoUris` |
| `M` | `lib/data/repositories/drift_meowoirs_repository.dart` | 315 | `pathsReferToSamePhoto` cross-reference resolution |
| `M` | `lib/data/repositories/collage_repository.dart` | 766 | `_runSerialized`, atomic transactions, editor-state persistence, sanitized errors, `cleanupOrphanedExportedFiles` hardening |
| `M` | `lib/services/photo_picker/local_photo_storage.dart` | 456 | Atomic `.tmp_*.part` copy + rename, 0-byte check, `managedPhotoBasename`, `pathsReferToSamePhoto` |
| `??` | `lib/services/storage/local_media_orphan_service.dart` | 288 | Unified fail-closed orphan scan/clean service |
| `??` | `lib/collage/core/collage_types.dart` | 477 | `CollageJsonParser` bounds & `NaN`/`Infinity` sanitization |
| `??` | `lib/collage/models/collage_layer.dart` | 882 | Fault-tolerant layer `fromJson` factories & fallback IDs |
| `??` | `lib/collage/models/collage_state.dart` | 243 | `currentSchemaVersion = 1`, `CollageStateLoadResult`, `tryDeserialize` |
| `??` | `lib/collage/canvas/collage_canvas.dart` | 1197 | `LocalPhotoStorage.resolveExistingFileSync` for photo & background layers |
| `M` | `lib/features/collage/collage_screen.dart` | 1767 | DB load `try/catch` + snackbar, `tryDeserialize` integration, retain background image refs |
| `??` | `test/database/phase2_database_integrity_test.dart` | 1033 | 13 comprehensive Phase 2 database, migration, recovery, orphan & concurrency tests |

---

## 15. Automated Test Results

- **New Phase 2 Suite:** `flutter test --no-pub test/database/phase2_database_integrity_test.dart`
  - Result: **13 / 13 passed** (`0` failed, `0` skipped).
  - Covers: Schema v3 WAL/`busy_timeout=5000`/6 indexes, `v1 -> v3` multi-row upgrade, `v2 -> v3` empty + populated upgrade + idempotent re-upgrade, full all-layer Collage cold DB restart fidelity (`schemaVersion == 1`), partial & total corrupt JSON recovery, `NaN`/out-of-bounds numeric clamping, `CollageCanvas` widget rendering with relocated iOS paths, JPEG/PNG/HEIC atomic copy + 0-byte/missing rejection, cross-table + `editorStateJson` + hidden `BackgroundLayer` reference protection, simulated SQLite transaction rollback safety, `LocalMediaOrphanService` (`dryRun`, `10m` grace window, active `.tmp_*.part` staging skip, fail-closed DAO abort, external gallery exclusion), and concurrent `updateCollage`/`deleteCollage` file-backed DB serialization.
- **Full Test Suite:** `flutter test --no-pub --reporter=compact`
  - Result: **`+1086: All tests passed!`** (`0` failed, `0` skipped, run in `2m 07s` after all final code edits).

---

## 16. Static Analysis & Formatting Verification

- **Formatter:** `dart format` ran on all 13 Phase 2 modified/new Dart files (exit `0`).
- **Analyzer:** `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test`
  - Result: `247 issues found. (ran in 4.5s)` — exit code `0`.
  - Breakdown verified via output search: **0 `error -` entries**, **0 `warning -` entries**; all 247 diagnostics are Flutter 3.47 `deprecated_member_use` `info` notices.

---

## 17. Signed Android Release AAB, Signing Certificate, R8 & Merged Manifest Verification

- **Build Command:** `flutter build appbundle --release --no-pub "--dart-define=REVENUECAT_ANDROID_API_KEY=<redacted>"` (`444.3s`, exit `0`; key verified `goog_` prefix, never logged).
- **AAB Output:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\meowoirs_flutter\build\app\outputs\bundle\release\app-release.aab`
- **File Size:** `88,619,197` bytes (`84.5 MB`)
- **AAB SHA-256 (before & after universal APK packaging):**
  `053B1B4BF34BE7132B9FEDFD2C29793CFC7AC123EEF2AE1D627ADD57BD7C48B0` *(identical)*
- **Universal Release APK:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\meowoirs_flutter\build\app\outputs\apk_from_bundle\release\app-release-universal.apk` (`87,013,345` bytes, `BUILD SUCCESSFUL in 5m 25s`)
- **Signing Verification (`jarsigner -verify`):** `jar verified.`
- **Certificate (`keytool -printcert -jarfile`):**
  - `Owner` / `Issuer`: `C=TR, ST=Kayseri, L=Kayseri, O=Limanex, OU=Limanex, CN=Limanex`
  - `Valid from`: `Fri Sep 04 23:06:27 GMT+03:00 2026 until: Tue Aug 29 23:06:27 GMT+03:00 2051`
  - `SHA256`: `D1:7F:35:B6:54:F5:69:8C:CE:F3:BF:A3:6C:BE:1D:8D:31:BB:7B:38:FA:DB:EC:74:F4:F1:3B:DF:A6:CE:64:C1`
- **R8 Full Mode Verification (`build\app\outputs\mapping\release\`):**
  - `seeds.txt`: Explicitly preserves `androidx.work.impl.WorkDatabase_Impl` (line 595) and `androidx.work.impl.WorkDatabase_Impl: WorkDatabase_Impl()` (line 9880).
  - `configuration.txt`: Contains `-keep class * extends androidx.room.RoomDatabase { <init>(); }` (lines 119–121).
  - `usage.txt`: `WorkDatabase_Impl.<init>()` is NOT listed as stripped.
- **Merged Manifest Verification (`build\app\intermediates\merged_manifest\release\processReleaseMainManifest\AndroidManifest.xml`):**
  - `android:versionCode="15"`, `android:versionName="0.1.8"`
  - `android:allowBackup="false"`, `android:fullBackupContent="false"`, `android:dataExtractionRules="@xml/data_extraction_rules"`
  - `firebase_data_collection_default_enabled="false"`, `firebase_crashlytics_collection_enabled="false"`
  - `FirebaseInitProvider` absent (removed).

---

## 18. Android Emulator Cold-Restart Persistence & Collage Runtime Verification (`Medium_Phone_API_36.1`)

- **AVD:** `Medium_Phone_API_36.1` (`API=36`, wiped clean with `4.9G` free on `/data/user/0`), booted headless with `-gpu swiftshader_indirect`.
- **Clean Install & Startup (`PASS`):** Installed `app-release-universal.apk` (`Success`); cold launch `com.limanex.meowoirs/.MainActivity` (`LaunchState: COLD`, `TotalTime: 7848ms`, `APP_PID=2502`).
- **Legal v1.2 Gate (`PASS`):** Verified `Legal Version 1.2 · Effective 9 December 2026`, unchecked default optional diagnostics checkbox (`checked=false`), accepted Privacy Policy + Terms of Service, tapped `Start Meowoirs →` into Home screen.
- **Data Creation & Persistence Across Force-Stop (`PASS`):**
  1. Created Cat `Phase2Cat` (`Home Cat`) -> verified visible on Cats tab (`Touching your life: 1 cat`).
  2. Created Memory `Phase2MemoryNote` (`Calm`, linked to `Phase2Cat`) -> verified `Phase2Cat, Home Cat. 1 memory.` on UI before stopping.
  3. Executed `adb shell am force-stop com.limanex.meowoirs` (`AFTER_FORCE_STOP_PID=` confirmed terminated).
  4. Cold-relaunched `com.limanex.meowoirs/.MainActivity` (`LaunchState: COLD`, `TotalTime: 7796ms`, `RELAUNCH_PID=6709`).
  5. Verified via `uiautomator dump` on Home screen: `Your Cats: 1 cat story` (`Phase2Cat Home Cat`) and `Recent Memories` (`Phase2Cat`, `“Phase2MemoryNote”`, `Calm`, `15 December 2026`) rendered intact.
- **Collage Card Navigation (`BLOCKED / NOT VERIFIED` for live interactive editor):**
  - Tapped Home `Collage` card (`[42,231][1038,449]`); no crash logged in Logcat, while `uiautomator dump --compressed` returned `ERROR: null root node returned by UiTestAutomationBridge` before clean emulator shutdown (`adb emu kill`), and without Play Store billing the Release build gates live editing/export behind entitlement checks. Interactive `CollageEditor` save/export persistence is instead verified in Flutter widget/repository automated tests (`collage_ui_closure_test.dart`, `collage_canvas_and_export_test.dart`, `phase2_database_integrity_test.dart`).
- **Logcat Audit (`PASS`):** Captured all `65,673` lines (`p2_logcat.txt`):
  - `0` occurrences of `WorkDatabase_Impl`, `InitializationProvider`, `SQLITE_BUSY`, `SQLITE_CORRUPT`, or `FATAL EXCEPTION` (only Android system `MobileNetworkDatabase` log matched substring `WorkDatabase` case-insensitively).
  - Clean `adb emu kill` shutdown confirmed (`adb devices` empty).

---

## 19. Preserved Protected Invariants

Verified unchanged across all Phase 2 changes:
- Legal Version `'1.2'` & Effective Date `'9 December 2026'` (`lib/core/config/app_config.dart`, assets/legal, UI gate).
- Application version `0.1.8+15` (`pubspec.yaml`).
- Database `schemaVersion => 3` (`meowoirs_database.dart`).
- WorkManager ProGuard rule (`-keep class * extends androidx.room.RoomDatabase { <init>(); }`).
- RevenueCat entitlement config, product pricing, AdMob fail-closed gating, and Firebase/Crashlytics consent gating.
- Phase 0 & Phase 1 Collage UI/export/cleanup fixes.

---

## 20. Known Limitations & Honest Blockers

1. **iOS Runtime & Cloud Build (`NOT VERIFIED`):** Running on Windows prevents executing Xcode builds, iOS TestFlight, or testing physical iOS OS container UUID upgrades end-to-end; all iOS container path resolution logic is verified in automated Dart/Flutter unit & widget tests, and `Info.plist` was audited statically.
2. **Physical Device Play Billing & Live `CollageEditor` Export (`BLOCKED / NOT VERIFIED` on emulator):** Testing actual RevenueCat live entitlement unlocks and multi-photo device gallery picking on Play Store internal track requires physical device + Play Store internal testing track.
3. **`LocalMediaOrphanService` Scheduled Invocation (`NOT WIRED TO AUTOMATIC BACKGROUND WORKER`):** The safe service (`dryRun: true` default, `10m` window, fail-closed DAO checks) is implemented, exported, and tested (`phase2_database_integrity_test.dart`), while background scheduling / automatic startup invocation can be evaluated or kept manual/diagnostic per release risk preference.

---

## 21. Phase 3 Readiness

Phase 2 local-first database integrity, Drift migrations, atomic photo storage, cross-table + JSON reference protection, corrupt recovery, R8/WorkManager startup safety, and cold-restart persistence on Android 16 (API 36) are verified and solid. No database schema migration (`v3`) blocker or data-loss regression remains before proceeding to Phase 3.
