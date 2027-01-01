# MEOWOIRS — FINAL iOS PRIVACY & STARTUP PERFORMANCE AUDIT

**Tarih:** 23 Aralık 2026  
**Denetim Türü:** Salt Okunur Teşhis & Yayın Öncesi Doğrulama (Kod değişikliği / commit / push yapılmadı)  
**Repository:** `https://github.com/azura-38/meowoirs`  
**Hedef Branch:** `recovery/pre-ios-sync-merge` (`HEAD`: `7d36d45` — *"Add StoreKit preview configuration and internal-test paywall fallback"*)  
**Uygulama / Bundle ID:** `com.limanex.meowoirs` · Sürüm (`recovery/pre-ios-sync-merge`): `0.2.0+19` · Legal Version: `1.2` (`9 December 2026`)  
**SDK Ortamı:** Flutter `3.50.1` / Dart `3.14.0` · `firebase_core: 5.3.0` (iOS CocoaPods `12.19.3` / SPM `13.3.0`) · `firebase_crashlytics: 6.2.0` · `google_mobile_ads: 9.3.0` (`Google-Mobile-Ads-SDK ~> 13.13`) · `purchases_flutter: 12.3.0` (`PurchasesHybridCommon 21.9.0`)

> **Çalışma Alanı Notu:** Yerel çalışma dizininde `2026-12-18` dalı (`1c9d55d`) üzerinde commit edilmemiş `versionCode: 19 -> 20` değişikliği (`pubspec.yaml`, `app_config.dart`, `release_metadata_test.dart`) bulunmaktadır. Bu denetimdeki tüm bulgular, satır numaraları ve workflow analizleri **`recovery/pre-ios-sync-merge` (`7d36d45`)** üzerinden doğrulanmıştır; kaynak koda hiçbir değişiklik yapılmamış ve hiçbir dal push edilmemiştir.

---

## Yönetici Özeti (Executive Summary)

| Alan | Durum | Kritik Bulgu Özeti |
|---|---|---|
| **A. Firebase & iOS Gizlilik** | **KRİTİK RİSK (P0)** | `pubspec.yaml` içinde `firebase_analytics` **yoktur**; ancak iOS'ta **`FLTFirebaseCorePlugin.swift:59-64`**, `GoogleService-Info.plist` bundle içinde bulunduğu için `GeneratedPluginRegistrant.register(with:)` sırasında (`main()` ve tüm rıza kontrollerinden **önce**) **`FirebaseApp.configure()` çağrısını otomatik çalıştırır**. Ayrıca `FirebaseCrashlyticsPlugin.swift:44` açılışta `[FIRCrashlytics crashlytics]` örneğini oluşturur. Android'de `FirebaseInitProvider` kaldırılmış olmasına rağmen (`AndroidManifest.xml:25-28`) iOS'ta eşdeğer otomatik başlatma engeli yoktur. |
| **A. Privacy Policy & App Privacy Labels** | **AKSİYON GEREKLİ (P0)** | Canlı web URL'lerinin tamamı (`privacy`, `terms`, `gdpr`, `kvkk`, `disclaimer`, `support`) **HTTP 200** döndürüyor. Ancak `APP_STORE_PRIVACY_WORKSHEET.md` hâlâ taslak (`0.1.8+13`, çoğu alan `VERIFY` / Xcode Privacy Report bekleniyor) ve `THIRD_PARTY_SERVICES.txt:57` / `GDPR_PRIVACY_NOTICE.txt:64` metinleri iOS'ta da otomatik Firebase başlatmanın kapalı olduğunu ima ediyor (mevcut iOS native davranışıyla kısmi çelişki). |
| **B. Startup Performance & RAM** | **ÖLÇÜM ARTEFAKTI + KOD OPTİMİZASYONU (P1)** | FlyTrap ölçümleri (**9.3s Launch / 10.1s Usable / 656.2 MB Peak RAM**) son Simulator Preview build'inin **`flutter build ios --simulator --debug --no-codesign`** (`codemagic.yaml:393`) yani **Debug JIT** moduyla derlenmesinden büyük ölçüde etkilenmiştir. Buna ek olarak kod içinde gerçek başlangıç ve bellek darboğazları da vardır: `main.dart` içinde `runApp()` öncesi seri `await`'ler (özellikle consented kullanıcıda `Crashlytics`), Drift `beforeOpen` her açılışta 9 ardışık SQL/DDL çalıştırması, cold start'ta erken `getCurrentOffering()` ve 1–4. açılışlarda gereksiz `preloadInterstitial()`, ayrıca `cacheWidth` olmadan tam çözünürlükte decode edilen ~6 MB/4 MB PNG asset'ler. |
| **E. App Store Review Checklist (6 Madde)** | **2 BLOKE EDİCİ EKSİK (P0)** | Uygulama içi Paywall'da Terms + Privacy + Restore + Manage mevcuttur; ancak **`STORE_LISTING_ASO_PACKAGE.md` App Store açıklamalarında (hiçbir dilde) Terms of Use (EULA) ve Privacy Policy linkleri yoktur (Guideline 3.1.2 red nedeni)** ve ekran görüntüleri v0.1.1 Android taslağında kalmıştır (`TARGETED_DEVICE_FAMILY = "1,2"` nedeniyle iPad ekran görüntüleri de gerekir). |
| **D. Test Doğrulaması** | **73/73 PASS (Dart/Mock)** | Flutter `3.50.1` ile 8 Firebase/Crashlytics/Consent/AdMob test süiti koşuldu ve **73/73 geçti**. Ancak bu testler Dart katmanındaki mock'ları doğrular; iOS native `FLTFirebaseCorePlugin` oto-başlatma ve gerçek ağ trafiği için macOS Xcode Privacy Report + fiziksel iOS Release paket yakalaması zorunludur. |

---

## A. Firebase Privacy Denetimi

### A.1. Firebase Analytics SDK binary içerisinde neden bulunuyor?

**Teşhis:** Uygulamanın Flutter bağımlılık ağacında **`firebase_analytics` doğrudan veya dolaylı olarak yer almamaktadır**; ancak derlenen iOS binary'sinde Firebase çekirdek/interop/telemetri bileşenleri ve Analytics yapılandırma anahtarları bulunur.

**Kanıtlar:**
1. **`pubspec.yaml:43-50`** (`recovery/pre-ios-sync-merge`): Yalnızca `google_mobile_ads: ^9.3.0`, `firebase_core: ^5.3.0`, `firebase_crashlytics: ^6.2.0`, `purchases_flutter: ^12.3.0` tanımlıdır. `firebase_analytics` **yoktur**.
2. **`pubspec.lock:308-347, 432-439`** ve **`.flutter-plugins-dependencies:1`**: Çözümlenen tek Firebase eklentileri `firebase_core` (`5.3.0`) ve `firebase_crashlytics` (`6.2.0`)'tır.
3. **iOS Native Podspec ve SPM Bağımlılık Zinciri (Pub Cache incelemesi):**
   - `firebase_core-5.3.0/ios/firebase_core.podspec:35`: `s.dependency 'Firebase/CoreOnly', '12.19.3'` → Yalnızca `FirebaseCore` çeker (`Firebase/Core` değil; `FirebaseAnalytics` içermez).
   - `firebase_crashlytics-6.2.0/ios/firebase_crashlytics.podspec:35`: `s.dependency 'Firebase/Crashlytics', '12.19.3'` → `Firebase/CoreOnly` + `FirebaseCrashlytics` (`FirebaseCore`, `FirebaseInstallations`, `FirebaseSessions`, `FirebaseRemoteConfigInterop`, `GoogleDataTransport`, `PromisesObjC`, `GoogleUtilities`) çeker.
   - `firebase_core-5.3.0/ios/firebase_core/Package.swift:22,31,45-46` ve `firebase_crashlytics-6.2.0/ios/firebase_crashlytics/Package.swift:19,29,39`: SPM yolunda da yalnızca `FirebaseCore`, `FirebaseInstallations`, `FirebaseCrashlytics` (`13.3.0`) bağlanır.
   - `google_mobile_ads-9.3.0/ios/google_mobile_ads.podspec:17`: `s.dependency 'Google-Mobile-Ads-SDK', '~> 13.13'` → Google Mobile Ads SDK v11.0.0 itibarıyla `GoogleAppMeasurement` bağımlılığını doğrudan podspec'ten kaldırmıştır; yalnızca `GoogleUserMessagingPlatform` çeker.
4. **Peki FlyTrap veya statik binary tarayıcılar neden "Firebase Analytics SDK" tespit ediyor?**
   - **`FirebaseCore` + `FirebaseCrashlytics` Interop Sembolleri:** `FirebaseCore` (`FIRApp`, `FIROptions`) içinde `IS_ANALYTICS_ENABLED`, `FIREBASE_ANALYTICS_COLLECTION_ENABLED`, `FIRAnalytics` sınıf araması; `FirebaseCrashlytics` içinde ise breadcrumb ve crash-event köprüsü için **`FIRAnalyticsInterop` / `FIRCLSAnalyticsManager`** sembolleri binary'ye derlenir.
   - **`FirebaseSessions` & `FirebaseInstallations` & `GoogleDataTransport`:** `FirebaseCrashlytics` tarafından çekilen bu framework'ler `firebaselogging-pa.googleapis.com` ve `firebaseinstallations.googleapis.com` uç noktalarını ve telemetri sınıflarını binary içinde taşır.
   - **Gömülü Yapılandırma Dosyaları:**
     - `ios/Runner/GoogleService-Info.plist:19-20` (`project.pbxproj:279` ve `codemagic.yaml:81,367,476` ile `Runner.app` içine kopyalanır) `<key>IS_ANALYTICS_ENABLED</key><false/>` anahtarını içerir.
     - `ios/Runner/Info.plist:77-78` eski Google App Measurement anahtarı `<key>GADDelayAppMeasurementInit</key><true/>` değerini taşır.
   - **Doğrulanması Gereken Eksik Kanıt (macOS Runner):** Repoda commit edilmiş `ios/Podfile.lock` dosyası yoktur (`MEOWOIRS_COCOAPODS_FIX_REPORT.md` doğrulamıştır). Codemagic macOS runner'ında üretilen gerçek `Podfile.lock` ve `Runner.app/Runner` binary'si üzerinde `nm` / `otool -L` / `strings` çalıştırılarak `GoogleAppMeasurement` veya `FirebaseAnalytics` framework'ünün transitif olarak girip girmediği kesinleştirilmelidir.

---

### A.2. Analytics (ve Firebase Core) hangi koşullarda başlatılıyor?

**KRİTİK BULGU (P0) — Android ve iOS Arasında Mimari Sapma:**

| Katman | Android Davranışı | iOS Davranışı |
|---|---|---|
| **Native Başlangıç** | `AndroidManifest.xml:25-28` içinde `FirebaseInitProvider` **`tools:node="remove"` ile kaldırılmıştır**. Firebase native açılışta **başlamaz**. | **`ios/Runner/AppDelegate.swift:15-16`** → `GeneratedPluginRegistrant.register(with:)` (`GeneratedPluginRegistrant.m:73`) → **`FLTFirebaseCorePlugin.register(with:)`** (`FLTFirebaseCorePlugin.swift:78`) → `FLTFirebaseCorePlugin.shared` (`FLTFirebaseCorePlugin.swift:59-64`): `GoogleService-Info.plist` bundle'da olduğu için **`FirebaseApp.configure()` UYGULAMA AÇILIR AÇILMAZ, `main()` VE RIZA KONTROLLERİNDEN ÖNCE OTOMATİK ÇALIŞIR!** |
| **Crashlytics Native Plugin** | Dart `Firebase.initializeApp()` çağrılana kadar başlamaz. | **`GeneratedPluginRegistrant.m:74`** → `FirebaseCrashlyticsPlugin.register(with:)` (`FirebaseCrashlyticsPlugin.swift:44`) → `CrashlyticsPlatformHelpers.setDevelopmentPlatformName("Flutter", version: "-1")` (`CrashlyticsPlatformHelpers.m:22-26`) → **`[FIRCrashlytics crashlytics]` singleton'ı açılışta hemen örneklenir!** |
| **Dart Katmanı (`CrashlyticsService`)** | `main.dart:32,87-99` + `crashlytics_service.dart:151-181`: Yalnızca `kReleaseMode && hasAcceptedRequiredLegalVersion('1.2') && diagnosticsConsentEnabled == true` ise `Firebase.initializeApp()` ve `setCrashlyticsCollectionEnabled(true)` çağırır. | Aynı Dart kapısı çalışır; ancak `FirebaseApp` iOS native tarafta **zaten yapılandırılmıştır**. Dart tarafında `firebase_analytics` çağrısı hiçbir koşulda yapılmaz. |

**Doğrudan Kod Kanıtı (`FLTFirebaseCorePlugin.swift:59-64`, pub cache `firebase_core-5.3.0`):**
```swift
if FirebaseOptions.defaultOptions() != nil,
  FirebaseApp.allApps?["__FIRAPP_DEFAULT"] == nil
{
  installAppCheckProviderFactoryIfLinked()
  FirebaseApp.configure()
}
```
Ve `codemagic.yaml:81` (Release) + `codemagic.yaml:367` (Simulator Preview) + `project.pbxproj:279` (`Copy Optional GoogleService-Info.plist`), `GoogleService-Info.plist` dosyasını `Runner.app` paketinin köküne kopyalar. Bu nedenle `FirebaseOptions.defaultOptions()` **her iOS build'inde (Debug, Preview ve Release dahil) non-nil** döner ve `FirebaseApp.configure()` **kullanıcı Onboarding Ekranı 1'i bile görmeden çalışır**.

---

### A.3. Diagnostics consent olmadan veri gönderiliyor mu?

**İki Katmanlı Teşhis:**

1. **Dart & Crashlytics Raporlama Katmanı — KORUMALI:**
   - `preferences_repository.dart:126-128`: `diagnostics_consent_enabled` varsayılanı **`false`**.
   - `main.dart:32,87-99` ve `crashlytics_service.dart:158-165`: Yasal onay `1.2` veya `diagnosticsConsentEnabled` eksikse Dart tarafı hiçbir error handler kurmaz ve `recordError` çağrısı yapmaz (`crashlytics_service.dart:404,454`).
   - `onboarding_provider.dart:96-114` ve `legal_consent_gate_screen.dart:49,70-90`: Opsiyonel tanılama kutucuğu varsayılan olarak **işaretsizdir (`false`)**.
   - `ios/Runner/Info.plist:73-76`: `FirebaseDataCollectionDefaultEnabled = false` ve `FirebaseCrashlyticsCollectionEnabled = false`.
   - `ios/Runner/GoogleService-Info.plist:19-20`: `IS_ANALYTICS_ENABLED = false`.

2. **iOS Native Ağ Katmanı (`FirebaseApp.configure()` Yan Etkisi) — DOĞRULANMAMIŞ / RİSKLİ (P0):**
   - `FLTFirebaseCorePlugin.swift:59-64` açılışta `FirebaseApp.configure()` çağırdığı ve `FirebaseCrashlyticsPlugin.swift:44` açılışta `[FIRCrashlytics crashlytics]` başlattığı için, `FirebaseInstallations` ve `FirebaseSessions` bileşenleri `FIRApp` yaşam döngüsüne bağlanır.
   - Firebase iOS SDK belgelerine göre (`firebase-ios-sdk 12.19.3`):
     - `FirebaseDataCollectionDefaultEnabled = false`, Crashlytics rapor gönderimini ve Analytics olay toplamasını bastırır.
     - Ancak **`FirebaseInstallations` (FID üretimi / token alımı için `firebaseinstallations.googleapis.com`)** ve **`FirebaseSessions` settings sorgusu (`firebase-settings.crashlytics.com`)**, `FirebaseApp.configure()` çağrıldığı anda bazı bileşenler tarafından tetiklenebilir (`FirebaseSessions/README.md` de settings isteklerinin `FirebaseSessionsEnabled` bayrağından ayrı olduğunu belirtir).
   - **Sonuç:** iOS'ta `GoogleService-Info.plist` otomatik yüklendiği sürece, fiziksel cihazda Charles/Proxyman/mitmproxy paket yakalaması yapılmadan *"diagnostics consent olmadan sıfır Firebase ağ isteği"* iddiası **kanıtlanamaz ve teknik olarak risklidir**.

---

### A.4. Crashlytics consent olmadan aktif oluyor mu?

- **Veri Toplama (`isCrashlyticsCollectionEnabled`):** **HAYIR.** `ios/Runner/Info.plist:73-76` her iki bayrağı da `<false/>` olarak ayarlar; Dart katmanı `setCrashlyticsCollectionEnabled(true)` çağrısını yalnızca `kReleaseMode && hasAcceptedRequiredLegalVersion('1.2') && diagnosticsConsentEnabled == true` koşulunda yapar (`crashlytics_service.dart:151-181, 249-258, 292-294`). Debug/Preview ve Profile derlemelerinde (`crashlytics_service.dart:78-106`) asla açılmaz.
- **Native SDK Örneklemesi (`FIRCrashlytics` Init):** **EVET (Pasif Başlatma).** `GeneratedPluginRegistrant.m:73-74` → `FLTFirebaseCorePlugin.swift:63` (`FirebaseApp.configure()`) ve `FirebaseCrashlyticsPlugin.swift:44` (`CrashlyticsPlatformHelpers.setDevelopmentPlatformName` → `[FIRCrashlytics crashlytics]`) nedeniyle `FIRCrashlytics` native objesi rıza öncesinde, hatta Debug/Preview modunda bile bellekte oluşturulur. Rıza verilmeden rapor göndermez ancak native başlangıç süresine ve SDK tespitine katkıda bulunur.

---

### A.5. Firebase collection default değerleri doğru mu?

| Anahtar / Yapılandırma | Dosya & Satır | Mevcut Değer | Değerlendirme |
|---|---|---|---|
| `FirebaseDataCollectionDefaultEnabled` | `ios/Runner/Info.plist:73-74` | `<false/>` | ✅ **Doğru** — Firebase global otomatik veri toplamayı varsayılan olarak kapatır. |
| `FirebaseCrashlyticsCollectionEnabled` | `ios/Runner/Info.plist:75-76` | `<false/>` | ✅ **Doğru** — Crashlytics otomatik raporlamayı varsayılan olarak kapatır. |
| `GADDelayAppMeasurementInit` | `ios/Runner/Info.plist:77-78` | `<true/>` | ✅/⚠️ **Güvenli ama eski anahtar** — AdMob v11 öncesi AppMeasurement ertelemesi içindir; v13.13'te zararsızdır ancak statik tarayıcılarda "AppMeasurement" eşleşmesine yol açabilir. |
| `IS_ANALYTICS_ENABLED` | `ios/Runner/GoogleService-Info.plist:19-20` | `<false/>` | ✅ **Doğru** — Plist düzeyinde Analytics kapalı. |
| `FIREBASE_ANALYTICS_COLLECTION_ENABLED` | `ios/Runner/Info.plist` | **Tanımlı değil** | ⚠️ **Önerilen Sertleştirme (P1)** — `FirebaseDataCollectionDefaultEnabled=false` üst anahtar olarak çalışsa da, açık `<false/>` eklenmesi denetim/savunma derinliği sağlar. *(Not: Kullanıcı talimatı C gereği Analytics gizlilik beyanından kaçınmak için kaldırılmayacak; yalnızca açık consent-first default bayraklar doğrulanacak.)* |
| `FirebaseAutomaticScreenReportingEnabled` | `ios/Runner/Info.plist` | **Tanımlı değil** | ⚠️ **Önerilen Sertleştirme (P2)** — `<false/>` eklenerek otomatik ekran izleme swizzling'i engellenebilir. |
| `GOOGLE_ANALYTICS_IDFV_COLLECTION_ENABLED` | `ios/Runner/Info.plist` | **Tanımlı değil** | ⚠️ **Önerilen Sertleştirme (P1)** — No-ATT politikasıyla uyum için `<false/>` eklenmesi önerilir. |
| `firebase_data_collection_default_enabled` (Android) | `android/app/src/main/AndroidManifest.xml:17-19` | `"false"` | ✅ **Doğru** (Android'e dokunulmayacak). |
| `firebase_crashlytics_collection_enabled` (Android) | `android/app/src/main/AndroidManifest.xml:20-22` | `"false"` | ✅ **Doğru** (Android'e dokunulmayacak). |
| `FirebaseInitProvider` removal (Android) | `android/app/src/main/AndroidManifest.xml:25-28` | `tools:node="remove"` | ✅ **Doğru** — Ancak iOS'ta karşılığı yok (bkz. A.2). *(Not: Satır 16 ve 24'teki yorumlarda eski `"Legal Version 1.4"` metni kalmış, yalnızca kozmetik yorumdur.)* |

---

### A.6. Privacy Policy üçüncü taraf SDK'ları açıklıyor mu?

**İncelenen Belgeler:**
- `assets/legal/PRIVACY_POLICY.txt` (`Version: 1.2`, `Effective Date: 9 December 2026`)
- `assets/legal/THIRD_PARTY_SERVICES.txt` (`Version: 1.2`)
- `assets/legal/ADVERTISING_AND_CONSENT.txt` (`Version: 1.2`)
- `assets/legal/GDPR_PRIVACY_NOTICE.txt` (`Version: 1.2`)
- `assets/legal/KVKK_AYDINLATMA_METNI_TR.txt` (`Yasal Sürüm: 1.2`, `9 Aralık 2026`)
- Canlı URL doğrulaması (23 Aralık 2026): `https://limanexstudio.com/privacy/meowoirs` → **HTTP 200** (`37,305 bytes`), Legal Version `1.2` ve `9 December 2026` ile senkron.

**Bulgular:**
1. **Kapsanan SDK'lar (✅ Açıklanmış):**
   - **RevenueCat** + **Apple In-App Purchase / StoreKit** / **Google Play Billing** (`PRIVACY_POLICY.txt:23,83-86`, `THIRD_PARTY_SERVICES.txt:15-32`)
   - **Google Mobile Ads (AdMob)** (`PRIVACY_POLICY.txt:23,88-91`, `THIRD_PARTY_SERVICES.txt:35-41`)
   - **Google User Messaging Platform (UMP)** (`PRIVACY_POLICY.txt:23,93-95`, `THIRD_PARTY_SERVICES.txt:44-50`)
   - **Firebase Crashlytics** & **Firebase Installations (FID)** (`PRIVACY_POLICY.txt:23,97-101`, `THIRD_PARTY_SERVICES.txt:53-59`)
2. **Tespit Edilen Metin–Kod Uyumsuzlukları (⚠️ P0/P1):**
   - **Uyumsuzluk #1 (iOS Otomatik Firebase Başlatma):** `THIRD_PARTY_SERVICES.txt:57` (*"On Android and iOS, automatic Firebase startup and default data/crash collection are disabled in the app configuration."*) ve `GDPR_PRIVACY_NOTICE.txt:64` ifadeleri iOS'ta otomatik Firebase başlatmanın devre dışı olduğunu belirtmektedir. Oysa `PRIVACY_POLICY.txt:98` daha temkinli bir dil kullanırken (`"On Android, automatic Firebase startup... are disabled ... (and automatic Crashlytics collection is disabled by default on iOS as well)"`), gerçek iOS kodu (`FLTFirebaseCorePlugin.swift:59-64`) `GoogleService-Info.plist` mevcut olduğundan `FirebaseApp.configure()` çağrısını açılışta otomatik çalıştırır.
   - **Uyumsuzluk #2 (Firebase Analytics / FirebaseSessions):** Politikalarda `Firebase Analytics` geçmemektedir (çünkü `firebase_analytics` kullanılmıyor). Ancak `FirebaseCrashlytics` ile birlikte gelen **`FirebaseSessions`** ve olası transitif `GoogleAppMeasurement` (Xcode Privacy Report ile teyit edilmeli) belgelerde ayrıca adlandırılmamıştır. Eğer Xcode Privacy Report `FirebaseAnalytics` veya `GoogleAppMeasurement` beyanı gösterirse, SDK'yı kaldırmak yerine Privacy Policy ve App Privacy Labels uyumlu hâle getirilmelidir.

---

### A.7. App Store Connect Privacy Labels ile gerçek veri akışı eşleşiyor mu?

**Durum:** **EŞLEŞTİRME HENÜZ TAMAMLANMAMIŞ / DOĞRULANMAMIŞ (P0 BLOCKER).**

**Kanıtlar:**
1. `docs/release/APP_STORE_PRIVACY_WORKSHEET.md:3,6,49-70`: Belge hâlâ `Internal Draft`, sürüm `0.1.8+13` olarak kalmış ve tablonun neredeyse tamamı **`VERIFY` / `REQUIRES XCODE REPORT + LEGAL REVIEW`** durumundadır.
2. `ios/Runner/PrivacyInfo.xcprivacy:5-31`: First-party `Runner` hedefi için `NSPrivacyTracking = false`, `NSPrivacyCollectedDataTypes = []` ve `NSPrivacyAccessedAPICategoryUserDefaults (CA92.1)` tanımlıdır (`project.pbxproj:18,61,121,228` ile Copy Bundle Resources'a bağlıdır ✅). Üçüncü taraf SDK'ların kendi `PrivacyInfo.xcprivacy` dosyaları ancak macOS'ta **Xcode → Product → Archive → Generate Privacy Report** ile birleştirilip doğrulanabilir.

**Gerçek Kod Akışına Göre App Store Connect App Privacy Eşleştirme Tablosu:**

| App Store Privacy Kategorisi | Veri Türü | Gerçek Uygulama Akışı (Kod Kanıtı) | App Store Connect'te Beyan Edilmeli mi? | Dikkat / Doğrulama Noktası |
|---|---|---|---|---|
| **Diagnostics** | **Crash Data** | Release + Legal 1.2 + `diagnostics_consent_enabled == true` olduğunda `FirebaseCrashlytics` (`crashlytics_service.dart:292,414,464`) | **EVET (Önerilen / Zorunlu kontrol)** | Apple kurallarında kullanıcı isteğe bağlı açsa bile SDK uygulama içinde aktif edilebiliyorsa beyan gerekir; `Not Linked to User`, `Not Used for Tracking`, amaç: `App Functionality`. |
| **Diagnostics** | **Performance Data / Other Diagnostic Data** | `FirebaseSessions` + `FirebaseCrashlytics` + `Google-Mobile-Ads-SDK` | **EVET (Xcode Privacy Report ile teyit)** | `App Functionality` + Free tier için `Third-Party Advertising`. |
| **Identifiers** | **Device ID / User ID** | `FirebaseInstallations` (FID, opt-in sonrası), `RevenueCat` app-scoped anonymous App User ID (`revenuecat_service.dart:225-226`), AdMob/UMP teknik cihaz/vendor sinyalleri (IDFA/ATT yok: `Info.plist:91`) | **EVET** | `Not Used for Tracking` (ATT yok; GMA iOS yapılandırması ve Xcode Privacy Report ile doğrulanmalı). |
| **Purchases** | **Purchase History** | `purchases_flutter` / StoreKit (`revenuecat_service.dart:249,603`) — Legal 1.2 sonrası | **EVET** | Amaç: `App Functionality` (abonelik/entitlement doğrulaması). |
| **Usage Data** | **Advertising Data & Product Interaction** | `AdManager` + `Google Mobile Ads` (`ad_manager.dart:604,1442`, `meowoirs_banner_ad.dart:234`) — yalnızca Free kullanıcı + Legal 1.2 + UMP `canRequestAds == true` | **EVET** | Amaç: `Third-Party Advertising`. |
| **Location** | **Coarse Location** | Google Mobile Ads / UMP / RevenueCat / Firebase HTTP isteklerinden IP tabanlı kaba konum çıkarımı | **EVET (GMA iOS Privacy Guide gereği)** | Google Mobile Ads iOS SDK privacy manifest'i IP tabanlı `Coarse Location` beyan eder — Xcode Privacy Report'tan birebir aktarılmalı. |
| **User Content / Photos / Contact Info** | Kedi profilleri, anılar, notlar, fotoğraflar | Yalnızca yerel SQLite (`meowoirs_database.sqlite`) ve `<Documents>/meowoirs_photos` (`local_photo_storage.dart:18-21`, `meowoirs_database.dart:103`). Sunucuya gönderilmez. | **HAYIR** | Kod ile doğrulandı. *(Gönüllü `mailto:` destek e-postası uygulama içi toplama değildir.)* |

---

## B. Startup Performance & Bellek Denetimi

**FlyTrap Ölçümleri (Son Preview Build):**
- **Launch:** `9.3 seconds`
- **Usable screen:** `10.1 seconds`
- **Peak memory:** `656.2 MB`

### B.1. Birincil Kök Neden: Preview Build'in `--debug` (JIT) Olması

`codemagic.yaml:387-395` (`recovery/pre-ios-sync-merge`, commit `2771771` → `7d36d45`):
```bash
flutter build ios --simulator --debug --no-codesign \
  --dart-define=REVENUECAT_IOS_API_KEY="$REVENUECAT_IOS_API_KEY" \
  --dart-define=MEOWOIRS_INTERNAL_TEST=true
```
Flutter 3.50.1 simülatör için `--release` modunu reddettiği için (`MEOWOIRS_SIMULATOR_DEBUG_FIX_REPORT.md:10`), FlyTrap'e yüklenen paket **Debug JIT** modundadır:
- **Dart VM JIT + Kernel Blob (`kernel_blob.bin`):** AOT makine kodu yerine çalışma anında JIT derleme yapılır; bu tek başına soğuk açılışa **~3–6+ saniye** ekler.
- **VM Service / DevTools / Debug Assertions / Impeller Validation:** Debug heap, sembol tabloları ve `Flutter.framework` debug katmanı iOS Simülatör'de bellek tepe noktasını **~250–450+ MB** şişirir (ek olarak simülatör `x86_64`/virtualized GPU ortamında Metal/Impeller bellek ayak izi gerçek cihaza göre belirgin yüksektir).
- **Sonuç:** `9.3s / 10.1s / 656.2 MB` rakamları **Release IPA'nın gerçek cihaz performansını temsil etmez**; kesin ölçüm için `meowoirs-ios-release` (veya fiziksel iPhone üzerinde `--profile`/`--release`) Instruments / Xcode MetricKit ölçümü zorunludur.

---

### B.2. Gerçek Başlangıç Sırası Analizi (Native → `main()` → First Frame → Usable)

Aşağıdaki sıra koddan birebir çıkarılmıştır:

```text
[T0] iOS Native Launch (AppDelegate.swift:8-16 → GeneratedPluginRegistrant.m:71-82)
  ├─ 10 native plugin kaydı (device_info_plus, firebase_core, firebase_crashlytics,
  │   gal, image_picker_ios, purchases_flutter, shared_preferences_foundation,
  │   url_launcher_ios, webview_flutter_wkwebview, google_mobile_ads)
  ├─ [!] FLTFirebaseCorePlugin.swift:59-64 → FirebaseApp.configure() (SENKRON / EAGER)
  └─ [!] FirebaseCrashlyticsPlugin.swift:44 → [FIRCrashlytics crashlytics] (SENKRON / EAGER)

[T1] Dart main() — runApp() ÖNCESİ (lib/main.dart:23-62)
  1. Line 24: WidgetsFlutterBinding.ensureInitialized()
  2. Line 25: await LocalPhotoStorage.warmUpDocumentsDirectory()   [SERİ AWAIT #1 - path_provider IPC]
  3. Line 28: await SharedPreferences.getInstance()                [SERİ AWAIT #2 - NSUserDefaults IPC]
  4. Line 32: await initializeStartupCrashlyticsIfLegallyConsented [SERİ AWAIT #3 - Release+Opt-in'de 2 Pigeon IPC!]
  5. Line 35-39: await preferencesRepo.updateLanguageCode(...)     [SERİ AWAIT #4 - İlk kurulumda disk yazma]
  6. Line 42-45: LaunchCounterManager + Uuid().v4() + recordGenuineLaunch() [2-3 async SharedPrefs yazımı tetikler]
  7. Line 49-52: AdEntitlementBridge.instance.attach(...)          [RevenueCatService + AdManager singleton init]
  8. Line 55-61: MeowoirsDatabase() (LazyDatabase) + DriftMeowoirsRepository

[T2] runApp(ProviderScope(...)) → İlk Frame (lib/main.dart:63-72, 141-176)
  ├─ MeowoirsApp.build() (main.dart:145-175):
  │   ├─ themeModeStreamProvider & languageCodeStreamProvider async* olduğu için Frame 1'de null,
  │   │   ardından 2 ayrı microtask rebuild → MeowoirsTheme.lightTheme & darkTheme (getter!) her
  │   │   build'de yeniden oluşturulur (meowoirs_theme.dart:77).
  │   └─ routerProvider (app_router.dart:61-343):
  │       ├─ İlk kurulum → /onboarding (OnboardingPage1: 1.45 MB + 922 KB PNG, cacheWidth YOK!)
  │       └─ Onaylı kullanıcı → / (HomeScreen: catsStreamProvider + recentMemoriesStreamProvider
  │           → Drift LazyDatabase açılır → 2. kez getApplicationDocumentsDirectory() +
  │           Isolate.spawn + beforeOpen içinde 9 ardışık SQL/DDL → bu sürede HomeScreen spinner gösterir!)

[T3] addPostFrameCallback (lib/main.dart:78-81) — Sadece Legal 1.2 onaylıysa
  ├─ initializeStartupRevenueCatIfLegallyConsented():
  │   ├─ Purchases.setLogLevel + isConfigured + Purchases.configure(key)
  │   └─ Future.wait([refreshCustomerInfo(), getCurrentOffering()])  [!] Paywall açılmadan StoreKit/Offerings fetch!
  └─ initializeStartupAdsIfLegallyConsented():
      ├─ 3 UMP IPC okuması + requestConsentInfoUpdate() (ağ)
      └─ Free + UMP izni varsa MobileAds.instance.initialize() (WKWebView RAM artışı!)
          └─ _triggerPostInitAdLoads() → preloadBanner() + preloadInterstitial() [!] Launch 1-4'te bile Interstitial preload!
```

---

### B.3. Tespit Edilen Gereksiz Senkron / Erken İşlemler ve Bellek Sıcak Noktaları

| # | Konum (Dosya:Satır) | Sorun / Darboğaz | Etki (Launch / Usable / RAM) | UX Bozmadan Geciktirme / İyileştirme Önerisi |
|---|---|---|---|---|
| **1** | `codemagic.yaml:393` | Preview build `--debug` JIT modunda | **Çok Yüksek** (Launch +3–6s, RAM +250–450 MB) | Release IPA / fiziksel cihaz `--profile` veya TestFlight Release build ile gerçek benchmark al. |
| **2** | `lib/main.dart:25,28` | `warmUpDocumentsDirectory()` ile `SharedPreferences.getInstance()` **seri** `await` ediliyor; üstelik `warmUpDocumentsDirectory()` Onboarding/Legal ekranlarında hiç gerekmiyor | **Orta** (Seri IPC beklemesi) | `SharedPreferences.getInstance()` tek başına veya `warmUpDocumentsDirectory()` ile `Future.wait` içinde paralel çalıştır; Onboarding/Legal akışında tamamen `unawaited`/post-frame ertele. |
| **3** | `lib/main.dart:32` | `await initializeStartupCrashlyticsIfLegallyConsented(preferencesRepo)` **`runApp()` öncesini blokluyor** | **Orta–Yüksek** (Consented Release kullanıcılarda 2 Firebase Pigeon IPC `runApp()` öncesi) | `addPostFrameCallback` içine (`RevenueCat` ve `AdMob` yanına) taşı — ilk kareyi hiç bloklamaz, gizlilik kapısı aynen korunur. |
| **4** | `lib/main.dart:35-39` | İlk açılışta `await preferencesRepo.updateLanguageCode(initialLang)` disk yazımını `runApp()` öncesi bekliyor | **Düşük–Orta** (İlk kurulum soğuk açılış) | `MeowoirsApp.build()` zaten `LocaleResolver.resolveDeviceLocale(...)` fallback'ine sahip (`main.dart:151-155`); yazım `unawaited` veya post-frame yapılabilir. |
| **5** | `lib/main.dart:42-45` | `LaunchCounterManager.recordGenuineLaunch()` `runApp()` öncesi 2–3 SharedPreferences yazımı tetikliyor | **Düşük** | Post-frame callback'e taşınabilir (interstitial zaten `1200ms` gecikmeyle ve güvenli rotada kontrol edilir: `ad_manager.dart:160-162`). |
| **6** | `lib/data/database/meowoirs_database.dart:52-78, 100-106` | `LazyDatabase` içinde `getApplicationDocumentsDirectory()` **ikinci kez** çağrılıyor; `NativeDatabase.createInBackground` soğuk açılışta yeni Dart Isolate başlatıyor; `beforeOpen` **her açılışta 6 adet `CREATE INDEX IF NOT EXISTS`** + 3 `PRAGMA` komutunu tek tek sırayla çalıştırıyor | **Yüksek** (`Usable screen` 9.3s → 10.1s farkının ve Home spinner süresinin ana sebebi + Isolate RAM) | `LocalPhotoStorage.cachedDocumentsDir` varsa tekrar `path_provider` çağırma; `CREATE INDEX IF NOT EXISTS` ifadelerini `onCreate` + `onUpgrade` içine taşı (`beforeOpen`'da yalnızca 3 `PRAGMA` kalsın). |
| **7** | `lib/services/purchases/revenuecat_service.dart:248-251` | Cold start'ta `Future.wait([refreshCustomerInfo(), getCurrentOffering()])` çalıştırılıyor — kullanıcı Paywall'ı açmasa bile StoreKit ürünleri ve offerings çekiliyor | **Orta** (Başlangıç ağ/StoreKit IPC + RAM) | Cold start'ta yalnızca `refreshCustomerInfo()` (entitlement/reklam kapısı için şart) çalıştır; `getCurrentOffering()` çağrısını Paywall açılışına veya 2–3 saniye idle sonrasına ertele. |
| **8** | `lib/services/ads/ad_manager.dart:904-914, 1401-1445` | `_triggerPostInitAdLoads()` her Free başlangıçta `preloadInterstitial()` çağırıyor — **launch 1–4 arasında interstitial asla gösterilmeyecek olmasına rağmen** (`launch_counter_manager.dart:53-57`) tam ekran `WKWebView`/reklam içeriği RAM'e yükleniyor! | **Yüksek RAM** (iOS `WKWebView` / WebContent bellek artışı + gereksiz ağ) | `preloadInterstitial()` içinde `_launchCounterManager?.isEligibleForInterstitial() == true` şartını kontrol et (veya yalnızca launch >= 4/5 iken önyükle). |
| **9** | `lib/features/onboarding/widgets/onboarding_header.dart:41-44`, `privacy_lock_illustration.dart:81-84`, `onboarding_page_1.dart:76-79`, `onboarding_page_2.dart:106-109`, `onboarding_page_3.dart:114-117,203-206`, `premium_paywall_screen.dart:415-418`, `collage_canvas_preview.dart:220-270` | **Hiçbir `Image.asset` çağrısında `cacheWidth`/`cacheHeight` yok!** Özellikle: `onboarding_logo.png` (`1254×1254`, 922 KB → **6.0 MB RGBA**) 30×30 ve 20×20 piksel alanda tam boy decode ediliyor; `onboarding_step1_hero.png` (`896×1200`, 1.45 MB → **4.1 MB RGBA**) ilk karede decode ediliyor; ayrıca `meowoirs-logo.png`, `ic_meowoirs_logo.png`, `onboarding_logo.png` olarak **3 adet ~922 KB kopya** ve 4 adet **1.45–1.88 MB sıkıştırılmamış büyük PNG** (toplam 6.37 MB onboarding PNG) var. | **Yüksek RAM & İlk Kare Decode Gecikmesi** | Tüm `Image.asset` çağrılarına `cacheWidth` ekle (ör. logo için `96–128`, hero görseller için ekran genişliği × DPR), büyük onboarding PNG'lerini WebP/optimize JPEG veya hedef çözünürlüğe küçült, 3 kopya logoyu tek asset'te birleştir. |
| **10** | `lib/core/theme/meowoirs_theme.dart:77`, `lib/main.dart:146-162`, `lib/data/repositories/preferences_repository.dart:46-56` | `MeowoirsTheme.lightTheme`/`darkTheme` önbelleksiz getter; `themeModeStreamProvider` ve `languageCodeStreamProvider` `async*` yüzünden Frame 1'de `null` dönüp ardından 2 tam `MaterialApp` rebuild tetikliyor; `PreferencesRepository._initStreams()` dinleyicisi olmayan 9 broadcast stream'e boşa event gönderiyor. | **Düşük–Orta** (Gereksiz Frame 1-2 rebuild & GC) | `lightTheme`/`darkTheme`'i `static final` yap; `MeowoirsApp.build()` ilk değerde `preferencesRepo.getThemeMode()` / `getLanguageCode()` senkron başlangıç değerini kullanabilir. |
| **11** | `pubspec.yaml:95-110` | 6 adet değişken TTF fontu toplam **2.68 MB** (`EBGaramond` 1.57 MB, `Fraunces` 757 KB, `PlusJakartaSans` 351 KB) | **Düşük–Orta** (İlk metin şekillendirme / font yükleme) | `Fraunces` yalnızca Collage Editor'da kullanılıyor; mevcut hali kabul edilebilir ancak subsetting (Latin + Türkçe) paket boyutunu ve font parse belleğini azaltır. |

---

## C. Regression & Koruma Sınırları Kontrolü

Kullanıcının belirlediği tüm koruma kuralları denetim boyunca %100 korunmuştur:

| Kural | Durum | Kanıt |
|---|---|---|
| Android uygulamasını değiştirme | ✅ **Korundu** | `android/` altında hiçbir dosya değiştirilmedi (`git status`). |
| RevenueCat entitlement sistemini değiştirme | ✅ **Korundu** | `revenuecat_service.dart`, `ad_entitlement_bridge.dart`, `revenuecat_providers.dart` değiştirilmedi. |
| Free/Premium kurallarını değiştirme | ✅ **Korundu** | `AdEntitlementPolicy`, Collage gating ve Paywall kurallarına dokunulmadı. |
| Legal version `1.2` değerini değiştirme | ✅ **Korundu** | `AppConfig.currentLegalVersion == '1.2'` (`lib/core/config/app_config.dart:38`) sabit. |
| Consent mekanizmasını devre dışı bırakma | ✅ **Korundu** | Onboarding Page 4, `LegalConsentGateScreen`, `Settings -> Diagnostics` ve UMP kapıları tam aktif. |
| Analytics'i gizlilik beyanından kaçınmak için kaldırma | ✅ **Korundu** | Hiçbir SDK kaldırılmadı; tam tersine gerçek binary içeriğinin şeffaf beyanı ve iOS oto-başlatma düzeltmesi raporlandı. |
| Önce teşhis et; kod değişikliği veya push yapma | ✅ **Korundu** | Yalnızca bu rapor oluşturuldu; hiçbir kaynak dosya düzenlenmedi, commit/push yapılmadı. |

---

## D. Test Sonuçları (Consent Öncesi & Sonrası Firebase / AdMob / Legal Davranışı)

Flutter `3.50.1` (`C:\Users\olum3\flutter\bin\flutter.bat`) ile mevcut gizlilik, Firebase, Crashlytics, opsiyonel tanılama ve reklam zamanlaması test süitleri çalıştırıldı:

**Komut:**
```powershell
flutter test --no-pub \
  test/services/firebase_configuration_test.dart \
  test/services/firebase_consent_gated_initialization_test.dart \
  test/services/crashlytics_runtime_privacy_test.dart \
  test/services/crashlytics_service_test.dart \
  test/services/diagnostics_consent_p1_remediation_test.dart \
  test/services/optional_diagnostics_consent_test.dart \
  test/release/cross_platform_legal_prep_test.dart \
  test/legal/legal_consent_ad_timing_test.dart
```

**Sonuç:** **73 / 73 PASS (`0` hata, `21s`)**

### Testlerle Doğrulanan Senaryolar (Dart Katmanı)
1. **Consent Öncesi (Fresh Install / Eksik veya Eski Legal Sürümü / `diagnostics_consent_enabled == false`):**
   - `firebaseInitCount == 0`, `collectionSetterCalls` boş, `isInitialized == false`, `isCollectionEnabled == false`, `areGlobalErrorHandlersInstalled == false`, uzaktan raporlama `0`.
   - AdMob/UMP başlatması Legal 1.2 kabul edilene kadar tamamen bloke; kısmi onay veya kaydetme hatasında başlatılmıyor.
2. **Consent Sonrası (Release + Legal `1.2` + `diagnostics_consent_enabled == true`):**
   - `Firebase.initializeApp()` tek seferlik (single-flight & idempotent) çalışıyor; `setCrashlyticsCollectionEnabled(true)` çağrılıyor; global error handler'lar yalnızca sanitize edilmiş `SanitizedCrashException` / `LocalDatabaseException` üretiyor (kedi adı, not, fotoğraf yolu, SQL parametresi sızmıyor).
3. **Consent Geri Çekme (`Settings -> Diagnostics` OFF):**
   - Yeni hata yönlendirmesi anında durduruluyor, önceki error handler'lar geri yükleniyor, `setCrashlyticsCollectionEnabled(false)` ve `deleteUnsentReports()` çağrılıyor.
4. **Build Modu Ayrımı:**
   - Debug ve Profile build'lerde rıza olsa dahi Crashlytics koleksiyonu açılmıyor (`shouldEnableCollectionFor == false`).

### Mevcut Testlerin KÖR NOKTASI (Kritik Boşluk!)
Yukarıdaki 73 testin tamamı **Dart unit/widget testleri** olup `CrashlyticsService.configureForTesting(...)` mock'larını kullanır. Bu testler:
- iOS native **`FLTFirebaseCorePlugin.swift:59-64`** içindeki otomatik `FirebaseApp.configure()` çağrısını **TEST ETMİYOR** (Windows/Dart test VM'inde Swift eklentisi çalışmaz).
- Gerçek iOS cihazda **consent verilmeden önce** `firebaseinstallations.googleapis.com`, `firebase-settings.crashlytics.com`, `firebaselogging-pa.googleapis.com`, `app-measurement.com` veya `revenuecat.com` / `googleads.g.doubleclick.net` uç noktalarına paket gidip gitmediğini **ÖLÇMÜYOR**.
- Bu nedenle App Store gönderimi öncesinde fiziksel iOS Release/TestFlight build'i üzerinde **Proxyman / Charles / Instruments Network Profiler** ile 3 senaryo canlı ölçülmelidir:
  1. Fresh install → Onboarding Ekran 1'de 60 sn bekleme (hedef: **0 Firebase / 0 AdMob / 0 RevenueCat ağı**).
  2. Legal 1.2 kabul + Diagnostics **OFF** → 60 sn kullanım (hedef: RevenueCat + UMP çalışır, **0 Crashlytics raporu**).
  3. Settings → Diagnostics **ON** (Release) → kontrollü non-fatal test → ardından Diagnostics **OFF** (collection durur).

---

## E. App Store Review Checklist Denetimi (Eklenen 6 Maddelik Kontrol Listesi)

Kullanıcının ilettiği 6 maddelik App Store Review red önleme listesi, kaynak kod ve canlı URL'ler üzerinden tek tek denetlendi:

| # | Kontrol Maddesi | Durum | Kanıt (Dosya / Satır / Canlı Kontrol) | Eksik / Yapılacak |
|---|---|---|---|---|
| **1** | **Abonelik / IAP — Guideline 3.1.2 (EULA / Kullanım Şartları linki hem uygulama içi paywall'da hem App Store açıklamasında, her dilde ayrı ayrı)** | ⚠️ **KISMİ — BLOKE EDİCİ EKSİK** | **Uygulama içi Paywall (`recovery/pre-ios-sync-merge` `premium_paywall_screen.dart`):** ✅ `premium_terms_link_button` (satır `1401`), ✅ `premium_privacy_link_button` (satır `1417`), ✅ `premium_restore_button` (satır `1370`), ✅ `premium_manage_subscription_button` (satır `1384`), ✅ `premium_renewal_notice` (satır `1087-1106`). `LegalDocumentViewerDialog` (`legal_document_viewer.dart:76-85`) hem yerel tam metni hem harici web linkini sunar. <br>**App Store Açıklaması (`STORE_LISTING_ASO_PACKAGE.md:144-230, 375-400, 437-463`):** ❌ Hiçbir dilde Terms of Use (EULA) veya Privacy Policy URL'si yer almıyor! | **P0:** App Store Connect'te yayınlanacak **her dilin** (10 dil: EN, TR, DE, ES, FR, IT, JA, NL, PL, PT) App Store açıklamasına hem **Terms of Use (EULA): `https://limanexstudio.com/terms/meowoirs`** hem **Privacy Policy: `https://limanexstudio.com/privacy/meowoirs`** linklerini ekle (ve App Store Connect EULA alanını doğrula). Ayrıca iOS `premiumRenewalNotice` metnine (`app_en.arb`) Apple ID ücretlendirme ve *"en az 24 saat önce iptal edilmezse otomatik yenilenir"* ifadesini eklemek Guideline 3.1.2(c) red riskini sıfırlar. |
| **2** | **Gizlilik Politikası — Guideline 5.1.1 (App Store Connect Privacy Policy URL çalışsın, uygulama içinden erişilsin, hangi veriyi nasıl/neden topladığını yazsın)** | ✅ / ⚠️ **URL ÇALIŞIYOR, 1 UYUMSUZLUK VAR** | Canlı kontrol: `https://limanexstudio.com/privacy/meowoirs` → **HTTP 200** (`37,305 bytes`, Legal v1.2, `9 December 2026`). Uygulama içi erişim: Onboarding Page 4, LegalConsentGateScreen, Settings, PremiumPaywallScreen. | **P0:** A.2/A.6'da tespit edilen *"iOS'ta otomatik Firebase başlatma kapalı"* metin-kod çelişkisini gider (öncelikle iOS kodunu düzelterek veya davranışı şeffaf beyan ederek). |
| **3** | **App Privacy Etiketi (App Store Connect veri beyanı gerçek uygulama + SDK veri akışıyla eşleşsin)** | ❌ **TAMAMLANMADI (P0)** | `docs/release/APP_STORE_PRIVACY_WORKSHEET.md:3,49-70` hâlâ taslak (`0.1.8+13`, `VERIFY`). `ios/Runner/PrivacyInfo.xcprivacy:19-20` yalnızca first-party boş liste. | **P0:** macOS'ta `meowoirs-ios-release` Archive sonrası **Xcode Privacy Report** oluştur; Bölüm A.7 tablosundaki `Diagnostics`, `Identifiers`, `Purchases`, `Usage Data`, `Coarse Location` beyanlarını App Store Connect'te birebir işle. |
| **4** | **Giriş Gerektiren Özellik — Guideline 2.1 (Demo hesap / sunucu açık olsun)** | ✅ **GİRİŞ YOK (NOT EKLE)** | `PRIVACY_POLICY.txt:46`: Kullanıcı hesabı, giriş veya yayıncı sunucusu yok; %100 yerel çevrimdışı çekirdek. | **P1:** App Store Connect → *App Review Information* kısmına *"No account or sign-in required; all journal data is local-only"* notunu, Sandbox abonelik test adımlarını ve Collage / Diagnostics test talimatını ekle. |
| **5** | **Destek Linki çalışıyor mu?** | ✅ **DOĞRULANDI (HTTP 200)** | 23 Aralık 2026 canlı HTTP kontrolleri:<br>• `https://limanexstudio.com/support` → **HTTP 200** (`3,133 bytes`, *"Studio Support & FAQ — Limanex Studio"*)<br>• `https://limanexstudio.com` → **HTTP 200** (`3,762 bytes`)<br>• `https://limanexstudio.com/privacy/meowoirs` → **HTTP 200**<br>• `https://limanexstudio.com/terms/meowoirs` → **HTTP 200**<br>• `https://limanexstudio.com/gdpr/meowoirs` → **HTTP 200**<br>• `https://limanexstudio.com/kvkk/meowoirs` → **HTTP 200**<br>• `https://limanexstudio.com/disclaimer/meowoirs` → **HTTP 200** | App Store Connect **Support URL** olarak `https://limanexstudio.com/support` kullanılmalı. |
| **6** | **Ekran Görüntüleri uygulamanın şu anki haliyle aynı mı?** | ⚠️ **GÜNCELLENMELİ (P0)** | `STORE_LISTING_ASO_PACKAGE.md:259-286` v0.1.1 Google Play taslağına ait (Collage Studio, güncel editorial Home başlığı, v0.2.0 arayüzü yok). Ayrıca `ios/Runner.xcodeproj/project.pbxproj:379,506,559` üzerinde **`TARGETED_DEVICE_FAMILY = "1,2"`** (iPhone + iPad) aktif! | **P0:** v0.2.0 iOS **Release** arayüzünden (üzerinde *StoreKit Preview* veya *Debug* bandı **olmadan**) güncel iPhone (6.9"/6.7"/6.5") ekran görüntüleri al; iPad desteği korunacaksa iPad (13") ekran görüntülerini de hazırla (veya yalnızca iPhone hedefleniyorsa karar ver). |

---

## F. Önceliklendirilmiş İyileştirme Yol Haritası (Onay Sonrası Uygulanacak)

### P0 — App Store Gönderimi Öncesi Zorunlu
1. **iOS Pre-Consent Firebase Başlatma Düzeltmesi & Canlı Ağ Doğrulaması:**
   - `GoogleService-Info.plist` bundle kökünde durduğu sürece `FLTFirebaseCorePlugin.swift:59-64` `FirebaseApp.configure()` çağrısını `main()` öncesi otomatik çalıştırıyor.
   - Çözüm seçenekleri (onay sonrası):
     - **Seçenek 1 (En Temiz — Android ile Tam Parite):** iOS'ta `GoogleService-Info.plist` dosyasını otomatik keşfedilen ad yerine alternatif kaynak adıyla (veya `FirebaseOptions` üzerinden yalnızca rıza sonrası) yükleyerek `FirebaseOptions.defaultOptions() == nil` kalmasını sağlamak ve `CrashlyticsService` rıza sonrası `Firebase.initializeApp(options: ...)` ile başlatmak. *(Not: `FirebaseCrashlyticsPlugin.swift:44` içindeki `setDevelopmentPlatformName` çağrısının default app olmadan çöküp çökmediği macOS'ta test edilmelidir!)*
     - **Seçenek 2 (SDK Bayrak Sertleştirme + Fiziksel Paket Doğrulama):** `Info.plist`'e `FIREBASE_ANALYTICS_COLLECTION_ENABLED=false`, `FirebaseAutomaticScreenReportingEnabled=false`, `GOOGLE_ANALYTICS_IDFV_COLLECTION_ENABLED=false` ekleyip fiziksel iOS Release cihazda Proxyman/Charles ile ön-rıza trafiğini ölçmek; herhangi bir `FirebaseInstallations` / `FirebaseSessions` isteği görülürse Seçenek 1'e geçmek ve `THIRD_PARTY_SERVICES.txt` metnini gerçek davranışla %100 hizalamak.
2. **macOS Xcode Privacy Report + `Podfile.lock` İncelemesi + App Store Connect App Privacy Labels:**
   - `meowoirs-ios-release` Archive çıktısından **Xcode Privacy Report** alınarak `APP_STORE_PRIVACY_WORKSHEET.md` (0.2.0) finalize edilmeli ve App Store Connect App Privacy etiketleri gerçek SDK akışıyla eşleştirilmelidir.
3. **App Store Connect Metadata (Guideline 3.1.2 & Ekran Görüntüleri):**
   - Yayınlanacak **her dildeki** App Store açıklamasına `Terms of Use (EULA): https://limanexstudio.com/terms/meowoirs` ve `Privacy Policy: https://limanexstudio.com/privacy/meowoirs` linklerini ekle.
   - Support URL olarak `https://limanexstudio.com/support` gir; App Review Notes'a hesap gerekmediğini ve Sandbox abonelik test adımlarını yaz.
   - v0.2.0 iOS ekran görüntülerini (preview/debug etiketi olmadan) iPhone (+ iPad desteği kalacaksa iPad) için yenile.

### P1 — Gerçek iOS Başlangıç Süresi & Bellek Optimizasyonları (UX Bozulmadan)
1. **Release Benchmark:** FlyTrap `--debug` Simulator ölçümü yerine fiziksel iPhone üzerinde `Release` / `Profile` launch + peak memory ölçümü al.
2. **`main.dart` Başlangıç Temizliği:**
   - `initializeStartupCrashlyticsIfLegallyConsented` çağrısını `runApp()` öncesinden `addPostFrameCallback` içine taşı.
   - `LocalPhotoStorage.warmUpDocumentsDirectory()` ile `SharedPreferences.getInstance()` paralel çalıştır (veya Onboarding/Legal yolunda ertele).
   - İlk açılış `updateLanguageCode` ve `LaunchCounterManager.recordGenuineLaunch` yazımlarını `runApp()` sonrasına/non-blocking taşı.
3. **Drift (`meowoirs_database.dart`):**
   - `beforeOpen` içindeki 6 adet `CREATE INDEX IF NOT EXISTS` DDL'ini `onCreate` ve `onUpgrade` içine taşı; `LocalPhotoStorage.cachedDocumentsDir` önbelleğini yeniden kullan.
4. **RevenueCat & AdMob Bellek/Ağ Ertelemesi:**
   - Cold start'ta `getCurrentOffering()` çağrısını Paywall açılışına (veya idle'a) ertele; yalnızca `refreshCustomerInfo()` çalıştır.
   - `AdManager.preloadInterstitial()` çağrısını launch 1–4 arasında (interstitial uygun değilken) çalıştırma.
5. **Görsel Bellek & Decode Optimizasyonu:**
   - Tüm `Image.asset` çağrılarına `cacheWidth` ekle (özellikle `onboarding_logo.png` 1254×1254 ve onboarding hero görselleri); duplicate 3 logo dosyasını tek optimize asset'e indir.

### P2 — Ek Kalite İyileştirmeleri
- `MeowoirsTheme.lightTheme` ve `darkTheme` getter'larını `static final` olarak önbelleğe al; `MeowoirsApp.build()` ilk karede senkron `preferencesRepo` başlangıç değerini okuyarak gereksiz Frame 1→2 rebuild'lerini kaldır.
- iOS paywall `premiumRenewalNotice` metnine Apple-spesifik 24 saat / Apple ID ücretlendirme ifadesini eklemeyi değerlendir.
