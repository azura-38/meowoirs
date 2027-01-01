# MEOWOIRS — Saved Collages, Export & Watermark System Report

- **Repository:** `https://github.com/azura-38/meowoirs`
- **Target Branch:** `recovery/pre-ios-sync-merge`
- **Status:** Yerel uygulama, Drift v3→v4 migration, testler ve doğrulama tamamlandı (commit/push yapılmadı — onay bekleniyor).
- **Test Sonucu:** `409 / 409` test **GEÇTİ** (`0` hata), `flutter analyze`: **0 error / 0 warning**.

---

## 1. Save Sisteminin Eski ve Yeni Davranışı

### Eski Davranış (Sorun)
- Gelişmiş `CollageScreen._saveAdvancedState()` akışında Save butonuna basıldığında yalnızca `editorStateJson` ve temel proje satırı Drift/SQLite veritabanına yazılıyordu.
- Tuvalden gerçek render edilmiş bir PNG görseli oluşturulmuyor, watermark uygulanmıyor ve kalıcı disk dosyası üretilmiyordu.
- Buna rağmen kullanıcıya "kaydedildi" mesajı gösteriliyordu; dolayısıyla "Saved Collages" ekranında gerçek görsel, boyut/watermark bilgisi veya çevrimdışı önizleme doğrulanamıyordu.

### Yeni Davranış (Gerçek Kayıt Pipeline'ı)
`lib/collage/widgets/collage_editor.dart` (`_saveProject`) ve `lib/features/collage/collage_screen.dart` (`_saveAdvancedStateCore`) üzerinden uçtan uca gerçek kayıt akışı kuruldu:

1. **Seçim çerçevelerinin gizlenmesi:** Save başladığında `_isSaving = true` yapılarak seçim kutuları/tutamaçlar gizlenir (`isExporting: _isExporting || _isSaving`) ve `SchedulerBinding.instance.endOfFrame` beklenir.
2. **Gerçek render:** `CollageExportService.exportBoundaryForProject(...)` ile `RepaintBoundary` üzerinden yüksek çözünürlüklü PNG baytları yakalanır (`1600px` hedef çözünürlük).
3. **Merkezi watermark uygulaması:** `CollageExportService.resolveEffectiveBranding(...)` aktif RevenueCat `premium` entitlement durumuna göre watermark kararını zorunlu olarak verir. Free kullanıcılar için 4 köşeden (`topLeft`, `topRight`, `bottomLeft`, `bottomRight`) rastgele bir köşe seçilir ve `CollageBrandingRenderer` ile PNG üzerine doğrudan basılır. Aynı kaydın sonraki Save/Download/Share işlemlerinde seçilen köşe korunur (`reuseExistingWatermarkCorner`).
4. **Thumbnail üretimi:** `CollageExportService.generateThumbnailPngBytes(...)` ile maksimum `480px` kenarlı gerçek PNG küçük resmi oluşturulur.
5. **Atomik dosya yazımı:** Önce geçici `.part` dosyalarına yazılıp `rename` ile nihai hedefe taşınır:
   - Tam görsel: `<docsDir>/collages/meowoirs_collage_<id>_<token>.png`
   - Thumbnail: `<docsDir>/collages/thumbs/meowoirs_thumb_<id>_<token>.png`
6. **SQLite/Drift metadata kaydı ve rollback:** Veritabanına `exportedFilePath`, `thumbnailFilePath`, `title`, `includeAppBranding`, `watermarkCorner`, `exportMetadataJson` atomik olarak kaydedilir.
   - Render veya disk yazımı başarısız olursa yeni oluşturulan veritabanı kaydı geri silinir (`deleteCollage`) ve yetim (orphan) dosya bırakılmaz.
   - DB commit başarısız olursa hem tam PNG hem thumbnail PNG `_safeDeleteUncommittedFile` ile silinir.
7. **Gerçek başarı / hata bildirimi:** Render + watermark + disk + DB commit zinciri tamamlanmadan başarı mesajı gösterilmez; herhangi bir aşamada hata oluşursa `_dirty = true` korunur ve gerçek hata mesajı gösterilir.
8. **Save vs Download ayrımı:** Save yalnızca uygulamanın özel arşivine (`<docsDir>/collages/`) yazar; cihaz fotoğraf galerisine dokunmaz.

---

## 2. Database Migration (Drift v3 → v4)

- **Dosyalar:**
  - `lib/data/database/tables/collages_table.dart`
  - `lib/data/database/meowoirs_database.dart` (`currentSchemaVersion = 4`)
  - `lib/data/database/meowoirs_database.g.dart` (yeniden üretildi)
  - `lib/data/database/daos/collage_dao.dart` & `collage_dao.g.dart`
  - `lib/data/models/collage_project.dart` (`CollageExportMetadata` modeli eklendi)
  - `lib/data/repositories/collage_repository.dart`

### Eklenen Sütunlar (`collages` tablosu)
| Sütun Adı | Tip | Varsayılan / Nullable | Amaç |
|---|---|---|---|
| `title` | `TEXT NOT NULL` | `''` | Kullanıcının veya şablonun kolaj başlığı |
| `thumbnail_file_path` | `TEXT` | `NULL` | `<docsDir>/collages/thumbs/...` küçük resim yolu |
| `watermark_corner` | `TEXT` | `NULL` | Seçilen köşe (`topLeft`, `topRight`, `bottomLeft`, `bottomRight`) |
| `export_metadata_json` | `TEXT` | `NULL` | `CollageExportMetadata` JSON (`width`, `height`, `byteLength`, `watermarked`, `watermarkCorner`, `exportedAt`) |

### Non-Destructive Migration Güvenliği
- `onUpgrade` içinde `if (from < 4)` bloğu `PRAGMA table_info('collages')` ile sütun varlığını kontrol ederek idempotent `ALTER TABLE collages ADD COLUMN ...` çalıştırır.
- Mevcut v1/v2/v3 kayıtları, kediler, anılar ve kullanıcı fotoğrafları **hiçbir veri kaybı olmadan** korunur.
- Eski kayıtlarda `title == ''`, `thumbnailFilePath == null`, `watermarkCorner == null`, `exportMetadataJson == null` güvenli varsayılanlarla okunur ve açılmaya devam eder.

---

## 3. Yerel Dosya Yapısı

```text
<ApplicationDocumentsDirectory>/
├── meowoirs_photos/                     # Kalıcı kaynak fotoğraflar (korunur, referans kontrollü)
└── collages/
    ├── meowoirs_collage_<id>_<uuid>.png # Kalıcı tam çözünürlüklü PNG kayıtları
    └── thumbs/
        └── meowoirs_thumb_<id>_<uuid>.png # Liste önizleme thumbnail PNG dosyaları (≤480px)

<ApplicationTemporaryDirectory>/
└── meowoirs_collage_share/
    └── verified_<uuid>.png              # Yalnızca Free kullanıcı unwatermarked legacy/eski-Premium
                                         # kaydı indirir/paylaşırken üretilen geçici watermarklı kopya
```

- **Silme tutarlılığı (`CollageRepository.deleteCollage`):** SQLite satırı atomik transaction ile silindikten sonra ilgili tam PNG (`exportedFilePath`), thumbnail PNG (`thumbnailFilePath`) ve başka kedi/anı/kolaj tarafından kullanılmayan yönetilen kaynak fotoğraflar temizlenir.
- **Orphan temizliği (`cleanupOrphanedExportedFiles`):** Hem `collages/` hem `collages/thumbs/` dizinlerini tarar; `collageDao.getAllExportedFilePaths()` her iki yolu da korumalı aktif dosya kümesine dahil eder.

---

## 4. Saved Collages ("Kayıtlı Kolajlar") Ekranı

- **Erişim noktaları:**
  - `CollageStudioShowcaseScreen` (`lib/features/collage/showcase/collage_studio_showcase_screen.dart`): Hero alanının hemen altında canlı kayıt sayısını ve son kaydedilen kolajın küçük resmini gösteren `_SavedCollagesShortcutCard` (`Key('collage_studio_saved_collages_card')`) + AppBar arşiv ikonu.
  - `CollageScreen` AppBar arşiv ikonu.
  - Route'lar (`lib/core/routing/app_router.dart`): `/collage/archive`, `/collage/saved` (yeni alias) ve `/collage/archive/:collageId`.
- **Liste ekranı (`CollageArchiveScreen`):**
  - Boş durumda estetik empty-state (`Key('saved_collages_empty_state')`) ve MEOWOIRS tasarım dili (cream zemin, EB Garamond başlık, kart sınırları).
  - Her kartta: thumbnail (`thumbnailFilePath ?? exportedFilePath`), MEOWOIRS watermark rozeti, başlık, kayıt tarihi (`formatShortDate`), ve hızlı aksiyonlar (**Aç**, **Düzenle**, **Paylaş**, **Galeriye İndir**, **Sil**).
  - Tüm kullanıcılar (Free ve Premium) kayıtlı kolajlarını görebilir, tam ekran açabilir, indirebilir, paylaşabilir ve silebilir.
- **Detay ve Tam Ekran Görüntüleyici (`CollageDetailScreen` & `_CollageFullscreenViewer`):**
  - Detay ekranında `InteractiveViewer` + `ConstrainedBox(minHeight: 220, maxHeight: 420)` ile kayıpsız/zıplamasız önizleme; görsele dokunulduğunda siyah arka planlı 5× zoom destekli tam ekran görüntüleyici (`Key('collage_fullscreen_viewer')`) açılır.
  - Başlık, kayıt tarihi, piksel boyutları (`width × height px`), watermark etiketi, Düzenle, Paylaş, Galeriye İndir ve Sil aksiyonları bulunur.
  - Bellek güvenliği kuralı (`test/services/local_photo_storage_test.dart`) gereği tüm `Image.file(...)` çağrılarında `cacheWidth` tanımlıdır (`420` thumbnail, `1440` detay/tam ekran).

---

## 5. Download ve Share Sonuçları

### Download (Cihaz Galerisine Aktarım)
- **Servis:** `lib/services/collage/collage_gallery_service.dart` (`CollageGalleryService` & `GalGalleryPlatformClient`) + `_downloadVerifiedCollage`.
- **Android & iOS:** Mevcut `gal` galeri altyapısı kullanıldı; görseller `'MEOWOIRS'` albümüne (`Gal.putImage(path, album: 'MEOWOIRS')`) kaydedilir. iOS add-only izni veya albüm kısıtlarında güvenli şekilde doğrudan `Gal.putImage(path)` fallback'i devreye girer.
- **İzin ve geri bildirim:** `hasAccess()` / `requestAccess()` kontrolü yapılır; başarı, izin reddi (`permissionDenied`), dosya eksikliği (`fileMissing`) ve genel hatalar ayrı kullanıcı bildirimleriyle gösterilir.
- **Save'den ayrım:** Download cihaz galerisine aktarır; Save yalnızca uygulama içi arşive kaydeder.

### Share (Gerçek Native Share Sheet)
- **Servis:** `lib/services/collage/collage_share_service.dart` (`CollageShareService` & `MethodChannelSharePlatformClient`) + `_shareVerifiedCollage`.
- **Native köprüler (değiştirilmeden doğrulandı):**
  - **Android:** `MainActivity.kt` üzerindeki `com.limanex.meowoirs/collage_share` kanalı `FileProvider` ile `image/png` MIME tipi, `EXTRA_STREAM`, `ClipData.newRawUri` ve `FLAG_GRANT_READ_URI_PERMISSION` kullanarak gerçek PNG dosyasını paylaşır (hem `app_flutter/collages` hem `cacheDir` destekli).
  - **iOS:** `AppDelegate.swift` üzerindeki `com.limanex.meowoirs/collage_share` kanalı `UIActivityViewController(activityItems: [fileUrl])` + iPad popover konumu ile gerçek PNG dosyasını paylaşır (`Info.plist` fotoğraf kütüphanesi izin anahtarları mevcut).
- Paylaşım konu başlığı (`subject`) kolajın başlığı (`project.title`) olarak aktarılır; boş metin veya yalnızca dosya yolu paylaşılmaz.

---

## 6. Watermark Enforcement & Countdown Ayrımı

### Merkezi Güvenlik Mimarisi
Watermark kuralı yalnızca UI'da değil, **4 katmanda** zorunlu uygulanır:
1. **Policy (`lib/domain/early_access/collage_access_policy.dart`):** `CollageEditorAccess.mustIncludeBranding` yalnızca `entitlementState == PremiumEntitlementState.premium` olduğunda `false` dönebilir.
2. **Settings UI & Callback Guard (`lib/features/settings/settings_screen.dart`):** Free kullanıcıya "Show MEOWOIRS Branding" toggle'ı kilitli gösterilir ve `_showCollageBrandingDialog` callback'i içinde canlı `premiumEntitlementStateProvider` tekrar doğrulanır.
3. **Repository (`lib/data/repositories/collage_repository.dart`):** `createCollage` ve `updateCollage` çağrıları `editorAccess.shouldIncludeBranding(...)` ile Free kullanıcılar için `includeAppBranding = true` değerini zorunlu kılar.
4. **Export & Delivery Pipeline (`lib/services/collage/collage_export_service.dart`):**
   - `exportBoundaryForProject` / `exportPngBytesForProject`: Free kullanıcı `includeBranding: false` geçse dahi watermark zorunlu uygulanır.
   - `prepareVerifiedDeliveryFile`: Download ve Share çağrılarının tamamı bu merkezi doğrulamadan geçer:
     - **Aynı kayıt tutarlılığı:** Save sırasında seçilen `watermarkCorner` SQLite'a kaydedilir; aynı kaydın Download ve Share çıktıları aynı watermarklı PNG dosyasını ve köşesini korur.
     - **Premium kaybı / eski unwatermarked kayıt:** Kullanıcı daha önce Premium iken watermark olmadan kaydettiği (veya legacy) bir kolajı Free durumdayken Download veya Share etmeye çalışırsa, orijinal kayıt/dosya bozulmadan `<tempDir>/meowoirs_collage_share/` altında anlık zorunlu MEOWOIRS watermarklı geçici PNG üretilir ve teslim edildikten sonra temizlenir.

### 90 Gün + 12 Saat Countdown Ayrımı (Kritik Kural)
- `EarlyAccessEngine` countdown'ı tamamen sona ermiş olsa bile (`clock` 2028 yılına alınarak test edildi) Free kullanıcının `PremiumEntitlementState.free` statüsü değişmez.
- Countdown bitişi Free kullanıcıya "Show MEOWOIRS Branding" ayarını **açmaz** ve export/save/download/share watermark zorunluluğunu **kaldırmaz**.
- Yalnızca aktif RevenueCat `premium` entitlement sahibi kullanıcılar Settings üzerinden branding'i kapatıp yeniden açabilir.

---

## 7. Free / Premium Test Sonuçları (16 Zorunlu Senaryo + Tam Regresyon)

Yeni oluşturulan `test/collage/saved_collages_export_watermark_test.dart` dosyası 16 zorunlu senaryonun tamamını ve Collage Studio kısayol kartını otomatik olarak doğrular:

| # | Senaryo | Durum |
|---|---|---|
| 1 | Save gerçek PNG görsel + thumbnail + Drift metadata oluşturuyor (galeriye yazmıyor) | **GEÇTİ** |
| 2 | Kayıtlı kolaj gerçek dosya-tabanlı SQLite DB kapatılıp yeniden açıldığında korunuyor | **GEÇTİ** |
| 3 | Saved Collages ekranı empty-state, liste, rozet, detay ve tam ekran görüntüleyiciyi doğru çalıştırıyor | **GEÇTİ** |
| 4 | Silme işlemi hem SQLite kaydını hem tam PNG + thumbnail dosyalarını temizliyor | **GEÇTİ** |
| 5 | Download gerçek PNG görselini cihaz galerisine (`MEOWOIRS` albümü) aktarıyor | **GEÇTİ** |
| 6 | Share gerçek PNG görselini ve başlığını native share sheet köprüsüne gönderiyor | **GEÇTİ** |
| 7 | Free Save işleminde zorunlu MEOWOIRS watermark piksel seviyesinde doğrulanıyor | **GEÇTİ** |
| 8 | Free Download işleminde aynı kaydın birebir aynı watermarklı PNG ve köşesi aktarılıyor | **GEÇTİ** |
| 9 | Free Share işleminde aynı kaydın birebir aynı watermarklı PNG ve köşesi paylaşılıyor | **GEÇTİ** |
| 10 | Free kullanıcı Settings üzerinden branding ayarını değiştiremiyor (UI + callback guard) | **GEÇTİ** |
| 11 | 90g+12s countdown tamamen bittikten sonra (2028 saati) Free watermark zorunluluğu devam ediyor | **GEÇTİ** |
| 12 | Premium kullanıcı Settings üzerinden "Show MEOWOIRS Branding" tercihini kapatıp açabiliyor | **GEÇTİ** |
| 13 | Premium branding kapalıyken yeni Save/Download/Share çıktıları watermark içermiyor; yeniden açıldığında içeriyor | **GEÇTİ** |
| 14 | Premium entitlement kaybolduğunda Free kuralları derhal uygulanıyor (yeni kayıt + eski unwatermarked kaydın Download/Share akışı zorunlu watermarklı) | **GEÇTİ** |
| 15 | Capture hatası, DB commit hatası rollback (0 orphan dosya), galeri izni reddi ve share hataları gerçek hata mesajlarıyla yönetiliyor | **GEÇTİ** |
| 16 | Mevcut Drift v3 veritabanı v4'e kayıpsız migrate ediliyor ve eski projeler açılmaya devam ediyor | **GEÇTİ** |

### Tam Regresyon & Statik Analiz Sonucu
- **Komut:** `flutter test --no-pub test/collage/ test/database/ test/domain/ test/purchases/ test/release/ test/services/`
- **Sonuç:** **`409 / 409` GEÇTİ** (`0` başarısız, `0` atlanan).
- **Statik Analiz:** `flutter analyze --no-pub lib test/collage test/database` → **0 error, 0 warning** (183 mevcut `info` — ağırlıklı Flutter 3.50 `material.dart` geçiş bilgisi).

---

## 8. Regresyon ve Güvenlik Doğrulaması

- **Android native / Premium sistemi:** Hiçbir Android native dosyası (`android/...`) değiştirilmedi.
- **RevenueCat entitlement & paket kimlikleri:** Değiştirilmedi (`premium` entitlement korunuyor).
- **Legal version `1.2`:** Değiştirilmedi (`test/release/release_metadata_test.dart` ve `test/services/optional_diagnostics_consent_test.dart` geçti).
- **Firebase consent davranışı:** Değiştirilmedi (`test/services/optional_diagnostics_consent_test.dart` geçti).
- **iOS Preview / Release workflow (`codemagic.yaml`):** Değiştirilmedi.
- **Kullanıcı yerel değişiklikleri:** Önceden mevcut `app_config.dart`, `pubspec.yaml`, `release_metadata_test.dart` (`versionCode` 20) ve `../components.json` değişiklikleri korundu.

---

## 9. Bilinen Eksikler / Cihaz Üzeri Doğrulama Notları

1. **Fiziksel iOS / Android cihaz doğrulaması:** Native galeri (`Gal.putImage(..., album: 'MEOWOIRS')`) ve native paylaşım (`UIActivityViewController` / Android `Intent.createChooser` + `FileProvider`) akışları Dart birim/widget testlerinde spy istemcilerle uçtan uca doğrulandı; gerçek iOS Photo Library add-only izni ve Android 13+/14+ Scoped Storage davranışı bir sonraki gerçek cihaz / TestFlight Preview build'inde canlı kontrol edilmelidir.
2. **Legacy (v1–v3) `exportedFilePath == null` kayıtlar:** Eski sürümlerde sadece editör state'i kaydedilmiş ama PNG üretilmemiş kolajlar Saved Collages ekranında güvenli fallback ile görünür ve açılıp düzenlenebilir; kullanıcı o kaydı tekrar Save ettiğinde gerçek PNG, thumbnail ve metadata otomatik olarak üretilir.
3. **Android geçici doğrulama dosyalarının temizliği:** Free kullanıcı daha önce Premium iken üretilmiş unwatermarked bir kaydı Android'de paylaştığında, alıcı uygulamanın `FileProvider` URI'sini okuyabilmesi için geçici watermarklı kopya `meowoirs_collage_share/` içinde hemen silinmez; mevcut `CollageShareService.cleanupStaleTempShareFiles()` mekanizmasıyla (15 dk TTL) temizlenir.
