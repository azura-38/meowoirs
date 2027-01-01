# MEOWOIRS — Phase 8: iOS Build & App Store Validation Report

**Proje:** MEOWOIRS (`com.limanex.meowoirs`)  
**Yerel Dizin:** `C:\Users\olum3\OneDrive\Masaüstü\Meowoirs`  
**Repository:** `https://github.com/azura-38/meowoirs`  
**Aktif Branch:** `recovery/pre-ios-sync-merge` (`HEAD = 2ac7368ae2f874b3de02ea250f34031a0f14ba21`)  
**Uygulama Sürümü / Derleme Numarası:** `0.1.8+13` (`versionName: 0.1.8`, `versionCode: 13`)  
**Rapor Tarihi:** `2026-12-13`  
**Çalışma Ortamı:** `Microsoft Windows NT 10.0.26300.0` (macOS/Xcode ve Apple Developer Portal erişimi yerel ortamda mevcut değildir)

---

## 1. Executive Summary

| Başlık | Durum | Özet |
|---|---|---|
| **Flutter Kod Tabanı, Statik Analiz & Test Paketi (Windows)** | **PASS** | `flutter pub get`: exit `0`; `dart analyze lib test`: `0` issue; `flutter analyze --no-pub lib test`: `0` issue; `flutter test --no-pub`: **`1037/1037` PASS** (`0` fail, `0` skip). |
| **iOS Proje & Codemagic Cloud Build Hazırlığı (Kod / Konfigürasyon)** | **PASS / WARNING** | `project.pbxproj`, `Podfile`, `Debug.xcconfig`, `Release.xcconfig`, `Info.plist`, `Runner.entitlements`, `PrivacyInfo.xcprivacy` ve `codemagic.yaml` incelendi ve tespit edilen gerçek CI/IPA engelleri giderildi. `LaunchImage.png` (`68` byte placeholder) için **WARNING** mevcuttur. |
| **Gerçek iOS `.ipa` Release Build (Xcode / macOS)** | **BLOCKED** | Çalışma ortamı Windows'tur; macOS/Xcode bulunmadığı için `pod install`, Xcode Archive ve imzalı `.ipa` çıktısı henüz üretilmemiştir. **Phase 8, gerçek macOS/Codemagic IPA build ve StoreKit sandbox doğrulaması tamamlanana kadar tam başarılı ilan edilmez.** |
| **Apple Signing & Codemagic Gizli Değişkenleri** | **BLOCKED** | Codemagic üzerinde `meowoirs_appstore_connect` entegrasyonu ile `meowoirs_ios_release_secrets` değişkenlerinin (`REVENUECAT_IOS_API_KEY`, `FIREBASE_IOS_CONFIG`, `ADMOB_IOS_APP_ID`, `ADMOB_IOS_BANNER_ID`, `ADMOB_IOS_INTERSTITIAL_ID`) kullanıcı tarafından tanımlanması gerekmektedir. |
| **RevenueCat iOS / App Store Connect Ürünleri & Sandbox QA** | **NOT TESTED** | Dart/Riverpod abonelik, trial, restore ve 90 günlük erken erişim kuralları kod ve birim testleriyle doğrulanmıştır (**PASS**); ancak App Store Connect ürün durumları, Review Screenshot görselleri ve gerçek StoreKit sandbox satın alma/iptal/yenileme akışı henüz dış ortamda doğrulanmamıştır (**BLOCKED / NOT TESTED**). |

---

## 2. Git Safety Status

Tüm Git güvenlik kontrolleri çalışma öncesi ve Phase 8 düzenlemeleri sonrasında doğrulanmıştır:

| Kontrol | Doğrulanan Değer | Durum |
|---|---|---|
| Aktif branch | `recovery/pre-ios-sync-merge` (`main` branch'ine geçilmedi) | **PASS** |
| `HEAD` commit | `2ac7368ae2f874b3de02ea250f34031a0f14ba21` | **PASS** |
| `main` branch | `2ac7368ae2f874b3de02ea250f34031a0f14ba21` (değiştirilmedi) | **PASS** |
| `backup/pre-recovery-main` | `2ac7368ae2f874b3de02ea250f34031a0f14ba21` (korundu) | **PASS** |
| `stash@{0}` | `stash@{0}: On main: MEOWOIRS pre-iOS sync backup` (korundu, pop/drop yapılmadı) | **PASS** |
| Staged dosyalar / Yeni commit / Push / Merge | `0` staged, `0` commit, `0` push, `0` merge | **PASS** |
| Secret dosya kontrolü | `android/app/google-services.json`: `False`, `ios/Runner/GoogleService-Info.plist`: `False`; ikisi de `.gitignore` ile hariç tutuldu | **PASS** |

---

## 3. iOS Project Audit

İncelenen dosyalar: [project.pbxproj](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Runner.xcodeproj/project.pbxproj), [Podfile](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Podfile), [Debug.xcconfig](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Flutter/Debug.xcconfig), [Release.xcconfig](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Flutter/Release.xcconfig), [Info.plist](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Runner/Info.plist), [Runner.entitlements](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Runner/Runner.entitlements), [PrivacyInfo.xcprivacy](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Runner/PrivacyInfo.xcprivacy), [AppDelegate.swift](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Runner/AppDelegate.swift), [pubspec.yaml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/pubspec.yaml).

| Kontrol Kalemi | Durum | Teknik Bulgu & Kanıt |
|---|---|---|
| **Bundle Identifier** | **PASS** | `PRODUCT_BUNDLE_IDENTIFIER = com.limanex.meowoirs` (`Debug`, `Release`, `Profile` yapılandırmaları, `project.pbxproj`). `RunnerTests` için `com.limanex.meowoirs.RunnerTests`. |
| **iOS Deployment Target** | **PASS** | `IPHONEOS_DEPLOYMENT_TARGET = 15.0` hem `project.pbxproj` (`Debug`, `Release`, `Profile`) hem [Podfile](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Podfile) (`platform :ios, '15.0'` ve `post_install`) içinde tutarlı. `image_picker_ios` (`0.8.13+10`), `firebase_core`, `firebase_crashlytics`, `purchases_flutter`, `google_mobile_ads` gereksinimleriyle uyumlu. |
| **Version & Build Number** | **PASS** | `pubspec.yaml` (`0.1.8+13`), `AppConfig` (`versionName = '0.1.8'`, `versionCode = 13`), `Info.plist` (`$(FLUTTER_BUILD_NAME)` ve `$(FLUTTER_BUILD_NUMBER)` -> `CURRENT_PROJECT_VERSION`). |
| **CocoaPods `.xcconfig` Bağlantısı** | **PASS** *(Phase 8 düzeltmesi uygulandı)* | `Debug.xcconfig` ve `Release.xcconfig` dosyaları yalnızca `Generated.xcconfig` içeriyordu; bu durum CocoaPods header/linker/framework ayarlarının Xcode Archive sırasında eksik kalmasına yol açabilirdi. `#include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.{debug,release}.xcconfig"` eklendi (`#include?` olduğu için Windows/CocoaPods-öncesi checkout'larda hata vermez). |
| **Release Signing Yapılandırması** | **BLOCKED / WARNING** | `project.pbxproj` içinde `CODE_SIGN_STYLE = Automatic` ve sabit `DEVELOPMENT_TEAM` yok. Codemagic CI ortamında `ios_signing` + `xcode-project use-profiles` bunu çözer; ancak yerel/manuel Xcode açılışı için Team seçimi gerekecektir. |
| **Entitlements (`Runner.entitlements`)** | **PASS** | `CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements` tüm yapılandırmalarda bağlı. Dosya gereksiz capability içermez (Apple IAP StoreKit capability App ID + Provisioning Profile üzerinden sağlanır; **NOT TESTED** — App ID üzerinde IAP açık olduğu Apple Portal'dan doğrulanmalı). |
| **Privacy Manifest (`PrivacyInfo.xcprivacy`)** | **PASS / WARNING** | `Runner` target `Resources` fazına bağlı (`A7C147022F900001007C117D`). First-party `NSPrivacyTracking = false`, `NSPrivacyAccessedAPICategoryUserDefaults = CA92.1`. **WARNING:** Derlenen üçüncü taraf CocoaPods (`Google-Mobile-Ads-SDK`, `GoogleUserMessagingPlatform`, `FirebaseCrashlytics`, `FirebaseInstallations`, `RevenueCat`) dâhil nihai **Xcode Privacy Report** yalnızca macOS üzerinde `pod install` + Archive sonrasında doğrulanabilir. |
| **App Transport Security (ATS)** | **PASS** | `Info.plist` içinde `NSAllowsArbitraryLoads` veya HTTP istisnası yok; varsayılan katı iOS TLS davranışı etkin. |
| **Bildirim İzinleri** | **PASS** | Uygulama push/local notification kullanmadığı için `aps-environment` veya notification izni tanımlanmamış (gereksiz izin yok). |
| **Fotoğraf & Galeri İzinleri** | **PASS** | `NSPhotoLibraryUsageDescription` (fotoğraf ekleme) ve `NSPhotoLibraryAddUsageDescription` (kolaj PNG kaydı) `Info.plist` içinde net açıklamalarla tanımlı. Kamera izni talep edilmiyor. |
| **StoreKit / IAP & RevenueCat** | **PASS** *(Kod)* / **NOT TESTED** *(iOS cihaz)* | `purchases_flutter: ^9.9.0` (resolved `9.16.2`), iOS anahtarı `--dart-define=REVENUECAT_IOS_API_KEY` (`appl_...`), secret key (`sk_`) reddi aktif. |
| **AdMob & UMP Entegrasyonu** | **PASS** *(Kod)* / **BLOCKED** *(CI Secret)* | `Info.plist` bilinçli olarak Android AdMob ID'si ve ATT izni içermez. `GADApplicationIdentifier` ve 43 resmi `SKAdNetworkItems` kaydı Codemagic Adım 3'te `PlistBuddy` ile enjekte edilir. Canlı çalışma için kullanıcıdan alınan gerçek `ADMOB_IOS_*` kimlikleri gereklidir. |
| **Firebase & Crashlytics iOS Bundling** | **PASS** *(Phase 8 düzeltmesi uygulandı)* | `Info.plist` içine `FirebaseDataCollectionDefaultEnabled = false` ve `ITSAppUsesNonExemptEncryption = false` eklendi (`FirebaseCrashlyticsCollectionEnabled = false` zaten mevcuttu). `project.pbxproj` hedef `buildPhases` içine `Copy Optional GoogleService-Info.plist` (`A7C147042F900001007C117D`) eklendi; CI'da decode edilen `ios/Runner/GoogleService-Info.plist` otomatik olarak `Runner.app` içine kopyalanır, dosya yokken derleme kırılmaz. |
| **iOS App Icon vs Launch Image** | **WARNING** | `AppIcon.appiconset` (`1024x1024` dâhil) eksiksiz; ancak `LaunchImage.png`, `@2x`, `@3x` hâlâ `68` byte beyaz placeholder. Engelleyici değil ama App Store görsel kalitesi için güncellenmesi önerilir. |

### Phase 8 Kapsamında Uygulanan Dosya Değişiklikleri
1. [Debug.xcconfig](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Flutter/Debug.xcconfig): İsteğe bağlı CocoaPods `#include?` satırı eklendi.
2. [Release.xcconfig](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Flutter/Release.xcconfig): İsteğe bağlı CocoaPods `#include?` satırı eklendi.
3. [Info.plist](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Runner/Info.plist): `FirebaseDataCollectionDefaultEnabled = false` ve `ITSAppUsesNonExemptEncryption = false` eklendi.
4. [project.pbxproj](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/ios/Runner.xcodeproj/project.pbxproj): `Runner` hedefinin `buildPhases` listesine `Copy Optional GoogleService-Info.plist` shell fazı eklendi.
5. [codemagic.yaml](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/codemagic.yaml): `meowoirs_appstore_connect` entegrasyonunda zaten yönetilen gereksiz/kullanılmayan 5 imza değişkeni zorunlu env kontrolünden temizlendi; `REVENUECAT_IOS_API_KEY` için `appl_` önek doğrulaması ve decode edilen `GoogleService-Info.plist` için `com.limanex.meowoirs` bundle ID doğrulaması eklendi.
6. [firebase_configuration_test.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/test/services/firebase_configuration_test.dart): Test 3; `FirebaseDataCollectionDefaultEnabled`, `ITSAppUsesNonExemptEncryption`, `Debug/Release.xcconfig` CocoaPods include'ları ve `Copy Optional GoogleService-Info.plist` fazını doğrulayacak şekilde genişletildi.

---

## 4. Codemagic Audit (`codemagic.yaml`)

| Codemagic Bileşeni | Durum | İnceleme Sonucu |
|---|---|---|
| **Flutter / Xcode / CocoaPods Sürümü** | **PASS** | `flutter: stable`, `xcode: latest`, `cocoapods: default`; `Podfile.lock` temizliği ve `pod install --repo-update` adımı mevcut. |
| **Working Directory & Bundle ID** | **PASS** | `working_directory: meowoirs_flutter`, `BUNDLE_ID: com.limanex.meowoirs`, `XCODE_WORKSPACE: ios/Runner.xcworkspace`, `XCODE_SCHEME: Runner`. |
| **Environment Variable Doğrulaması** | **PASS** *(Phase 8 düzeltmesi uygulandı)* | Önceki sürüm, script içinde hiç referans verilmeyen 5 değişkeni (`APP_STORE_CONNECT_*`, `APPLE_TEAM_ID`) zorunlu kılıyordu. Düzeltme sonrasında script `meowoirs_ios_release_secrets` grubundaki 5 gerçek bağımlılığı (`REVENUECAT_IOS_API_KEY`, `FIREBASE_IOS_CONFIG`, `ADMOB_IOS_APP_ID`, `ADMOB_IOS_BANNER_ID`, `ADMOB_IOS_INTERSTITIAL_ID`), `appl_` önekini ve `com.limanex.meowoirs` bundle ID eşleşmesini doğrular. |
| **Code Signing & API Entegrasyonu** | **BLOCKED** | `integrations.app_store_connect: meowoirs_appstore_connect` + `environment.ios_signing` (`distribution_type: app_store`, `bundle_identifier: com.limanex.meowoirs`) + `xcode-project use-profiles` doğru yapılandırılmıştır. Ancak Codemagic hesabında `meowoirs_appstore_connect` entegrasyonu ve certificate/profile bağlantısı kullanıcı tarafından oluşturulmalıdır. |
| **AdMob Enjeksiyonu & `--dart-define`** | **PASS** | `PlistBuddy` ile `GADApplicationIdentifier` ve `SKAdNetworkItems` (`43` ağ) enjekte edilir; `flutter build ipa --release` dört `--dart-define` değişkenini (`REVENUECAT_IOS_API_KEY`, `ADMOB_IOS_APP_ID`, `ADMOB_IOS_BANNER_ID`, `ADMOB_IOS_INTERSTITIAL_ID`) güvenli biçimde enjekte eder. |
| **Analiz, Test & IPA Artifact Çıktısı** | **PASS** *(Konfigürasyon)* / **NOT TESTED** *(Runner)* | `dart analyze`, `flutter analyze --no-pub`, `flutter test --no-pub`, IPA & `.dSYM` artifact arşivleme ve e-posta bildirimi tanımlı. macOS runner üzerinde henüz koşturulmadı. |
| **TestFlight Otomatik Dağıtım** | **PASS** | `submit_to_testflight: true` bloğu kullanıcı onayı olmadan otomatik dağıtım yapılmaması için yorum satırında bırakılmıştır. |

---

## 5. Apple Signing Requirements

Gerçek iOS `.ipa` imzalama için kullanıcının Codemagic / Apple Developer Portal üzerinde sağlaması gereken **harici** gereksinimler (**BLOCKED — kullanıcı aksiyonu gerekli**):

1. **Apple Developer Program Üyeliği & Team ID:** `com.limanex.meowoirs` Bundle ID kaydı ve **In-App Purchase** capability'sinin aktif olması.
2. **App Store Connect API Key (`.p8`):**
   - App Store Connect → Users and Access → Integrations → Team Keys üzerinden oluşturulmuş `.p8` dosyası, **Key ID** ve **Issuer ID**.
   - Bu bilgilerin Codemagic → Integrations → **`meowoirs_appstore_connect`** adı altında bağlanması.
3. **iOS Distribution Certificate & App Store Provisioning Profile:**
   - Otomatik imzalama (`xcode-project use-profiles`) için `meowoirs_appstore_connect` API anahtarının profil/sertifika fetch veya oluşturma yetkisine (`App Manager` / `Admin` + `Cloud Managed Distribution`) sahip olması.
4. **Codemagic Environment Group (`meowoirs_ios_release_secrets`):**
   - `REVENUECAT_IOS_API_KEY`: RevenueCat Apple App Store uygulamasından alınan **`appl_...`** public key (kesinlikle `sk_...` değil).
   - `FIREBASE_IOS_CONFIG`: Firebase `meowoirs` projesindeki iOS uygulamasından (`com.limanex.meowoirs`) indirilen `GoogleService-Info.plist` dosyasının Base64 çıktısı.
   - `ADMOB_IOS_APP_ID`, `ADMOB_IOS_BANNER_ID`, `ADMOB_IOS_INTERSTITIAL_ID`: Google AdMob üzerinde iOS Meowoirs uygulaması için ayrı oluşturulan ID'ler.

---

## 6. RevenueCat & Abonelik Denetimi

İncelenen dosyalar: [revenuecat_config.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/purchases/revenuecat_config.dart), [revenuecat_service.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/purchases/revenuecat_service.dart), [revenuecat_providers.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/services/purchases/revenuecat_providers.dart), [premium_package_helper.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/premium/premium_package_helper.dart), [premium_subscription_details.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/premium/premium_subscription_details.dart), [premium_paywall_screen.dart](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/meowoirs_flutter/lib/features/premium/premium_paywall_screen.dart).

| Madde | Durum | Bulgular & Dikkat Notları |
|---|---|---|
| **Entitlement & Offering** | **PASS** | `premiumEntitlementId = 'premium'`, `defaultOfferingId = 'default'`. Aktif kontrol yalnızca `customerInfo.entitlements.active['premium']?.isActive` üzerinden yapılır. |
| **Package ID'leri (`$rc_monthly`, `$rc_three_month`, `$rc_six_month`)** | **PASS** | Üç standart paket kimliği ve fallback `PackageType.{monthly,threeMonth,sixMonth}` eşleşmeleri doğrulanmıştır. |
| **iOS Public SDK Key (`appl_`) & Secret Key Reddi** | **PASS** | `RevenueCatConfig.isValidPublicSdkKey` iOS'ta yalnızca `appl_...` kabul eder, `goog_...` veya `sk_...` anahtarlarını reddeder. Loglarda `redactApiKey` maskeleme kullanır. |
| **Monthly-Only 3-Day Free Trial** | **PASS** | `PremiumPackageHelper.eligibleFreeTrialDays(package)` yalnızca `PremiumPlanTier.monthly` için `freePhase` veya `0.0` `introductoryPrice` kontrolü yapar; `threeMonths` ve `sixMonths` için kesinlikle `null` döner. |
| **Restore / Expiration / Billing Error / Cancellation / Free Reversion** | **PASS** *(Kod & Mock Testler)* / **NOT TESTED** *(Gerçek StoreKit)* | `restorePurchases()`, `hasExpiredCachedEntitlement` + foreground resume refresh (`15s` throttle), `billingIssueDetectedAt` tespiti, `willRenew == false` (cancelled / nonRenewing) durumları ve süresi dolduğunda `PremiumEntitlementState.free` dönüşü birim testleriyle doğrulanmıştır. |
| **Apple Product ID Eşleşme Uyarısı** | **WARNING** | `RevenueCatConfig` ve `PremiumSubscriptionDetails._tierForToken` mağaza ürün ID'si olarak `monthly`, `three_month`, `six_month` tokenlarını bekler. App Store Connect ürün ID'leri **aynı prefix veya tam eşleşmeye** sahip olmazsa (ör. `com.limanex.meowoirs.monthly` vs `monthly`), `currentOffering` geçici olarak yüklenemezse abonelik detaylarında tier `null` görünebilir (RevenueCat `Offering` yüklendiğinde `PackageType` üzerinden doğru çalışır, ancak App Store Connect ürün ID'lerinin birebir `monthly`, `three_month`, `six_month` veya RevenueCat dokümantasyonuna uygun seçilmesi önerilir). |
| **RevenueCat Apple Dashboard Yapılandırması** | **BLOCKED** | Apple App Store uygulaması RevenueCat paneline eklenmeli, App Store Connect In-App Purchase API (`.p8`) veya App-Specific Shared Secret bağlanmalı, `monthly` / `three_month` / `six_month` ürünleri `default` offering içindeki `$rc_monthly`, `$rc_three_month`, `$rc_six_month` paketlerine ve `premium` entitlement'a atanmalıdır. |

---

## 7. App Store Connect Kontrolü

Yerel kod tabanından dış App Store Connect paneline erişim yoktur; aşağıdaki tüm maddeler kullanıcı tarafından App Store Connect üzerinde oluşturulmalı / doğrulanmalıdır (**BLOCKED**):

| App Store Connect Kalemi | Durum | Gereken Değer / Kontrol |
|---|---|---|
| **App Kaydı & Bundle ID** | **BLOCKED** | Uygulama adı `Meowoirs`, Bundle ID `com.limanex.meowoirs` (`Capabilities: In-App Purchase` açık). |
| **Subscription Group** | **BLOCKED** | Grup adı: `MEOWOIRS Premium`. |
| **Monthly Aboneliği** | **BLOCKED** | Product ID: `monthly` (önerilen); Süre: 1 Ay; Fiyat: `$4.99` USD baz kademe; Localization; Subscription Metadata. |
| **Monthly Introductory Offer (3-Day Free Trial)** | **BLOCKED** | Yalnızca `monthly` üzerinde **3 günlük Free Trial** Introductory Offer tanımlanmalı (`three_month` ve `six_month` üzerinde trial **Olmamalı**). |
| **Three-Month Aboneliği** | **BLOCKED** | Product ID: `three_month`; Süre: 3 Ay; Fiyat: `$13.50` USD baz kademe; Localization; Metadata (trial yok). |
| **Six-Month Aboneliği** | **BLOCKED** | Product ID: `six_month`; Süre: 6 Ay; Fiyat: `$26.00` USD baz kademe; Localization; Metadata (trial yok). |
| **Subscription Review Screenshot vs Cancellation / Auto-Renewal Disclosure Görseli** | **BLOCKED / WARNING** | **İKİ AYRI GEREKSİNİMDİR — BİRBİRİNİN YERİNE GEÇMEZ:**<br>1. **App Store Connect Subscription Review Screenshot** (App Store Connect içindeki her bir subscription ürünü için yüklenen, paywall'da fiyatı, süreyi ve trial şartlarını açıkça gösteren `Ready to Submit` ekran görüntüsü).<br>2. **Paywall / Subscription Management & Cancellation Disclosure Akışı** (Uygulama içinde `PremiumPaywallScreen` üzerindeki net otomatik yenileme, deneme bitişi ve App Store abonelik yönetim/iptal linki `https://apps.apple.com/account/subscriptions` — inceleme ekibinin abonelik yönetim ve iptal bilgisini görebilmesi için bu durumları gösteren ayrı ekran görüntüsü/review notu hazırlanmalıdır). |
| **App Privacy Nutrition Labels** | **BLOCKED** | macOS üzerinde üretilen **Xcode Privacy Report** ve [APP_STORE_PRIVACY_WORKSHEET.md](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/docs/release/APP_STORE_PRIVACY_WORKSHEET.md) rehberiyle doldurulmalı (`NSPrivacyTracking = false` — ATT yok). |
| **App Store Açıklaması, Support URL, Privacy Policy URL** | **BLOCKED** | Support URL: `https://limanexstudio.com/support` (veya `https://limanexstudio.com`); Privacy Policy URL: `https://limanexstudio.com/privacy/meowoirs` (**PASS** — yayında v1.2); Marketing/Keywords/Screenshots. |
| **Age Rating & App Review Information** | **BLOCKED** | Age Rating anketi doldurulmalı; Google Play Families / Apple Kids politikası kararıyla uyumlu yaş hedefi seçilmeli; App Review iletişim e-postası (`limanexsoftware@outlook.com`) ve demo/inceleme notları (hesap gerekmediği, abonelik/reklam/UMP test adımları) girilmelidir. |

---

## 8. TestFlight Readiness & Test Planı

Otomatik TestFlight yüklemesi `codemagic.yaml` içinde bilinçli olarak **kapalı** bırakılmıştır (**PASS**). İlk imzalı IPA üretilip manuel/onaylı TestFlight dağıtımı yapıldığında çalıştırılacak tam test planı (**NOT TESTED — fiziksel iOS cihaz bekliyor**):

### A. Satın Alma Senaryoları
| Senaryo | Beklenen Sonuç |
|---|---|
| **Monthly satın alma + 3-day free trial** | Uygun yeni Apple Sandbox hesabında paywall `Start 3-Day Free Trial` gösterir; StoreKit onay ekranında 3 gün ücretsiz + `$4.99/mo` görünür; satın alma sonrası `premium` aktif olur, banner/interstitial kapanır, Collage erken erişim açılır (`CollageScreen` erişilebilir). |
| **3-month satın alma** | Trial rozeti/vaadi görünmez; `$13.50 / 3 ay` ücretlendirilir; `premium` aktif olur ve paywall kapanış/aktif abonelik durumu doğru yenilenir. |
| **6-month satın alma** | Trial rozeti/vaadi görünmez; `$26.00 / 6 ay` ücretlendirilir; `premium` aktif olur. |

### B. Abonelik Yönetimi Senaryoları
| Senaryo | Beklenen Sonuç |
|---|---|
| **Restore Purchases** | Silip yeniden yükleme veya aynı Apple ID ile yeni cihazda `Restore Purchases` aktif `premium` entitlement'ı geri getirir; aktif abonelik yoksa uygun bilgilendirme gösterir (`noActivePurchases`). |
| **Cancellation (İptal)** | Abonelik süresi dolana kadar `premium` açık kalır; `PremiumSubscriptionDetails.status == cancelled` (`willRenew == false`) görünür. |
| **Expiration (Süre Bitimi)** | Sandbox süresi dolduğunda uygulama ön plana dönünce entitlement `free` olur; önce kaydedilmiş Collage projeleri & PNG arşivleri **kesinlikle silinmez** (salt-okunur arşiv erişimi korunur); reklamlar yalnızca UMP `canRequestAds == true` ise başlatılır. |
| **Renewal (Yenileme)** | Otomatik yenilemede `premium` kesintisiz kalır, yeni bitiş tarihi güncellenir. |
| **Billing Failure (Ödeme Hatası / Grace Period)** | RevenueCat iptal/hata kodlarını kullanıcıya anlaşılır mesajla gösterir; uygulama çökmez; `billingIssueDetectedAt` varsa uyarı durumu yansıtılır. |
| **Premium'dan Free'ye Geçiş** | `ProfileScreen` üzerinde `ProfileCollageCard` görünür, `AdManager` UMP izni geçerliyse banner/interstitial akışına döner. |

### C. Uygulama & Gizlilik Senaryoları (iOS Fiziksel Cihaz)
| Senaryo | Beklenen Sonuç |
|---|---|
| **Fresh Install & Legal Consent** | Onboarding Page 4 zorunlu Hukuki Belge (v1.2) kabul edilene kadar AdMob, UMP, RevenueCat ve Firebase başlamaz; isteğe bağlı tanılama anahtarı varsayılan `false` kalır. |
| **Existing User (Sürüm Yükseltme)** | v1.4/eski kabulü olan kullanıcı `LegalConsentGateScreen` üzerinden v1.2 onayı verir; önceki kabul geçmişi korunur; eski onay tanılama izni olarak yorumlanmaz. |
| **App Restart & Offline Startup** | Yerel Drift SQLite veritabanı (`cats`, `memories`, `collages`) ve `meowoirs_photos` internetsiz açılır; mevcut yerel işlevler ağ yokken çalışır. |
| **Firebase Consent Gating & Crashlytics** | Legal `1.2` + `diagnosticsConsentEnabled == true` olmadan ve Debug/Profile build'lerde Firebase başlatılmaz. Ayarlardan kapatıldığında `setCrashlyticsCollectionEnabled(false)` + `deleteUnsentReports()` çalışır. |
| **AdMob / UMP Consent** | EEA/UK test coğrafyasında UMP formu görünür; Premium kullanıcıda reklam yüklenmez ama Settings → Privacy Options/UMP güncelleme akışı çalışmaya devam eder. |
| **Collage Erişim, Export & Gallery** | `collageLaunchDateUtc == null` iken Coming Soon / erken erişim kuralı tutarlıdır. PNG export gerçek görüntü üretir, `UIActivityViewController` paylaşım sayfasını açar, `gal` ile `NSPhotoLibraryAddUsageDescription` izni sonrası Photos kütüphanesine kaydeder, izin reddedilirse çökmeden hata mesajı gösterir. |
| **Localization** | 10 dil (`en, tr, de, es, fr, it, ja, nl, pl, pt`) UI metinleri eksik anahtar veya overflow olmadan render edilir. |

---

## 9. Security Audit

| Güvenlik Gereksinimi | Durum | Kanıt |
|---|---|---|
| Firebase yapılandırması yokken uygulama çökmez | **PASS** | `CrashlyticsService._performConsentGatedEnable` içindeki `try/catch` + `firebase_configuration_test.dart` Test 4 (`1037` test içinde doğrulandı). |
| Yasal izin olmadan Crashlytics başlatılmaz | **PASS** | Android manifest (`FirebaseInitProvider` removal + meta-data `false`), iOS `Info.plist` (`FirebaseDataCollectionDefaultEnabled = false`, `FirebaseCrashlyticsCollectionEnabled = false`), Dart (`hasAcceptedRequiredLegalVersion && diagnosticsConsentEnabled && kReleaseMode`). |
| İzinsiz reklam SDK kişisel veri/reklam başlatmaz | **PASS** | `AdManager.initialize()` 4'lü kilit: Legal `1.2` + UMP `canRequestAds == true` + `PremiumEntitlementState.free` + `AdConfig.isConfigured`. `unknown`/`loading`/`error`/`premium` fail-closed engellidir. |
| RevenueCat secret key (`sk_`) uygulamaya gömülmez | **PASS** | `RevenueCatConfig.isValidPublicSdkKey` `sk_` önekini reddeder; anahtarlar yalnızca `--dart-define` ile verilir. |
| Firebase secret dosyaları Git'e dâhil edilmez | **PASS** | `.gitignore` hem `google-services.json` hem `GoogleService-Info.plist` dosyalarını yok sayar; dosya diskte yoktur. |
| Release build'de debug davranışı bulunmaz | **PASS** | `AppConfig.isDebugCenterAccessible` `kDebugMode` gerektirir; `AdConfig` ve `CrashlyticsService` Release/Debug ayrımını `kReleaseMode` üzerinden zorlar. |
| Hassas bilgiler loglara yazılmaz | **PASS** | `SanitizedCrashException` & `LocalDatabaseException` metin/dosya yolu/SQL parametrelerini sıyırır; `RevenueCatConfig.redactApiKey` anahtarı maskeler; `debugPrint` çağrıları Release'te sessiz/temizdir. |
| Legal consent sürüm kontrolü çalışır | **PASS** | `AppConfig.currentLegalVersion = '1.2'` ve `GoRouter` redirect + `LegalConsentGateScreen` testlerle doğrulanmıştır. |

---

## 10. Verified Results

Son kod düzenlemelerinden **sonra** çalıştırılan gerçek doğrulamalar:
- `flutter pub get` (proxy env temizlenerek): **PASS** (`exit 0`, Flutter `3.41.0` / Dart `3.11.0`, `pubspec.lock` uyumlu)
- `dart analyze lib test`: **PASS** (`exit 0`, `Analyzing lib, test... No issues found!`)
- `flutter analyze --no-pub lib test`: **PASS** (`exit 0`, `Analyzing 2 items... No issues found!`)
- `flutter test --no-pub`: **PASS** (`exit 0`, **`1037` passed, `0` failed, `0` skipped, `0` asset uyarısı**)

*(Not: macOS/Xcode mevcut olmadığı için gerçek `.ipa` build ve fiziksel iPhone/iPad TestFlight testi çalıştırılamamıştır — `BLOCKED / NOT TESTED`.)*

---

## 11. Remaining Blockers

1. **BLOCKED (Ortam):** macOS / Xcode runner üzerinde ilk imzalı `.ipa` build henüz alınmadı (Codemagic çalıştırılması bekleniyor).
2. **BLOCKED (Apple Developer & Codemagic Credentials):** `meowoirs_appstore_connect` entegrasyonu ve 5 encrypted environment variable (`REVENUECAT_IOS_API_KEY`, `FIREBASE_IOS_CONFIG`, `ADMOB_IOS_APP_ID`, `ADMOB_IOS_BANNER_ID`, `ADMOB_IOS_INTERSTITIAL_ID`) henüz Codemagic'te tanımlanmadı.
3. **BLOCKED (App Store Connect & RevenueCat Ürünleri):** Bundle ID IAP capability, `MEOWOIRS Premium` abonelik grubu, 3 abonelik ürünü (`monthly` w/ 3-day trial, `three_month`, `six_month`), **ayrı** Subscription Review Screenshot + cancellation/renewal akışı görseli ve RevenueCat Apple dashboard bağlantısı bekleniyor.
4. **BLOCKED (App Privacy / Xcode Privacy Report):** `pod install` sonrası **Xcode Privacy Report** üretilmeden App Store Connect Privacy Nutrition Label yanıtları kesinleştirilemez.
5. **BLOCKED (Yasal / Sahip Girdileri):** [OWNER_INPUT_REGISTER.md](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/docs/release/OWNER_INPUT_REGISTER.md) ve [LEGAL_COUNSEL_REVIEW.md](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/docs/release/LEGAL_COUNSEL_REVIEW.md) içindeki posta adresi, hukuki inceleme (KVKK m.5/9, GDPR, çocuk/yaş geçidi) ve `app-ads.txt` yayını bekleniyor.
6. **NOT TESTED (Fiziksel Cihaz QA):** iOS TestFlight / StoreKit sandbox satın alma-iptal-yenileme testleri ve gerçek cihaz ağ trafiği ölçümü (Android & iOS) henüz yapılmadı.

---

## 12. Required User Actions

1. **Git / Branch Onayı:** `recovery/pre-ios-sync-merge` branch'indeki mevcut değişiklikleri (Phase 7 + Phase 8 düzeltmeleri) gözden geçirip commit/merge/push için açık onay verin (**Codemagic'in bu yeni ayarları görebilmesi için kodun ilgili branch/main üzerinden erişilebilir olması gerekir**).
2. **Apple Developer Portal & App Store Connect:**
   - `com.limanex.meowoirs` App ID'sinde **In-App Purchase** capability'sini etkinleştirin.
   - `Meowoirs` uygulamasını oluşturup `MEOWOIRS Premium` subscription grubunu ve `monthly` ($4.99, 3-day free trial), `three_month` ($13.50), `six_month` ($26.00) ürünlerini + Review Screenshot'ları + App Information/Privacy/Age Rating alanlarını yapılandırın.
   - `.p8` App Store Connect API Key üretin.
3. **Firebase & AdMob (iOS):**
   - Firebase `meowoirs` projesine `com.limanex.meowoirs` iOS uygulamasını ekleyip `GoogleService-Info.plist` dosyasını indirin (Git'e koymayın, Base64'e çevirin).
   - AdMob'da Meowoirs iOS uygulaması + Banner + Interstitial birimlerini oluşturun.
4. **RevenueCat Paneli:**
   - Apple App Store uygulamasını bağlayın, `.p8` / Shared Secret yükleyin, 3 iOS ürününü `default` offering (`$rc_monthly`, `$rc_three_month`, `$rc_six_month`) -> `premium` entitlement'a eşleyin ve `appl_...` public anahtarını alın.
5. **Codemagic Paneli:**
   - Integrations altında `meowoirs_appstore_connect` bağlantısını kurun.
   - `meowoirs_ios_release_secrets` grubuna yukarıdaki 5 değişkeni ekleyin ve ilk **IPA + dSYM + Xcode Privacy Report** test build'ini tetikleyin.

---

## 13. Recommended Next Phase

1. **Kullanıcı Onayı ile Git Konsolidasyonu:** `recovery/pre-ios-sync-merge` değişikliklerinin onaylanıp güvenli commit + PR/merge planıyla senkronize edilmesi.
2. **Phase 9 — First Codemagic iOS IPA Archive & TestFlight Sandbox QA:**
   - Yukarıdaki 5 Codemagic secret ve App Store Connect kurulumundan sonra `meowoirs-ios-release` workflow'unu çalıştırıp **0 hata** ile imzalı `.ipa` üretilmesi.
   - Çıkan build'den **Xcode Privacy Report**'un incelenmesi ve [APP_STORE_PRIVACY_WORKSHEET.md](file:///C:/Users/olum3/OneDrive/Masaüstü/Meowoirs/docs/release/APP_STORE_PRIVACY_WORKSHEET.md) yanıtlarının kesinleştirilmesi.
   - Kullanıcı onayıyla TestFlight'a yükleme yapılıp Bölüm 8'deki fiziksel iOS Sandbox / StoreKit / Collage / UMP / Crashlytics test matrisinin tamamlanması.
