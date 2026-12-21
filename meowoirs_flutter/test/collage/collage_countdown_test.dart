import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meowoirs/core/localization/app_localizations.dart';
import 'package:meowoirs/core/theme/meowoirs_theme.dart';
import 'package:meowoirs/domain/early_access/collage_release_config.dart';
import 'package:meowoirs/features/collage/countdown/collage_countdown.dart';

Widget _app({DateTime Function()? nowOverride}) {
  return MaterialApp(
    theme: MeowoirsTheme.lightTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: CollageCountdown(nowOverride: nowOverride),
      ),
    ),
  );
}

void main() {
  group('CollageCountdownCalculator — official window contract', () {
    test('release countdown is activated in this build', () {
      expect(CollageCountdownCalculator.isActivated, isTrue);
      expect(CollageReleaseConfig.isCountdownActivated, isTrue);
    });

    test('window opens 22 December 2026, 12:00 Europe/Istanbul (09:00 UTC)',
      () {
        final start = CollageCountdownCalculator.windowStartUtc!;
        expect(start, DateTime.utc(2026, 12, 22, 9, 0, 0));
        // Same instant expressed in Istanbul local time (+03:00).
        final istanbul = start.add(const Duration(hours: 3));
        expect(istanbul.year, 2026);
        expect(istanbul.month, 12);
        expect(istanbul.day, 22);
        expect(istanbul.hour, 12);
      },
    );

    test('window duration is exactly 90 days + 12 hours', () {
      expect(
        CollageCountdownCalculator.windowDuration,
        const Duration(days: 90, hours: 12),
      );
    });

    test('target is window start + 90d12h == 2027-03-22T21:00:00Z', () {
      final target = CollageCountdownCalculator.targetUtc!;
      expect(target, DateTime.utc(2027, 3, 22, 21, 0, 0));
      // == 23 March 2027, 00:00 Europe/Istanbul.
      final istanbul = target.add(const Duration(hours: 3));
      expect(istanbul.month, 3);
      expect(istanbul.day, 23);
      expect(istanbul.hour, 0);
    });

    test('target matches the release config unlock timestamp', () {
      expect(
        CollageCountdownCalculator.targetUtc,
        CollageReleaseConfig.collageUnlockTimestampUtc,
      );
    });
  });

  group('CollageCountdownCalculator — remaining time', () {
    test('before the window opens, remaining is clamped to the full 90d12h',
      () {
        final remaining = CollageCountdownCalculator.remainingFromUtc(
          DateTime.utc(2026, 12, 21, 9, 0, 0),
        );
        expect(remaining, const Duration(days: 90, hours: 12));
        final parts = CollageCountdownCalculator.decomposed(remaining);
        expect(parts.days, '90');
        expect(parts.hours, '12');
        expect(parts.minutes, '00');
        expect(parts.seconds, '00');
      },
    );

    test('at window start, the full 90d12h is remaining', () {
      final parts = CollageCountdownCalculator.remainingComponentsFromUtc(
        DateTime.utc(2026, 12, 22, 9, 0, 0),
      );
      expect(parts.days, '90');
      expect(parts.hours, '12');
      expect(parts.minutes, '00');
      expect(parts.seconds, '00');
    });

    test('mid-window decomposition (15h 42m 18s remaining)', () {
      final parts = CollageCountdownCalculator.remainingComponentsFromUtc(
        DateTime.utc(2027, 3, 22, 5, 17, 42),
      );
      expect(parts.days, '00');
      expect(parts.hours, '15');
      expect(parts.minutes, '42');
      expect(parts.seconds, '18');
    });

    test('timezone inputs are compared as absolute instants', () {
      // 12:00 Istanbul == 09:00 UTC on 22 Dec 2026: window start.
      final fromIstanbul = CollageCountdownCalculator.remainingFromUtc(
        DateTime.parse('2026-12-22T12:00:00+03:00'),
      );
      expect(fromIstanbul, const Duration(days: 90, hours: 12));

      final oneHourBeforeEnd = CollageCountdownCalculator.remainingFromUtc(
        DateTime.parse('2027-03-23T00:00:00+03:00')
            .subtract(const Duration(hours: 1)),
      );
      expect(oneHourBeforeEnd, const Duration(hours: 1));
    });
  });

  group('CollageCountdownCalculator — passed target safety', () {
    test('never returns negative values after the target', () {
      final remaining = CollageCountdownCalculator.remainingFromUtc(
        DateTime.utc(2028, 1, 1),
      );
      expect(remaining < Duration.zero, isFalse);
      expect(remaining, Duration.zero);
    });

    test('one second after target clamps to all zeros', () {
      final parts = CollageCountdownCalculator.remainingComponentsFromUtc(
        DateTime.utc(2027, 3, 22, 21, 0, 1),
      );
      expect(parts.days, '00');
      expect(parts.hours, '00');
      expect(parts.minutes, '00');
      expect(parts.seconds, '00');
    });
  });

  group('CollageCountdown widget', () {
    testWidgets('renders four zero-padded segments and updates every second',
      (tester) async {
        var fakeNow = DateTime.utc(2027, 3, 21, 21, 0, 0); // 1 day left
        await tester.pumpWidget(_app(nowOverride: () => fakeNow));
        await tester.pump();

        expect(
          find.byKey(const Key('collage_gallery_countdown')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('collage_gallery_countdown_days')),
          findsOneWidget,
        );
        expect(find.text('01'), findsOneWidget); // 1 day remaining

        // Advance the wall clock by 1 second: values recompute from the
        // clock difference, not from a decrementing counter.
        fakeNow = fakeNow.add(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));

        final secondsText = tester.widget<Text>(
          find.byKey(const Key('collage_gallery_countdown_seconds')),
        );
        expect(secondsText.data, '59');
      },
    );

    testWidgets('shows all zeros and no negatives once the target passed',
      (tester) async {
        await tester.pumpWidget(
          _app(nowOverride: () => DateTime.utc(2027, 6, 1)),
        );
        await tester.pump();

        for (final key in [
          'collage_gallery_countdown_days',
          'collage_gallery_countdown_hours',
          'collage_gallery_countdown_minutes',
          'collage_gallery_countdown_seconds',
        ]) {
          final text = tester.widget<Text>(find.byKey(Key(key)));
          expect(text.data, '00', reason: key);
          expect(text.data!.startsWith('-'), isFalse, reason: key);
        }
      },
    );

    testWidgets('recomputes correctly after a simulated app restart',
      (tester) async {
        // First session: 2 days remaining.
        await tester.pumpWidget(
          _app(nowOverride: () => DateTime.utc(2027, 3, 20, 21, 0, 0)),
        );
        await tester.pump();
        expect(find.text('02'), findsOneWidget);

        // "Restart": a brand-new widget computes from the new wall clock
        // (1.5 days later) instead of resuming any prior counter state.
        await tester.pumpWidget(
          _app(nowOverride: () => DateTime.utc(2027, 3, 22, 9, 0, 0)),
        );
        await tester.pump();
        final daysText = tester.widget<Text>(
          find.byKey(const Key('collage_gallery_countdown_days')),
        );
        final hoursText = tester.widget<Text>(
          find.byKey(const Key('collage_gallery_countdown_hours')),
        );
        expect(daysText.data, '00');
        expect(hoursText.data, '12');
      },
    );

    testWidgets('cancels its timer on dispose without crashing', (tester) async {
      await tester.pumpWidget(
        _app(nowOverride: () => DateTime.utc(2027, 3, 20, 21, 0, 0)),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('fits on narrow screens without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(nowOverride: () => DateTime.utc(2027, 3, 20, 21, 0, 0)),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
