# MEOWOIRS — Android Release AAB v14 Report (`0.1.8+14`)

- **Uygulama:** MEOWOIRS
- **Package ID:** `com.limanex.meowoirs`
- **Hedef Sürüm:** `0.1.8+14` (Version Name: `0.1.8`, Version Code: `14`)
- **Build Türü & Ortamı:** Release `.aab`, Yerel Windows
- **Dağıtım Hedefi:** Google Play Console → Testing → Internal Testing (otomatik yükleme yapılmadı)
- **Sonuç:** **BAŞARILI**

> **Güvenlik Notu:** RevenueCat API anahtarı, keystore/alias parolaları ve `google-services.json` gizli içerikleri bu rapora ve terminal çıktısına yazılmamıştır.

---

## 1. Build Öncesi Git Durumu

- **Aktif Branch:** `recovery/pre-ios-sync-merge` (`origin/recovery/pre-ios-sync-merge` ile eşit)
- **HEAD Commit:** `810e6d85bd77a88f0f71dac3f7072f1a3bcf4e99` (`Fix App Store Connect integration reference`)
- **Korunan Referanslar:**
  - `main`: `2ac7368ae2f874b3de02ea250f34031a0f14ba21` (dokunulmadı)
  - `backup/pre-recovery-main`: `2ac7368ae2f874b3de02ea250f34031a0f14ba21` (dokunulmadı)
  - `stash@{0}`: `On main: MEOWOIRS pre-iOS sync backup` (korundu)
- **Mevcut Yerel Değişiklikler:** Collage ve release-access çalışmasına ait mevcut uncommitted dosyalar tamamen korundu; branch değiştirilmedi, commit/push yapılmadı.

---

## 2. Version Değişikliği

Yalnızca `versionCode` `13` → `14` olarak güncellendi (`versionName` `0.1.8` korundu):

1. `meowoirs_flutter/pubspec.yaml`: `version: 0.1.8+13` → `version: 0.1.8+14`
2. `meowoirs_flutter/lib/core/config/app_config.dart`: `static const int versionCode = 13;` → `static const int versionCode = 14;`
3. `meowoirs_flutter/test/release/release_metadata_test.dart`: `expect(AppConfig.versionCode, 13);` → `expect(AppConfig.versionCode, 14);`

*(Not: Google Play Console API bağlantısı yerel ortamda bulunmadığından `versionCode = 14`'ün Play Console tarafındaki kullanım durumu yerel araçlarla sorgulanamamıştır; bir önceki yerel build `0.1.8+13` idi ve `0.1.8+14` manuel yükleme öncesi Play Console'da doğrulanmalıdır.)*

---

## 3. Android Yapılandırma Kontrolü

| Ayar | Beklenen | Doğrulanan Değer | Kaynak |
|---|---|---|---|
| `applicationId` | `com.limanex.meowoirs` | `com.limanex.meowoirs` | `android/app/build.gradle.kts` |
| `minSdk` | `26` | `26` | `android/app/build.gradle.kts` |
| `compileSdk` | `36` | `36` | `android/app/build.gradle.kts` |
| `targetSdk` | `36` | `36` | `android/app/build.gradle.kts` |
| Java | `17` | `17` (`Temurin 17.0.18+8`, `JAVA_HOME`) | `android/app/build.gradle.kts` |
| Gradle | `8.14` | `8.14` (`gradle-8.14-all.zip`) | `gradle-wrapper.properties` |
| AGP | `8.11.1` | `8.11.1` | `android/settings.gradle.kts` |
| Kotlin | `2.2.20` | `2.2.20` | `android/settings.gradle.kts` |
| R8 & Resource Shrinking | Etkin | `isMinifyEnabled = true`, `isShrinkResources = true` | `android/app/build.gradle.kts` |

---

## 4. Keystore / Signing Doğrulaması

- **Properties Dosyası:** `meowoirs_flutter/android/keystore.properties` (`exists=True`, `storeFile`, `storePassword`, `keyAlias`, `keyPassword` alanları mevcut; içeriği ve konumu değiştirilmedi).
- **Keystore Dosyası:** `meowoirs_flutter/android/meowoirs-release-key` (`exists=True`, `2684` bayt; yeni keystore üretilmedi, kopyalanmadı/taşınmadı).
- **Debug Signing Reddi:** `build.gradle.kts` `preReleaseBuild` koruması korundu; üretilen AAB debug sertifikası ile imzalanmadı (`IS_DEBUG_CERT=False`).
- **`jarsigner -verify -verbose -certs`:** `JARSIGNER_EXIT=0` (**`jar verified.`**).
- **`keytool -printcert -jarfile`:**
  - `Owner`: `C=TR, ST=Kayseri, L=Kayseri, O=Limanex, OU=Limanex, CN=Limanex`
  - `Issuer`: `C=TR, ST=Kayseri, L=Kayseri, O=Limanex, OU=Limanex, CN=Limanex`
  - `Valid from`: `Fri Sep 04 23:06:27 TRT 2026` until `Tue Aug 29 23:06:27 TRT 2051`
  - `SHA256`: `D1:7F:35:B6:54:F5:69:8C:CE:F3:BF:A3:6C:BE:1D:8D:31:BB:7B:38:FA:DB:EC:74:F4:F1:3B:DF:A6:CE:64:C1`
  - **İmza Meta Dosyaları:** `META-INF/MEOWOIRS.SF`, `META-INF/MEOWOIRS.RSA` mevcut.

---

## 5. RevenueCat, Firebase ve AdMob Kontrolleri

- **RevenueCat:** Build sırasında `MEOWOIRS_REVENUECAT_ANDROID_KEY` ortam değişkeni `--dart-define=REVENUECAT_ANDROID_API_KEY=...` üzerinden aktarıldı (`starts_goog=True`, `starts_sk=False`, başka anahtar eklenmedi, değer yazdırılmadı).
- **AdMob:** Android Release manifest placeholder `ca-app-pub-5877011177866406~4355156867` doğrulandı (`MobileAdsInitProvider` kaldırılmış durumda: `ADS_INIT_PRESENT=False`).
- **Firebase:** `meowoirs_flutter/android/app/google-services.json` mevcut (`project_id=meowoirs`, `package_name=com.limanex.meowoirs`). Merged manifest içinde `firebase_data_collection_default_enabled=false`, `firebase_crashlytics_collection_enabled=false` ve `FirebaseInitProvider` yok (`FB_INIT_PRESENT=False`).
- **Consent Mekanizmaları:** Legal consent v1.2, diagnostics consent ve AdMob fail-closed kapıları değiştirilmeden korundu.

---

## 6. Test ve Analiz Sonuçları

| Adım | Çıkış Kodu | Sonuç |
|---|---|---|
| `flutter doctor` | `0` | Flutter `3.41.0`, Android SDK `36.1.0` (yalnızca Android lisans uyarısı, build engelleyici değil) |
| `flutter pub get` | `0` | Bağımlılıklar çözüldü (`PUB_EXIT=0`) |
| `dart analyze --no-fatal-warnings lib test` | `0` | `No issues found!` |
| `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test` | `0` | `No issues found!` (`25.3s`) |
| `flutter test --no-pub` | `0` | **1047/1047 test geçti** (`+1047: All tests passed!`) |

---

## 7. AAB Build Sonucu

- **Komut:** `flutter build appbundle --release --no-pub --dart-define=REVENUECAT_ANDROID_API_KEY=<redacted>`
- **Süre & Çıkış Kodu:** `258,6s` (`AAB_BUILD_EXIT=0`, `√ Built build\app\outputs\bundle\release\app-release.aab (65.5MB)`).
- **AAB İçeriği (600 ZIP girdisi):** `base/manifest/AndroidManifest.xml`, `META-INF/MEOWOIRS.SF`, `META-INF/MEOWOIRS.RSA`, `base/lib/arm64-v8a/libapp.so`, `base/lib/armeabi-v7a/libapp.so`, `base/lib/x86_64/libapp.so` doğrulandı.

---

## 8. Package ID ve Version Doğrulaması

- **Release Merged Manifest** (`meowoirs_flutter/build/app/intermediates/merged_manifest/release/outputReleaseAppLinkSettings/AndroidManifest.xml`):
  - `package="com.limanex.meowoirs"` (`PKG_OK=True`)
  - `android:versionName="0.1.8"` (`VNAME_OK=True`)
  - `android:versionCode="14"` (`VCODE_OK=True`)
  - `com.google.android.gms.ads.APPLICATION_ID` = `ca-app-pub-5877011177866406~4355156867` (`ADMOB_OK=True`)
- **AAB İç Protobuf Manifest (`base/manifest/AndroidManifest.xml`, 32.579 bayt):**
  - `com.limanex.meowoirs`, `0.1.8` ve `5877011177866406~4355156867` string havuzunda doğrulandı.

---

## 9. AAB ve Mapping Dosya Konumu ve Boyutu

- **Release AAB Yolu:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\meowoirs_flutter\build\app\outputs\bundle\release\app-release.aab`
  - **Boyut:** `68,642,705` bayt (`65.46 MB` / `flutter` CLI çıktısında `65.5MB`)
  - **Zaman damgası:** `2026-12-14 21:19:08`
- **R8 Deobfuscation `mapping.txt` Yolu:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\meowoirs_flutter\build\app\outputs\mapping\release\mapping.txt`
  - **Boyut:** `32,567,313` bayt (`31.06 MB`)
  - **Zaman damgası:** `2026-12-14 21:18:47`

---

## 10. Google Play Internal Testing İçin Hazır Olma Durumu

- İmzalı `app-release.aab` (**Version Name:** `0.1.8`, **Version Code:** `14`, **Package ID:** `com.limanex.meowoirs`) **Google Play Console → Testing → Internal Testing** bölümüne **manuel yükleme için hazırdır** (R8 `mapping.txt` dosyası da hazırdır).
- Otomatik Play Console yüklemesi, Git commit veya push yapılmamıştır; bir sonraki adım için kullanıcı onayı beklenmektedir.
