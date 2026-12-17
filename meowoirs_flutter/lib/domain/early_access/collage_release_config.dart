/// Centralized official release configuration governing Memory Collage's
/// release-based 90-day + 12-hour access window.
///
/// SECURITY & ANTI-RESET INVARIANTS:
/// - The countdown NEVER starts on installation, onboarding, cat/memory
///   creation, opening Collage, or purchasing Premium.
/// - No mutable per-user countdown start timestamp is ever stored in
///   SharedPreferences or SQLite, so uninstall/reinstall, clearing app data,
///   clearing cache, creating profiles, switching devices, app updates, or
///   restoring backups cannot reset or regenerate a countdown.
/// - [collageReleaseTimestampUtcIso] MUST remain `null` until the project owner
///   explicitly announces Release readiness and provides the official timestamp.
///
/// TRUSTED TIME LIMITATION:
/// - MEOWOIRS is strictly offline-first with no backend time server.
/// - Therefore, runtime comparisons evaluate the immutable compile-time UTC
///   timestamps below against `clock().toUtc()` (`DateTime.now().toUtc()` in
///   production). Changing device timezones never shifts the UTC instant, but
///   manual manipulation of the device system clock can affect client-side
///   countdown calculation.
class CollageReleaseConfig {
  const CollageReleaseConfig._();

  /// Official UTC release timestamp (`COLLAGE_RELEASE_TIMESTAMP_UTC`) in strict
  /// ISO-8601 UTC format (e.g. `'2027-01-15T12:00:00Z'`).
  ///
  /// Intentionally `null` (UNSET / INACTIVE) until explicit project-owner
  /// approval for the Release build.
  static const String? collageReleaseTimestampUtcIso = null;

  /// Official access duration (`COLLAGE_ACCESS_DURATION`): 90 days + 12 hours.
  static const Duration collageAccessDuration = Duration(days: 90, hours: 12);

  /// Parsed immutable UTC release timestamp, or `null` when unset/inactive.
  static DateTime? get collageReleaseTimestampUtc {
    final raw = collageReleaseTimestampUtcIso;
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    return DateTime.tryParse(raw.trim())?.toUtc();
  }

  /// True only when an official release timestamp has been explicitly
  /// configured and parsed.
  static bool get isCountdownActivated => collageReleaseTimestampUtc != null;

  /// Deterministically computes `releaseTimestampUtc + duration` in UTC
  /// (`COLLAGE_UNLOCK_TIMESTAMP_UTC = COLLAGE_RELEASE_TIMESTAMP_UTC + 90d 12h`),
  /// returning `null` if [releaseTimestampUtc] is `null`.
  static DateTime? computeUnlockTimestampUtc(
    DateTime? releaseTimestampUtc, {
    Duration duration = collageAccessDuration,
  }) {
    if (releaseTimestampUtc == null) {
      return null;
    }
    return releaseTimestampUtc.toUtc().add(duration);
  }

  /// Official unlock UTC timestamp derived from [collageReleaseTimestampUtc]
  /// plus [collageAccessDuration], or `null` while unset/inactive.
  static DateTime? get collageUnlockTimestampUtc =>
      computeUnlockTimestampUtc(collageReleaseTimestampUtc);
}
