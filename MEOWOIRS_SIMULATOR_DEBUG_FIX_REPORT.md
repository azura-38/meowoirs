# MEOWOIRS — iOS Simulator Preview Debug Fix Report

**Tarih:** 22 Aralık 2026

## 1. Hata

| Alan | Değer |
|---|---|
| İş akışı (Workflow) | `meowoirs-ios-simulator-preview` ("MEOWOIRS iOS Simulator App Preview") |
| Başarısız adım | `7. Build unsigned iOS Simulator app (Release, .app)` |
| Hata mesajı | `Release mode is not supported for simulators.` |
| Kök neden | Flutter 3.50.1, `flutter build ios --simulator` komutunda Release modunu reddediyor (simulator hedefleri yalnızca Debug/Profile destekler) |

## 2. Uygulanan Düzeltme

**Commit:** `2771771ba30197ded4a5e8d302c36562cf1b5e23` → `recovery/pre-ios-sync-merge`'e push edildi (`4c62a9b..2771771`)

| Önce | Sonra |
|---|---|
| `flutter build ios --simulator --release --dart-define=…` | `flutter build ios --simulator --debug --no-codesign --dart-define=…` |
| Adım adı: `7. Build unsigned iOS Simulator app (Release, .app)` | `7. Build unsigned iOS Simulator app (Debug, .app)` |

Korunanlar:
- `--dart-define=REVENUECAT_IOS_API_KEY="$REVENUECAT_IOS_API_KEY"` ✅
- `--dart-define=MEOWOIRS_INTERNAL_TEST=true` ✅ (Debug modunda `AdConfig.iosDebugConfig` zaten Google test reklam birimlerini çözer; tanım açık semantik için tutuldu)
- Adım 8 (Runner.app doğrulaması + ZIP paketleme) değişmedi ✅
- Artifact yolları değişmedi: `build/ios/iphonesimulator/Runner.app` + `MEOWOIRS-iOS-Simulator-Preview.zip` ✅
- Adım 8'deki doğrulamalar Debug build için de geçerlidir (Assets.car, App.framework/flutter_assets, fontlar ve örnek fotoğraflar Debug simulator build'inde de bundle'a kopyalanır)

## 3. Push Öncesi Doğrulamalar (hepsi geçti)

| # | Kontrol | Sonuç |
|---|---|---|
| 1 | YAML syntax (PyYAML, 3 iş akışı) | ✅ `YAML_VALID=true` |
| 2 | Simulator iş akışındaki (workflow) betiklerde `--release` anahtar kelimesi (token) yok | ✅ (yorum dâhil hiçbir yerde yok) |
| 3 | Build komutu `flutter build ios --simulator --debug --no-codesign` | ✅ (+ 2 dart-define) |
| 4 | Adım adı `7. Build unsigned iOS Simulator app (Debug, .app)` | ✅ |
| 5 | `meowoirs-ios-release` iş akışı (workflow) HEAD ile birebir aynı | ✅ (9 adım, değişiklik yok) |
| 6 | `meowoirs-android-internal` iş akışı (workflow) değişmedi | ✅ |

Diff kapsamı: yalnızca `codemagic.yaml` (+8/−2).

## 4. Git Güvenliği

- Push yalnızca `recovery/pre-ios-sync-merge` branch'ine yapıldı
- `main` / `backup/pre-recovery-main` / diğer branch'lere dokunulmadı
- Force push, reset, rebase yok
- Kullanıcının izlenmeyen (untracked) dosyaları (`components.json`) commit kapsamına alınmadı

## 5. Codemagic Tetikleme (kullanıcı tarafı)

- Uygulama: **MEOWOIRS iOS Simulator App Preview**
- İş akışı (Workflow): `meowoirs-ios-simulator-preview`
- Dal (Branch): `recovery/pre-ios-sync-merge` · **Commit: `2771771ba30197ded4a5e8d302c36562cf1b5e23`**
- Gerekli gizli anahtarlar (secrets): `REVENUECAT_IOS_API_KEY` (appl_…) + `FIREBASE_IOS_CONFIG` (`meowoirs_ios_release_secrets` grubundan)
- Beklenen çıktı: **`MEOWOIRS-iOS-Simulator-Preview.zip`** (içinde gerçek `Runner.app`) + `Runner.app` artifact'i

Not: Codemagic uygulamasının iş akışını (workflow) tanıması, repo kökündeki `codemagic.yaml`'dan otomatik gelir; tetikleme ekranında iş akışı (workflow) adının `MEOWOIRS iOS Simulator App Preview` ve dalın (branch) `recovery/pre-ios-sync-merge` olarak göründüğünü teyit edin.
