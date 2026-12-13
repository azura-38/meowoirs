# MEOWOIRS — iOS Simulator App Preview Workflow Report

- **Branch:** `recovery/pre-ios-sync-merge`
- **Mevcut `HEAD` Commit:** `6ce2cf7321178b5e150f03000a8675d03de890ac` (`Add Android Internal Testing workflow and dual-platform release plan`)
- **Workflow Adı:** `MEOWOIRS iOS Simulator App Preview` (YAML anahtarı: `meowoirs-ios-simulator-preview`)
- **Rapor Tarihi:** `2026-12-14`

> **Durum Notu:** Bu rapor Windows üzerinde [codemagic.yaml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/codemagic.yaml) yapılandırması, statik analizler ve birim/widget test doğrulamalarını özetler. Gerçek iOS Simulator `.app` derlemesi ve tarayıcı **Quick Launch** önizlemesi yalnızca Codemagic macOS runner'ı üzerinde çalışır (**henüz çalıştırılmadı — push onayı ve Codemagic tetiklemesi bekleniyor**).

---

## 1. Workflow Yapısı ve Mevcut Workflow'ların Korunması

| Workflow | Durum | Özet |
|---|---|---|
| **`meowoirs-ios-release`** | **KORUNDU (0 değişiklik)** | İmzalama (`ios_signing`), `meowoirs_appstore_connect`, TestFlight kapalı ayarı ve Release IPA akışı birebir korundu. |
| **`meowoirs-android-internal`** | **KORUNDU (0 değişiklik)** | Android Release AAB yapılandırması ve Google Play kapalı ayarı birebir korundu. |
| **`meowoirs-ios-simulator-preview`** | **YENİ EKLENDİ** | Bağımsız unsigned Debug iOS Simulator workflow'u (`Runner.app`), App Store Connect ve Apple Distribution sertifikası gerektirmez. |

---

## 2. Flutter ve Xcode Ortam Ayarları

| Ayar | Değer | Açıklama |
|---|---|---|
| `working_directory` | `meowoirs_flutter` | Tüm build ve test adımları Flutter proje kökünde çalışır. |
| `flutter` | `stable` | Yerel doğrulama ortamı: Flutter `3.41.0` / Dart `3.11.0`; macOS çıktısında `flutter --version` yazdırılır. |
| `xcode` | `latest` | macOS üzerinde `xcodebuild -version` ve `xcrun simctl list runtimes` çıktısı adım 1'de kaydedilir. |
| `cocoapods` | `default` | Adım 6'da `cd ios && pod install` ile CocoaPods bağımlılıkları kurulur (`Podfile.lock` silinmez). |
| `BUNDLE_ID` | `com.limanex.meowoirs` | `Debug` hedefinin `Runner.app` paket kimliği. |
| Apple Signing / App Store Connect | **Devre Dışı (Gerekmez)** | Unsigned Simulator `.app` için `integrations` ve `ios_signing` tanımlanmamıştır. |

---

## 3. Kullanılan Dart Define & Environment Değişkenleri

`lib/` genelinde yapılan `String.fromEnvironment` / `bool.fromEnvironment` taraması doğrultusunda:

- **Kullanılan Environment Group:** Mevcut `meowoirs_ios_release_secrets` grubu yeniden kullanıldı (ayarları değiştirilmedi).
- **Build Sırasında Kullanılan `--dart-define`:**
  - **`REVENUECAT_IOS_API_KEY`** (`appl_...` önek doğrulamalı; `sk_` secret key kesinlikle reddedilir ve loglara yazdırılmaz).
- **Gereksiz Define Eklenmedi:** `ADMOB_IOS_APP_ID`, `ADMOB_IOS_BANNER_ID`, `ADMOB_IOS_INTERSTITIAL_ID` Release-only üretim kimlikleridir; Simulator build `--debug` çalıştığı için [ad_config.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/ads/ad_config.dart) otomatik olarak `iosDebugConfig` (Google resmi iOS test reklam birimleri) kullanır.
- **AdMob `Info.plist` Guard:** Debug Simulator açılışında Google Mobile Ads iOS SDK'sının `GADApplicationIdentifier` eksikliğinden çökmesini önlemek amacıyla Adım 5'te `Info.plist` içine Google'ın resmi iOS **test App ID** değeri (`ca-app-pub-3940256099942544~1458002511`) enjekte edilir (gerçek üretim ID'si ve TestFlight/Release ayarları etkilenmez).

---

## 4. Firebase Yapılandırma Sonucu
- **Konfigürasyon Geri Yükleme:** Adım 5'te `FIREBASE_IOS_CONFIG` gizli değişkeninden `ios/Runner/GoogleService-Info.plist` Base64 çözülür; boş olmadığı ve `com.limanex.meowoirs` içerdiği doğrulanır (içerik loglara basılmaz).
- **Test Çakışması Önlemi:** Adım 2–4 (`flutter pub get`, `dart analyze`, `flutter analyze`, `flutter test --no-pub`) temiz checkout üzerinde Firebase plist decode ve `Info.plist` test App ID enjeksiyonundan **önce** çalışır.
- **Consent Koruması:** Uygulama açılışında Firebase & Crashlytics yalnızca `kReleaseMode && hasAcceptedRequiredLegalVersion && diagnosticsConsentEnabled` ile aktifleştiği için `--debug --simulator` önizleme derlemesinde Crashlytics veri toplaması kapalı kalır.

---

## 5. Doğrulama & Test Sonuçları (Windows Yerel)

| Kontrol | Çıkış Kodu | Sonuç |
|---|---|---|
| **Triple YAML Kontrolü (`package:yaml`)** | `0` | **PASS** (`YAML_VALID=true`, 3 workflow: `meowoirs-ios-release`, `meowoirs-android-internal`, `meowoirs-ios-simulator-preview`) |
| **`dart analyze lib test`** | `0` | **PASS** (`No issues found!`) |
| **`flutter analyze --no-pub lib test`** | `0` | **PASS** (`No issues found!`, `6.8s`) |
| **`flutter test --no-pub cross_platform_legal_prep_test.dart firebase_configuration_test.dart`** | `0` | **PASS** (`21/21` test geçti) |

---

## 6. Simulator Build, `.app` Artifact & Quick Launch Uygunluğu

- **Simulator Build Komutu (Adım 7):**
  `flutter build ios --debug --simulator --dart-define=REVENUECAT_IOS_API_KEY="$REVENUECAT_IOS_API_KEY"`
- **`SUPPORTED_PLATFORMS` İncelemesi ([project.pbxproj](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Runner.xcodeproj/project.pbxproj)):**
  - `SUPPORTED_PLATFORMS = iphoneos` kısıtı yalnızca **`Profile`** (`line 378`) ve **`Release`** (`line 556`) yapılandırmalarındadır; **`Debug`** yapılandırması varsayılan `iphonesimulator` + `iphoneos` hedeflerini destekler. Bu nedenle `.pbxproj` dosyasında gereksiz değişiklik yapılmamıştır.
  - Eğer ilk macOS çalıştırmasında *"Unable to find a destination matching the provided destination specifier"* hatası görülürse Adım 1'deki `xcodebuild -version` ve `xcrun simctl list runtimes` çıktısı incelenerek CocoaPods hedef platformu (`Podfile`) ve `Debug` hedef ayarları üzerinden müdahale edilecektir.
- **Artifact Yolları (`artifacts:`):**
  - `build/ios/iphonesimulator/Runner.app` *(Codemagic App Preview algılama yolu)*
  - `meowoirs_flutter/build/ios/iphonesimulator/Runner.app` *(clone-root çözümleme fallback)*
  - `/tmp/xcodebuild_logs/*.log`
- **Quick Launch Uygunluğu:** Codemagic resmi dokümantasyonuna göre `--debug --simulator` ile üretilen ve `build/ios/iphonesimulator/Runner.app` artifact yoluyla toplanan paketler Build Overview ekranında `.app` yanında **Quick Launch** seçeneğini destekler (**macOS runner build'i sonrası Codemagic UI üzerinden canlı doğrulanacaktır**).

---

## 7. App Preview Test Adımları (Push & Codemagic Build Sonrası)
1. Codemagic **Applications → MEOWOIRS** sayfasında branch olarak **`recovery/pre-ios-sync-merge`** ve workflow olarak **`meowoirs-ios-simulator-preview`** seçilerek build başlatılır (`REVENUECAT_IOS_API_KEY` ve `FIREBASE_IOS_CONFIG` değişkenlerinin `meowoirs_ios_release_secrets` grubunda tanımlı olduğu doğrulanır).
2. Build başarıyla tamamlandığında **Artifacts** bölümünde **`Runner.app`** doğrulanır.
3. **`Runner.app`** yanındaki **Quick Launch** butonuyla tarayıcı üzerinde iOS Simulator başlatılıp Onboarding, Legal Gate, kediler/anılar, kolaj önizleme ve tema/dil akışları etkileşimli olarak test edilir.

---

## 8. Git Güvenlik Durumu
- **Commit / Push / Merge / Stash Silme:** Yapılmadı.
- **Değişen Dosyalar:** Yalnızca [codemagic.yaml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/codemagic.yaml) (`meowoirs-ios-simulator-preview` eklendi) ve bu rapor [MEOWOIRS_IOS_SIMULATOR_PREVIEW_REPORT.md](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/MEOWOIRS_IOS_SIMULATOR_PREVIEW_REPORT.md) oluşturuldu (önceki yerel `MEOWOIRS_LOCAL_ANDROID_AAB_BUILD_REPORT.md` korundu).
- **Sonraki Adım:** Onayınızla yalnızca `codemagic.yaml` (ve isterseniz rapor) `recovery/pre-ios-sync-merge` dalına commit/push edilebilir.
