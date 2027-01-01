# MEOWOIRS — iOS Simulator Preview Build Report

**Tarih:** 22 Aralık 2026 · **Rapor tipi:** Kurulum + push doğrulaması (Codemagic build tetiklemesi kullanıcı tarafında)

---

## 1. Repository ve Branch

| Alan | Değer |
|---|---|
| Repository | `https://github.com/azura-38/meowoirs` (origin) |
| Branch | `recovery/pre-ios-sync-merge` |
| Önceki HEAD | `1c9d55da8de0da4296ca88f6b6c19fd92c56c112` |
| **Yeni HEAD** | `f4f949c` — "Upgrade iOS Simulator Preview workflow to release build with verified ZIP artifact" |
| İş akışı (Workflow) | `meowoirs-ios-simulator-preview` ("MEOWOIRS iOS Simulator App Preview") |
| Değişen dosya | Yalnızca `codemagic.yaml` (+85/−7) — Release/IPA ve Android iş akışları (workflow) **dokunulmadı** (9 adım, aynı pin'ler) |

`main`, `backup/pre-recovery-main` ve diğer branch'lere push yapılmadı; force push / reset / rebase yok.

## 2. Workflow Değişiklikleri

| # | Adım | Değişiklik |
|---|---|---|
| Ortam | `flutter: stable` → `flutter: 3.50.1` | Proje SDK'sı ve `meowoirs-ios-release` ile aynı pin; yeni `FlutterImplicitEngineDelegate` AppDelegate API'sinin sürüm kayması riski ortadan kalktı |
| 3 | Analiz sertliği | `--no-fatal-infos --no-fatal-warnings` (release workflow'taki 472cbc5 düzeltmesiyle hizalandı) |
| 7 | **Build komutu** | `flutter build ios --simulator --release --dart-define=REVENUECAT_IOS_API_KEY=… --dart-define=MEOWOIRS_INTERNAL_TEST=true` (eski: `--debug`) |
| 8 | **YENİ — Doğrulama + ZIP** | Aşağıdaki kontroller + `MEOWOIRS-iOS-Simulator-Preview.zip` üretimi |
| Artifact | ZIP eklendi | `MEOWOIRS-iOS-Simulator-Preview.zip` indirilebilir artifact olarak eklendi (Runner.app de korunuyor) |

**Secret kullanımı:** Yalnızca `REVENUECAT_IOS_API_KEY` (appl_… doğrulamalı) ve `FIREBASE_IOS_CONFIG` (base64 GoogleService-Info.plist) zorunlu — AdMob üretim secret'ları simulator önizlemesi için **gerekmez**: Info.plist'e Google'ın resmi iOS test App ID'si (`ca-app-pub-3940256099942544~1458002511`) enjekte edilir ve `MEOWOIRS_INTERNAL_TEST=true` ile Dart tarafı da aynı test birimlerini çözer (`AdConfig.resolve()` → `iosDebugConfig`). Secret değerleri loglanmaz.

## 3. Adım 8 — Runner.app Doğrulama Kontrolleri (build'i başarısız kılan)

1. `Runner.app` klasörü ve `Info.plist` var
2. `CFBundleExecutable` çalıştırılabilir (`test -x`)
3. `CFBundleIdentifier == com.limanex.meowoirs`
4. `Frameworks/Flutter.framework` + `Frameworks/App.framework` gömülü
5. `Assets.car` + `flutter_assets/assets/fonts` (6 ttf) + `flutter_assets/assets/images/showcase_cats` (**10 jpg** — Collage Gallery örnek fotoğrafları)
6. `GoogleService-Info.plist` bundle'da + `GADApplicationIdentifier` geçerli (ca-app-pub-…)
7. `lipo -info` ile simulator mimarisi dilimi (arm64 / x86_64)
8. `zip -r --symlinks` ile `MEOWOIRS-iOS-Simulator-Preview.zip` (boyut loglanır, boşsa hata)

## 4. Yerel Doğrulama (bu makinede)

| Kontrol | Sonuç |
|---|---|
| `codemagic.yaml` YAML ayrıştırma (3 iş akışı) | **GEÇTİ** — `meowoirs-ios-release` (9 adım, değişmedi), `meowoirs-android-internal`, `meowoirs-ios-simulator-preview` (8 adım) |
| Asset beklentileri | 6 font ttf + 10 `sample_cat_*.jpg` repo'da mevcut (workflow assert'leriyle eşleşir) |
| `flutter analyze` @ `1c9d55d` | 0 hata / 0 uyarı (263 info, non-fatal) |
| Tam test süiti @ `1c9d55d` | **1143/1143 geçti** |
| Git push | `1c9d55d..f4f949c` → `recovery/pre-ios-sync-merge` |

## 5. Codemagic Tetikleme (kullanıcı tarafı)

Bu makineden Codemagic API erişimi yok (token/CLI bulunmuyor) — build'i sizin tetiklemeniz gerekiyor:

1. Codemagic → **MEOWOIRS iOS Simulator App Preview** uygulaması
2. İş akışı (Workflow): `meowoirs-ios-simulator-preview` · Dal (Branch): `recovery/pre-ios-sync-merge` · Commit: `f4f949c`
3. Environment group `meowoirs_ios_release_secrets` içinde `REVENUECAT_IOS_API_KEY` + `FIREBASE_IOS_CONFIG` tanımlı olmalı (AdMob secret'ları bu iş akışı için gerekmez)
4. Beklenen çıktı: **`MEOWOIRS-iOS-Simulator-Preview.zip`** artifact'i (içinde gerçek `Runner.app`) + `Runner.app` klasörü

## 6. Bilinen Eksikler / Notlar

- **Codemagic build henüz çalıştırılmadı** — tetikleme kullanıcı tarafında; build sonucu (Xcode sürümü, ZIP boyutu, test çıktıları) build tamamlandığında bu rapora eklenmeli.
- Simulator build'i imzasızdır (App Store signing / IPA export yok) — yalnızca `xcrun simctl` ile simulator üzerinde çalışır; gerçek cihaz/FlyTrap kurulumu için geçerli değildir (bu bilinçli bir tercihtir).
- Release-modda simulator derlemesi için `MEOWOIRS_INTERNAL_TEST=true` kullanılır; üretime dair hiçbir AdMob kimliği bundle'a girmez.
- Bu görev kapsamında FlyTrap crash teşhisi ertelendi (talimat gereği); teşhis yarıda kalan ayrı bir görev olarak duruyor.
