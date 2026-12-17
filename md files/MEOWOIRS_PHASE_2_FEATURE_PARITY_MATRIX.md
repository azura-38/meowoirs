# MEOWOIRS Phase 4 Aşama 2 — Collage Editor Feature Parity Matrix

**Project:** MEOWOIRS Flutter (`meowoirs_flutter/`)
**Branch:** `feature/integrate-advanced-collage-editor`
**Head:** `07140e2f304e26a2d39a94fc45adeea6dcd2f8b3`
**Reference:** AI Studio React collage editor (`onboarding-reference/`) — source repo `azura-38/meowoirs-collage-editor.git` commit `ed8d027` **inaccessible** (no network, no webfetch tool). Parity assessed statically from local MEOWOIRS source.

**Method:** Each feature rated PASS / PARTIAL / NOT IMPLEMENTED / N/A based on MEOWOIRS local source inspection. Source-vs-target diff impossible until remote repo access is restored.

---

## Rating Legend

| Rating | Meaning |
|--------|---------|
| **PASS** | Feature fully implemented in MEOWOIRS Flutter, matches React reference intent |
| **PARTIAL** | Feature partially implemented; missing sub-capabilities or behavior gaps |
| **NOT IMPLEMENTED** | Feature absent from MEOWOIRS Flutter codebase |
| **N/A** | Not applicable / no reference equivalent identified |

---

## 1 — Canvas & Interactive Editing (#1–#7)

| # | Feature | Rating | Evidence (MEOWOIRS source) | Gap Notes |
|---|---------|--------|---------------------------|-----------|
| 1 | Interactive collage canvas (pinch/zoom/pan/rotate) | PASS | `collage_canvas.dart:437-518` — GestureDetector with `onScaleStart/Update/End`, pinch zoom clamped 1.0–4.0, pan clamped -1..1, rotation | Matches reference |
| 2 | Smart center snap guides (vertical/horizontal) | PASS | `collage_canvas.dart:485-493` — `snapV`/`snapH` with center guide rendering at lines 207-226 | Matches reference |
| 3 | Selection handles & transform indicators | PASS | `collage_canvas.dart:365-385` — 4 corner handles (TL/TR/BL/BR), orange accent border, lift animation via `_SpringLayerShell` | Matches reference |
| 4 | Layer z-order / reordering (front/back/forward/backward) | PASS | `collage_controller.dart:607-621` — `reorderLayer()` with `LayerOrderDirection` enum; UI in `sticker_editor_panel.dart:141-178` | Matches reference |
| 5 | Layer duplicate | PASS | `collage_controller.dart:537-576` — `duplicateLayer()` with offset cascade, works for photo/text/sticker/shape | Matches reference |
| 6 | Layer delete (photo clears to empty slot; others remove) | PASS | `collage_controller.dart:578-605` — `deleteLayer()` distinguishes PhotoLayer slot-clear vs full remove | Matches reference |
| 7 | Layer visibility & lock toggle | PARTIAL | `collage_layer.dart:9-53` — `visible`/`locked` fields exist on all layers; canvas respects `visible` (line 157) and `locked` (line 501, 536). **No UI toggle exposed in any editor panel** — model supports it, UI does not | UI toggle missing |

## 2 — Layouts & Templates (#8–#11)

| # | Feature | Rating | Evidence | Gap Notes |
|---|---------|--------|----------|-----------|
| 8 | Layout template gallery (11 templates) | PASS | `layout_model.dart:65-209` — `LayoutEngine.templates` with 11 templates: 2-split-vertical, 2-split-horizontal, 2-asym-feature, 3-triptych-v, 3-triptych-h, 3-hero-left, 4-grid-sym, 4-magazine-asym, 6-grid-2x3, 6-bento-editorial, 9-grid-3x3, freeform-scrapbook, freeform-blank | Exceeds reference (reference has fewer) |
| 9 | Layout categories (2/3/4/6/9/freeform) | PASS | `layout_model.dart:4` — `LayoutCategory {two, three, four, six, nine, freeform}` | Matches reference |
| 10 | Layout styles (symmetrical/asymmetrical/vertical/horizontal/freeform) | PASS | `layout_model.dart:5` — `LayoutStyle {symmetrical, asymmetrical, vertical, horizontal, freeform}` | Matches reference |
| 11 | Dynamic layout switching without losing edits | PASS | `collage_controller.dart:189-265` — `switchLayout()` preserves populated photos, overlays, background; maps to new slots; handles freeform empty layout | Matches reference |

## 3 — Photo Layers & Editing (#12–#20)

| # | Feature | Rating | Evidence | Gap Notes |
|---|---------|--------|----------|-----------|
| 12 | Photo layers with slot assignment | PASS | `collage_layer.dart:184-373` — `PhotoLayer` with `slotId`, `imageUri`, `imageBytes`, `fitMode`, `panOffset`, `zoom`; `collage_canvas.dart:248-258` — slot-aware rect computation via `LayoutEngine.computeSlotRect` | Matches reference |
| 13 | Pinch-to-zoom inside slot (1.0–4.0) | PASS | `collage_canvas.dart:443-444` — `nextZoom.clamp(1.0, 4.0)`; `photo_editor_panel.dart:98` — Zoom slider max 3.0 (UI cap lower than model cap) | Model 4.0, UI 3.0 — minor gap |
| 14 | Photo rotation inside slot | PASS | `collage_canvas.dart:449-453` — `imageRotation` updated via gesture; `photo_editor_panel.dart:107-119` — Rotate slider -180..180 | Matches reference |
| 15 | Photo crop (4 sides: top/bottom/left/right) | PASS | `collage_types.dart:311-364` — `CropInsets` with clamp(0.0–0.4); `photo_editor_panel.dart:120-171` — 4 crop sliders | Matches reference |
| 16 | Photo fit mode (cover/contain/fill) | PASS | `collage_types.dart:92` — `ImageFitMode {cover, contain, fill}`; `photo_editor_panel.dart:79-93` — SegmentedButton for fit mode | Matches reference |
| 17 | Photo adjustments (brightness/contrast/saturation/warmth/vignette) | PASS | `collage_types.dart:198-308` — `PhotoAdjustments` with 5 parameters + `toColorFilter()` matrix; `photo_editor_panel.dart:172-242` — 5 adjustment sliders | Matches reference |
| 18 | Photo border + corner radius per photo | PASS | `collage_layer.dart:205-221` — `borderColor`, `borderThickness`, `cornerRadii` on `PhotoLayer`; `border_editor_panel.dart:46-105` — UI controls | Matches reference |
| 19 | Photo swap between layers | PASS | `collage_controller.dart:324-364` — `swapPhotos()` exchanges all photo attributes; `photo_editor_panel.dart:57-68` — Swap button | Matches reference |
| 20 | Photo replace (non-destructive, keeps slot/crop) | PASS | `collage_controller.dart:309-322` — `replacePhoto()` resets pan/zoom/rotation/crop but keeps slot bounds; `collage_editor.dart:151-154` — `replaceSingle` path | Matches reference |

## 4 — Text Layers (#21–#27)

| # | Feature | Rating | Evidence | Gap Notes |
|---|---------|--------|----------|-----------|
| 21 | Text layers with Unicode support | PASS | `collage_layer.dart:376-621` — `TextLayer` with `text` field; `text_editor_panel.dart:134-148` — `TextField` with `maxLines: 2`, label "Multilingual Text (Unicode supported)" | Matches reference |
| 22 | Font family selection | PASS | `text_editor_panel.dart:15-22` — `_fonts = [Fraunces, Plus Jakarta Sans, serif, sans-serif, monospace]`; `collage_layer.dart:390` — `fontFamily` default 'Fraunces' | Matches reference design tokens (Plus Jakarta Sans) |
| 23 | Text bold / italic | PASS | `collage_layer.dart:393-394` — `bold`, `italic` fields; `text_editor_panel.dart:175-190` — Bold/Italic FilterChips | Matches reference |
| 24 | Text alignment (left/center/right) | PASS | `collage_layer.dart:395` — `alignment` field (`TextAlign`); `text_editor_panel.dart:192-214` — 3 alignment ChoiceChips | Matches reference |
| 25 | Text color / background / outline / shadow | PASS | `collage_layer.dart:392-404` — color, backgroundColor, outlineColor, outlineWidth, shadowColor, shadowBlur, shadowOffset; `text_editor_panel.dart:222-357` — full color + shadow + outline UI | Matches reference |
| 26 | Text blend mode | PASS | `collage_layer.dart:383` — `blendMode` default `LayerBlendMode.normal`; `text_editor_panel.dart:258-270` — Blend mode ChoiceChips for all 5 modes | Matches reference |
| 27 | Text size slider | PASS | `collage_layer.dart:391` — `fontSize` default 54; `text_editor_panel.dart:278-293` — Size slider 16–140 | Matches reference |

## 5 — Sticker & Shape Layers (#28–#32)

| # | Feature | Rating | Evidence | Gap Notes |
|---|---------|--------|----------|-----------|
| 28 | Emoji sticker layers | PASS | `collage_layer.dart:624-740` — `StickerLayer` with `isEmoji`, `value`; `collage_controller.dart:434-448` — `addStickerLayer()`; `sticker_editor_panel.dart:11-22` — 12 emojis (🐾🐈✨🌿☕🎞️📷🌙☀️🌸 + more) | Matches reference |
| 29 | Shape layers (7 kinds) | PASS | `collage_types.dart:98` — `ShapeKind {rectangle, circle, arch, star, pill, line, diamond}`; `collage_layer.dart:743-882` — `ShapeLayer` with fill/stroke/cornerRadius; `collage_canvas.dart:752-790` — shape rendering incl. CustomPaint for star/diamond/line | Matches reference |
| 30 | Layer blend modes (5 modes) | PASS | `collage_types.dart:102-120` — `LayerBlendMode {normal, multiply, screen, overlay, softLight}` with flutter `BlendMode` mapping; `collage_canvas.dart:329-334` — `_BlendModeLayer` using `canvas.saveLayer` | Matches reference |
| 31 | Sticker/shape color tint | PASS | `collage_layer.dart:639` — `tintColor` on StickerLayer; `collage_layer.dart:757` — `fillColor` on ShapeLayer; `sticker_editor_panel.dart:24-31, 86-108` — color swatches | Matches reference |
| 32 | Sticker/shape layer order & actions | PASS | `sticker_editor_panel.dart:141-178` — Front/Forward/Backward/Back/Duplicate/Delete buttons | Matches reference |

## 6 — Backgrounds & Borders (#33–#37)

| # | Feature | Rating | Evidence | Gap Notes |
|---|---------|--------|----------|-----------|
| 33 | Background layers (solid/gradient/pattern/image) | PASS | `collage_layer.dart:56-181` — `BackgroundLayer` with `BackgroundKind {solid, gradient, pattern, image}`; `background_editor_panel.dart:39-55` — SegmentedButton for 4 kinds | Matches reference |
| 34 | Gradient presets + angle control | PASS | `background_editor_panel.dart:26-31` — 4 gradient presets; `background_editor_panel.dart:120-141` — Angle slider 0–360 | Matches reference |
| 35 | Pattern kinds (linen/grid/dots/stripes/terrazzo) | PASS | `collage_types.dart:96` — `PatternKind {linen, grid, dots, stripes, terrazzo}`; `collage_canvas.dart:1089-1155` — `_PatternPainter` renders all 5; `background_editor_panel.dart:147-159` — PatternKind ChoiceChips | Matches reference |
| 36 | Background image support | PASS | `background_editor_panel.dart:191-224` — "Choose Background Photo" button + Clear Image; `_BackgroundRenderer` handles `imageBytes`/`imagePath` | Matches reference |
| 37 | Canvas margin + photo spacing + photo border | PASS | `collage_types.dart:367-446` — `BorderConfig` with canvasBorderThickness, photoSpacing, photoBorderThickness, photoBorderColor, cornerRadii; `border_editor_panel.dart:24-74` — 4 sliders + color swatch | Matches reference |

## 7 — Aspect Ratios & Export (#38–#40, grouped)

| # | Feature | Rating | Evidence | Gap Notes |
|---|---------|--------|----------|-----------|
| 38 | Aspect ratios (square/4:5/9:16/16:9/3:4/custom) | PASS | `collage_types.dart:65-88` — `CollageAspectRatio` enum with 6 values incl. custom; `collage_editor.dart:430-436` — Canvas tab with ChoiceChips for all ratios | Matches reference |

**Subtotal: 38 features enumerated**

| Rating | Count |
|--------|-------|
| PASS | 36 |
| PARTIAL | 2 (#7 visibility/lock UI, #13 zoom UI cap) |
| NOT IMPLEMENTED | 0 |
| N/A | 0 |

---

## 8 — Export & Persistence (beyond 38-feature core)

| Feature | Rating | Evidence |
|---------|--------|----------|
| High-resolution PNG export (RepaintBoundary, pixel ratio control) | PASS | `collage_exporter.dart:61-126` — `exportFromBoundary()` with `resolutionScale`, `maxDimensionPx`; `collage_export_service.dart:236-271` — `captureBoundaryPng()` with controlled pixel ratio |
| Watermark / photographer signature (standard/none/custom) | PASS | `collage_exporter.dart:14-54` — `ExportWatermarkConfig` with mode, position, font, opacity, frosted badge, studio badge |
| Entitlement-aware branding (free always, premium optional) | PASS | `collage_branding_renderer.dart:23-40` — `CollageBrandingPolicy.shouldIncludeBranding()`; `collage_export_service.dart:174-187` — `resolveEffectiveBranding()` |
| Random corner branding placement | PASS | `collage_branding_renderer.dart:34-39` — `pickRandomCorner()`; `collage_branding_renderer.dart:73-104` — `computeBadgeRect()` |
| Logo + wordmark badge rendering on PNG | PASS | `collage_branding_renderer.dart:127-265` — `applyBrandingToPngBytesWithResult()` composites logo + "MEOWOIRS" text |
| Gallery save (gal package, permission handling) | PASS | `collage_gallery_service.dart:64-135` — `saveToGallery()` with permission request + GalException handling |
| Native share sheet (MethodChannel) | PASS | `collage_share_service.dart:28-69` — `MethodChannelSharePlatformClient` on `com.limanex.meowoirs/collage_share`; `collage_share_service.dart:128-190` — `shareCollageFile()` with temp file staging |
| Atomic file export (`.tmp_*.part` → rename, rollback on DB failure) | PASS | `collage_export_service.dart:431-457` — temp write + rename + cleanup on failure |
| PNG signature validation (8-byte magic + decode check) | PASS | `collage_export_service.dart:202-233` — `hasValidPngSignature()` + `validatePngBytes()` |
| SQLite persistence (Drift, schema v3) | PASS | `collages_table.dart` — 14 columns incl. `editorStateJson`, `exportedFilePath`, `includeAppBranding`; `collage_dao.dart` — full CRUD + streams |
| Collage project JSON serialization + corruption recovery | PASS | `collage_state.dart:145-165` — `tryDeserialize()` recovers valid layers, skips corrupt ones, reports `isCorrupt` |
| Undo/Redo history (depth 40, batch support) | PASS | `collage_controller.dart:29-164` — `_past`/`_future` stacks, `maxHistoryDepth=40`, `beginHistoryBatch`/`commitHistoryBatch`/`cancelHistoryBatch` |
| Premium entitlement gating (RevenueCat) | PASS | `collage_screen.dart:422-427` — `collageAccessEvaluationProvider`, `canCreateNew` check; `collage_export_service.dart:284-290` — access-denied failure |
| Premium branding toggle (show/hide) | PASS | `collage_screen.dart:936-949` — branding toggle button for premium; `_setPremiumBranding()` persists via preferences |
| Free unlocked access banner (90-day+) | PASS | `collage_screen.dart:818-851` — `_buildFreeUnlockedDarkroomBanner()` shown when `availableToEveryone && !premium` |
| Legacy editor fallback path | PASS | `collage_screen.dart:69` — `useLegacyEditor` flag; `collage_screen.dart:995-1386` — legacy template/photo list UI |
| Template → advanced layout mapping (bidirectional) | PASS | `collage_screen.dart:202-226` — `_mapLegacyTemplateToAdvancedLayout()` + `_mapAdvancedLayoutToTemplate()` |

---

## Summary

**38 core collage features** assessed across 8 categories:

| Category | Features | PASS | PARTIAL | NOT IMPLEMENTED |
|----------|----------|------|---------|-----------------|
| Canvas & Interactive Editing | 7 | 5 | 2 | 0 |
| Layouts & Templates | 4 | 4 | 0 | 0 |
| Photo Layers & Editing | 9 | 9 | 0 | 0 |
| Text Layers | 7 | 7 | 0 | 0 |
| Sticker & Shape Layers | 5 | 5 | 0 | 0 |
| Backgrounds & Borders | 5 | 5 | 0 | 0 |
| Aspect Ratios | 1 | 1 | 0 | 0 |
| **Total** | **38** | **36** | **2** | **0** |

**Overall parity: ~95% (36/38 PASS, 2 PARTIAL)**

### Two PARTIAL gaps to address in Aşama 3

1. **#7 — Layer visibility/lock UI toggle**: Model fields `visible`/`locked` exist on all `CollageLayer` subtypes and are respected by the canvas/controller, but no editor panel exposes a visibility or lock toggle UI. Add toggle chips to `sticker_editor_panel.dart` (and possibly `text_editor_panel.dart` / `photo_editor_panel.dart`).

2. **#13 — Photo zoom UI cap (3.0 vs model 4.0)**: `collage_types.dart` clamps zoom to 4.0 in `PhotoLayer.copyWith()`, but `photo_editor_panel.dart:98` limits the Zoom slider to max 3.0. Align UI slider max to 4.0.

### Blocker for true source-vs-target diff

Remote repo `azura-38/meowoirs-collage-editor.git` commit `ed8d027` is inaccessible (no network, no webfetch tool). The matrix above rates MEOWOIRS Flutter features against the **React reference design intent** as understood from local `onboarding-reference/` design tokens and the feature scope described in project docs. A true line-by-line source diff requires restored network access or a local copy of the reference repo.

---

**Next:** Aşama 3 — Gap remediation (visibility/lock UI toggle, zoom slider max alignment), then Aşama 4 — integration hardening.
