import 'package:beugeltrekkie/domain/wear_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';

void main() {
  final now = at('2026-06-10 12:00');

  group('the night counts for the next day', () {
    for (final (bedtime, hours) in [
      ('18:00', 13.0),
      ('19:00', 12.0),
      ('21:00', 10.0),
      ('23:30', 7.5),
    ]) {
      test('from $bedtime till 07:00', () {
        final s = session('2026-06-09 $bedtime', '2026-06-10 07:00');
        expect(
          s.wornOn(day('2026-06-10'), now),
          Duration(minutes: (hours * 60).round()),
        );
        expect(s.wornOn(day('2026-06-09'), now), Duration.zero);
      });
    }

    test('also when the brace goes in after midnight', () {
      final s = session('2026-06-10 00:30', '2026-06-10 07:00');
      expect(
        s.wornOn(day('2026-06-10'), now),
        const Duration(hours: 6, minutes: 30),
      );
    });

    test('an evening without the night counts for that same day', () {
      final s = session('2026-06-09 19:00', '2026-06-09 20:30');
      expect(s.wornOn(day('2026-06-09'), now), const Duration(minutes: 90));
      expect(s.wornOn(day('2026-06-10'), now), Duration.zero);
      final untilMidnight = session('2026-06-09 19:00', '2026-06-10 00:00');
      expect(
        untilMidnight.wornOn(day('2026-06-09'), now),
        const Duration(hours: 5),
      );
    });

    test('a running session moves along when it passes midnight', () {
      final s = session('2026-06-09 20:00');
      final before = at('2026-06-09 23:00');
      final after = at('2026-06-10 01:00');
      expect(s.wornOn(day('2026-06-09'), before), const Duration(hours: 3));
      expect(s.wornOn(day('2026-06-10'), before), Duration.zero);
      expect(s.wornOn(day('2026-06-09'), after), Duration.zero);
      expect(s.wornOn(day('2026-06-10'), after), const Duration(hours: 5));
    });
  });

  group('marked as night', () {
    test('counts for tomorrow right away', () {
      final s = session('2026-06-09 18:15', null, true);
      final evening = at('2026-06-09 20:15');
      expect(s.wornOn(day('2026-06-10'), evening), const Duration(hours: 2));
      expect(s.wornOn(day('2026-06-09'), evening), Duration.zero);
    });

    test('also when the brace comes out before midnight', () {
      final s = session('2026-06-09 21:00', '2026-06-09 23:00', true);
      expect(s.wornOn(day('2026-06-10'), now), const Duration(hours: 2));
    });

    test('does not skip a day once midnight has passed', () {
      final s = session('2026-06-09 21:00', '2026-06-10 07:00', true);
      expect(s.wornOn(day('2026-06-10'), now), const Duration(hours: 10));
    });
  });

  test('more than 24 hours in one go is spread over the days', () {
    final s = session('2026-06-08 19:00', '2026-06-10 07:00');
    expect(s.wornOn(day('2026-06-08'), now), Duration.zero);
    expect(s.wornOn(day('2026-06-09'), now), const Duration(hours: 24));
    expect(s.wornOn(day('2026-06-10'), now), const Duration(hours: 12));
    final parts = s.parts(now).toList();
    expect(parts.map((p) => p.day), [day('2026-06-09'), day('2026-06-10')]);
    expect(parts.first.to, at('2026-06-09 19:00'));
    expect(parts.last.from, at('2026-06-09 19:00'));
  });

  test('good night only holds for the first night', () {
    final s = session('2026-06-08 20:00', null, true);
    final nextEvening = at('2026-06-09 22:00');
    expect(s.wornOn(day('2026-06-09'), nextEvening), const Duration(hours: 26));
    expect(currentDay([s], nextEvening), day('2026-06-09'));
  });

  test('never yields negative time when the clock was set back', () {
    final s = session('2026-06-10 13:00');
    expect(s.duration(now), Duration.zero);
    expect(s.wornOn(day('2026-06-10'), now), Duration.zero);
    expect(s.parts(now), isEmpty);
  });

  test('copies with another end or as a night', () {
    final s = session('2026-06-10 10:30');
    final closed = s.closedAt(now);
    expect(closed.end, now);
    expect(closed.id, s.id);
    expect(closed.reopened().isActive, isTrue);
    expect(s.asNight(true).isNight, isTrue);
    expect(s.asNight(true).closedAt(now).isNight, isTrue);
    expect(s.asNight(true), isNot(s));
  });

  test('equality is by value', () {
    expect(
      WearSession(id: 1, start: now, end: null),
      WearSession(id: 1, start: now, end: null),
    );
  });

  test('the running day turns into tomorrow once the night has begun', () {
    final evening = at('2026-06-09 21:00');
    expect(currentDay([], evening), day('2026-06-09'));
    expect(
      currentDay([session('2026-06-09 19:00')], evening),
      day('2026-06-09'),
    );
    expect(
      currentDay([session('2026-06-09 20:00', null, true)], evening),
      day('2026-06-10'),
    );
    // Out for a moment: the night goes on.
    expect(
      currentDay([
        session('2026-06-09 20:00', '2026-06-09 20:30', true),
      ], evening),
      day('2026-06-10'),
    );
    expect(
      currentDay([session('2026-06-09 20:00', null, true)], now),
      day('2026-06-10'),
    );
  });

  group('usual bedtime', () {
    test('is half past eight until there are nights to learn from', () {
      expect(
        usualBedtime([session('2026-06-09 13:00', '2026-06-09 15:00')], now),
        const Duration(hours: 20, minutes: 30),
      );
    });

    test('is the middle one of the last seven nights', () {
      expect(
        usualBedtime([
          session('2026-05-01 23:00', '2026-05-02 07:00'),
          for (final (d, t) in [
            (1, '18:00'),
            (2, '19:00'),
            (3, '19:10'),
            (4, '19:20'),
            (5, '19:30'),
            (6, '21:00'),
            (7, '21:30'),
          ])
            session('2026-06-0$d $t', '2026-06-0${d + 1} 07:00'),
        ], now),
        const Duration(hours: 19, minutes: 20),
      );
    });
  });
}
