/// Centralized official release configuration governing Memory Collage's
/// release-based 90-day access window.
///
/// SECURITY & ANTI-RESET INVARIANTS:
/// - The countdown NEVER starts on installation, onboarding, cat/memory
///   creation, opening Collage, or purchasing Premium.
/// - No mutable per-user countdown start timestamp is ever stored in
///   SharedPreferences or SQLite, so uninstall/reinstall, clearing app data,
///   clearing cache, creating profiles, switching devices, app updates, or
///   restoring backups cannot reset or regenerate a countdown.
/// - [collageReleaseTimestampUtcIso] is configured to 1 January 2027,
///   12:00 Europe/Istanbul (`2027-01-01T09:00:00Z`) and runs for exactly
///   90 days, unlocking for everyone at 1 April 2027, 12:00 Europe/Istanbul
///   (`2027-04-01T09:00:00Z`). Before the reference timestamp, remaining time
///   remains clamped at 90 days.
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
  /// ACTIVATED: 1 January 2027, 12:00 Europe/Istanbul == 09:00 UTC. The
  /// 90-day early-access window opens at this instant; the feature unlocks
  /// for everyone at [collageUnlockTimestampUtc]
  /// (2027-04-01 09:00 UTC == 1 April 2027, 12:00 Europe/Istanbul).
  static const String? collageReleaseTimestampUtcIso =
      '2027-01-01T09:00:00Z';

  /// Official access duration (`COLLAGE_ACCESS_DURATION`): exact 90 days.
  static const Duration collageAccessDuration = Duration(days: 90);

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
  /// (`COLLAGE_UNLOCK_TIMESTAMP_UTC = COLLAGE_RELEASE_TIMESTAMP_UTC + 90d`),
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
