// COMMITTED PLACEHOLDER — carries EMPTY values only, never real secrets.
//
// Purpose
// ───────
// iOS privacy architecture: GoogleService-Info.plist is deliberately NOT
// bundled into the iOS app (a bundled plist would make the FlutterFire
// firebase_core plugin call FirebaseApp.configure() during plugin
// registration — before Dart `main()` and before any user consent).
// Instead, Firebase is initialized on iOS ONLY after the required Legal
// Version AND optional diagnostics consent are granted, using explicit
// options from [FirebaseIOSOptions].
//
// Build contract
// ──────────────
// • This file is COMMITTED with empty placeholders so every checkout —
//   Android CI, local Flutter tests, clean clones, analyzers — compiles
//   without any generation step. With empty placeholders it fails CLOSED
//   at runtime (descriptive StateError, caught by the consent-gated
//   initializer; nothing is granted).
// • iOS CI builds (`meowoirs-ios-release` and
//   `meowoirs-ios-simulator-preview` in codemagic.yaml) OVERWRITE this
//   file in their ephemeral workspace, AFTER the test suite and BEFORE
//   `flutter build`: the `FIREBASE_IOS_CONFIG` secret (base64
//   GoogleService-Info.plist) is decoded and its option values are
//   written here via PlistBuddy. Values are never logged and this
//   placeholder version is what lives in Git.
// • Guard tests assert the committed file keeps empty placeholder values,
//   so real values can never be committed by accident.
import 'package:firebase_core/firebase_core.dart';

/// iOS-only Firebase options. The committed version contains empty
/// placeholders; iOS CI builds replace the values at build time from the
/// `FIREBASE_IOS_CONFIG` secret.
class FirebaseIOSOptions {
  FirebaseIOSOptions._();

  static const String apiKey = '';
  static const String appId = '';
  static const String projectId = '';
  static const String messagingSenderId = '';
  static const String storageBucket = '';

  /// Whether all required option fields are present.
  static bool get isConfigured =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      projectId.isNotEmpty &&
      messagingSenderId.isNotEmpty;

  /// Builds the [FirebaseOptions] for iOS initialization.
  ///
  /// Throws a [StateError] when required fields are missing so callers can
  /// fail closed (the consent-gated initializer catches this and reports a
  /// failure status without crashing the app).
  static FirebaseOptions get current {
    if (!isConfigured) {
      throw StateError(
        'Firebase iOS options are not configured. iOS builds must generate '
        'the FIREBASE_IOS_CONFIG values into firebase_ios_options.dart '
        'before flutter build (see codemagic.yaml), or the placeholder '
        'fails closed.',
      );
    }
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
    );
  }
}
