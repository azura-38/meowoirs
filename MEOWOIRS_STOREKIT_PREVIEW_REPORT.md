# MEOWOIRS — StoreKit Preview Report

**Tarih:** 23 Aralık 2026 · **Branch:** `recovery/pre-ios-sync-merge`

## 1. Sorun

iOS Simulator Preview build'inde Premium ekranı açılıyor ancak App Store abonelik
ürünleri yüklenmediği için fiyat kartları görünmüyordu. Neden: `.storekit`
yapılandırması yalnızca Xcode şemasından başlatılan çalıştırmalarda etkindir;
ZIP'ten `simctl` ile kurulan build'de RevenueCat `getOfferings()` gerçek mağaza
ürünü bulamıyor (simülatörde App Store ürünleri yok) → boş paket listesi.

## 2. Çözüm Mimarisi (iki katman)

**Katman 1 — Xcode StoreKit testi (geliştirici akışı):**
- `ios/Runner/MeowoirsStoreKitPreview.storekit`: `premium` grubunda 3 auto-renewable abonelik
  - `com.limanex.meowoirs.premium.monthly` — P1M, $4.99, **3 günlük introductory free trial** (`paymentMode: free`, `P3D`)
  - `com.limanex.meowoirs.premium.3months` — P3M, $13.50
  - `com.limanex.meowoirs.premium.6months` — P6M, $26.00
- `Runner.xcscheme` LaunchAction'ına `StoreKitConfigurationFileReference` eklendi → Xcode'dan Run/Test yapıldığında StoreKit testi otomatik aktif.

**Katman 2 — In-app önizleme kataloğu (ZIP/simctl akışı):**
- `lib/services/purchases/storekit_preview_catalog.dart`: `.storekit` dosyasıyla birebir aynı ürünleri içeren sentetik `Package`/`StoreProduct` kataloğu.
- `revenueCatDisplayPackagesProvider` (yeni): yalnızca `MEOWOIRS_INTERNAL_TEST=true` **ve iOS** durumunda, gerçek RevenueCat offerings **boş** olduğunda kataloga düşer. Gerçek store paketleri geldiğinde her zaman gerçek paketler kazanır. Üretim ve Android build'lerinde fallback imkânsızdır (flag yok + platform kilidi).
- **Satın alma kapısı:** `_handlePurchase`, önizleme paketlerinde (`isPreviewPackage`) RevenueCat'e hiç ulaşmadan bildirim gösterir → gerçek/test satın alma başlamaz, Premium entitlement verilmez.
- Restore ve Manage Subscription alanları korunur (gerçek RevenueCat akışı).
- Paywall'da "StoreKit Preview" banner'ı + satın alma bildirimi (10 dilde yeni l10n anahtarları).

## 3. Doğrulama (testlerle kanıt)

`test/premium/storekit_preview_catalog_test.dart` — **11/11 geçti**:
- Katalog: 3 paket, doğru ürün ID'leri/fiyatları/periyotları; aylıkta 3 günlük free introductory phase
- Helper uyumu: `eligibleFreeTrialDays(monthly) == 3`, diğer tier'larda `null`; varsayılan seçim aylık
- Fallback: preview mode + boş gerçek offerings → katalog; preview mode + dolu offerings → gerçek paketler; preview mode kapalı → her zaman gerçek
- `.storekit` dosya paritesi: JSON içeriği katalog sabitleriyle eşleşiyor; şema referansı bağlı
- **Uçtan uca widget testi:** boş mağaza simülasyonunda paywall 3 paketi de gösteriyor ($4.99/$13.50/$26.00), aylık kartta deneme rozeti, banner görünür; **Subscribe'e basınca mağaza istemcisi hiç çağrılmıyor** (`purchaseCalls == 0`) ve önizleme bildirimi çıkıyor; Restore butonu mevcut
- Negatif test: preview mode olmadan boş offerings → "unavailable" kartı, önizleme fiyatları asla görünmez

Ayrıca: premium+purchases test paketleri **66/66**, `flutter analyze` 0 hata/0 uyarı,
`codemagic.yaml` YAML geçerli, Release/IPA workflow'u dokunulmadı (9 adım aynı).

## 4. Codemagic

Simulator workflow'una yeni **7b** adımı: `.storekit` dosyasının varlığını, 3 ürün
ID'sini ve şema referansını doğrular (eksikse build başarısız olur). Build komutu
değişmedi: `flutter build ios --simulator --debug --no-codesign` +
`MEOWOIRS_INTERNAL_TEST=true` (in-app fallback'i aktive eden flag zaten mevcuttu).

## 5. Değişen Dosyalar

| Dosya | Değişiklik |
|---|---|
| `ios/Runner/MeowoirsStoreKitPreview.storekit` | YENİ — StoreKit test yapılandırması |
| `ios/Runner.xcodeproj/.../Runner.xcscheme` | StoreKitConfigurationFileReference |
| `lib/services/purchases/storekit_preview_catalog.dart` | YENİ — önizleme kataloğu |
| `lib/services/purchases/revenuecat_providers.dart` | `storekitPreviewModeProvider` + `revenueCatDisplayPackagesProvider` |
| `lib/features/premium/premium_paywall_screen.dart` | Display packages + satın alma kapısı + önizleme banner'ı |
| `lib/core/localization/app_*.arb` + üretilen dart | 2 yeni anahtar × 10 dil |
| `test/premium/storekit_preview_catalog_test.dart` | YENİ — 11 test |
| `codemagic.yaml` | 7b StoreKit doğrulama adımı |

## 6. Bilinen Sınırlar

- ZIP'ten simctl ile kurulan build'de Xcode şema StoreKit'i devreye girmez; paket
  görünürlüğü Dart fallback'iyle sağlanır ve satın almalar bilinçli olarak kapalıdır.
  Xcode'dan çalıştıran geliştirici gerçek StoreKit test akışını kullanır.
- Önizleme fiyatları USD sabit değerlerdir (yerel para birimi biçimlendirmesi yok) —
  yalnızca internal test build'lerinde görünür.
