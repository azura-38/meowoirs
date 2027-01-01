# MEOWOIRS — Single IAP Review Screenshot Report
### (Önceki iki analiz talebini de kapsar: capture failure + blank screen)

**Tarih:** 26 Aralık 2026 · **Branch:** `test/firebase-privacy-remediation` @ `c3a0160` (çalışma ağacı; **commit/push yapılmadı**)

---

## 1. Kök Neden Analizi (kanıtlı)

### 1.1 Kanıt — yerel artifact incelemesi
`C:\Users\olum3\Downloads\meowoirs_7_artifacts\iap_monthly_review.png` (Codemagic build `6b300c8a2ec2fb6a1d458765`):
- **1206×2622 piksel**, **RGBA** (alpha var), 74.747 bayt.
- Piksel analizi: içerik yalnızca satır 0–110 (iOS status bar); geri kalan **saf beyaz (255,255,255)**.

### 1.2 Step 10 `exit 1` nedeni (kanıtlı)
- Boyut kontrolü **geçmişti**: artifact 1206×2622 (iPhone 16/17 Pro native çözünürlüğü — beklenenle birebir aynı).
- Screenshot **RGBA** olduğu için `HAS_ALPHA=yes` dalı çalıştı: `sips -s format bmp …` → `sips -s format png …` → `test "$(sips -g hasAlpha …)" = "no"`.
- Artifact hâlâ RGBA ve dosya adı yerinde olduğundan **hata tam olarak bu alpha-düzleştirme bloğunda, PNG'nin üzerine yazılmadan önce** oluştu.
- **Kesinleştirilemeyen:** bloğun hangi komutunun exit 1 verdiği (`sips bmp` desteği mi, dönüşüm sonrası `hasAlpha` hâlâ `yes` mı) — `sips` stderr'i loglanmadı. Yeni akış bu kodun tamamını kaldırdı (bkz. §2.5), bu belirsizlik ortadan kalktı.

### 1.3 Beyaz ekran nedeni (kanıtlanan + kanıtlanamayan)
- **Kanıtlanan:** Uygulama foreground'daydı (status bar render edilmiş) ama **Flutter ilk frame'i hiç gelmedi** — ekran, şablonla birebir aynı beyaz `LaunchScreen.storyboard`'da takılıydı (tema rengi `cream` değil saf beyaz çıktı; bu paywall ekranının render edilmediğini kanıtlar).
- **Kanıtlanan:** Native dosyalar Flutter 3.50.1 resmi şablonuyla birebir aynı: `AppDelegate.swift` (FlutterImplicitEngineDelegate), `SceneDelegate.swift`, Info.plist anahtarları, `Main.storyboard` + `LaunchScreen.storyboard` (md5 eşit).
- **Kanıtlanan:** `main()`'deki `runApp` öncesi await'ler hata-yutar (`LocalPhotoStorage.warmUpDocumentsDirectory` try/catch; Drift `LazyDatabase` lazy; capture seeding'i production onboarding ile aynı `completeOnboarding` çağrısı).
- **Kanıtlanamayan:** Uygulamanın stdout/stderr'i yakalanmamıştı (`simctl launch --console-pty` kullanılmıyordu) → Dart `main()`'de bir exception mı oluştu yoksa engine/isolate mi başlamadı **kesinleştirilemedi**. Aynı imzanın iki bağımsız iOS çalıştırmasında görülmesi (FlyTrap release IPA `app_state_not_running` + bu simulator debug build) app-level bir iOS başlangıç sorununa işaret ediyor; bu ayrı bir inceleme konusu.
- **Yeni akış bu boşluğu kapattı:** `--console-pty` ile tüm uygulama konsolu log dosyasına alınır ve her başarısızlıkta build log'una basılır; ayrıca otomatik doğrulama, beyaz/eksik ekranı explicit hata ile build'i düşürür.

---

## 2. Uygulanan Sadeleştirilmiş Tek-Screenshot Akışı

### 2.1 `meowoirs_flutter/lib/core/config/preview_screenshot_config.dart`
- Plan seçimi artık hem launch ortamından (`SIMCTL_CHILD_MEOWOIRS_PREVIEW_PAYWALL_PLAN`, simctl) hem compile-time `--dart-define=MEOWOIRS_PREVIEW_PAYWALL_PLAN` fallback'inden okunur (integration test'in capture modunu açabilmesi için). **Çift kapı korunuyor:** `MEOWOIRS_INTERNAL_TEST=true` + iOS; production'da her getter etkisiz.

### 2.2 `premium_paywall_screen.dart` — `captureMode` (varsayılan `false`)
- **Preview uyarısı:** "StoreKit Preview — … purchases are disabled in this preview build" banner'ı **yalnızca capture modunda gizlenir** (`isPreviewCatalogActive && !widget.captureMode`). Production/Android/normal preview davranışı değişmedi.
- **Dinamik çerçeveleme:** Sabit offset (1112) kaldırıldı. Capture modunda:
  - İlk plan kartı + Privacy linki `GlobalKey` ile işaretlenir; `ListView.cacheExtent = 6000` ile tüm bölümler eagerly build edilir (lazy build yüzünden alttaki anchor'ın context'i null kalma sorunu bu görevde keşfedilip düzeltildi).
  - `RenderAbstractViewport.getOffsetToReveal` ile **gerçek cihaz layout'undan** kart üstü ve privacy altı hesaplanır; sığıyorsa pencereyi kartlar→Privacy aralığını kaplayacak şekilde ayarlar, sığmıyorsa kart üstüne hizalar ve `fits=false` loglar.
  - `debugPrint('PAYWALL_CAPTURE_FRAME fits=… viewport=… cardTop=… privacyBottom=… span=… offset=…')` → console-pty loguna düşer (CI'da görünür kanıt).
- Production paywall UI/fiyat/ürün ID/trial davranışı değişmedi (`captureMode=false`'da tüm kod yolları eskisi gibi).

### 2.3 `app_router.dart`
- `/premium` route'u `captureMode: PreviewScreenshotConfig.isPaywallCaptureMode` geçirir (yine yalnız capture modunda aktif; route/navigasyon production'da aynı).

### 2.4 `integration_test/iap_review_paywall_flow_test.dart` (gerçek widget etkileşimi)
Simülatörde çalışır (`flutter test integration_test/... -d <UDID>` + dart-define'lar):
- Gerçek `app.main()` → capture entry → gerçek `PremiumPaywallScreen`.
- Doğrular: `MEOWOIRS PREMIUM` başlığı; **üç plan kartı + $4.99/$13.50/$26.00**; preview uyarısının gizli olduğu; monthly seçili → trial rozeti + trial satırı + CTA "Free Trial"; **gerçek tap:** 3 Months → CTA `$13.50` + trial satırı kaybolur; 6 Months → `$26.00`; Monthly → trial geri gelir; renewal notice + CTA + Terms + Privacy mevcut.

### 2.5 `tool/iap_screenshot_validator.swift` (macOS CoreGraphics + Vision)
Yeni tek doğrulayıcı (`xcrun swift` ile):
1. Native boyut şartı (1206×2622) — iPhone 16/17 Pro native çözünürlüğüyle birebir.
2. **RGBA→RGB düzleştirme** (opaque CGContext → RGB PNG, alpha yok) — kırılgan `sips` BMP hilesi tamamen kaldırıldı.
3. **Beyaz/boş ekran reddi:** non-white piksel oranı < %5 ise fail.
4. **Vision OCR içerik şartları** (gerçek piksel üzerinden): `premium`, `monthly`, `3 months`, `6 months`, `4 99`, `13 50`, `26 00`, `free trial`, `start`, `renew automatically`, `terms of service`, `privacy policy` — **ve** `purchases are disabled` / `storekit preview` **olmamalı**. Eksikse liste halinde fail + exit 1.

### 2.6 `codemagic.yaml` — Step 10 yeniden yazıldı
`10. Capture single IAP review screenshot (internal-test simulator)`:
1. Simulator (iPhone 16 Pro → fallback 17 Pro; native 1206×2622), boot, status bar 9:41, önizleme `Runner.app`'in kopyası korunur (`flutter test integration_test -d` build dizinini test entrypoint'i ile ezer — bu yüzden korunmuş kopya sonradan kurulur).
2. **`flutter test integration_test/iap_review_paywall_flow_test.dart -d <UDID>`** (dart-define: RC key, INTERNAL_TEST=true, PLAN=monthly) — gerçek etkileşim doğrulaması.
3. Korunmuş preview app'i kur → `SIMCTL_CHILD_…PLAN=monthly xcrun simctl launch --console-pty` (arka planda, log dosyasına) → 15 sn → `launchctl list` ile **app'in gerçekten çalıştığı** kontrolü → `xcrun simctl io <UDID> screenshot` → terminate → console log'un son 80 satırı build log'una basılır.
4. `xcrun swift tool/iap_screenshot_validator.swift <raw> <out> 1206 2622` — başarısızsa build düşer.
5. Artifact: yalnızca **`meowoirs_iap_review.png`** (eski `iap_*_review.png` artifact satırları kaldırıldı).

### 2.7 Diğer
- `pubspec.yaml`: `integration_test` dev bağımlılığı eklendi (test altyapısı; production bağımlılığı değil).
- **Veri kurtarma notu:** Çalışma ağacındaki `codemagic.yaml`, bu oturum sırasında beklenmedik biçimde **P2 öncesi (a80c1a6) sürüme dönmüş** bulundu. Dosya, `HEAD (c3a0160)` içeriği + yeni step 10 dönüşümüyle yeniden inşa edildi → **P2 değişiklikleri korundu** (release + android workflow'ları HEAD ile birebir aynı doğrulandı).
- Ayrıca `flutter pub get` sırasında silinen l10n üretilmiş dosyaları `flutter gen-l10n` ile geri üretildi (içerik farkı yok — yalnızca satır sonu).

---

## 3. Doğrulama Sonuçları (bu makinede)

| Kontrol | Sonuç |
|---|---|
| `flutter analyze` (tüm proje + integration_test) | **0 hata**; 4 uyarı — hepsi HEAD'de de mevcut (`unused_import` ×3 + `unnecessary_cast`, `iap_review_screenshot_mode_test.dart` ve `storekit_preview_catalog_test.dart`); 278 info (çoğu repo genelinde `material.dart` deprecation; yeni koda ait 2 info: `cacheExtent` deprecation, integration test doc comment `<UDID>`) |
| `flutter test test/premium/iap_review_screenshot_mode_test.dart` + `storekit_preview_catalog_test.dart` | **20/20 geçti** (3 yeni captureMode testi: banner gizleme, auto-frame >500px, captureMode false'ta banner korunması) |
| `codemagic.yaml` YAML + tutarlılık | ✅ geçerli; **release + android workflow'ları HEAD ile birebir aynı**; yalnız step 10 + 2 artifact satırı değişti |
| Tam süit (`flutter test --no-pub`) | **1198/1198 geçti — `All tests passed!`** (aynı ağaçla iki bağımsız koşu: ikisi de 1198/1198) |

### 3.1 Commit öncesi doğrulama (Final IAP Capture Pre-Push Verification)
| # | Kontrol | Sonuç |
|---|---|---|
| 1 | `flutter test --no-pub` tam paket | ✅ 1198/1198 `All tests passed!` |
| 2 | `flutter analyze` | ✅ 0 hata; 4 uyarı — tamamı HEAD'de mevcut (yeni kod uyarı eklemedi); 278 info |
| 3 | `integration_test/iap_review_paywall_flow_test.dart` mevcut + Codemagic komutuyla aynı ad | ✅ dosya var; `codemagic.yaml:697` aynı yolu kullanıyor |
| 4 | `codemagic.yaml` diff | ✅ YAML parse karşılaştırması: `meowoirs-ios-release` ve `meowoirs-android-internal` HEAD ile birebir aynı; simulator workflow 11/11 adım aynı, yalnız step 10 değişti + `artifacts` yalnız `meowoirs_iap_review.png` satırlarıyla değişti; P2 Firebase adımları (consent-gated `firebase_ios_options.dart` üretimi, release + simulator) yerinde |
| 5 | Değişen dosya incelemesi | ✅ `preview_screenshot_config.dart` (çift kapı korunmuş), `main.dart` (HEAD'de zaten commit'li capture seeding, değişmemiş), `app_router.dart` (`captureMode` yalnız capture'da), `premium_paywall_screen.dart` (tüm yeni yollar `captureMode`/`isPreviewCatalogActive` ardında), integration test, Swift validator (boyut + non-white + OCR + yasaklı metin) |
| 6 | Production paywall davranışı | ✅ `captureMode` varsayılan `false`; production release'de `MEOWOIRS_INTERNAL_TEST` tanımlı değil → `isPaywallCaptureMode=false`. Banner koşulu, paket key'leri, Privacy key'i, `cacheExtent`, scroll davranışı captureMode=false'ta eski haliyle. `storekit_preview_catalog.dart`, `revenuecat_*`, `crashlytics/*`, `main.dart` HEAD'e göre değişmemiş (fiyatlar/ürün ID'leri/trial/terms aynı) |
| 7 | Kullanıcı değişiklikleri | ✅ `pubspec.yaml` 0.2.0+20, `app_config.dart` versionCode 20, `release_metadata_test.dart` 20 beklentisi yerinde; `md files/` (54 dosya) ve `components.json` korunmuş |
| 8 | Secret taraması | ✅ Değişen dosyalar + yeni dosyalar + untracked listesinde API key / private key / password / GoogleService-Info / google-services.json / keystore eşleşmesi yok |

**Gerçek `meowoirs_iap_review.png`:** Bu makinede üretilemez (macOS simulator gerekli) — **sahte görsel üretilmedi**. Codemagic'te `test/firebase-privacy-remediation` @ bu değişikliklerin commit'lenmiş haliyle (mevcut commit `c3a0160` sonrası yeni bir commit gerekir) simulator workflow'u tetiklendiğinde: beyaz/eksik ekran veya eksik içerik **otomatik olarak build'i düşürür**; başarılıysa artifact olarak tek `meowoirs_iap_review.png` yayınlanır. Başarısızlıkta build log'unda `PAYWALL_CAPTURE_FRAME` satırı ve uygulama konsolu (`--console-pty`) kök nedeni doğrudan gösterir.

## 4. Bilinen Sınırlar / CI'da Kanıtlanacaklar
- `flutter test integration_test -d` + `xcrun swift` doğrulayıcı yalnız macOS'ta çalışır — ilk gerçek koşturma kullanıcının CI tetiklemesiyle olur.
- **Kapsam geometrisi:** kartlar+deneme+renewal+CTA+Terms+Privacy'nin tek viewport'a sığması gerçek font metriklerine bağlı; auto-frame sığmıyorsa `fits=false` loglar ve OCR eksik içerikle build'i düşürür — bu durumda karar (kadraj/aygıt) raporlanır, sessizce geçilmez.
- Önceki beyaz ekranın Dart/engine kökü konsol logu olmadan kanıtlanamadı; yeni akış bunu gözlemlenebilir kıldı (bkz. §1.3).
