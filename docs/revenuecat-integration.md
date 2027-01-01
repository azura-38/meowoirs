# MEOWOIRS — RevenueCat Integration Guide (Phase 1 Foundation)

This document describes the Phase 1 RevenueCat subscription foundation implemented in `Meowoirs/meowoirs_flutter`.

## 1. Architecture Overview

All subscription code lives under `lib/services/purchases/` and uses the official `purchases_flutter` SDK (`^9.9.0`, locked at `9.16.2`):

- `revenuecat_config.dart` — Build-time environment variables (`--dart-define`), catalog identifiers, platform key validation (`goog_` / `appl_`), secret-key (`sk_`) rejection, and key redaction for logs.
- `revenuecat_models.dart` — Immutable state (`RevenueCatState`), initialization status, structured error types (`RevenueCatFailure`), purchase outcomes (`RevenueCatPurchaseOutcome`), and restore outcomes (`RevenueCatRestoreOutcome`).
- `revenuecat_client.dart` — Thin `RevenueCatClient` abstraction and `OfficialRevenueCatClient` backed directly by `Purchases` static APIs (`Purchases.configure`, `Purchases.getOfferings`, `Purchases.purchase(PurchaseParams.package(...))`, `Purchases.restorePurchases`, `Purchases.getCustomerInfo`, `Purchases.addCustomerInfoUpdateListener`).
- `revenuecat_service.dart` — Singleton (`RevenueCatService.instance`) and test-injectable service coordinating idempotent initialization, single-registration `CustomerInfoUpdateListener`, offerings lookup, purchase/restore flows, and strict `premium` entitlement checks.
- `revenuecat_providers.dart` — Riverpod `StateNotifierProvider` (`revenueCatControllerProvider`) and granular selector providers (`isPremiumProvider`, `revenueCatCurrentOfferingProvider`, `revenueCatAvailablePackagesProvider`, `revenueCatCustomerInfoProvider`, `revenueCatIsInitializedProvider`, `revenueCatIsBusyProvider`, `revenueCatLastErrorProvider`).
- `ad_entitlement_bridge.dart` — Phase 2 integration bridge (`AdEntitlementPolicy` and `shouldSuppressPassiveAdsProvider`) prepared without altering `AdManager` in Phase 1.

## 2. RevenueCat & Store Identifiers

| Setting | Value |
|---|---|
| Entitlement ID | `premium` |
| Offering ID | `default` |
| Package IDs | `$rc_monthly`, `$rc_three_month`, `$rc_six_month` |
| Store Product IDs | `monthly` (`$4.99`, 3-day free trial), `three_month` (`$13.50`, no trial), `six_month` (`$26.00`, no trial) |
| Android Package / Namespace | `com.limanex.meowoirs` |

### Product Policy Notes
- **Free trial:** Offered strictly on `monthly` (`$rc_monthly`, 3 days). `three_month` and `six_month` have no free trial.
- **Collage Early Access (future phase):** Global launch `2026-12-09 UTC`, global free unlock `2027-03-09 UTC`. `premium` users receive immediate access; expired subscriptions never delete saved collages. Collage gating UI is intentionally deferred to a later phase.

## 3. Secure Build-Time Configuration

Never hardcode or commit RevenueCat SDK keys or secret keys (`sk_`). Pass the Public SDK Key at build/run time using `--dart-define`:

- Android Public SDK Key (`goog_...`): `REVENUECAT_ANDROID_API_KEY`
- iOS Public SDK Key (`appl_...`, future Cloud macOS builds): `REVENUECAT_IOS_API_KEY`

Safeguards enforced by `RevenueCatConfig`:
1. Secret keys starting with `sk_` are rejected at runtime.
2. Platform mismatches (e.g., `appl_` on Android or `goog_` on iOS) are rejected.
3. Missing keys transition cleanly to `RevenueCatInitializationStatus.disabledMissingConfig` without throwing or crashing the app.
4. `RevenueCatConfig.redactApiKey` masks keys (`goog_***` / `appl_***` / `<missing>`) so full SDK keys are never logged.

## 4. Startup Behavior & Legal / Ad Preservation

In `lib/main.dart`:
- `initializeStartupCrashlyticsIfLegallyConsented(preferencesRepo)` remains strictly gated by Legal Version `1.3`.
- `initializeStartupAdsIfLegallyConsented(preferencesRepo)` remains scheduled post-frame and strictly gated by Legal Version `1.3` + UMP.
- `initializeStartupRevenueCat()` runs post-frame independently so it:
  - does not block the first Flutter frame,
  - does not require AdMob/UMP consent,
  - does not trigger AdMob initialization or Crashlytics collection, and
  - catches missing config / SDK errors cleanly without crashing startup.

## 5. Purchase & Restore API Usage

### Service Layer
```dart
final service = RevenueCatService.instance;

// Purchase canonical packages
final monthlyResult = await service.purchaseMonthly();
final threeMonthResult = await service.purchaseThreeMonth();
final sixMonthResult = await service.purchaseSixMonth();

// Or purchase an Offering Package directly
final customResult = await service.purchasePackage(package);

if (monthlyResult.status == RevenueCatPurchaseStatus.purchasedWithPremium) {
  // CustomerInfo confirmed `premium` entitlement is active
} else if (monthlyResult.isCancelled) {
  // User cancelled checkout sheet — not an error
}

// Restore purchases
final restore = await service.restorePurchases();
if (restore.status == RevenueCatRestoreStatus.restoredPremium) {
  // Active `premium` entitlement restored
} else if (restore.status == RevenueCatRestoreStatus.noActivePurchases) {
  // Restore succeeded, but no active `premium` entitlement was found
}
```

### Riverpod UI / Domain Consumption
```dart
final isPremium = ref.watch(isPremiumProvider);
final packages = ref.watch(revenueCatAvailablePackagesProvider);
final controller = ref.read(revenueCatControllerProvider.notifier);

await controller.purchaseMonthly();
await controller.restorePurchases();
```

`RevenueCatService.purchasePackage` always performs a follow-up `CustomerInfo` refresh and checks `customerInfo.entitlements.active.containsKey('premium')`. A store purchase call that completes without an active `premium` entitlement returns `RevenueCatPurchaseStatus.purchasedPendingEntitlement` with `isPremiumActive == false`.

## 6. AdManager Integration Point (Phase 2)

`AdManager` (`lib/services/ads/ad_manager.dart`) was **intentionally left untouched** in Phase 1 to preserve the verified 1:1 `MeowoirsBannerAd` lifecycle and UMP flow.

In Phase 2, bind `isPremiumProvider` / `shouldSuppressPassiveAdsProvider` to `AdManager`:
- Pass `AdEntitlementPolicy.shouldSuppressBannerAds(isPremiumActive: isPremium)` and `AdEntitlementPolicy.shouldSuppressInterstitialAds(isPremiumActive: isPremium)` to tear down active banner/interstitial ads and skip new passive ad requests while `premium` is active.
- Keep rewarded ad eligibility controlled by `AdEntitlementPolicy.shouldSuppressRewardedAds` (`false`) so opt-in rewarded ads are not unintentionally disabled.

## 7. Local Development & Testing Commands

Use placeholder keys only (`goog_REPLACE_WITH_PUBLIC_ANDROID_KEY`).

```powershell
# Resolve dependencies (requires internet; use --offline in airgapped shells)
flutter pub get

# Format & static analysis
dart format lib/services/purchases lib/main.dart test/purchases
dart analyze

# Run full test suite (all unit + widget tests; no Play Store credentials needed)
flutter test
```

Run app or build Android artifacts with `--dart-define`:

```powershell
# Debug run / APK
flutter run --dart-define=REVENUECAT_ANDROID_API_KEY=goog_REPLACE_WITH_PUBLIC_ANDROID_KEY
flutter build apk --debug --dart-define=REVENUECAT_ANDROID_API_KEY=goog_REPLACE_WITH_PUBLIC_ANDROID_KEY

# Release AAB (requires existing release keystore.properties; never uses debug signing)
flutter build appbundle --release --dart-define=REVENUECAT_ANDROID_API_KEY=goog_REPLACE_WITH_PUBLIC_ANDROID_KEY
```

### Android Billing & ProGuard Notes
- `purchases_flutter` (`9.16.2`) brings in `com.revenuecat.purchases:purchases-hybrid-common` (`bc8`, Google Play Billing v8) along with bundled `consumerProguardFiles`.
- No duplicate `billingclient` dependency was added manually, and `android/app/build.gradle.kts` (`applicationId`, `minSdk 26`, `compileSdk 36`, `targetSdk 36`, Java/Kotlin 17, R8, fail-fast release signing) was preserved unchanged.

## 8. Future iOS Setup (Cloud macOS / Codemagic)

iOS is **not built or production-ready** yet because development runs on Windows and Apple Developer enrollment is pending. When ready to target iOS via Cloud macOS:

1. Enable **In-App Purchase** capability in Apple Developer Portal / Xcode (`Runner.entitlements`).
2. Create subscriptions (`monthly` w/ 3-day free trial, `three_month`, `six_month`) in App Store Connect.
3. Configure App Store Connect In-App Purchase / App-Specific Shared Secret or StoreKit 2 credentials in the RevenueCat dashboard and attach products to the `default` offering and `premium` entitlement.
4. Pass `REVENUECAT_IOS_API_KEY` (`appl_...`) via `--dart-define=REVENUECAT_IOS_API_KEY=...` in Codemagic / Xcode archive builds.
5. Verify CocoaPods compatibility (`ios/Podfile` currently declares `platform :ios, '13.0'`; bump only if required by resolved pods during Cloud macOS build).
6. Run sandbox StoreKit / TestFlight purchase & restore verification on iOS before claiming iOS production readiness.

## 9. Known Limitations (Phase 1)

- No paywall UI screen or Collage early-access gating is included in Phase 1.
- Live Google Play Billing sandbox purchases have not yet been executed on a physical Android device with Play Console products and a real `goog_` key.
- iOS compilation and App Store sandbox verification require Cloud macOS/Xcode and Apple Developer provisioning.
