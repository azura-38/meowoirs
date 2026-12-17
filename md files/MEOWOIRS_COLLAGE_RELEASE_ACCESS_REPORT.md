# MEOWOIRS — Collage Feature & Release-Based Access System Report

**Branch:** `recovery/pre-ios-sync-merge`  
**App Version:** `0.1.8` (`versionCode = 13`, unchanged)  
**Official Release Timestamp (`COLLAGE_RELEASE_TIMESTAMP_UTC`):** `null` (**UNSET / INACTIVE** — awaits explicit project-owner approval before Release build)

---

## 1. Root Cause of Missing Collage Button

1. **Profile entry point was hidden by entitlement state:**  
   In `meowoirs_flutter/lib/features/collage/widgets/profile_collage_card.dart`, `ProfileCollageEntrySection` switched on `premiumEntitlementStateProvider` and returned `const SizedBox.shrink()` for `PremiumEntitlementState.premium`, `PremiumEntitlementState.unknown`, and `PremiumEntitlementState.error`. As soon as a user became Premium (or while entitlement was `unknown`/`error`), the only in-app Collage entry point completely vanished.
2. **Home screen had no Collage entry point:**  
   `meowoirs_flutter/lib/features/home/home_screen.dart` (`HomeGreetingHeader`) rendered only the `Meowoirs` heading and tagline without any permanent navigation action to `/collage`.
3. **Previous `EarlyAccessEngine` locked Premium when launch date was `null`:**  
   In `meowoirs_flutter/lib/domain/early_access/early_access_engine.dart`, when `launchDateUtc == null` or `isActivatedInRelease == false`, `EarlyAccessEngine` returned `FeatureAvailabilityStatus.comingSoon` (`isUnlocked: false`) for **all** entitlement states including active `PremiumEntitlementState.premium`.

---

## 2. Files Changed & Created

### Modified Source Files
- `meowoirs_flutter/lib/domain/early_access/early_access.dart` — exports `collage_release_config.dart`
- `meowoirs_flutter/lib/domain/early_access/feature_access_metadata.dart` — adds `earlyAccessDuration`, `allowPremiumBeforeReleaseCountdown`, exact UTC timestamp normalization, and `FeatureAccessEvaluation` fields (`countdownDays`, `countdownHours`, `countdownMinutes`, `isCountdownActive`, `freeUnlockDateLocal`)
- `meowoirs_flutter/lib/domain/early_access/feature_registry.dart` — wires `MeowoirsFeatureRegistry` to `CollageReleaseConfig` (`90 days + 12 hours` duration, permanent `FeatureVisibilityStatus.visible` for Collage, and unbuilt roadmap items kept inactive)
- `meowoirs_flutter/lib/domain/early_access/early_access_engine.dart` — separates implemented Collage release gating (`allowPremiumBeforeReleaseCountdown`) from unbuilt roadmap items; unlocks immediately for active `premium`, keeps countdown inactive when unset, unlocks for all after `90d + 12h`, and fails closed on `unknown`/`loading`/`error`
- `meowoirs_flutter/lib/services/collage/collage_export_service.dart` — enforces `CollageBrandingPolicy`, picks a random corner per export, composites branding pixels before atomic PNG write/validation, and records `brandingApplied` / `brandingCorner`
- `meowoirs_flutter/lib/data/providers/collage_providers.dart` — adds `collageBrandingRandomProvider`, `collageBrandingRendererProvider`, `collagePremiumBrandingPreferenceProvider`, and wires them into `collageExportServiceProvider`
- `meowoirs_flutter/lib/data/repositories/preferences_repository.dart` — persists `collage_branding_enabled` (`bool`, default `false` = `Hide branding`) independently of subscription lifecycle
- `meowoirs_flutter/lib/data/providers/database_provider.dart` — adds `collageBrandingEnabledStreamProvider`
- `meowoirs_flutter/lib/features/home/home_screen.dart` — adds permanent `Key('home_collage_entry_button')` beside the `Meowoirs` heading in `HomeGreetingHeader` across all states and view modes
- `meowoirs_flutter/lib/features/collage/widgets/profile_collage_card.dart` — keeps `ProfileCollageEntrySection` / `ProfileCollageCard` visible for all entitlement states while restricting the countdown footer to confirmed `free` users
- `meowoirs_flutter/lib/features/collage/widgets/collage_canvas_preview.dart` — supports corner-aligned MEOWOIRS logo + wordmark preview rendering
- `meowoirs_flutter/lib/features/collage/collage_screen.dart` — integrates `CollageLockedPreview` when `!access.canCreateNew`, restricts post-unlock Free banner to non-Premium accounts, exposes Premium `Branding on Collage` toggle (`collage_editor_branding_switch`), and enforces branding policy during PNG export
- `meowoirs_flutter/lib/features/settings/settings_screen.dart` — adds `Collage` -> `Branding on Collage` setting (`settings_collage_branding_row`) for Premium users (`Hide branding` default / `Show branding`) and upgrade prompt for Free users
- `meowoirs_flutter/lib/core/localization/app_{en,tr,de,es,fr,it,ja,nl,pl,pt}.arb` & generated `app_localizations*.dart` — adds 17 localized keys across all 10 languages

### New Source Files
- `meowoirs_flutter/lib/domain/early_access/collage_release_config.dart` — centralized `CollageReleaseConfig` (`collageReleaseTimestampUtcIso`, `collageAccessDuration`)
- `meowoirs_flutter/lib/services/collage/collage_branding_renderer.dart` — `CollageBrandingCorner`, `CollageBrandingPolicy`, and `CollageBrandingRenderer` (renders bundled MEOWOIRS logo + `'MEOWOIRS'` wordmark directly onto PNG image bytes)
- `meowoirs_flutter/lib/features/collage/widgets/collage_locked_preview.dart` — Free preview experience with large days/hours/minutes countdown, local timezone display, interactive 9-template preview browser, bundled sample cat collages, and Premium CTA

### Modified & New Test Files
- `meowoirs_flutter/test/domain/early_access/early_access_domain_test.dart`
- `meowoirs_flutter/test/collage/profile_collage_integration_test.dart`
- `meowoirs_flutter/test/collage/collage_audit_hardening_test.dart`
- `meowoirs_flutter/test/collage/collage_ui_closure_test.dart`
- `meowoirs_flutter/test/collage/collage_release_access_and_branding_test.dart` (new comprehensive 25-case unit/widget/pixel suite)

---

## 3. New Collage Navigation

- **Home Screen (`HomeScreen` / `HomeGreetingHeader`):**  
  Added an always-visible Collage pill button (`Key('home_collage_entry_button')`) beside the `Meowoirs` heading in both Empty State A and Content States B/C. Clicking navigates directly to `/collage` (via `GoRouter.push('/collage')` with `Navigator.push` fallback). Visibility is never gated on `isPremiumProvider` or `premiumEntitlementStateProvider`.
- **Profile Screen (`ProfileCollageEntrySection`):**  
  Keeps `ProfileCollageCard` (`Key('profile_collage_entry_card')`) visible across all 5 `PremiumEntitlementState` values (`free`, `premium`, `loading`, `unknown`, `error`), showing the countdown/pending footer strictly to `free` users and hiding the countdown for `premium` and unresolved states.

---

## 4. Official Release Timestamp & Countdown Calculation

- **Centralized Config (`CollageReleaseConfig`):**
  - `collageReleaseTimestampUtcIso = null` (`COLLAGE_RELEASE_TIMESTAMP_UTC`) — intentionally **UNSET / INACTIVE** until explicit project-owner approval.
  - `collageAccessDuration = Duration(days: 90, hours: 12)` (`COLLAGE_ACCESS_DURATION`).
  - `collageUnlockTimestampUtc` computes `releaseTimestampUtc.toUtc().add(collageAccessDuration)` (`COLLAGE_UNLOCK_TIMESTAMP_UTC`), returning `null` while unset.
- **Precision & Display:**
  - `EarlyAccessFeatureMetadata.normalizedLaunchDateUtc` preserves full `.toUtc()` timestamp precision without stripping hours/minutes.
  - All eligibility and countdown calculations run strictly in UTC via injectable `UtcClock` (`earlyAccessClockProvider` / `EarlyAccessEngine`).
  - UI converts `freeUnlockDateUtc` to local timezone via `.toLocal()` strictly for user-facing display (`collageLocalUnlockDateLabel`).

---

## 5. Anti-Reset & Trusted Time Validation Status

- **Anti-Reset Implementation:**
  - No countdown start timestamp is ever created on app install, onboarding completion, cat/memory creation, Collage opening, or Premium purchase.
  - No mutable countdown timestamp is stored in `SharedPreferences` or SQLite (`MeowoirsDatabase`), so app uninstall/reinstall, clearing data/cache, switching local profiles, app updates, backup restores, and device timezone changes cannot reset or extend the countdown.
- **Trusted Time Validation Status:**
  - **Audited existing dependencies & infrastructure:** MEOWOIRS is strictly offline-first with no backend API (`pubspec.yaml` contains only local Drift SQLite, `shared_preferences`, `purchases_flutter`, `google_mobile_ads`, `firebase_core`, and `firebase_crashlytics`).
  - **Decision:** No paid backend or mandatory account system was introduced. Countdown comparisons use `DateTime.now().toUtc()` against the immutable compile-time UTC constants (`CollageReleaseConfig`).
  - **Honest Limitation:** Because there is no trusted UTC time server in the existing architecture, changing the device system clock manually in OS settings can affect the displayed client-side countdown or local unlock evaluation.

---

## 6. Free & Premium Access Behavior

- **Free User Before Unlock:**
  - **Timestamp unset:** Sees `collage_coming_soon_card` explaining the public countdown has not started yet, zero countdown digits/timers, Premium upgrade CTA (`'/premium'`), and interactive 9-template preview mode with bundled cat examples. Photo selection, Save, Export PNG, Share, and Save to Gallery are omitted, and repository/export APIs fail closed.
  - **Timestamp active inside `90d + 12h`:** Sees `COLLAGE UNLOCKS IN` with large Days / Hours / Minutes tiles, local unlock date/time, explanation copy, 9-template preview browser with bundled examples, and Premium upgrade CTA. Creation/export/download controls remain blocked.
- **Free User After `90d + 12h`:**
  - Automatically unlocks full template selection, photo picking, editing, saving, PNG export, sharing, and gallery saving without manual user action.
  - Displays `collage_free_unlocked_banner` noting Free access with mandatory MEOWOIRS branding on exports.
- **Premium User (`RevenueCat` entitlement `premium`):**
  - Unlocks Collage immediately both before release-countdown activation and inside the `90d + 12h` window, hiding all countdowns and locked preview UI.
  - Responds live to RevenueCat entitlement refresh, restore purchases, offline/error fail-closed states, and subscription expiration while preserving saved SQLite collages, PNG exports, and the user's saved Premium branding preference.

---

## 7. Branding Implementation (Free & Premium)

- **Pixel-Level PNG Watermarking (`CollageBrandingRenderer`):**
  - Draws a warm dark-brown pill with an orange accent border, the bundled MEOWOIRS app icon (`assets/images/app_icon.png`, with crisp vector paw fallback if unavailable), and bold `'MEOWOIRS'` wordmark text directly onto the exported PNG raster image via `ui.PictureRecorder` + `Canvas` and `TextPainter` before PNG re-encoding and validation.
  - Randomly picks one of four corners (`topLeft`, `topRight`, `bottomLeft`, `bottomRight`) via `CollageBrandingPolicy.pickRandomCorner(_random)` on every branded export, keeping badge dimensions scaled to image edges (`<= 42%` width, `<= 24%` height with clean corner margin) to avoid covering central photo subjects.
- **Free Enforcement:** `CollageBrandingPolicy.shouldIncludeBranding(...)` and `CollageExportService.resolveEffectiveBranding(...)` force branding `true` for all non-Premium users; Free users cannot disable branding in either `SettingsScreen` or `CollageScreen`.
- **Premium `Branding on Collage` Setting:** Persisted in `SharedPreferences` (`collage_branding_enabled`, defaulting to `false` = `Hide branding`). Editable from both `SettingsScreen` (`Collage` section) and `CollageScreen` editor (`SwitchListTile`). If Premium expires, Free branding rules take effect immediately without deleting the saved preference; restoring Premium restores the user's prior choice.

---

## 8. Localization Changes (All 10 Languages)

Added 17 new localized keys (`collageUnlocksInTitle`, `collageCountdownDaysLabel`, `collageCountdownHoursLabel`, `collageCountdownMinutesLabel`, `collageCountdownInactiveNotice`, `collageLocalUnlockDateLabel`, `collagePreviewExamplesTitle`, `collagePreviewExamplesSubtitle`, `collagePreviewModeBadge`, `collageAccessUnlockedTitle`, `collageFreeAccessInfo`, `collageBrandingSettingTitle`, `collageBrandingShow`, `collageBrandingHide`, `collageBrandingPremiumDesc`, `collageBrandingFreeLockedDesc`, `settingsCollageSectionTitle`) across all 10 ARB files (`en`, `tr`, `de`, `es`, `fr`, `it`, `ja`, `nl`, `pl`, `pt`), regenerated `AppLocalizations`, and verified `untranslated_messages.json == {}`.

---

## 9. Verification Results

Executed after final code edit (with local HTTP proxy env vars cleared in PowerShell):
- `flutter gen-l10n` → **PASS** (exit code `0`, `untranslated_messages.json` = `{}`)
- `dart analyze lib test` → **PASS** (`No issues found!`, exit code `0`)
- `flutter analyze --no-pub lib test` → **PASS** (`No issues found!`, exit code `0`)
- `flutter test --no-pub` → **PASS** (**1047 passed, 0 failed**, exit code `0`)

New and updated automated coverage includes:
- Release timestamp unset vs activated, exact `90d + 12h` UTC boundary (`-1s` locked, `+0s` unlocked), UTC-to-local display, anti-reset across fresh prefs/DB wipe/updates/timezones
- RevenueCat purchase, refresh, restore, expiration, fail-closed `unknown`/`loading`/`error`, and read-only archive preservation
- Permanent `HomeScreen` button visibility across all 5 entitlement states and navigation to `/collage`
- Decoded RGBA pixel-level verification confirming all 4 random corners (`topLeft`, `topRight`, `bottomLeft`, `bottomRight`) render visible branding into exported PNGs (both fallback and bundled `app_icon.png`), while Premium `Hide branding` leaves 0 pixel differences
- Responsive dark/light theme checks at `360x800`, `375x667`, `393x852`, and `834x1194`
- 10-language ARB completeness check

---

## 10. Remaining Limitations

1. **Client-Side System Clock:** Without a backend UTC time endpoint, client-side countdown evaluation relies on `DateTime.now().toUtc()`. Changing the OS device clock manually can advance or delay the locally evaluated countdown.
2. **Countdown Not Activated Yet:** `CollageReleaseConfig.collageReleaseTimestampUtcIso` remains `null`. Once you approve the Release timestamp, setting that constant to an explicit ISO-8601 UTC string (e.g., `'2026-12-20T12:00:00Z'`) activates the 90-day + 12-hour public countdown across both Android and iOS builds.
3. **Physical Device / Runner Verification Pending:** Automated tests verify UI, domain, SQLite, RevenueCat mocks, and RGBA PNG pixel output in headless Flutter test; on-device Android/iOS visual spot-checks and physical store receipt tests remain part of release testing.
