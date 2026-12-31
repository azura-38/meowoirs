import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/meowoirs_theme.dart';
import '../../../domain/early_access/collage_release_config.dart';

/// Pure countdown math for the Collage Preview Gallery reveal countdown.
///
/// The countdown visualizes the OFFICIAL Memory Collage early-access window
/// from [CollageReleaseConfig]: the window opens 1 January 2027, 12:00
/// Europe/Istanbul (`2027-01-01T09:00:00Z`) and runs for exactly 90 days;
/// when it ends (1 April 2027, 12:00 Europe/Istanbul / `2027-04-01T09:00:00Z`),
/// the Collage system unlocks for everyone.
///
/// It is a purely visual, informational component. It NEVER grants Premium
/// access and does not replace the early-access entitlement engine — the
/// engine and this calculator simply share the same immutable config.
///
/// Timezone rules:
/// - Every tick recomputes `target - now` from the wall clock, so resuming
///   from background or reopening the app always shows the correct remaining
///   time. Device timezone changes never shift the instant because both
///   values are compared as absolute instants (UTC-normalized).
/// - Before the window opens, the remaining time is clamped to the full
///   window duration (90d 00h 00m 00s), mirroring the engine's pre-launch clamp.
class CollageCountdownCalculator {
  const CollageCountdownCalculator._();

  /// Canonical window start (release timestamp) from the release config:
  /// 1 January 2027, 12:00 Europe/Istanbul == 09:00 UTC, or `null` while
  /// the release countdown is not activated.
  static DateTime? get windowStartUtc =>
      CollageReleaseConfig.collageReleaseTimestampUtc;

  /// The exact early-access window duration (90 days).
  static Duration get windowDuration =>
      CollageReleaseConfig.collageAccessDuration;

  /// The instant when Collage unlocks for everyone
  /// (`windowStartUtc + windowDuration`), or `null` while inactive.
  /// 2027-01-01T09:00:00Z + 90d == 2027-04-01T09:00:00Z
  /// (== 1 April 2027, 12:00 Europe/Istanbul).
  static DateTime? get targetUtc {
    final start = windowStartUtc;
    if (start == null) return null;
    return CollageReleaseConfig.computeUnlockTimestampUtc(
      start,
      duration: windowDuration,
    );
  }

  /// Whether the official countdown is activated in this build.
  static bool get isActivated => windowStartUtc != null && targetUtc != null;

  /// Remaining duration from [nowUtc] until Collage opens for everyone.
  ///
  /// - Clamped to zero once the target has passed (NEVER negative).
  /// - Clamped to the full [windowDuration] before the window opens,
  ///   mirroring the engine's pre-launch clamp.
  static Duration remainingFromUtc(DateTime nowUtc) {
    final target = targetUtc;
    if (target == null) return Duration.zero;
    final now = nowUtc.toUtc();
    var diff = target.difference(now);
    if (diff > windowDuration) {
      diff = windowDuration;
    }
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Decomposes [remaining] into zero-padded calendar components.
  ///
  /// Example: `3661s` → days `00`, hours `01`, minutes `01`, seconds `01`.
  static ({
    String days,
    String hours,
    String minutes,
    String seconds,
  }) decomposed(Duration remaining) {
    final totalSeconds = remaining.inSeconds;
    final days = totalSeconds ~/ 86400;
    final hours = (totalSeconds % 86400) ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    String pad(int v) => v.toString().padLeft(2, '0');
    return (
      days: pad(days),
      hours: pad(hours),
      minutes: pad(minutes),
      seconds: pad(seconds),
    );
  }

  /// Convenience: remaining components for [nowUtc] in a single call.
  static ({
    String days,
    String hours,
    String minutes,
    String seconds,
  }) remainingComponentsFromUtc(DateTime nowUtc) {
    return decomposed(remainingFromUtc(nowUtc));
  }
}

/// Elegant real-time countdown widget for the Collage Preview Gallery.
///
/// - Ticks every second by recomputing `target - DateTime.now()` (never a
///   naive decrementing counter, so it stays correct across backgrounding,
///   app restarts, and clock drift).
/// - Resyncs immediately when the app returns to the foreground.
/// - Shows `00 : 00 : 00 : 00` once the target has passed — never negative.
/// - Always cancels its [Timer] on dispose.
class CollageCountdown extends StatefulWidget {
  const CollageCountdown({super.key, this.nowOverride});

  /// Optional deterministic clock for tests. Production leaves this null and
  /// uses the real wall clock.
  final DateTime Function()? nowOverride;

  @override
  State<CollageCountdown> createState() => _CollageCountdownState();
}

class _CollageCountdownState extends State<CollageCountdown>
    with WidgetsBindingObserver {
  Timer? _timer;

  DateTime _now() {
    final override = widget.nowOverride;
    if (override != null) return override().toUtc();
    return DateTime.now().toUtc();
  }

  void _resync() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _resync());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Recompute from the wall clock the moment the app becomes visible
    // again, instead of waiting for the next periodic tick.
    if (state == AppLifecycleState.resumed) {
      _resync();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!CollageCountdownCalculator.isActivated) {
      // Release countdown not activated in this build: render nothing.
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final colors = context.meowoirsColors;
    final parts = CollageCountdownCalculator.remainingComponentsFromUtc(
      _now(),
    );

    return Semantics(
      label:
          '${int.parse(parts.days)} ${l10n.collageCountdownDaysLabel}, '
          '${int.parse(parts.hours)} ${l10n.collageCountdownHoursLabel}, '
          '${int.parse(parts.minutes)} ${l10n.collageCountdownMinutesLabel}, '
          '${int.parse(parts.seconds)} ${l10n.collageCountdownSecondsLabel}',
      child: Container(
        key: const Key('collage_gallery_countdown'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.cardBorder),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CountdownSegment(
                valueKey: const Key('collage_gallery_countdown_days'),
                value: parts.days,
                label: l10n.collageCountdownDaysLabel,
              ),
              const _CountdownSeparator(),
              _CountdownSegment(
                valueKey: const Key('collage_gallery_countdown_hours'),
                value: parts.hours,
                label: l10n.collageCountdownHoursLabel,
              ),
              const _CountdownSeparator(),
              _CountdownSegment(
                valueKey: const Key('collage_gallery_countdown_minutes'),
                value: parts.minutes,
                label: l10n.collageCountdownMinutesLabel,
              ),
              const _CountdownSeparator(),
              _CountdownSegment(
                valueKey: const Key('collage_gallery_countdown_seconds'),
                value: parts.seconds,
                label: l10n.collageCountdownSecondsLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountdownSegment extends StatelessWidget {
  const _CountdownSegment({
    required this.valueKey,
    required this.value,
    required this.label,
  });

  final Key valueKey;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          key: valueKey,
          style: TextStyle(
            fontFamily: 'EB Garamond',
            fontWeight: FontWeight.w600,
            fontSize: 26,
            height: 1.0,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 10,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
            color: colors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _CountdownSeparator extends StatelessWidget {
  const _CountdownSeparator();

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Text(
        ':',
        style: TextStyle(
          fontFamily: 'EB Garamond',
          fontWeight: FontWeight.w600,
          fontSize: 22,
          height: 1.4,
          color: colors.orange,
        ),
      ),
    );
  }
}
