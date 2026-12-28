# MEOWOIRS — GitHub Actions iOS Simulator Preview Implementation Report

**Tarih:** 27 Aralık 2026
**Branch:** `test/firebase-privacy-remediation` @ `50c7d83` (çalışma ağacı; **commit/push yapılmadı**)
**Kapsam:** Yalnızca `.github/workflows/ios-simulator-preview.yml` oluşturuldu. Uygulama kaynakları, `codemagic.yaml`, `pubspec.*`, Firebase/RevenueCat/AdMob yapılandırmaları ve kullanıcı değişiklikleri değiştirilmedi.

---

## 1. Oluşturulan dosya

- **`.github/workflows/ios-simulator-preview.yml`** (yeni, tek workflow dosyası; repo'da önceden `.github/` yoktu)
- **`MEOWOIRS_GITHUB_ACTIONS_IMPLEMENTATION_REPORT.md`** (bu rapor)

Codemagic `meowoirs-ios-simulator-preview` workflow'unun GitHub Actions'a birebir portu (17 adım):

| # | Adım | Not |
|---|---|---|
| 1 | Checkout (`actions/checkout@v4`, `persist-credentials: false`) | — |
| 2 | Flutter 3.50.1 (`subosito/flutter-action@v2`, `channel: stable`, `cache: true`) | Codemagic ile aynı sürüm |
| 3 | Ortam / Xcode / simulator / secret doğrulama | `xcodebuild -version`, `flutter --version`, `simctl list runtimes`, `simctl list devices available` loglanır; `REVENUECAT_IOS_API_KEY` (`appl_*`) zorunlu; `FIREBASE_IOS_CONFIG` opsiyonel (değerler loglanmaz); gerekli proje dosyaları kontrol; **simulator seçimi: iPhone 17 Pro → fallback iPhone 16 Pro**, UDID + cihaz adı `$GITHUB_ENV`'e yazılır; bulunamazsa anlaşılır hata |
| 4 | `flutter pub get` (log: `build-logs/pub-get.log`) | — |
| 5 | `dart analyze --no-fatal-warnings lib test` + `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test` | Codemagic ile aynı bayraklar (repo'da HEAD'den gelen 4 uyarı / 282 info var; düz `flutter analyze` exit 1 veriyor — bkz. §5) |
| 6 | `flutter test --no-pub` (log: `build-logs/flutter-test.log`) | 1198 test |
| 7 | Firebase iOS Dart options — **yalnız `FIREBASE_IOS_CONFIG` secret'ı varsa** | Codemagic step 5'in birebir aynısı; secret yoksa committed boş placeholder korunur (Debug build Firebase'i hiç başlatmaz); değerler loglanmaz |
| 8 | AdMob **test** App ID (`ca-app-pub-3940256099942544~1458002511`) → workspace `ios/Runner/Info.plist` | Yalnız CI çalışma alanı; production reklam kimlikleri değişmez |
| 9 | `pod install` (log: `build-logs/pod-install.log`) | — |
| 10 | Xcode workspace + `Runner` scheme + StoreKit doğrulama | `xcodebuild -list -workspace ios/Runner.xcworkspace`; 3 ürün ID `ios/Runner/MeowoirsStoreKitPreview.storekit` içinde; scheme dosyası `.storekit`'e referans veriyor |
| 11 | `flutter build ios --simulator --debug --no-codesign` + dart-define'lar | `REVENUECAT_IOS_API_KEY` (secret, `env:` üzerinden), `MEOWOIRS_INTERNAL_TEST=true`, `MEOWOIRS_PREVIEW_PAYWALL_PLAN=monthly`; log: `build-logs/xcode-simulator-build.log` |
| 12 | `Runner.app` doğrulama + korunmuş kopya + ZIP | bundle id `com.limanex.meowoirs`, `Flutter.framework`/`App.framework`, `Assets.car`, ≥6 font, 10 örnek kedi fotoğrafı, `GoogleService-Info.plist` YOK, `GADApplicationIdentifier` test ID, `lipo` simulator slice; **`Runner.app` integration test'ten önce `$GITHUB_WORKSPACE/.preview-app/Runner-preview.app` konumuna kopyalanır**; `MEOWOIRS-iOS-Simulator-Preview.zip` üretilir |
| 13 | Simulator boot + `bootstatus` + `status_bar override` (9:41, %100, wifi 3, cellular 4) | `$UDID` (step 3'ten) |
| 14 | Integration test: `flutter test integration_test/iap_review_paywall_flow_test.dart -d "$UDID" --no-pub --dart-define=REVENUECAT_IOS_API_KEY=… --dart-define=MEOWOIRS_INTERNAL_TEST=true --dart-define=MEOWOIRS_PREVIEW_PAYWALL_PLAN=monthly` | Tam stack trace `build-logs/integration-test.log`'a `tee` ile yazılır; `set -o pipefail` sayesinde hata gizlenmez |
| 15 | Korunmuş preview app'i yeniden kur → `SIMCTL_CHILD_MEOWOIRS_PREVIEW_PAYWALL_PLAN=monthly xcrun simctl launch --console-pty` → 15 sn → `launchctl list` canlılık kontrolü → `xcrun simctl io screenshot` → terminate → console log son 80 satırı → shutdown | Uygulama konsolu: `build-logs/iap_capture_app.log` (Dart exception veya `PAYWALL_CAPTURE_FRAME` satırı burada görünür) |
| 16 | `xcrun swift tool/iap_screenshot_validator.swift <raw> <out> 1206 2622` | Boyut 1206×2622, RGBA→RGB, non-white ≥ %5, Vision OCR zorunlu metinler (premium, monthly/3 months/6 months, $4.99/$13.50/$26.00, free trial, start, renew automatically, terms of service, privacy policy) ve yasaklı metinler (purchases are disabled / storekit preview); ayrıca çıktı dosyası > 0 byte; rapor `build-logs/screenshot-validation.log`; başarısızsa `exit 1` |
| 17 | `actions/upload-artifact@v4` — ad `meowoirs-ios-simulator-preview`, `retention-days: 7`, `if: always()`, `if-no-files-found: warn` | `meowoirs_flutter/build/iap_review_screenshots/meowoirs_iap_review.png`, `meowoirs_flutter/build/ios/iphonesimulator/MEOWOIRS-iOS-Simulator-Preview.zip`, `build-logs/**` (build/test/analyze/pod/validation logları + app console). Başarısızlıkta da yüklenir. |

---

## 2. Workflow tetikleme yöntemi

- Yalnızca **`on: workflow_dispatch`** (manuel). Push/PR/schedule/tag tetikleyicisi yok.
- Job guard: `if: ${{ github.repository == 'azura-38/meowoirs' && github.ref == 'refs/heads/test/firebase-privacy-remediation' }}` — başka repo veya branch'te job çalışmaz (workflow_dispatch dropdown'undan başka branch seçilse bile).
- `permissions: contents: read` (tek izin; yazma yok).
- `concurrency: group: ios-simulator-preview-${{ github.ref }}, cancel-in-progress: false`.
- `timeout-minutes: 60`.
- İmzalama (`ios_signing`, certificates), IPA üretimi, TestFlight/App Store gönderimi, release/deployment adımı yok.

---

## 3. Runner ve Simulator seçimi

- `runs-on: macos-latest` (GitHub-hosted, Apple Silicon).
- Step 3 logları: `uname -a`, `xcodebuild -version`, `flutter --version`, `xcrun simctl list runtimes`, `xcrun simctl list devices available`.
- Seçim: `xcrun simctl list devices available` içinde **`iPhone 17 Pro (`** önce aranır; yoksa **`iPhone 16 Pro (`**; ikisi de yoksa açık hata mesajı + mevcut cihaz listesi ile `exit 1`.
- Seçilen `SIM_DEVICE_NAME`, runtime/device satırı ve `UDID` loglanır; `UDID` sonraki adımlara `$GITHUB_ENV` ile aktarılır.
- Her iki cihaz da 402×874 pt @3x = **1206×2622 px**; validator beklentisi sabit `1206 2622`.

---

## 4. Kullanılması gereken Secrets

GitHub → Repository → **Settings → Secrets and variables → Actions → New repository secret**:

| Secret | Zorunlu | Açıklama |
|---|---|---|
| `REVENUECAT_IOS_API_KEY` | **Evet** | RevenueCat iOS Public SDK key, `appl_` ile başlamalı. Eksik/yanlış formatta step 3 açık hatayla durur. Yalnız step 3 (varlık kontrolü), step 11 (build dart-define) ve step 14 (test dart-define) içinde `env:` üzerinden geçer; değeri hiçbir yerde `echo` edilmez. |
| `FIREBASE_IOS_CONFIG` | Opsiyonel | Base64 `GoogleService-Info.plist`. Varsa step 7 Codemagic ile aynı şekilde workspace `firebase_ios_options.dart`'ı üretir (değerler loglanmaz). Yoksa committed boş placeholder kalır — Debug simulator build'i Firebase/Crashlytics'i hiç initialize etmediği için yeterlidir. |

- Secret değerleri workflow dosyasına yazılmadı; `GoogleService-Info.plist`, keystore, API key dosyaları repoya eklenmedi.
- Step 12 `Runner.app` içinde `GoogleService-Info.plist` bulunmadığını doğrular.

---

## 5. Yapılan statik kontroller

| Kontrol | Sonuç |
|---|---|
| YAML syntax (PyYAML 6.0.5 `safe_load`) | ✅ Geçerli; `on: {workflow_dispatch: }`, `permissions`, `concurrency`, 1 job, 17 step beklendiği gibi parse edildi |
| **actionlint** (npm `actionlint@2.0.6`, wasm, `run(source, path)` API) | ✅ **0 bulgu** (`[]`) — syntax, `${{ }}` ifadeleri, `env`/`if` kullanımı, action input'ları temiz |
| `bash -n` — workflow'daki 15 `run:` script'inin tamamı | ✅ Hepsi sözdizimsel olarak geçerli |
| Path/komut doğrulaması (gerçek repo ağacına karşı) | ✅ `meowoirs_flutter/` proje dizini; `integration_test/iap_review_paywall_flow_test.dart`; `tool/iap_screenshot_validator.swift`; `ios/Podfile`; `ios/Runner.xcworkspace/contents.xcworkspacedata`; `ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme` (`MeowoirsStoreKitPreview.storekit` referansı satır 66); `ios/Runner/MeowoirsStoreKitPreview.storekit` (3 ürün ID); `assets/images/showcase_cats` = 10 `.jpg`; `assets/fonts` = 6 `.ttf` |
| Dart define'ların teste aktarımı | ✅ Step 14 komutu Codemagic step 10 ve test dosyası başlığıyla birebir aynı: `--dart-define=REVENUECAT_IOS_API_KEY=…`, `--dart-define=MEOWOIRS_INTERNAL_TEST=true`, `--dart-define=MEOWOIRS_PREVIEW_PAYWALL_PLAN=monthly`. `PreviewScreenshotConfig` önce `SIMCTL_CHILD_…` ortamına, boşsa compile-time `MEOWOIRS_PREVIEW_PAYWALL_PLAN`'a bakar — test sürecinde ortam olmadığından dart-define fallback'i kullanılır |
| Git durumu | ✅ `git status`: yeni dosya yalnız `.github/workflows/ios-simulator-preview.yml` (+ bu rapor ve önceki plan raporu untracked); `codemagic.yaml` HEAD ile aynı (`git diff --quiet` → SAME); uygulama kaynağı/pubspec/Firebase/RevenueCat/AdMob tracked dosyalarında bu görevde değişiklik yok (mevcut `M`/`D`/untracked kullanıcı değişiklikleri duruyor) |
| Kullanıcı değişiklikleri | ✅ `pubspec.yaml` `version: 0.2.0+20`; `app_config.dart` `versionCode = 20`; `release_metadata_test.dart` 20 beklentisi; `md files/` 54 dosya; `components.json` yerinde |
| `flutter analyze` gerçek çıkış kodları (karar gerekçesi) | Düz `flutter analyze --no-pub` → **exit 1** (HEAD'den gelen 4 uyarı: 3 `unused_import`, 1 `unnecessary_cast`); `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test` → **exit 0** (280 issue). Workflow, Codemagic ile aynı bayrakları kullanır; hatalar yine fatal. |
| Secret taraması | ✅ Workflow dosyasında secret değeri yok; yalnız `${{ secrets.* }}` referansları; loglama yok |

### Codemagic'teki `integration_test/iap_review_paywall_flow_test.dart:57` `Bad state: No element` hatası hakkında not

- Satır 57: `await tester.scrollUntilVisible(card, 200, scrollable: scrollable);` — `scrollable` satır 48'de `find.byType(Scrollable).first` olarak tanımlı.
- Flutter 3.50.1 `WidgetController.scrollUntilVisible` ilk iş olarak `widget<Scrollable>(scrollable!)` çağırır (`packages/flutter_test/lib/src/controller.dart:2428`); bu `scrollable.evaluate().single` demektir. Eşleşme 0 ise Flutter'ın fırlattığı hata tam olarak **`Bad state: No element`**'dir.
- Yani statik olarak kaynak finder: **`find.byType(Scrollable).first`** — çağrı anında widget ağacında hiç `Scrollable` yoktu (paywall `ListView`, key `premium_paywall_scroll_view`, ağaçta değildi veya başka bir ekran render ediliyordu). Root cause'u kesinleştirmek için o koşunun gerçek stack trace'i gerekir.
- Bu görevde test dosyası **değiştirilmedi**; workflow step 14 çıktının tamamını `build-logs/integration-test.log`'a yazar ve step 17 başarısızlıkta da artifact olarak yükler — hata gizlenmez, gerçek stack trace korunur.

---

## 6. Bilinen riskler

| Risk | Etki | Mevcut azaltma |
|---|---|---|
| `macos-latest` görüntüsünde **iPhone 17 Pro simülatörü (iOS 26 runtime) olmayabilir** | İlk tercih bulunamaz | iPhone 16 Pro fallback (aynı 1206×2622); ikisi de yoksa açık hata + cihaz/runtime listesi logu |
| `macos-latest` Xcode sürümü Flutter 3.50.1 ile uyumsuz olabilir | Build hatası | Step 3 gerçek `xcodebuild -version` + `flutter --version` loglar; gerekirse runner image sabitlemesi ayrı onay gerektirir |
| GitHub-hosted macOS runner dakikaları ücretli (10× çarpan) | Maliyet | Manuel `workflow_dispatch` + concurrency + 60 dk timeout |
| Headless runner'da ilk frame / simulator boot gecikmesi | Boş/beyaz screenshot | 15 sn bekleme + `launchctl list` canlılık kontrolü + `--console-pty` logu + Swift validator (non-white + OCR) başarısızsa build düşer |
| İlk adımlarda (checkout/Flutter kurulumu) hata olursa `build-logs/` oluşmamış olur | Artifact boş kalabilir | `if-no-files-found: warn`; asıl hata GitHub job log'unda görünür |
| `flutter test integration_test -d` `build/ios/iphonesimulator/Runner.app`'i test entrypoint'iyle ezebilir | Yanlış app görüntüsü | Step 12'de `Runner.app` → `.preview-app/Runner-preview.app` kopyası alınır; step 15 kopyayı kurar |
| `integration_test` paketi `flutter test -d <UDID>` için simülatör runtime + Xcode gerektirir | Simulator yoksa test başlamaz | Step 3 önceden seçer/doğrular; hata açık mesajlı |
| `FIREBASE_IOS_CONFIG` secret'ı yanlış/eksik base64 ise | Step 7 hata verir | Dekodlama + `com.limanex.meowoirs` içerik kontrolü; secret'ı hiç tanımlamamak da geçerli bir seçenek (opsiyonel) |
| StoreKit preview yalnız Xcode scheme'e bağlı; `flutter build` scheme StoreKit testing'i kullanmaz | Preview kataloğu Dart fallback'inden gelir | `MEOWOIRS_INTERNAL_TEST=true` dart-define'ı build + test'te aynı (Codemagic ile birebir) |
| `actions/upload-artifact@v4` varsayılanı hidden dosyaları dışlar | `.meowoirs_iap_review_raw.png` yüklenmez (istenen; validasyon sonrası zaten silinir) | — |

---

## 7. Çalıştırılmamış testler

Bu makine Windows olduğu için aşağıdakiler **çalıştırılmadı** (yalnız statik doğrulama yapıldı):

- Workflow'un GitHub Actions üzerinde gerçek koşusu (macOS runner, Xcode, iOS Simulator gerekir).
- `flutter build ios --simulator --debug --no-codesign` (Codemagic/GitHub macOS gerekir).
- Step 14 integration testinin simülatörde koşusu (`Bad state: No element` tekrar edip etmeyeceği ilk gerçek koşuda görülecek).
- Step 15 `xcrun simctl` capture ve step 16 `xcrun swift tool/iap_screenshot_validator.swift` (macOS + Vision framework gerekir).
- Bu görev kapsamında `flutter test` / `flutter analyze` yeniden koşulmadı; önceki doğrulama sonucu geçerli: **1198/1198 geçti**, analyze 0 hata / 4 önceden var olan uyarı (rapor: `MEOWOIRS_SINGLE_IAP_SCREENSHOT_REPORT.md`).

---

## 8. GitHub Actions üzerinden ilk çalıştırma adımları

1. GitHub repo `azura-38/meowoirs` → **Settings → Secrets and variables → Actions** → `REVENUECAT_IOS_API_KEY` ekle (`appl_…`). `FIREBASE_IOS_CONFIG` opsiyonel.
2. Bu değişiklikleri (`.github/workflows/ios-simulator-preview.yml` + raporlar) `test/firebase-privacy-remediation` branch'ine commit'leyip push et (ayrı onayla).
3. GitHub → **Actions** → **MEOWOIRS iOS Simulator Preview** → **Run workflow** → Branch: `test/firebase-privacy-remediation` → Run.
4. İlk koşuda step 3 logundan runner Xcode sürümü ve seçilen simülatörü (iPhone 17 Pro mu, 16 Pro fallback mi) kontrol et. Fallback kullanıldıysa 1206×2622 yine geçerlidir.
5. Başarıda **Artifacts → `meowoirs-ios-simulator-preview`** (7 gün saklanır) içinden `meowoirs_iap_review.png`, `MEOWOIRS-iOS-Simulator-Preview.zip` ve `build-logs/` içindeki `iap_capture_app.log`, `screenshot-validation.log`, `integration-test.log`, `xcode-simulator-build.log` indirilir.
6. Başarısızlıkta aynı artifact'daki loglar incelenir: `integration-test.log` (step 14 gerçek stack trace), `iap_capture_app.log` (Dart exception / `PAYWALL_CAPTURE_FRAME`), `screenshot-validation.log` (boyut/non-white/OCR eksikleri).

**Not:** `codemagic.yaml` ve mevcut Codemagic workflow'ları değiştirilmedi; GitHub Actions yan yana alternatif olarak eklendi. Main / recovery branch'lerine dokunulmadı; commit, push, merge, stash, reset, clean veya checkout yapılmadı.
