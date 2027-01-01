# MEOWOIRS — PHASE 2.4 RELEASE AAB BUILD REPORT

**Uygulama:** MEOWOIRS (`com.limanex.meowoirs`)  
**Sürüm:** `0.1.8+11` (`versionName: 0.1.8`, `versionCode: 11`)  
**Yasal Sürüm:** `1.4` (`Effective Date: 7 December 2026`)  
**Derleme Tarihi:** `2026-12-07 22:39:08`  
**Durum:** **BAŞARILI (`app-release.aab` oluşturuldu ve imzası doğrulandı)**

> **Güvenlik Notu:** `MEOWOIRS_REVENUECAT_ANDROID_KEY` değeri ve release keystore kimlik/şifre bilgileri terminal çıktısına veya bu rapora kesinlikle yazılmamıştır (yalnızca önek doğrulaması yapıldı: `goog_***`).

---

## 1. Ön Kontrol & Araç Zinciri Notları

- **`MEOWOIRS_REVENUECAT_ANDROID_KEY` (`Process` kapsamı):** Boş olmadığı ve geçerli Android Public SDK anahtarı önekine (`goog_***`, `sk_` değil) sahip olduğu doğrulandı (`PROCESS_KEY=OK`).
- **`pubspec.yaml` & `AppConfig`:** Değiştirilmedi; sürüm `0.1.8+11` olarak korundu.
- **Bağımlılık Eşitlemesi (Offline):** Daha önce farklı bir Flutter sürümü tarafından güncellenen `.flutter-plugins-dependencies` içindeki AGP 9 uyarlamalı eklenti sürümleri (`image_picker_android 0.8.13+25` vb.) mevcut Flutter `3.41.0` / AGP `8.11.1` yapısıyla derleme hatası verdiği için, `pubspec.yaml` değiştirilmeden yerel önbellekten `flutter pub get --offline` çalıştırıldı ve uyumlu önbellek sürümleri (`image_picker_android 0.8.13+17`, `shared_preferences_android 2.4.23`, `url_launcher_android 6.3.30`, `webview_flutter_android 4.12.0`) eşitlendi.
- **Sandbox TLS / Crashlytics Mapping Notu:**
  - `flutter build appbundle --release --no-pub "--dart-define=REVENUECAT_ANDROID_API_KEY=<redacted>"` komutu Dart AOT, Kotlin/Java, R8 küçültme ve `build/app/outputs/mapping/release/mapping.txt` (`32.5 MB`) üretimini hatasız tamamladı; ancak son adımda `:app:uploadCrashlyticsMappingFileRelease` görevi sandbox HTTPS sertifika deposu kısıtı (`javax.net.ssl.SSLHandshakeException: PKIX path building failed`) nedeniyle başarısız oldu.
  - Bunu takiben imzalı AAB paketleme adımı, aynı Base64 `--dart-define` girdisi ile doğrudan Gradle üzerinden `:app:uploadCrashlyticsMappingFileRelease` dışarıda bırakılarak tamamlandı:
    ```powershell
    .\gradlew.bat :app:bundleRelease -x :app:uploadCrashlyticsMappingFileRelease "-Pdart-defines=<base64(REVENUECAT_ANDROID_API_KEY=goog_***)>" "-Ptarget=lib/main.dart" "-Ptarget-platform=android-arm,android-arm64,android-x64" "-Ptree-shake-icons=true" "-Ptrack-widget-creation=true"
    ```
  - **Sonuç:** `BUILD SUCCESSFUL in 3m 43s` (**Çıkış kodu: `0`**).

---

## 2. Üretilen AAB Çıktısı & Boyut Doğrulaması

| Özellik | Doğrulanan Değer |
|---|---|
| **Dosya Yolu** | [app-release.aab](file:///C:/Users/olum3/OneDrive/Masa%C3%BCst%C3%BC/Meowoirs/meowoirs_flutter/build/app/outputs/bundle/release/app-release.aab) |
| **Varlık (`AAB_EXISTS`)** | `True` |
| **Boyut (`AAB_BYTES` / `AAB_MB`)** | `70.875.762 bayt` (`67.59 MB`) |
| **Son Yazım Zamanı (`AAB_TIME`)** | `2026-12-07 22:39:08` |
| **İçerik Doğrulaması** | `base/manifest/AndroidManifest.xml` mevcut (`True`); 3 hedef ABI kütüphanesi mevcut (`arm64-v8a/libapp.so`, `armeabi-v7a/libapp.so`, `x86_64/libapp.so`) |

---

## 3. Release İmza Doğrulaması

`jarsigner -verify -verbose -certs build\app\outputs\bundle\release\app-release.aab` ile doğrulandı:

| Kontrol | Sonuç |
|---|---|
| **`jarsigner` Çıkış Kodu** | `0` |
| **İmza Durumu** | `jar verified.` (`JAR_VERIFIED=True`) |
| **Debug Sertifikası Kontrolü** | `IS_DEBUG_CERT=False` (Debug sertifikası ile imzalanmamış; mevcut release keystore sertifikası kullanıldı) |
| **İmza Meta Dosyaları** | `META-INF/*.SF` ve `META-INF/*.RSA` imzaları mevcut |

---

## 4. Derlenmiş Release Manifest & Sürüm Doğrulaması

Derlenmiş [AndroidManifest.xml](file:///C:/Users/olum3/OneDrive/Masa%C3%BCst%C3%BC/Meowoirs/meowoirs_flutter/build/app/intermediates/merged_manifest/release/outputReleaseAppLinkSettings/AndroidManifest.xml) çıktısından okunan değerler:

- **`package` (`applicationId`):** `com.limanex.meowoirs`
- **`android:versionName`:** `0.1.8`
- **`android:versionCode`:** `11`

---

## 5. Kısıt & Sınır Doğrulaması

- Hiçbir kaynak kod, legal dosya veya `pubspec.yaml` sürümü (`0.1.8+11`) değiştirilmedi.
- Hiçbir gizli anahtar (`MEOWOIRS_REVENUECAT_ANDROID_KEY`) veya keystore şifre/bilgisi loglara ve rapora yazdırılmadı.
- Git commit, Git push veya Google Play Console yüklemesi yapılmadı.

---

## 6. Play Console Yükleme Öncesi Son Hatırlatma

1. **R8 Mapping Dosyası (Crashlytics Sembol Çözümleme):** Bu ortamda Crashlytics mapping yükleme görevi sandbox SSL nedeniyle atlandığından, Google Play Console'a AAB yüklerken `build/app/outputs/mapping/release/mapping.txt` dosyasını *"ReTrace / Deobfuscation file"* olarak ekleyebilir veya kendi normal PowerShell terminalinizde şu komutu çalıştırıp Crashlytics sunucusuna mapping yükleyebilirsiniz:
   ```powershell
   cd "C:\Users\olum3\OneDrive\Masaüstü\Meowoirs\meowoirs_flutter\android"
   .\gradlew.bat :app:uploadCrashlyticsMappingFileRelease
   ```
2. **Canlı Web Legal URL'leri:** Play Console Dahili Test'ten üretime geçmeden önce [privacy.html](file:///C:/Users/olum3/OneDrive/Masa%C3%BCst%C3%BC/Meowoirs/privacy.html) ve [terms.html](file:///C:/Users/olum3/OneDrive/Masa%C3%BCst%C3%BC/Meowoirs/terms.html) dosyalarının `https://limanexstudio.com` üzerinde yayınlandığından emin olun.
