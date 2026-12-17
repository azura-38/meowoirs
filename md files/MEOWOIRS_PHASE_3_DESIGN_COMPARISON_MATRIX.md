# MEOWOIRS Phase 3 — Design-to-Code Comparison Matrix

**Source:** AI Studio React reference (`onboarding-reference/`) vs Flutter implementation (`meowoirs_flutter/`)
**Date:** 2026-12-16
**Flutter version:** 3.41.0 (Dart 3.11.0 — SDK constraint ^3.14.0 not satisfiable in this env)
**Rating scale:** PASS = matches design intent | PARTIAL = partially matches | FAIL = does not match

---

## Design Token Comparison

| Token | AI Studio (React) | Flutter | Rating |
|-------|-------------------|---------|--------|
| Primary | `#2D241E` (dark chocolate) | `kDarkBrown #FF594A42` | PARTIAL — different hue (more red, less chocolate) |
| Surface / Background | `#FDFCF8` (warm cream) | `kCream #FFFFF9F2` | PARTIAL — close but #FFF9F2 is more yellow |
| Secondary | `#C05C3A` (orange/peach) | `kOrangePrimary #FFE8753D` | FAIL — #E8753D is much brighter/more orange than #C05C3A |
| Tertiary / Accent | `#8A9A5B` (sage) | `kSage #FF79A88B` | PARTIAL — close value, Flutter variant slightly greener |
| Headline font | EB Garamond (serif) | Flutter system default | FAIL — serif vs sans-serif |
| Body font | Plus Jakarta Sans (sans-serif) | Flutter system default | FAIL — custom font not embedded |
| Spacing scale | 4px base (4, 8, 12, 16, 20, 24, 32, 40, 48, 64) | Custom `meowoirs_spacing.dart` | PARTIAL — need to verify alignment |
| Border radius | 8px, 12px, 16px, 24px | `meowoirs_shapes.dart` | PARTIAL — need to verify alignment |

**Summary:** Color palette is directionally similar but not token-accurate. Typography is completely different (system fonts vs EB Garamond / Plus Jakarta Sans). This is a FAIL for visual parity with AI Studio designs.

---

## Screen-by-Screen Comparison

### 1. Home Screen

| Element | AI Studio Design | Flutter Implementation | Rating |
|---------|-----------------|----------------------|--------|
| Layout | Centered hero with cat illustration, CTA buttons | ListView with header, stats, cat cards, memory timeline | PARTIAL — different structure |
| Colors | Dark chocolate primary, warm cream surface | Cream bg, orange/sage accents | PARTIAL |
| Typography | EB Garamond headlines, Plus Jakarta Sans body | System fonts | FAIL |
| CTA buttons | Primary/secondary with specific styling | MeowoirsPrimaryButton/SecondaryButton | PARTIAL |
| Empty state | Illustrated empty state | `_CompletelyEmptyStoryCard` with icons | PARTIAL |
| Legal consent | 4-step onboarding, legal on step 4 | `LegalConsentGateScreen` separate gate | PARTIAL — separate flow, not integrated into onboarding |

### 2. Cats Screen

| Element | AI Studio Design | Flutter Implementation | Rating |
|---------|-----------------|----------------------|--------|
| Cat grid | Photo grid with cat names | Horizontal ListView + CatPreviewCard | PARTIAL |
| Cat cards | Rounded image, name overlay, action buttons | `CatPreviewCard` / `CatCard` | PARTIAL |
| Add cat FAB | Floating action button | MeowoirsFAB | PASS |
| Cat detail | Photo, name, story, memories | `cat_detail_screen.dart` | PARTIAL |

### 3. Memories Screen

| Element | AI Studio Design | Flutter Implementation | Rating |
|---------|-----------------|----------------------|--------|
| Memory list | Card-based timeline | `MemoryCard` in ListView | PARTIAL |
| Memory detail | Full photo, date, notes | `memory_detail_screen.dart` | PARTIAL |
| Add memory | Photo picker + text | `add_memory_screen.dart` | PARTIAL |
| Empty state | Illustrated | Empty state card | PARTIAL |

### 4. Memory Detail Screen

| Element | AI Studio Design | Flutter Implementation | Rating |
|---------|-----------------|----------------------|--------|
| Full-screen photo | Hero image | Photo display | PARTIAL |
| Date & notes | Below photo | Date formatted, notes text | PARTIAL |
| Actions | Edit, delete, share | Action buttons | PARTIAL |

### 5. Add Memory Screen

| Element | AI Studio Design | Flutter Implementation | Rating |
|---------|-----------------|----------------------|--------|
| Photo picker | Gallery/camera | `local_photo_storage.dart` | PARTIAL |
| Text input | Notes field | TextFormField | PARTIAL |
| Date picker | Calendar | Date picker | PARTIAL |
| Save button | Primary CTA | MeowoirsPrimaryButton | PARTIAL |

### 6. Profile Screen

| Element | AI Studio Design | Flutter Implementation | Rating |
|---------|-----------------|----------------------|--------|
| Profile header | Avatar, name, stats | `profile_avatars.dart` | PARTIAL |
| Collage gallery | Grid of collages | `profile_collage_card.dart` | PARTIAL |
| Settings | Theme, language, legal | `settings_screen.dart` | PARTIAL |
| Coming soon | Placeholder | `coming_soon_screen.dart` | PARTIAL |

### 7. Premium Paywall Screen

| Element | AI Studio Design | Flutter Implementation | Rating |
|---------|-----------------|----------------------|--------|
| Offering cards | Tier cards (monthly/yearly/lifetime) | `premium_package_helper.dart` | PARTIAL |
| Pricing | $4.99/mo, $13.50/3mo, $26/6mo | Same pricing | PASS |
| Trial badge | 3-day trial (monthly only) | Same | PASS |
| Restore purchases | Restore button | RevenueCat restore | PARTIAL |
| CTA | Subscribe button | Purchase flow | PARTIAL |

### 8. Onboarding Screen

| Element | AI Studio Design | Flutter Implementation | Rating |
|---------|-----------------|----------------------|--------|
| Steps | 4-step wizard | `onboarding_screen.dart` | PARTIAL |
| Step 1-3 | Features, illustrations | Feature cards | PARTIAL |
| Step 4 | Legal consent | `LegalConsentGateScreen` separate | FAIL — legal consent not integrated as step 4 |
| Pagination | Dot indicators | `onboarding_pagination.dart` | PARTIAL |
| Skip option | Skip button | Present | PARTIAL |

### 9. Legal Consent Gate

| Element | AI Studio Design | Flutter Implementation | Rating |
|---------|-----------------|----------------------|--------|
| Privacy/Terms checkboxes | Mandatory unchecked | `_ConsentCheckboxRow` | PARTIAL |
| Document viewer | Modal dialog | `LegalDocumentViewerDialog` | PARTIAL |
| KVKK notice (Turkey) | Optional checkbox | Conditional rendering | PARTIAL |
| Diagnostics consent | Optional, unchecked by default | Present | PARTIAL |
| Accept button | Primary CTA | MeowoirsPrimaryButton | PARTIAL |
| Exit app | Secondary action | TextButton | PARTIAL |
| Back navigation blocked | Cannot bypass | `PopScope canPop: false` | PASS |

### 10. Collage Screen

| Element | AI Studio Design | Flutter Implementation | Rating |
|---------|-----------------|----------------------|--------|
| Canvas | Drag, pinch, zoom, rotate | `collage_canvas.dart` | PARTIAL |
| Layers panel | Reorder, delete, duplicate | `collage_layer.dart` | PARTIAL |
| Text editor | Font, color, alignment | `text_editor_panel.dart` | PARTIAL |
| Stickers | Sticker library | `sticker_editor_panel.dart` | PARTIAL |
| Photo editor | Crop, filter, adjust | `photo_editor_panel.dart` | PARTIAL |
| Border editor | Border width, color, radius | `border_editor_panel.dart` | PARTIAL |
| Background editor | Color, gradient, image | `background_editor_panel.dart` | PARTIAL |
| Export | PNG with watermark | `collage_exporter.dart` | PARTIAL |
| Layouts | Grid templates | `layout_model.dart` | PARTIAL |
| Locked preview | Paywall-gated preview | `collage_locked_preview.dart` | PARTIAL |

---

## Monetization Integrity Comparison

| Element | AI Studio Design | Flutter Implementation | Rating |
|---------|-----------------|----------------------|--------|
| Premium entitlement | `premium` | RevenueCat `premium` entitlement | PASS |
| Offering | `default` | RevenueCat `default` offering | PASS |
| Products | Monthly $4.99, 3-mo $13.50, 6-mo $26.00 | Same | PASS |
| Trial | 3-day (monthly only) | 3-day trial monthly only | PASS |
| AdMob App ID | Production | `ca-app-pub-5877011177866406~4355156867` | PASS (preserved) |
| UMP consent | EEA/UK required | UMP-gated ad initialization | PASS |
| Ad entitlement | Premium = no ads | `ad_entitlement_bridge.dart` | PASS |
| Crashlytics | After legal consent | `CrashlyticsService.enableCollectionIfLegallyConsented` | PASS |
| Firebase | Initialized after legal | `main.dart` Firebase init | PASS |

---

## Overall Rating Summary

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

**Typography: FAIL across all screens** — EB Garamond and Plus Jakarta Sans are not embedded; system fonts used throughout.

**Color: PARTIAL across all screens** — Directionally similar but not token-accurate (#2D241E vs #594A42, #C05C3A vs #E8753D).

**Layout: PARTIAL across all screens** — Structural differences between React web and Flutter mobile are expected, but core layout patterns are preserved.

**Monetization: PASS** — All RevenueCat products, entitlements, AdMob app ID, UMP consent, and Crashlytics gating are correctly implemented.

---

## Recommendations

1. **Typography (FAIL):** Add `google_fonts` dependency, embed EB Garamond for headlines and Plus Jakarta Sans for body text. Update `meowoirs_typography.dart` to use these font families.

2. **Color accuracy (PARTIAL):** Update `meowoirs_colors.dart` to match AI Studio tokens exactly: primary `#2D241E`, secondary `#C05C3A`, surface `#FDFCF8`, tertiary `#8A9A5B`.

3. **Onboarding integration (FAIL):** Move legal consent into onboarding as step 4 instead of separate gate screen, matching AI Studio's 4-step flow.

4. **Flutter analyze blocked:** Dart SDK 3.11.0 installed, project requires ^3.14.0. Upgrade Flutter SDK before running static analysis or tests.
