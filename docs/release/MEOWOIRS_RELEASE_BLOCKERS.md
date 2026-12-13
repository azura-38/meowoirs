# MEOWOIRS — Release Blockers Register

**Application:** MEOWOIRS (`com.limanex.meowoirs`, `0.1.6+8`)  
**Target Release Strategy:** Coordinated simultaneous Android (Google Play) & iOS (Apple App Store) launch when ready  
**Policy Baseline:** Family-friendly cat memory journal (children under 13, teenagers, and adults); no personalized ads for children; suppress ads if compliance cannot be verified.

---

## 1. Confirmed Blockers (Must Be Resolved Before Publication)

1. **Missing Age Screening / Child-Safe Ad & SDK Enforcement (`CRITICAL`):**
   - App allows children under 13, yet zero age screening, parental consent / verifiable parental consent, `RequestConfiguration` child-directed flags (`TFCD` / `TFUA` / `maxAdContentRating.g`), or unknown-age ad suppression exist (`ad_manager.dart`, `main.dart`, `legal_consent_gate_screen.dart`).
   - Current Legal `1.2` checkboxes are **not** verifiable parental consent.
2. **Personalized Advertising Risk for Children in Non-UMP Regions (`CRITICAL`):**
   - `const AdRequest()` serves personalized GAID ads outside EEA/UK without age filtering — directly violating COPPA, Play Families rules, and the user's confirmed policy (*"Children must not receive personalized advertising; if compliant advertising cannot be verified, do not request or display advertisements"*).
3. **Play Families / Apple App Store Child-Audience Policy Alignment (`CRITICAL`):**
   - Store target-audience selections, Google Play Families Self-Certified Ads SDK rules (and GAID/`AD_ID` restrictions), and Apple Guideline 1.3 (parental gate / Kids restrictions) must be resolved technically and in console declarations before submission.
4. **Missing Data Controller Physical Correspondence Address & KVKK Art. 9 / Legal Counsel Sign-Off (`HIGH`):**
   - `KVKK_AYDINLATMA_METNI_TR.txt`, `PRIVACY_POLICY.txt`, `privacy.html`, and `terms.html` require owner's valid address in Türkiye plus Turkish/GDPR/COPPA legal counsel review (including KVKK Art. 5, 9, 10, 11 and EU DSA trader status).
5. **Unfinalized Legal Effective Date (`HIGH`):**
   - `To be determined before publication` must be replaced with the actual publication date across `AppConfig`, all `7` `.txt` assets, `.md`, `privacy.html`, `terms.html`, and tests on launch day.
6. **Removal of Temporary `CRASHLYTICS_VERIFY_TEST` Instrumentation (`HIGH`):**
   - Dormant diagnostic code in `crashlytics_service.dart` (`lines 34-37, 57, 306-399`) and `main.dart` (`lines 86-91`) must be removed before generating final store builds.
7. **Apple Developer Account & macOS/Xcode Build Environment (`HIGH` for iOS):**
   - Cannot build, sign, run `pod install`, generate **Xcode Privacy Report**, verify `PrivacyInfo.xcprivacy` merge, add `GoogleService-Info.plist` & Crashlytics dSYM Run Script, or verify on physical iOS hardware without an Apple Developer account and macOS/Xcode.
8. **Missing iOS AdMob Production IDs & `SKAdNetworkItems` (`HIGH` for iOS Ads):**
   - `AdConfig.iosProduction*` and `Info.plist` (`GADApplicationIdentifier` + `SKAdNetworkItems`) intentionally omit production credentials and must be populated (or iOS ads kept strictly off) before iOS release.
9. **Website Deployment Pending (`HIGH`):**
   - `privacy.html`, `terms.html`, and Turkish KVKK publication URLs must be live over HTTPS with HTTP `200` matching finalized in-app documents before store review.

---

## 2. Conditional Blockers (Require Legal Counsel, Console, or Hardware Verification)

1. **`FirebaseInitProvider` Native Cold-Start Behavior on Android:**
   - Needs proxy/Logcat verification and legal/technical determination on whether Android's unremoved `FirebaseInitProvider` makes any network call before Dart checks Legal `1.2` / age / parental consent.
2. **Google Play Data Safety & Apple App Privacy Final Checkboxes:**
   - Conditional on Xcode Privacy Report output and whether ads/Crashlytics are disabled completely for children vs enabled under COPPA/Families/internal-operations rules (`GOOGLE_PLAY_DATA_SAFETY_WORKSHEET.md`, `APP_STORE_PRIVACY_WORKSHEET.md`).
3. **UK Children's Code (AADC), EU GDPR Art. 27 Representative & US State Privacy Applicability:**
   - Conditional on legal counsel assessment of UK/EEA/US distribution scope and child-safe defaults.
4. **Google Mobile Ads `AD_ID` Manifest Merger Behavior:**
   - If the Play Families target audience includes children under 13, `google_mobile_ads` merges `com.google.android.gms.permission.AD_ID` unless explicitly stripped (`tools:node="remove"`) or age-segmented per Play Families policy.
5. **`app-ads.txt` Hosting on `limanexstudio.com`:**
   - Strongly recommended before AdMob launch to prevent AdMob unauthorized inventory errors / fill drops.

---

## 3. Non-Blocking Improvements (Safe to Defer / Post-MVP Polish)

1. Replace the 68-byte default white `LaunchImage.png` placeholder on iOS with branded artwork in Xcode.
2. Provide translated Privacy Policy / Terms / Disclaimer editions across all 10 UI languages (currently English + Turkish KVKK).
3. Add an optional direct Turkish KVKK link (`privacy_tr.html` or `/kvkk`) on the `privacy.html` top navigation header.
4. Implement async container-relocation lookup in `MemoryThumbnail` using `LocalPhotoStorage.resolveExistingFileSync(...)` if iOS container UUID migration issues appear in future app updates.
