# MEOWOIRS — GitHub Actions iOS Simulator Preview Planı

**Tarih:** 27 Aralık 2026
**Kapsam:** Salt okunur inceleme + uygulama planı. **Hiçbir kod/CI dosyası değiştirilmedi, commit/push yapılmadı.**
**Repo:** `azura-38/meowoirs` · **Branch:** `test/firebase-privacy-remediation` @ `50c7d83`

---

## 1. Tespitler (salt okunur inceleme)

### 1.1 Flutter proje dizini
- Gerçek Flutter projesi: **`meowoirs_flutter/`** (repo kökü Vite/React web + dokümanlar içeriyor; `pubspec.yaml` yalnızca bu alt dizinde).
- Codemagic'te tüm iOS workflow'ları `working_directory: meowoirs_flutter` kullanıyor.

### 1.2 Mevcut `.github/workflows/`
- **`.github/` dizini yok** → üzerine yazılacak mevcut GitHub Actions dosyası yok. Yeni workflow sıfırdan eklenecek.
- Mevcut CI yalnızca `codemagic.yaml` (3 workflow: `meowoirs-ios-release`, `meowoirs-android-internal`, `meowoirs-ios-simulator-preview`). **Bunlara dokunulmayacak.**

### 1.3 Flutter sürümü ve bağımlılıklar
- Codemagic iOS workflow'ları Flutter'ı **`3.50.1`**'e pinliyor (`codemagic.yaml:26`, `:408`); GitHub Actions'ta aynı sürüm pinlenmeli.
- `pubspec.yaml`: `environment: sdk: ^3.14.0`; `version: 0.2.0+20` (çalışma ağacında kullanıcı değişikliği; commit `50c7d83`'te `+19`).
- `pubspec.lock`: 160 paket girdisi; `sdks: dart ">=3.14.0 <4.0.0"`, `flutter ">=3.47.0"`.
- Öne çıkan bağımlılıklar: `flutter_riverpod ^3.5.0`, `go_router ^18.2.0`, `drift ^2.36.0`, `sqlite3_flutter_libs ^0.6.0+eol`, `shared_preferences`, `image_picker`, `gal`, `purchases_flutter ^12.3.0`, `google_mobile_ads ^9.3.0`, `firebase_core ^5.3.0`, `firebase_crashlytics ^6.2.0`, `url_launcher`.
- Dev bağımlılığı olarak yeni eklenen `integration_test` (SDK) ve transitive `flutter_driver`, `webdriver`, `sync_http`, `fuchsia_remote_debug_protocol` lock'a işlendi (`50c7d83`).

### 1.4 iOS Simulator hedefleri
| Değer | Kaynak | Sonuç |
|---|---|---|
| Bundle identifier | `project.pbxproj` (3 config) + Codemagic `BUNDLE_ID` | **`com.limanex.meowoirs`** |
| Scheme | `ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme` | **`Runner`** (workspace: `ios/Runner.xcworkspace`) |
| Deployment target | `project.pbxproj` + `ios/Podfile` | **iOS 15.0** |
| StoreKit preview | `Runner.xcscheme:66` → `ios/Runner/MeowoirsStoreKitPreview.storekit` | Scheme'e bağlı |
| Display name | `ios/Runner/Info.plist` | `Meowoirs` |

### 1.5 `integration_test/iap_review_paywall_flow_test.dart`
- Gerçek `app.main()`'i simülatörde başlatır (`flutter test integration_test/... -d <UDID> --no-pub --dart-define=...`) ve gerçek `PremiumPaywallScreen`'i sürer.
- Doğruladıkları: `MEOWOIRS PREMIUM` başlığı; üç paket kartı (`$rc_monthly`, `$rc_three_month`, `$rc_six_month`) + `$4.99` / `$13.50` / `$26.00`; `premium_storekit_preview_banner` **yok** (capture mode); monthly seçili → trial rozeti + `premium_trial_billing_detail` + CTA `Free Trial`; gerçek tap: 3 Months → trial satırı yok + CTA `$13.50`; 6 Months → `$26.00`; Monthly → trial geri gelir; renewal notice, purchase CTA, Terms ve Privacy butonları mevcut.
- Girdi parametreleri yalnız `--dart-define`: `REVENUECAT_IOS_API_KEY`, `MEOWOIRS_INTERNAL_TEST=true`, `MEOWOIRS_PREVIEW_PAYWALL_PLAN=monthly`.

### 1.6 `PreviewScreenshotConfig` ve `MEOWOIRS_INTERNAL_TEST`
- `MEOWOIRS_INTERNAL_TEST` compile-time `bool.fromEnvironment` — yalnız Simulator Preview build'inde `true`; release IPA'da tanımlı değil.
- `PreviewScreenshotConfig.isPaywallCaptureMode` = `internalTestBuild && iOS && platform` girişi:
  - önce `SIMCTL_CHILD_MEOWOIRS_PREVIEW_PAYWALL_PLAN` (simctl launch ortamı),
  - boşsa `--dart-define=MEOWOIRS_PREVIEW_PAYWALL_PLAN` (integration test fallback'i).
  - `monthly` → `$rc_monthly`, `3months` → `$rc_three_month`, `6months` → `$rc_six_month`.
- Capture modunda: `main.dart` onboarding + Legal Version consent seed eder; router `initialLocation: '/premium'` ve `PremiumPaywallScreen(captureMode: true)`; paywall StoreKit preview uyarısını gizler ve `RenderAbstractViewport` ile gerçek layout'tan otomatik kadrajlar (`PAYWALL_CAPTURE_FRAME …` debug logu). Production'da tüm bu yollar etkisiz.

### 1.7 Firebase / RevenueCat / AdMob hangi koşullarda etkin
- **Firebase/Crashlytics:** Yalnız **Release build + Legal Version kabulü + diagnostics consent `true`** üçlüsü birlikteyken başlar (`CrashlyticsService.enableCollectionIfLegallyConsented` → `_effectiveReleaseMode`). **Debug/Profile build'de hiç initialize edilmez** → Simulator Preview (Debug) Firebase'e hiç bağlanmaz. Bundle'da `GoogleService-Info.plist` yok (CI step 9 bunu ayrıca doğruluyor). Committed `firebase_ios_options.dart` boş placeholder; CI'da `FIREBASE_IOS_CONFIG` (base64 plist) secret'ından workspace'te üretilir, loglanmaz.
- **RevenueCat:** `REVENUECAT_IOS_API_KEY` (`appl_…`) `--dart-define` ile build'e girer (`RevenueCatConfig.iosPublicSdkKey`). `StoreKitPreviewCatalog.isPreviewMode` = `MEOWOIRS_INTERNAL_TEST && !kIsWeb && Platform.isIOS`; gerçek offering boşsa preview kataloğu (`$4.99` 3 günlük trial / `$13.50` / `$26.00`) devreye girer. **Gerçek satın alma başlatılmaz.**
- **AdMob:** Codemagic step 6 `Info.plist`'e Google'ın resmi iOS test App ID'sini (`ca-app-pub-3940256099942544~1458002511`) yalnız CI workspace'inde yazar; Debug build `AdConfig.iosDebugConfig` + `MEOWOIRS_INTERNAL_TEST` ile test ad unit'lerini kullanır.

### 1.8 Codemagic `meowoirs-ios-simulator-preview` referansı (11 adım)
1. Ortam sürümleri + `REVENUECAT_IOS_API_KEY` (`appl_*`) / `FIREBASE_IOS_CONFIG` varlık kontrolü
2. `flutter pub get`
3. `dart analyze --no-fatal-warnings lib test` + `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test`
4. `flutter test --no-pub` (1198 test)
5. `FIREBASE_IOS_CONFIG` → `firebase_ios_options.dart` üretimi (değerler loglanmaz)
6. Simulator AdMob test App ID → `Info.plist`
7. `pod install`
8. `flutter build ios --simulator --debug --no-codesign --dart-define=REVENUECAT_IOS_API_KEY=… --dart-define=MEOWOIRS_INTERNAL_TEST=true`
8b. StoreKit preview doğrulaması (3 ürün ID + scheme referansı)
9. `Runner.app` doğrulamaları (bundle id, framework'ler, 6 font, 10 örnek kedi fotoğrafı, `GoogleService-Info.plist` YOK, `GADApplicationIdentifier` var, simulator arch) + `MEOWOIRS-iOS-Simulator-Preview.zip`
10. **Tek screenshot yakalama:** iPhone 16 Pro (fallback 17 Pro, 1206×2622) → boot + status bar override → integration test (`--dart-define`lar ile) → korunmuş preview app'i yeniden kur → `SIMCTL_CHILD_MEOWOIRS_PREVIEW_PAYWALL_PLAN=monthly xcrun simctl launch --console-pty` → 15 sn → `launchctl list` ile uygulama canlılık kontrolü → `xcrun simctl io screenshot` → `xcrun swift tool/iap_screenshot_validator.swift raw out 1206 2622` (boyut + RGBA→RGB + non-white ≥ %5 + Vision OCR zorunlu/yasaklı metinler) → başarısızlıkta build düşer → artifact yalnız `meowoirs_iap_review.png`.

---

## 2. Önerilen GitHub Actions Workflow

**Dosya yolu:** `.github/workflows/ios-simulator-preview.yml`

### 2.1 Tetikleyici ve güvenlik
- `on: workflow_dispatch` (manuel; isteğe bağlı `inputs: capture_screenshot` — varsayılan `true`).
- Job-level guard: `if: github.ref == 'refs/heads/test/firebase-privacy-remediation' && github.repository == 'azura-38/meowoirs'` — başka daldan tetiklenirse iş çalışmadan geçer.
- `permissions: contents: read` (en az yetki; yazma/push yok).
- `concurrency: group: ios-simulator-preview-${{ github.ref }}, cancel-in-progress: false`.
- Push/PR/tag tetikleyicisi yok; App Store'a yükleme/dağıtım adımı yok; imzalama (`ios_signing`, certificates) yok (`--no-codesign`, simulator).
- `timeout-minutes: 60`.

### 2.2 Runner
- `runs-on: macos-latest` (Apple Silicon, arm64). **Risk:** `macos-latest` görüntüsünde kurulu Xcode sürümü iPhone 17 Pro simülatörünü (iOS 26 runtime) içermeyebilir; runner image zaman içinde değişir.
- Bu yüzden simülatör seçimi Codemagic'teki gibi **iki kademeli** olacak: `iPhone 17 Pro` → yoksa `iPhone 16 Pro` (ikisi de 402×874 pt @3x = 1206×2622 px; validator beklentisi değişmez). Ayrıca `xcrun simctl list runtimes` ve `xcodebuild -version` loglanır.
- Runner image sabitlemek istenirse (örn. `macos-26` / belirli `macos-15`) ayrı onay gerektirir; plan varsayılan `macos-latest`.

### 2.3 Adımlar
| # | Adım | İçerik |
|---|---|---|
| 1 | Checkout | `actions/checkout@v4` |
| 2 | Flutter kurulum | `subosito/flutter-action@v2`, `flutter-version: 3.50.1`, `channel: stable`, cache açık |
| 3 | Ortam kontrolü | `flutter --version`, `xcodebuild -version`, `xcrun simctl list runtimes`, secret varlık kontrolü (`REVENUECAT_IOS_API_KEY` boş değil ve `appl_` önekli; değer basılmaz) |
| 4 | `flutter pub get` | `meowoirs_flutter` working directory (`defaults.run.working-directory: meowoirs_flutter`) |
| 5 | Analyze | Codemagic ile birebir: `dart analyze --no-fatal-warnings lib test` + `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test` (opsiyonel input ile atlanabilir) |
| 6 | Test süiti | `flutter test --no-pub` (opsiyonel input; varsayılan çalışır) |
| 7 | Firebase iOS Dart options | Codemagic step 5 ile aynı script: `FIREBASE_IOS_CONFIG` secret'ı base64 → plist → `firebase_ios_options.dart` (değerler loglanmaz, `trap` ile temp silinir). **Not:** Debug build Firebase'i hiç başlatmadığı için bu adım secret yoksa atlanabilir (`if: env.FIREBASE_IOS_CONFIG != ''`); öneri: parity için secret tanımlıysa çalıştır, değilse placeholder ile devam et — placeholder yalnız Firebase initialize edilirse hata fırlatır, Debug'da çağrılmaz. |
| 8 | Simulator AdMob test App ID | Codemagic step 6 birebir (workspace `ios/Runner/Info.plist`) |
| 9 | CocoaPods | `cd ios && pod install` |
| 10 | Simulator build | `flutter build ios --simulator --debug --no-codesign --dart-define=REVENUECAT_IOS_API_KEY="$REVENUECAT_IOS_API_KEY" --dart-define=MEOWOIRS_INTERNAL_TEST=true` (secret `env` üzerinden; komut satırında loglanmaz) |
| 11 | StoreKit preview doğrulama | Codemagic step 8b birebir |
| 12 | `Runner.app` doğrulama + ZIP | Codemagic step 9 birebir (bundle id, framework, font/asset sayıları, plist gizlilik kontrolleri, arch, `MEOWOIRS-iOS-Simulator-Preview.zip`) |
| 13 | Integration test (gerçek etkileşim) | `flutter test integration_test/iap_review_paywall_flow_test.dart -d "$UDID" --no-pub --dart-define=REVENUECAT_IOS_API_KEY=… --dart-define=MEOWOIRS_INTERNAL_TEST=true --dart-define=MEOWOIRS_PREVIEW_PAYWALL_PLAN=monthly` |
| 14 | Screenshot yakalama | Codemagic step 10 birebir: korunmuş `Runner-preview.app` kopyası → simülatör boot + `status_bar override` → `SIMCTL_CHILD_MEOWOIRS_PREVIEW_PAYWALL_PLAN=monthly xcrun simctl launch --console-pty … > app.log` → `sleep 15` → `launchctl list` canlılık kontrolü → `xcrun simctl io "$UDID" screenshot` → terminate + shutdown |
| 15 | Doğrulama | `xcrun swift tool/iap_screenshot_validator.swift raw out 1206 2622` → başarısızsa `exit 1` (beyaz/eksik ekran build'i düşürür) |
| 16 | Artifact yükleme | `actions/upload-artifact@v4`: (a) **`meowoirs_iap_review.png`** (koşul: adım 15 başarılı), (b) `MEOWOIRS-iOS-Simulator-Preview.zip` (opsiyonel), (c) **loglar** — `iap_capture_app.log`, integration test çıktısı, `xcodebuild`/analyze logları; `if: always()` ve ayrı `failure-logs` artifact'ı `if: failure()` ile. `if-no-files-found: error` (PNG için) |

### 2.4 Secrets (GitHub repo Settings → Secrets and variables → Actions)
| Secret | Zorunlu | Kullanım |
|---|---|---|
| `REVENUECAT_IOS_API_KEY` | **Evet** (integration test + build dart-define'ı; `appl_` public SDK key) | Yalnız `env:` üzerinden geçirilir, değer asla `echo` edilmez |
| `FIREBASE_IOS_CONFIG` | Opsiyonel (parity için önerilir; base64 `GoogleService-Info.plist`) | Yalnız workspace'te Dart dosyasına yazılır; değerler loglanmaz |

- `secrets` context'i `if:` koşullarında job seviyesinde doğrudan kullanılamaz → varlık kontrolü adım 3'te `env:` ile yapılır.
- Secret dosyaları (`GoogleService-Info.plist`, keystore vb.) repoya eklenmez; `Runner.app` içinde `GoogleService-Info.plist` bulunmadığı step 12'de doğrulanır.

### 2.5 Artifact çıktıları
- `meowoirs_iap_review.png` — tek gerçek paywall ekran görüntüsü (1206×2622 RGB PNG).
- `MEOWOIRS-iOS-Simulator-Preview.zip` — opsiyonel simülatör paketi.
- `iap-capture-logs` (`if: failure()`) — uygulama konsolu, integration test çıktısı, `simctl list`, build logları. Başarıda da `always()` ile PNG ile birlikte saklanabilir (küçük dosyalar).

---

## 3. Riskler ve dikkat edilecekler

| Risk | Etki | Azaltma |
|---|---|---|
| `macos-latest`'te **iPhone 17 Pro simülatörü (iOS 26 runtime) yok** | Adım 13/14 cihaz bulamaz | `iPhone 17 Pro → iPhone 16 Pro` fallback + `simctl list runtimes` logu; ikisi de 1206×2622 |
| GitHub-hosted runner'da `macos-latest` Xcode sürümü Flutter 3.50.1'in beklediği minimum Xcode'dan eski olabilir | Build hatası | Adım 3 `xcodebuild -version` logu + `subosito/flutter-action` ile Flutter 3.50.1 pinleme; gerekirse runner image sabitleme (onay gerekir) |
| **Ücretli dakika** — GitHub-hosted macOS runner dakikaları ücretlidir (10× çarpan) | Maliyet | `workflow_dispatch` manuel + concurrency; 60 dk timeout |
| Headless runner'da simülatör boot / ilk frame gecikmesi | Boş/beyaz screenshot | `--console-pty` logu + 15 sn bekleme + `launchctl list` kontrolü + Swift validator (non-white + OCR) build'i düşürür |
| `FIREBASE_IOS_CONFIG` yoksa | Adım 7 başarısız olur | Kod yolu Debug'da Firebase'i hiç çağırmadığından bu adımı koşullu yap (secret varsa üret, yoksa placeholder) |
| `meowoirs_flutter/build` dizini checkout'ta yok | — | `flutter build` üretir; `pub get` + `pod install` cache temiz |
| StoreKit preview `.storekit` yalnız Xcode scheme'e bağlı; `flutter build` scheme'i kullanmaz → preview kataloğu Dart fallback'ten gelir | Beklenen davranış | `MEOWOIRS_INTERNAL_TEST=true` dart-define'ı build'e ve teste verilir (Codemagic ile aynı) |
| `integration_test` `flutter test -d` çalıştırması `build/ios/iphonesimulator/Runner.app`'i test entrypoint'i ile ezer | Yanlış app ekran görüntüsü | Codemagic'teki gibi `Runner.app` önce kopyalanır, capture öncesi kopya kurulur |
| YAML hataları / secret leak | — | Script'lerde `set -euo pipefail`, secret'lar `env:` üzerinden, `echo` yok; workflow doğrulaması (yamllint / actionlint) uygulama sonrası |
| Codemagic workflow'ları ile drift | İki CI farklı davranır | GH Actions adımları Codemagic step 1-10'un birebir portu; her iki dosya aynı repo'da kalır |

---

## 4. Uygulama adımları (onay sonrası)

1. `.github/workflows/ios-simulator-preview.yml` oluştur (yukarıdaki 16 adım; Codemagic step 10 ve step 5/6/8b/9 script'lerinin birebir portu).
2. Workflow'u yerelde `actionlint` / YAML parse ile doğrula (macOS runner'da çalıştırmadan).
3. Kullanıcı GitHub'da `REVENUECAT_IOS_API_KEY` (ve istenirse `FIREBASE_IOS_CONFIG`) secret'larını ekler.
4. Yeni bir commit ile `test/firebase-privacy-remediation` branch'ine push eder → GitHub → Actions → **MEOWOIRS iOS Simulator Preview** → *Run workflow* → branch `test/firebase-privacy-remediation`.
5. İlk koşuda Adım 3 loglarından runner Xcode/simülatör sürümleri doğrulanır; simülatör fallback'i çalıştıysa not edilir.
6. Başarıda artifact `meowoirs_iap_review.png` indirilir; başarısızlıkta `iap-capture-logs` artifact'ı + `PAYWALL_CAPTURE_FRAME` logu incelenir.

### Değişecek dosyalar (onay sonrası)
- **Yeni:** `.github/workflows/ios-simulator-preview.yml` (tek CI dosyası)
- **Yeni (rapor):** `MEOWOIRS_GITHUB_ACTIONS_PLAN.md` (bu belge)
- **Değişmeyecek:** `codemagic.yaml` (tümüyle dokunulmaz), `meowoirs_flutter/lib/**`, `meowoirs_flutter/ios/**`, `pubspec.*`, kullanıcı değişiklikleri (`versionCode 20`, `md files/`, `components.json`), Firebase/RevenueCat/AdMob yapılandırmaları.

---

## 5. Sonuç

- Salt okunur inceleme tamamlandı; hiçbir dosya değiştirilmedi, git işlemi yapılmadı.
- GitHub Actions kurulumu için **tek yeni dosya** yeterli: `.github/workflows/ios-simulator-preview.yml`; adımlar mevcut Codemagic simulator workflow'unun birebir portu olacak (aynı Flutter 3.50.1, aynı bundle id `com.limanex.meowoirs`, `Runner` scheme, iOS 15.0 target, aynı `--dart-define`lar, aynı Swift validator ve artifact).
- Tek dış bağımlılık: repo secret'ı `REVENUECAT_IOS_API_KEY` (zorunlu), `FIREBASE_IOS_CONFIG` (opsiyonel/parity).
- **Kod/CI değişikliği için onay bekleniyor.** Onaydan sonra workflow dosyası yazılacak; commit/push yine kullanıcı onayıyla ayrı bir adımda yapılır.
