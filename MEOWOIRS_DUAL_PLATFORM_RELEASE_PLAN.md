# MEOWOIRS — Android Internal Testing & Dual Platform Release Plan

- **Proje:** MEOWOIRS (`com.limanex.meowoirs`)
- **Repository:** `azura-38/meowoirs` (`https://github.com/azura-38/meowoirs`)
- **Aktif Branch:** `recovery/pre-ios-sync-merge` (`HEAD = e04d4a495cc67d3aa0871ec1b04b3d18d8132e9e`)
- **Sürüm & Build:** `0.1.8+13` (`versionName: '0.1.8'`, Android `versionCode: 13`, iOS `CFBundleVersion: 13`)
- **Rapor Tarihi:** `2026-12-14`

> **PRODUCTION DURUMU: HER İKİ PLATFORM DA HENÜZ PRODUCTION READY DEĞİLDİR**
> - Android `0.1.8+13` kod ve test düzeyinde doğrulanmıştır; ancak yeni AAB build, Google Play Internal Testing gerçek cihaz QA, fiziksel cihaz ağ ölçümü ve Play Console beyanları henüz tamamlanmamıştır.
> - iOS tarafında Codemagic `meowoirs-ios-release` yapılandırılmıştır; ancak gerçek macOS `.ipa` arşivi, Xcode Privacy Report, TestFlight ve StoreKit sandbox testleri henüz çalıştırılmamıştır.

---

## 1. Android Release Audit

İncelenen dosyalar: [build.gradle.kts](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/app/build.gradle.kts), [settings.gradle.kts](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/settings.gradle.kts), [gradle-wrapper.properties](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/gradle/wrapper/gradle-wrapper.properties), [proguard-rules.pro](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/app/proguard-rules.pro), [AndroidManifest.xml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/app/src/main/AndroidManifest.xml), [MainActivity.kt](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/app/src/main/kotlin/com/limanex/meowoirs/MainActivity.kt), [collage_share_paths.xml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/app/src/main/res/xml/collage_share_paths.xml), [data_extraction_rules.xml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/android/app/src/main/res/xml/data_extraction_rules.xml).

| Alan | Durum | Doğrulanan Teknik Ayrıntı |
|---|---|---|
| **`applicationId` & `namespace`** | **PASS** | `com.limanex.meowoirs` (`build.gradle.kts:14,28`). |
| **`versionName` & `versionCode`** | **PASS** | `pubspec.yaml` (`0.1.8+13`) -> `flutter.versionName` / `flutter.versionCode` (`build.gradle.kts:31-32`) ve `AppConfig` (`'0.1.8'` / `13`). *Not:* Yüklemeden önce Play Console'daki en yüksek `versionCode` > `12` olduğu teyit edilmelidir (`versionCode = 13` uygundur veya gerekiyorsa `+14` yapılır). |
| **`compileSdk` / `targetSdk` / `minSdk`** | **PASS** | `compileSdk = 36`, `targetSdk = 36`, `minSdk = 26` (`build.gradle.kts:15,29-30`), Google Play hedef API zorunluluğunu karşılar. |
| **Gradle / AGP / Kotlin / Java** | **PASS** | Gradle `8.14`, AGP `8.11.1`, Kotlin `2.2.20`, Java `17` (`sourceCompatibility` & `targetCompatibility = JavaVersion.VERSION_17`). |
| **Release Signing (Korundu)** | **PASS** | Mevcut upload keystore ve `keystore.properties` / env (`KEYSTORE_FILE`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) fallback sırası korundu; Release signing yoksa `:app:preReleaseBuild` `GradleException` ile fail-fast durur (`build.gradle.kts:39-122`), asla debug key kullanmaz. Yeni keystore üretilmedi, parolalar değiştirilmedi. |
| **R8 / ProGuard** | **PASS** | `isMinifyEnabled = true`, `isShrinkResources = true`, `proguard-android-optimize.txt` + `proguard-rules.pro` (`SourceFile`, `LineNumberTable`, `MainActivity`). AAB ile `mapping.txt` üretilir. |
| **Firebase** | **PASS** *(Kod)* / **BLOCKED** *(CI Secret)* | `com.google.gms.google-services:4.4.2`, `com.google.firebase.crashlytics:3.0.3`. `AndroidManifest.xml` `FirebaseInitProvider` kaldırır (`tools:node="remove"`) ve `firebase_data_collection_default_enabled=false`, `firebase_crashlytics_collection_enabled=false` ayarlar. `google-services.json` Git dışında tutulur (CI'da `FIREBASE_ANDROID_CONFIG` ile çözülür). |
| **AdMob** | **PASS** | Production App ID `ca-app-pub-5877011177866406~4355156867` (manifest placeholder), Banner `.../2930394553`, Interstitial `.../2195897382`; `MobileAdsInitProvider` kaldırılmıştır (`tools:node="remove"`). Free + UMP + Legal `1.2` olmadan fail-closed kapalıdır (`AdManager`). *(İsteğe bağlı `-PmeowoirsInternalTest=true` + `MEOWOIRS_INTERNAL_TEST=true` bayrağı varsa Google test ID'lerine geçebilir; varsayılan false/production'dır).* |
| **RevenueCat** | **PASS** *(Kod)* / **NOT TESTED** *(Play Billing)* | `purchases_flutter: ^9.9.0` (locked `9.16.2`); Play Billing v8 (`purchases-hybrid-common`); `REVENUECAT_ANDROID_API_KEY` (`goog_...`) `--dart-define` ile verilir; `sk_` secret key reddedilir. |
| **UMP Consent** | **PASS** *(Kod/Emülatör geçmişi)* / **NOT TESTED** *(0.1.8+13 fiziksel cihaz)* | `AdManager` UMP consent + Privacy Options güncellemelerini Premium kullanıcılar dâhil destekler, ancak yalnızca `PremiumEntitlementState.free` ve `canRequestAds == true` durumunda `MobileAds.initialize()` çağırır. |
| **Android Permissions, Scoped Storage & Backups** | **PASS** | Yalnızca `INTERNET` ve `WRITE_EXTERNAL_STORAGE (maxSdkVersion=28)`. API 29+ Scoped Storage MediaStore kullanır; kamera veya geniş galeri okuma izni istemez. `collage_share_provider` (`FileProvider` yalnızca `cache/meowoirs_collage_share/`), `android:allowBackup="false"`, `fullBackupContent="false"`, `data_extraction_rules.xml` eksiksizdir. |
| **Play Store Uyumluluğu** | **WARNING / REQUIRES CONSOLE INPUT** | Teknik olarak uyumlu (`targetSdk 36`, `allowBackup=false`, R8 açık). Ancak Play Console Data Safety, Target Audience / Play Families (13 yaş altı uyumu), Ads beyanı, ürün/trial yapılandırması ve `app-ads.txt` konsolda doğrulanmalıdır. |

---

## 2. Codemagic Çift Platform Workflow Yapısı ([codemagic.yaml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/codemagic.yaml))

İki workflow birbirinden tamamen izole edilmiştir:

| Workflow | Hedef | Env Group (Gerekli Gizli Değişkenler) | Build Komutu & Çıktılar | Otomatik Dağıtım |
|---|---|---|---|---|
| **`meowoirs-android-internal`** *(Yeni)* | Android Internal Testing (Release AAB) | **`meowoirs_android_release_secrets`**:<br>`ANDROID_KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`, `FIREBASE_ANDROID_CONFIG`, `REVENUECAT_ANDROID_API_KEY` (`goog_...`) | `flutter build appbundle --release --dart-define=REVENUECAT_ANDROID_API_KEY="$REVENUECAT_ANDROID_API_KEY"`<br>Artifacts: `app-release.aab`, `mapping.txt` | **Kapalı** (`google_play` bloğu yorumda, kullanıcı onayı olmadan yükleme yapılmaz) |
| **`meowoirs-ios-release`** *(Korundu)* | iOS Release (Signed IPA & dSYMs) | **`meowoirs_ios_release_secrets`** + `meowoirs_appstore_connect`:<br>`REVENUECAT_IOS_API_KEY` (`appl_...`), `FIREBASE_IOS_CONFIG`, `ADMOB_IOS_APP_ID`, `ADMOB_IOS_BANNER_ID`, `ADMOB_IOS_INTERSTITIAL_ID` | `flutter build ipa --release` + 4 `--dart-define` + `/Users/builder/export_options.plist`<br>Artifacts: `*.ipa`, `*.dSYM`, `/tmp/xcodebuild_logs/*.log` | **Kapalı** (`submit_to_testflight` yorumda, değiştirilmedi) |

---

## 3. Google Play Internal Testing Hazırlık Kontrol Listesi

AAB derlemesi üretilip kullanıcı tarafından incelendikten ve yükleme için açık onay verildikten sonra Play Console'da izlenecek adımlar:

1. **Google Play Uygulama Kaydı:** `com.limanex.meowoirs` uygulamasının App Access (hesap gerekmediği beyanı), Ads (`Contains ads`), Content Rating, Target Audience / Families ve Data Safety (`GOOGLE_PLAY_DATA_SAFETY_WORKSHEET.md`) alanlarının doldurulması.
2. **Subscriptions & Offers Doğrulaması:** Play Console → Monetize → Subscriptions altında `monthly` (`$4.99`, **3-day free trial** offer), `three_month` (`$13.50`, trial yok), `six_month` (`$26.00`, trial yok) planlarının aktif ve RevenueCat `default` offering -> `premium` entitlement ile eşli olması.
3. **Internal Testing Track:** Testing → Internal testing → Create new release.
4. **AAB & R8 Mapping Yükleme:** Codemagic artifact çıktısı `app-release.aab` ve deobfuscation için `mapping.txt` dosyalarının yüklenmesi (`Google Play Upload için ayrı kullanıcı onayı gerekir`).
5. **Release Notes Taslağı (Internal Test `0.1.8+13`):**
   - `en-US`: `Internal testing build 0.1.8+13: Local-first cat memory journal, Legal v1.2 consent & optional diagnostics, RevenueCat Premium plans (Monthly w/ 3-day trial, 3-Month, 6-Month), fail-closed AdMob/UMP consent, and Memory Collage preparation.`
   - `tr-TR`: `İç test sürümü 0.1.8+13: Yerel kedi anı günlüğü, Hukuki Sürüm 1.2 onayı ve isteğe bağlı tanılama, RevenueCat Premium planları (3 gün denemeli Aylık, 3 Aylık, 6 Aylık), fail-closed AdMob/UMP ve Memory Collage altyapısı.`
6. **Tester Listesi & Opt-In Bağlantısı:** Testers sekmesinde iç test e-posta listesinin seçilmesi (Play Billing lisans testi için aynı Gmail hesaplarının Play Console Settings → License testing altına eklenmesi gerekir) ve sürüm yayınlandıktan sonra üretilen **"Copy link"** tester opt-in URL'sinin paylaşılması.

---

## 4. Android Internal Testing Test Planı (22 Senaryo)

| # | Test Alanı | Beklenen Sonuç | Durum |
|---|---|---|---|
| 1 | **Fresh Install** | Onboarding açılır, dil otomatik algılanır, Onboarding Page 4 öncesi AdMob/Firebase/RevenueCat çalışmaz. | NOT TESTED *(Cihaz)* |
| 2 | **Existing User Update** | Önceki sürümden (`v1.0`/`v1.4`) yükseltmede `LegalConsentGateScreen` çıkar; `legal_consent_history` korunur; mevcut kediler/anılar/fotoğraflar silinmez. | NOT TESTED *(Cihaz)* |
| 3 | **Local Database (Drift v2)** | Kedi ve anı ekleme/düzenleme/silme, `collages` şema migrasyonu (`v1 -> v2`) sorunsuz çalışır. | NOT TESTED *(Cihaz)* |
| 4 | **App Restart** | Tema, dil, onboarding durumu, Legal v1.2 ve `diagnostics_consent_enabled` tercihleri kalıcı kalır. | NOT TESTED *(Cihaz)* |
| 5 | **Offline Usage** | Uçak modunda tüm yerel kedi/anı/fotoğraf/kolaj görüntüleme işlevleri hatasız çalışır. | NOT TESTED *(Cihaz)* |
| 6 | **Legal Consent** | Zorunlu gizlilik/koşullar kabulü ile isteğe bağlı tanılama kutucuğu bağımsızdır (`diagnostics` varsayılan `false`). | NOT TESTED *(Cihaz)* |
| 7 | **Firebase Consent** | Onay öncesi Firebase/Crashlytics sıfır ağ trafiği üretir (Logcat/proxy ile doğrulanmalı). | NOT TESTED *(Cihaz)* |
| 8 | **Crashlytics** | Yalnızca Release + Legal v1.2 + `diagnosticsConsentEnabled == true` iken aktif olur; kapatılınca `setCrashlyticsCollectionEnabled(false)` + `deleteUnsentReports()` çalışır. | NOT TESTED *(Cihaz)* |
| 9 | **AdMob Banner** | Yalnızca `free` + UMP `canRequestAds == true` iken yüklenir; hata durumunda alan bırakmaz (`0dp`); Premium olunca anında gizlenir. | NOT TESTED *(Cihaz)* |
| 10 | **Interstitial** | 1–4. açılışlarda gösterilmez, 5–7. açılış döngüsünde yüklenir; Premium veya belirsiz entitlement durumunda asla gösterilmez. | NOT TESTED *(Cihaz)* |
| 11 | **UMP Consent** | EEA test coğrafyasında consent formu açılır; Ayarlar üzerinden Privacy Options yeniden açılabilir (Premium kullanıcı dâhil). | NOT TESTED *(Cihaz)* |
| 12 | **RevenueCat Purchase** | Play Billing sandbox test kartıyla satın alma tamamlanır, `premium` anında aktif olur. | NOT TESTED *(Cihaz)* |
| 13 | **Restore Purchases** | Silip yeniden yükleme sonrasında `Restore Purchases` aktif aboneliği geri getirir. | NOT TESTED *(Cihaz)* |
| 14 | **Subscription Expiration** | Test aboneliği süresi dolduğunda entitlement `free` olur; reklamlar UMP izinliyse döner; kaydedilmiş kolajlar **silinmez**. | NOT TESTED *(Cihaz)* |
| 15 | **Monthly Trial** | Yalnızca `$rc_monthly` (`$4.99`) için uygun kullanıcıya **3 günlük ücretsiz deneme** gösterilir ve Play Billing onayında görünür. | NOT TESTED *(Cihaz)* |
| 16 | **Three-Month Plan** | `$rc_three_month` (`$13.50`) trial olmadan sunulur ve satın alınır. | NOT TESTED *(Cihaz)* |
| 17 | **Six-Month Plan** | `$rc_six_month` (`$26.00`) trial olmadan sunulur ve satın alınır. | NOT TESTED *(Cihaz)* |
| 18 | **Collage Access** | `collageLaunchDateUtc == null` erken erişim kuralı, `ProfileCollageEntrySection` Free kartı ve Premium gizleme kuralı doğru çalışır. | NOT TESTED *(Cihaz)* |
| 19 | **PNG Export** | Seçilen şablondan geçerli yüksek çözünürlüklü PNG dosyası üretilir ve atomik kaydedilir. | NOT TESTED *(Cihaz)* |
| 20 | **Gallery Permissions** | Android 10+ MediaStore izinsiz kaydeder; Android 8–9'da `WRITE_EXTERNAL_STORAGE` ister; reddedilirse çökmeden hata gösterir. | NOT TESTED *(Cihaz)* |
| 21 | **Sharing** | Paylaşım galeri izni istemez; `FileProvider` üzerinden sistem `ACTION_SEND` ekranını açar ve geçici share dosyasını temizler. | NOT TESTED *(Cihaz)* |
| 22 | **10 Localization Languages** | `en, tr, de, es, fr, it, ja, nl, pl, pt` dillerinde Paywall, Legal Gate, Settings, Collage ve Profil ekranları taşma olmadan render edilir. | NOT TESTED *(Cihaz)* |

---

## 5. Dual-Platform Release Yönetimi Sırası (7 Adım)

1. **Adım 1 — Android AAB Build:** Kullanıcı onayıyla commit/push -> `meowoirs_android_release_secrets` girişi -> Codemagic `meowoirs-android-internal` çalıştırılıp imzalı `app-release.aab` + `mapping.txt` üretilmesi.
2. **Adım 2 — Android Internal Testing:** Kullanıcı onayıyla AAB'nin Play Console Internal Testing'e yüklenmesi ve opt-in test ekibine açılması.
3. **Adım 3 — Android Test Sonuçlarının Değerlendirilmesi:** Yukarıdaki 22 senaryonun gerçek Android cihazlarda doğrulanması; varsa tespit edilen hataların düzeltilmesi.
4. **Adım 4 — iOS IPA Build:** `meowoirs_ios_release_secrets` + `meowoirs_appstore_connect` kurulumu sonrasında Codemagic `meowoirs-ios-release` çalıştırılıp imzalı `.ipa`, `.dSYM` ve Xcode Privacy Report'un üretilmesi.
5. **Adım 5 — iOS TestFlight:** Kullanıcı onayıyla TestFlight dağıtımı ve [MEOWOIRS_PHASE8_IOS_STORE_VALIDATION.md](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/MEOWOIRS_PHASE8_IOS_STORE_VALIDATION.md) Bölüm 8 test matrisinin fiziksel iPhone/iPad üzerinde yürütülmesi.
6. **Adım 6 — Çapraz Platform Karşılaştırması:** Android Internal Testing ve iOS TestFlight sonuçlarının (abonelik paketleri, 3-day trial, UMP, Firebase/Crashlytics, Collage PNG/share/galeri, 10 dil UI) karşılaştırılması ve varsa farkların kapatılması.
7. **Adım 7 — Production Release Hazırlığı:** Hukuki/sahip eksiklerinin kapatılması, `App Privacy` / `Data Safety` formlarının kesinleştirilmesi, artımlı final build numarasıyla (ör. `0.1.8+14` veya `1.0.0+15`) **ayrı kullanıcı onayları** alındıktan sonra mağaza gönderimlerinin yapılması.

---

## 6. Version & Build Number Yönetimi

| Aşama | `versionName` (`CFBundleShortVersionString`) | Android `versionCode` | iOS `CFBundleVersion` | Kural / Not |
|---|---|---|---|---|
| **Mevcut Durum** | `0.1.8` | `13` | `13` | `pubspec.yaml: version: 0.1.8+13` hem Android (`flutter.versionCode`) hem iOS (`FLUTTER_BUILD_NUMBER`) için tek kaynaktır (`AppConfig.versionName` / `AppConfig.versionCode` ile eşleşmeli — `release_metadata_test.dart` tarafından zorlanır). |
| **İlk Internal / TestFlight** | `0.1.8` | `13` | `13` | Play Console'daki son yüklenen build ≤ `12` ise `13` doğrudan kabul edilir; zaten `13` yüklüyse ilk internal/TestFlight öncesinde `+14` artırılmalıdır. |
| **Test Düzeltme Turu** | `0.1.8` | `14` | `14` | Aynı pazarlama sürümü içinde her yükleme için `buildNumber` kesinlikle monoton +1 artırılır (`pubspec.yaml` + `AppConfig` birlikte güncellenir). |
| **Production Candidate** | `0.1.8` (veya `1.0.0`) | `>= 15` | `>= 15` | Android ve iOS aynı kaynak commit ve senkronize `versionName+buildNumber` üzerinden derlenmelidir. |

---

## 7. Ayrı Platform Hazırlık Durum Tabloları

### A. Android Durum Tablosu
| Bileşen | Durum | Açıklama |
|---|---|---|
| Kod, Statik Analiz & Birim/Widget Testleri | **PASS** | `dart analyze` & `flutter analyze` `0` hata; hedefli `24/24` PASS (`1037/1037` Phase 8 tam paket). |
| Gradle, R8, Permissions, Signing Guard | **PASS** | Mevcut keystore yapısı korundu; fail-fast imza & R8 aktif. |
| Codemagic `meowoirs-android-internal` YAML | **PASS** *(Yerel — henüz push edilmedi)* | `check_yaml.dart` doğrulandı (`6` adım, `4` artifact); henüz Codemagic runner'da koşturulmadı. |
| AAB Build & Play Console Internal Testing | **BLOCKED / NOT TESTED** | Commit/push + `meowoirs_android_release_secrets` girişi + kullanıcı onayı bekleniyor. |
| **Android Production Ready?** | **HAYIR (NOT READY)** | 22 maddelik fiziksel cihaz test planı + Data Safety + hukuki/sahip onayları bekleniyor. |

### B. iOS Durum Tablosu
| Bileşen | Durum | Açıklama |
|---|---|---|
| Kod, `Info.plist`, `PrivacyInfo.xcprivacy`, `Podfile` | **PASS** | Bundle ID `com.limanex.meowoirs`, Deployment Target `15.0`, `Debug/Release.xcconfig`, `Copy Optional GoogleService-Info.plist` hazır. |
| Codemagic `meowoirs-ios-release` YAML | **PASS** | Android workflow'undan tamamen izole korundu (`submit_to_testflight` kapalı). |
| Signed IPA Build, CocoaPods & Xcode Privacy Report | **BLOCKED / NOT TESTED** | Windows ortamında derlenemez; Codemagic macOS runner + `meowoirs_appstore_connect` + `meowoirs_ios_release_secrets` bekleniyor. |
| TestFlight & StoreKit Sandbox QA | **NOT TESTED** | İlk IPA başarıyla üretilip kullanıcı onayıyla dağıtılana kadar test edilemez. |
| **iOS Production Ready?** | **HAYIR (NOT READY)** | İlk macOS IPA build, Xcode Privacy Report ve TestFlight sandbox doğrulaması tamamlanmadı. |

---

## 8. Zorunlu Kullanıcı Onay Kapıları (Güvenlik Kilidi)

Aşağıdaki işlemlerin **hiçbiri** açık kullanıcı onayı olmadan çalıştırılmaz:
1. **Commit & Push Onayı:** `codemagic.yaml` ve `MEOWOIRS_DUAL_PLATFORM_RELEASE_PLAN.md` dosyalarının yalnızca `recovery/pre-ios-sync-merge` dalına commit/push edilmesi.
2. **Google Play Upload Onayı:** Üretilen `app-release.aab` ve `mapping.txt` dosyalarının Internal Testing track'ine yüklenmesi.
3. **TestFlight Upload Onayı:** İlk `.ipa` çıktısı doğrulandıktan sonra TestFlight'a gönderilmesi.
4. **Production Release Onayı:** Her iki platform test raporları karşılaştırıldıktan sonra mağaza yayınına geçilmesi.
