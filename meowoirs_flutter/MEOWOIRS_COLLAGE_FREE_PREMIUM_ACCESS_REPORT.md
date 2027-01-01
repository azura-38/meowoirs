# MEOWOIRS — Collage Studio Free / Premium Experience Redesign Report

- **Repository:** `https://github.com/azura-38/meowoirs`
- **Branch:** `recovery/pre-ios-sync-merge` (base commit `7d36d45`)
- **Scope:** Local implementation & full automated verification (no commit / no push performed yet)

---

## 1. Yeni Giriş Ekranı — Collage Studio

`/collage` ana giriş rotası hem **Free** hem de **Premium** kullanıcılar için **Collage Studio** (`CollageStudioShowcaseScreen`) olacak şekilde yeniden düzenlendi.

- **Router & Giriş Noktaları:**
  - `lib/core/routing/app_router.dart`:
    - `/collage` (parametre veya başlangıç state'i olmadan açıldığında) artık doğrudan `CollageStudioShowcaseScreen` gösterir. Free kullanıcılar artık eski doğrudan düzenleme ekranına veya kilitli önizleme ekranına otomatik yönlendirilmez.
    - `/collage` bir `collageId` query parametresi, `extra` (serialize edilmiş `CollageState`), veya `mode=editor` ile açıldığında `CollageScreen` düzenleme ekranına girer.
    - `/collage/studio` (Collage Studio alias), `/collage/editor` (doğrudan editör alias), `/collage/archive` ve `/collage/archive/:collageId` rotaları korunmuştur.
  - `lib/features/home/home_screen.dart`: GoRouter dışı fallback navigasyon da `CollageStudioShowcaseScreen` hedefine yönlendirildi.
  - `lib/features/collage/showcase/collage_studio_showcase_screen.dart`:
    - Mevcut MEOWOIRS renkleri, tipografisi (`EB Garamond` / `Plus Jakarta Sans`), boşlukları ve görsel dili korundu.
    - Hero alanında **Collage Studio**, **"Anılarınız, Zarif Bir Düzenle"**, büyük editorial collage preview, **Kolaj Oluştur** CTA butonu, **Stilleri Keşfet**, **90 gün + 12 saat UTC geri sayım (`CollageCountdown`)** ve ücretsiz erişim açıklaması korunur.
    - AppBar'a kayıtlı projelere doğrudan erişim için **Kolajlarım / Arşiv** (`collage_studio_archive_button`) butonu eklendi.
    - **Kolaj Oluştur** butonu seçili hero örneğini (`linen-monograph`, 10 ücretsiz şablondan biri) açarak düzenleme ekranına gider; katalogdan seçilen 10 ücretsiz şablon (`CollageTemplateAccessPolicy.freeTemplateIds`) düzenleme ekranına açılırken, kalan Premium şablonlar kilit rozetiyle gösterilir ve dokunulduğunda Premium yönlendirmesini açar.

---

## 2. Merkezi Erişim Kontrol Mimarisi

Tek kaynaklı merkezi erişim kontrolü **`CollageEditorAccess`** ve **`CollageEditorFeature`** olarak oluşturuldu:

- **Yeni Dosya:** `lib/domain/early_access/collage_access_policy.dart`
- **Provider:** `collageEditorAccessProvider` (`lib/domain/early_access/early_access_providers.dart`)
- **Kaynak:** Mevcut RevenueCat `premium` entitlement durumu (`premiumEntitlementStateProvider` + `collageAccessEvaluationProvider`).
- **Fail-Closed Kuralı:** `PremiumEntitlementState.free`, `unknown`, `loading`, ve `error` durumlarının tamamı **`CollageEditorAccessMode.freeLimited`** olarak değerlendirilir; yalnızca doğrulanmış `PremiumEntitlementState.premium` durumu **`CollageEditorAccessMode.premiumFull`** yetkisi alır.
- **Canlı Güncelleme:** `CollageScreen`, `collageEditorAccessProvider` değişimlerini canlı izler ve `_advancedController.updateAccess(editorAccess)` çağrısıyla entitlement değiştiğinde (satın alma, restore veya abonelik bitişi) ekran ve controller yetkilerini anında günceller.

---

## 3. Free Kullanıcı İzinleri (Free Limited Editor Mode)

Free kullanıcı **Kolaj Oluştur** veya 10 ücretsiz şablondan birini seçtiğinde editöre girer ve **yalnızca iki düzenleme yetkisine** sahip olur:

### A. Fotoğraf Değiştirme (`CollageEditorFeature.replacePhoto`)
- Mevcut şablondaki fotoğraf alanını (slot) seçebilme (tuvale dokunarak veya `Photo 1..N` slot chip'leriyle).
- Cihaz galerisinden (**Değiştir / Replace**) veya uygulama anılarından (**Anılar / Memories**) fotoğraf seçebilme.
- Seçilen fotoğrafı mevcut slot sınırlarını koruyarak ilgili alana yerleştirebilme ve mevcut fotoğrafı değiştirebilme (`CollageController.replacePhoto`).
- Free modda yeni serbest (freeform) fotoğraf katmanı ekleme kapalıdır (`addFreeformPhoto` engellenir).

### B. Metni Kaldırma (`CollageEditorFeature.removeText`)
- Şablondaki örnek metin katmanını kaldırabilme (`CollageController.removeTextLayer` / `collage_free_remove_text_button`).
- Metin kaldırıldığında görünmez/kaldırılmış duruma geçer.
- **Yeniden eklenemez:** `addTextLayer()` Free modda tamamen engellenir; ayrıca Free modda kaldırılan metin katmanlarının ID'leri history (`undo`/`redo`) yığınından temizlendiği için `Undo` ile dahi metin geri getirilemez.
- **İçerik düzenlenemez:** Metin alanı salt-okunur kilitli görünümde gösterilir ve `updateTextLayer()` controller seviyesinde engellenir.

---

## 4. Kilitlenen Araçlar & Katman Bazlı Koruma

Aşağıdaki tüm özellikler Free kullanıcı için **hem UI (kilit simgesi `Icons.lock_rounded` + dokununca `/premium` paywall) hem de `CollageController` / `CollageCanvas` / `CollageRepository` / `CollageExportService` seviyesinde** kilitlenmiştir:

| Kategori | Kilitlenen Özellikler | UI Kilit Göstergesi | Controller / Servis Koruması |
| :--- | :--- | :--- | :--- |
| **Layout & Şablon** | Layout değiştirme, yeni layout ekleme, şablon değiştirme | Alt sekmede `collage_tab_lock_layout` kilit rozeti | `switchLayout`, `restoreFromJson` + `canOpenShowcaseState` |
| **Metin Araçları** | Metin ekleme, metin düzenleme, font, boyut, kalın/italik, hizalama, metin/kart renkleri, gölge, dış çizgi | `collage_locked_add_text_button`, `collage_locked_edit_text_field`, `collage_locked_font_control`, `collage_locked_size_control`, vb. | `addTextLayer` (`''` döner), `updateTextLayer` bloklu |
| **Filtreler & Efektler** | Brightness, Contrast, Saturation, Warmth, Vignette, film presetleri | `collage_locked_filters_control`, `contrast`, `saturation`, `warmth`, `vignette` | `updatePhotoLayer` (adjustments), `applyFilmAdjustmentsToAll` bloklu |
| **Fotoğraf Konum & Kırpma** | FitMode (Cover/Contain/Fill), Zoom, Pan, Rotate, Swap, Shuffle, Advanced Crop (Top/Bottom/Left/Right), tuvalde sürükle/pinch/döndür | `collage_locked_fit_mode`, `zoom`, `rotate`, `crop`, `swap`, `remove_photo` + tuval köşe tutamaçları gizli | `CollageCanvas` scale/drag kapalı, `updatePhotoLayer`, `transformLayer`, `swapPhotos`, `shufflePhotoSlots`, `deleteLayer(PhotoLayer)` bloklu |
| **Arka Plan** | Solid, Gradient, Pattern, Image arka plan kontrolleri | Alt sekmede `collage_tab_lock_background` | `updateBackground` bloklu |
| **Çerçeve & Kenarlık** | Canvas margin, photo spacing, photo border, corner radius, border color | Alt sekmede `collage_tab_lock_border` | `updateBorderConfig` bloklu |
| **Sticker & Şekiller** | Stickers, Emoji, Shapes, Decorations | Alt sekmede `collage_tab_lock_stickers` | `addStickerLayer`, `addShapeLayer`, `updateShapeLayer` bloklu |
| **Katman Yönetimi** | Katman çoğaltma, sıralama (Front/Back/Forward/Backward), görünürlük (metin kaldırma hariç), kilitleme, blend mode | `collage_locked_duplicate_text_button`, `collage_locked_text_layer_control` | `duplicateLayer`, `reorderLayer`, `updateLayerBlendMode`, non-text `deleteLayer` bloklu |
| **Tuval & Export** | Aspect ratio değiştirme, gelişmiş export / branding kontrolü | Alt sekmede `collage_tab_lock_canvas`, AppBar'da `collage_editor_branding_locked_button` | `setAspectRatio`, `_setPremiumBranding`, `CollageRepository` ve `CollageExportService` zorunlu korumalı |

---

## 5. Premium Paywall & Premium Kullanıcı Deneyimi

- **Premium Paywall (`/premium` -> `PremiumPaywallScreen`):**
  - Free kullanıcı kilitli herhangi bir sekmeye, araca, kilitli şablona veya kilitli branding simgesine dokunduğunda mevcut RevenueCat tabanlı `PremiumPaywallScreen` açılır.
  - Mevcut avantaj listesi, Aylık / 3 Aylık / 6 Aylık paketler, Aylık 3 günlük ücretsiz deneme, Subscribe butonu, Restore Purchases ve yasal bağlantılar (Terms & Privacy) korunmuştur.
  - RevenueCat üzerinden paketler yüklenemediğinde gerçek hata/unavailable durumu gösterilir; sahte satın alma veya sahte Premium erişimi verilmez.
- **Premium Kullanıcı Modu (`CollageEditorAccessMode.premiumFull`):**
  - Mevcut gelişmiş Collage Editor'ın tüm araçları (tüm layout ve 42 editorial template, tüm metin/font/stil araçları, filtreler, kırpma, arka plan, çerçeve, sticker/şekil, katman yönetimi, tuval jestleri, yüksek çözünürlüklü export ve branding tercihi) kilit olmaksızın eksiksiz çalışır.

---

## 6. Branding Güvenliği

MEOWOIRS branding zorunluluğu çok katmanlı olarak garanti altına alındı:

1. **UI Katmanı (`lib/features/collage/collage_screen.dart`):**
   - Free kullanıcıya etkileşimli switch/toggle yerine kilitli branding göstergesi (`collage_editor_branding_locked_button`) gösterilir; dokunulduğunda `/premium` açılır.
   - Premium kullanıcıya etkileşimli `collage_editor_branding_toggle` sunulur.
2. **Callback Katmanı (`CollageScreen._setPremiumBranding`):**
   - `collageEditorAccessProvider.canModifyBranding` doğrulanmadan tercih değiştirilemez; Free çağrısı `/premium` ekranına yönlendirilir.
3. **Repository Katmanı (`lib/data/repositories/collage_repository.dart`):**
   - `createCollage` ve `updateCollage`, `editorAccess` parametresiyle non-premium kullanıcılar için `includeAppBranding` alanını her zaman `true` olarak zorlar ve kilitli Premium şablon state'lerini reddeder (`CollageAccessDeniedException`).
   - Ek iyileştirme: `_persistSingleUriIfNeeded` içinde paket içi `assets/` URI'lerinin diske kopyalanması önlenerek şablon kaydetme hızı ve dosya bütünlüğü iyileştirildi.
4. **Export Servisi Katmanı (`lib/services/collage/collage_export_service.dart`):**
   - `resolveEffectiveBranding`, `exportProjectFromBoundary` ve `exportPngBytesForProject`, `CollageBrandingPolicy.shouldIncludeBranding` üzerinden non-premium kullanıcılar için (`free`, `unknown`, `loading`, `error`) `includeBranding: false` geçilse dahi MEOWOIRS branding damgasını PNG piksellerine zorunlu işler.

---

## 7. Geri Sayım, Şablonlar ve Regresyon Korumaları

- **90 Gün + 12 Saat UTC Geri Sayım:** `CollageReleaseConfig` (`2026-12-22T09:00:00Z` -> `2027-03-22T21:00:00Z`), `CollageCountdownCalculator`, `CollageCountdown` ve `EarlyAccessEngine` değiştirilmedi.
- **10 Ücretsiz Şablon:** `CollageTemplateAccessPolicy.freeTemplateIds` (10 şablon) aynen korundu.
- **Dokunulmayan Sistemler:**
  - Android yapılandırması ve çalışan Premium sistemi değiştirilmedi.
  - RevenueCat paket ve entitlement (`premium`) isimleri değiştirilmedi.
  - Legal version `1.2` değiştirilmedi.
  - Firebase consent / diagnostics davranışı değiştirilmedi.
  - App Store Release workflow (`codemagic.yaml`) değiştirilmedi.
  - Kullanıcının mevcut yerel değişiklikleri (`app_config.dart`, `pubspec.yaml`, `test/release/release_metadata_test.dart` — versionCode 20) korundu ve mevcut Drift/SQLite verileri silinmedi.

---

## 8. Test Sonuçları

Flutter SDK `3.50.1` (`C:\Users\olum3\flutter\bin\flutter.bat`) ile çalıştırılan doğrulamalar:

- **Statik Analiz:** `flutter analyze --no-pub lib test/collage` -> **0 error, 0 warning** (yalnızca mevcut Flutter 3.50 `material.dart` info bildirimleri).
- **Yeni 14-Senaryo Tasarım Test Paketi:** `test/collage/collage_free_premium_redesign_test.dart` -> **11/11 test geçti (14/14 senaryo doğrulandı):**
  1. Free ve Premium kullanıcılar `/collage` üzerinden Collage Studio ana ekranını görür — **PASS**
  2. Free kullanıcı Collage Studio'dan *Kolaj Oluştur* ile kolaj oluşturup kaydedebilir — **PASS**
  3. Free kullanıcı mevcut fotoğraf alanındaki fotoğrafı değiştirebilir — **PASS**
  4. Free kullanıcı şablondaki metni kaldırabilir (ve Undo ile geri getiremez) — **PASS**
  5. Free kullanıcı metin ekleyemez veya düzenleyemez (UI + controller) — **PASS**
  6. Free kullanıcı layout veya aspect ratio değiştiremez (UI + controller) — **PASS**
  7. Free kullanıcı filtre, efekt, kırpma, arka plan, kenarlık, sticker/şekil ve katman işlemlerini kullanamaz (UI + controller) — **PASS**
  8. Free kullanıcı kilitli araçlara dokunduğunda gerçek `PremiumPaywallScreen` açılır; RevenueCat offerings hatasında sahte Premium verilmez — **PASS**
  9. Free export sırasında (`includeBranding: false` geçilse dahi) MEOWOIRS branding zorunlu uygulanır ve PNG çıktısına işlenir — **PASS**
  10. Premium kullanıcı kilit olmadan tüm araçları kullanabilir — **PASS**
  11. Premium kullanıcı branding tercihini açıp kapatabilir — **PASS**
  12. Premium erişimi canlı olarak kaybedildiğinde editör anında Free izinlerine ve kilitli branding moduna döner — **PASS**
  13. Mevcut Drift/SQLite kayıtlı kolaj projeleri açılmaya devam eder — **PASS**
  14. 90 gün + 12 saat UTC geri sayımı doğru hesaplanır ve Collage Studio üzerinde görünür — **PASS**
- **Geniş Regresyon Paketi:**
  - `test/collage/` + `test/domain/` + `test/database/collage_data_layer_test.dart` + `test/purchases/` + `test/release/` + `test/services/` -> **360 / 360 PASS** (0 hata).

---

## 9. Bilinen Eksikler / Notlar

1. **Free Modda Kilitli Alt Sekmeler:** Free kullanıcı kilitli sekmelere (`Layout`, `Bg`, `Border`, `Stickers`, `Canvas`) dokunduğunda tasarım gereği doğrudan `/premium` paywall ekranına yönlendirilir; bu nedenle bu 5 sekmenin içindeki alt kontroller (kilitli önizleme kartları gibi) ayrı ayrı açılmadan sekme düzeyinde kilitlenir. (Controller seviyesinde ilgili tüm metodlar ayrıca bağımsız olarak korumalıdır.)
2. **Eski `CollageLockedPreview` Widget'ı:** Geriye dönük uyumluluk ve `useLegacyEditor: true` test kapsamı için `lib/features/collage/widgets/collage_locked_preview.dart` dosyası silinmeden korunmuştur; üretimdeki modern Collage akışı artık `CollageStudioShowcaseScreen` + Free/Premium `CollageScreen` üzerinden ilerler.
3. **Fiziksel iOS/Android Cihaz Üzerinde Görsel Doğrulama:** Tüm senaryolar headless widget & entegrasyon testleriyle (gerçek PNG piksel doğrulaması ve Drift in-memory SQLite dahil) doğrulandı; gerçek StoreKit / Google Play canlı teklifleriyle son görsel kontrol cihaz build'i üzerinde yapılmalıdır.
