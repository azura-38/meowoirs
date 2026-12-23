// TEMPLATE — never imported by application code.
//
// Purpose
// ───────
// iOS privacy architecture: GoogleService-Info.plist is deliberately NOT
// bundled into the iOS app (its presence would make the FlutterFire
// firebase_core plugin call `FirebaseApp.configure()` during plugin
// registration — before Dart `main()` and before any user consent).
// Instead, Firebase is initialized on iOS ONLY after the required Legal
// Version AND optional diagnostics consent are granted, using explicit
// options produced from this template.
//
// How the real file is produced
// ─────────────────────────────
// • CI (codemagic.yaml `meowoirs-ios-release` and
//   `meowoirs-ios-simulator-preview`) decodes the `FIREBASE_IOS_CONFIG`
//   secret (base64 GoogleService-Info.plist), extracts the option values
//   with PlistBuddy, and writes them into
//   `lib/services/crashlytics/firebase_ios_options.dart` (gitignored).
// • The values are never logged and never committed.
//
// Local development
// ──────────────────
// Copy this file to `firebase_ios_options.dart` next to it:
//   cp lib/services/crashlytics/firebase_ios_options_template.dart \
//      lib/services/crashlytics/firebase_ios_options.dart
// The empty-placeholder copy compiles everywhere and fails CLOSED at
// runtime (a descriptive StateError is thrown if iOS initialization is
// ever attempted without CI-generated values) — it grants nothing.
import 'package:firebase_core/firebase_core.dart';

/// iOS-only Firebase options, generated at CI build time from the
/// `FIREBASE_IOS_CONFIG` secret. Contains empty placeholders in the
/// committed template; the gitignored generated copy carries the real
/// build-time values.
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
        'Firebase iOS options are not configured. This build must generate '
        'lib/services/crashlytics/firebase_ios_options.dart from the '
        'FIREBASE_IOS_CONFIG secret (see the template header for details).',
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
