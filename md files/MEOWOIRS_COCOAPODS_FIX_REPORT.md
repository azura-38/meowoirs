# MEOWOIRS – CocoaPods Installation Failure Fix Report

**Tarih:** 2026-12-14  
**Branch:** `recovery/pre-ios-sync-merge` (HEAD: `810e6d85bd77a88f0f71dac3f7072f1a3bcf4e99`)  
**Hata:** `Step 10 script: 7. CocoaPods installation` -> `Unable to find a specification for webview_flutter_wkwebview depended upon by google_mobile_ads`

---

## 1. İncelenen Dosyalar ve Kök Neden Analizi

### Kontrol edilen dosyalar
- `meowoirs_flutter/ios/Podfile` (`exists=True`)
- `meowoirs_flutter/ios/Podfile.lock` (`exists=False` — repository'de takip edilen bir `Podfile.lock` yok; CI runner'ında taze oluşturuluyor)
- `meowoirs_flutter/ios/Flutter/Generated.xcconfig` (`exists=True`)
- `meowoirs_flutter/.flutter-plugins-dependencies` (`exists=True`)
- `meowoirs_flutter/pubspec.yaml` & `meowoirs_flutter/pubspec.lock`
- `codemagic.yaml`
- Pub cache podspec'leri (`google_mobile_ads-5.3.1`, `webview_flutter_wkwebview-3.25.1`)
- Flutter `3.47.3` SDK kaynak kodu (`packages/flutter_tools/lib/src/features.dart`, `flutter_features_config.dart`, `packages/flutter_tools/bin/podhelper.rb`)

### Doğrulanan Bulgular

1. **`google_mobile_ads` (`5.3.1` in `pubspec.lock`):**
   - CocoaPods tabanlı bir eklentidir (`Package.swift` yok).
   - `ios/google_mobile_ads.podspec` dosyasında `s.dependency 'webview_flutter_wkwebview'` bildirimi yer alır.
2. **`webview_flutter_wkwebview` (`3.25.1` in `pubspec.lock`, `shared_darwin_source: true`):**
   - CocoaPods Trunk'a (`cdn.cocoapods.org`) yayınlanmış bir pod **değildir**; `darwin/webview_flutter_wkwebview.podspec` içinde `Downloaded by pub (not CocoaPods).` olarak işaretlenmiş yerel Flutter plugin pod'udur.
   - Aynı paketin `darwin/webview_flutter_wkwebview/Package.swift` dosyası da mevcuttur (Swift Package Manager uyumludur).
3. **Neden Codemagic'te (Flutter 3.47 `stable`) `webview_flutter_wkwebview` bulunamadı?**
   - Yerel Flutter `3.41.0` (`features.dart:207-214`) sürümünde `swiftPackageManager` varsayılanı **kapalıydı** (`swift_package_manager_enabled.ios = false`).
   - Codemagic'in `flutter: stable` (3.47+) ortamında (`C:\Users\olum3\flutter\packages\flutter_tools\lib\src\features.dart:233-240`) `swiftPackageManager` `stable` kanalda **`enabledByDefault: true`** olmuştur (`--[no-]enable-swift-package-manager (defaults to on)`).
   - Step 2 (`flutter pub get`) çalıştığında Flutter `3.47+`, `.flutter-plugins-dependencies` içine `swift_package_manager_enabled.ios: true` yazar.
   - Step 7 (`cd ios && pod install`) içinde `podhelper.rb:329-330`:
     ```ruby
     swift_package_exists = File.exist?(File.join(relative, platform_directory, plugin_name, "Package.swift"))
     next if swift_package_manager_enabled && swift_package_exists
     ```
     satırı `webview_flutter_wkwebview`'u CocoaPods pod listesinden **atlar**; ancak CocoaPods-only olan `google_mobile_ads` `pod 'google_mobile_ads', path: ...` olarak eklenmeye devam eder.
   - Bunun sonucunda CocoaPods, `google_mobile_ads`'in bağımlılığı olan `webview_flutter_wkwebview` spec'ini yerel path pods içinde bulamayıp CocoaPods CDN'de arar ve hata verir:
     `Unable to find a specification for webview_flutter_wkwebview depended upon by google_mobile_ads`.
4. **`ios/Podfile` CDN ve `Podfile.lock` durumu:**
   - `ios/Podfile` özel bir git `source` override'ı içermez; CocoaPods varsayılan Trunk CDN kaynağını kullanır, `platform :ios, '15.0'` ve `flutter_install_all_ios_pods` tanımlıdır.
   - Repository içinde `ios/Podfile.lock` dosyası yoktur (`exists=False`).
   - `pod install --repo-update`, uzak CocoaPods Trunk spec indekslerini `pod update` çalıştırmadan (mevcut lock/constraint kurallarını koruyarak) günceller; ancak `webview_flutter_wkwebview` CocoaPods Trunk'ta yer almayan yerel bir Flutter plugin pod'u olduğu için `--repo-update` ile birlikte Flutter'da Swift Package Manager'ın açıkça kapatılması gerekir.

---

## 2. Uygulanan Minimum Değişiklik (`codemagic.yaml`)

Yalnızca `codemagic.yaml` içerisindeki **`meowoirs-ios-release`** workflow'unda 3 satır güncellendi:

1. **`environment.vars` içine ortam geçersiz kılma eklendi:**
   - `FLUTTER_SWIFT_PACKAGE_MANAGER: "false"`
2. **`2. Flutter setup & dependency installation (Flutter pub get)` adımında `.flutter-plugins-dependencies` üretilmeden önce SwiftPM kapatıldı:**
   - `flutter config --no-enable-swift-package-manager` (hem `3.41.0` hem `3.47.3` CLI tarafından desteklendiği `--help` ve `flutter_features_config.dart` ile doğrulandı)
3. **`7. CocoaPods installation` adımında CocoaPods spec kaynaklarının güncellenmesi eklendi:**
   - `pod install` -> `pod install --repo-update`

### `git diff -- codemagic.yaml`
```diff
       vars:
         BUNDLE_ID: com.limanex.meowoirs
         XCODE_WORKSPACE: ios/Runner.xcworkspace
         XCODE_SCHEME: Runner
+        FLUTTER_SWIFT_PACKAGE_MANAGER: "false"
       ios_signing:
         distribution_type: app_store
         bundle_identifier: com.limanex.meowoirs
...
       - name: 2. Flutter setup & dependency installation (Flutter pub get)
         script: |
           set -euo pipefail
           flutter --version
+          flutter config --no-enable-swift-package-manager
           flutter pub get
...
       - name: 7. CocoaPods installation
         script: |
           set -euo pipefail
           cd ios
-          pod install
+          pod install --repo-update
```

---

## 3. Korunan Yapılandırmalar

- `Podfile.lock` silinmedi / oluşturulmadı ve `pod update` eklenmedi.
- `google_mobile_ads` (`5.3.1`), `webview_flutter_wkwebview` (`3.25.1`) veya diğer Flutter plugin sürümleri değiştirilmedi (`pubspec.yaml` bu görevde değiştirilmedi).
- `ios/Podfile` ve `IPHONEOS_DEPLOYMENT_TARGET` (`15.0`) değiştirilmedi.
- Firebase yapılandırması, `integrations.app_store_connect: MEOWOIRS Codemagic`, Apple signing/provisioning ve kapalı `submit_to_testflight` ayarları korundu.
- Diğer Codemagic workflow'larına (`meowoirs-android-internal`, `meowoirs-ios-simulator-preview`) ve Android yapılandırmasına dokunulmadı.

---

## 4. Doğrulama Sonuçları

- **YAML sözdizimi (`check_yaml.dart`):** `YAML_VALID=true` (`YAML_EXIT=0`), tüm 3 workflow geçerli.
- **Parse edilen YAML alanları (`package:yaml`):**
  - `vars={BUNDLE_ID: com.limanex.meowoirs, XCODE_WORKSPACE: ios/Runner.xcworkspace, XCODE_SCHEME: Runner, FLUTTER_SWIFT_PACKAGE_MANAGER: false}`
  - `step2` içinde `flutter config --no-enable-swift-package-manager` doğrulanmıştır.
  - `step7` içinde `pod install --repo-update` doğrulanmıştır.
  - `codemagic.yaml` içerisinde `sk_` ve `BEGIN PRIVATE KEY` bulunmamaktadır.
- **Flutter CLI flag doğrulaması:** `flutter config --no-enable-swift-package-manager` bayrağı hem yerel Flutter `3.41.0` hem ikincil Flutter `3.47.3` (`--help` ve `features.dart`) üzerinde doğrulanmıştır.
- **`flutter test` ortam notu:** Çalışma Windows ortamında yürütüldüğü ve IDE tarafındaki ikincil Flutter `3.47.3` SDK'sı `.dart_tool/package_config.json` dosyasını güncellediği için `flutter test --no-pub` sırasında `.dart_tool/hooks_runner/objective_c/.../hook.dill` kernel format uyuşmazlığı (127 vs 138) görüldü; `pubspec.lock` üzerindeki değişikliklere dokunulmamak için `pub get` yeniden tetiklenmedi.
- **macOS / CocoaPods yürütme sınırı:** Yerel makine Windows olduğu için `pod install --repo-update` komutunun gerçek CocoaPods çalışması Codemagic macOS runner'ında doğrulanacaktır.

---

## 5. Git Durumu

- **Aktif branch:** `recovery/pre-ios-sync-merge`
- **HEAD commit:** `810e6d85bd77a88f0f71dac3f7072f1a3bcf4e99`
- **Korunanlar:** `main` (`2ac7368ae2f874b3de02ea250f34031a0f14ba21`), `backup/pre-recovery-main` (`2ac7368ae2f874b3de02ea250f34031a0f14ba21`), `stash@{0}`, mevcut Collage/release-access ve Android v14 değişiklikleri.
- **Commit / Push:** Yapılmadı; kullanıcı onayı beklenmektedir.
