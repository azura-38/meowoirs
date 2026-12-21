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
/// - [collageReleaseTimestampUtcIso] was activated on 2026-12-21 by explicit
///   project-owner approval: the official window opens 22 December 2026,
///   12:00 Europe/Istanbul and runs for exactly 90 days + 12 hours, after
///   which the Collage system unlocks for everyone.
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
  /// ISO-8601 UTC format.
  ///
  /// ACTIVATED: 22 December 2026, 12:00 Europe/Istanbul == 09:00 UTC. The
  /// 90-day + 12-hour early-access window opens at this instant; the feature
  /// unlocks for everyone at [collageUnlockTimestampUtc]
  /// (2027-03-22 21:00 UTC == 23 March 2027, 00:00 Istanbul).
  static const String? collageReleaseTimestampUtcIso =
      '2026-12-22T09:00:00Z';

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
