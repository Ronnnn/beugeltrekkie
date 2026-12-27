import 'package:beugeltrekkie/domain/session_rules.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';

void main() {
  final now = at('2026-06-10 12:00');

  group('start', () {
    test('opens a new session', () {
      expect(SessionRules.start([], now), [OpenSession(now)]);
    });

    test('does nothing when the brace is already in', () {
      final sessions = [session('2026-06-10 10:00')];
      expect(SessionRules.start(sessions, now), isEmpty);
    });

    test('continues the last session after an accidental stop', () {
      final last = session('2026-06-10 10:00', '2026-06-10 12:00');
      final soon = now.add(const Duration(seconds: 59));
      final later = now.add(const Duration(seconds: 60));
      expect(SessionRules.start([last], soon), [SaveSession(last.reopened())]);
      expect(SessionRules.start([last], later), [OpenSession(later)]);
    });
  });

  group('stop', () {
    test('closes the running session', () {
      final running = session('2026-06-10 10:00');
      expect(SessionRules.stop([running], now), [
        SaveSession(running.closedAt(now)),
      ]);
    });

    test('does nothing when the brace is not in', () {
      final closed = session('2026-06-10 10:00', '2026-06-10 11:00');
      expect(SessionRules.stop([closed], now), isEmpty);
    });

    test('throws away an accidental start of less than a minute', () {
      final running = session('2026-06-10 11:59');
      final tooSoon = running.start.add(const Duration(seconds: 59));
      expect(SessionRules.stop([running], tooSoon), [DropSession(running)]);
      expect(SessionRules.stop([running], now), [
        SaveSession(running.closedAt(now)),
      ]);
    });
  });

  group('sleep', () {
    final evening = at('2026-06-10 20:00');

    test('makes the whole new session the night', () {
      final running = session('2026-06-10 20:00');
      expect(SessionRules.sleep([running], evening), [
        SaveSession(running.asNight(true)),
      ]);
    });

    test('keeps the evening with today when an older session went on', () {
      // STOP and START within a minute continue the same session.
      final running = session('2026-06-10 18:30');
      expect(SessionRules.sleep([running], evening), [
        SaveSession(running.closedAt(evening)),
        OpenSession(evening, isNight: true),
      ]);
    });

    test('does nothing without the brace or when it is night already', () {
      expect(SessionRules.sleep([], evening), isEmpty);
      final running = session('2026-06-10 19:00', null, true);
      expect(SessionRules.sleep([running], evening), isEmpty);
    });

    test('START after a break before midnight continues the night', () {
      final first = session('2026-06-10 20:00', '2026-06-10 22:00', true);
      final again = at('2026-06-10 22:10');
      expect(SessionRules.start([first], again), [
        OpenSession(again, isNight: true),
      ]);
      final morning = at('2026-06-11 09:00');
      expect(SessionRules.start([first], morning), [OpenSession(morning)]);
    });
  });

  group('settle', () {
    test('keeps what was worn so far with today', () {
      final running = session('2026-06-10 10:00');
      expect(SessionRules.settle([running], now), [
        SaveSession(running.closedAt(now)),
        OpenSession(now),
      ]);
    });

    test('is not needed for a night or without the brace', () {
      expect(SessionRules.settle([session('2026-06-09 20:00')], now), isEmpty);
      expect(
        SessionRules.settle([
          session('2026-06-10 10:00', '2026-06-10 11:00'),
        ], now),
        isEmpty,
      );
      expect(
        SessionRules.settle([
          session('2026-06-10 19:00', null, true),
        ], at('2026-06-10 21:00')),
        isEmpty,
      );
    });
  });

  group('validate', () {
    final other = session('2026-06-10 08:00', '2026-06-10 09:00');

    SessionProblem? check(
      String start,
      String? end, [
      List<WearSession>? all,
    ]) => SessionRules.validate(session(start, end), all ?? [other], now);

    test('accepts a neat session', () {
      expect(check('2026-06-10 09:00', '2026-06-10 10:00'), isNull);
      expect(check('2026-06-10 07:00', '2026-06-10 08:00'), isNull);
      expect(check('2026-06-10 09:30', null), isNull);
    });

    test('rejects an end before or at the start', () {
      expect(
        check('2026-06-10 10:00', '2026-06-10 10:00'),
        SessionProblem.endBeforeStart,
      );
    });

    test('rejects the future', () {
      expect(
        check('2026-06-10 11:00', '2026-06-10 12:01'),
        SessionProblem.future,
      );
      expect(check('2026-06-10 12:01', null), SessionProblem.future);
    });

    test('rejects overlap, also with a running session', () {
      expect(
        check('2026-06-10 07:00', '2026-06-10 08:01'),
        SessionProblem.overlap,
      );
      expect(check('2026-06-10 07:00', null), SessionProblem.overlap);
      expect(
        check('2026-06-10 10:00', '2026-06-10 11:00', [
          session('2026-06-10 10:30'),
        ]),
        SessionProblem.overlap,
      );
    });

    test('does not compare a session with its own old version', () {
      final edited = WearSession(
        id: other.id,
        start: at('2026-06-10 08:15'),
        end: at('2026-06-10 09:15'),
      );
      expect(SessionRules.validate(edited, [other], now), isNull);
    });
  });

  group('resolving a picked clock time', () {
    test('a stretch over midnight ends on the day it counts for', () {
      final night = SessionRules.onDay(
        day('2026-06-10'),
        from: const ClockTime(20, 15),
        to: const ClockTime(7, 0),
      );
      expect(night.start, at('2026-06-09 20:15'));
      expect(night.end, at('2026-06-10 07:00'));
      expect(night.wornOn(day('2026-06-10'), now), isNot(Duration.zero));
    });

    test('a stretch by day stays on that day', () {
      final evening = SessionRules.onDay(
        day('2026-06-09'),
        from: const ClockTime(19, 0),
        to: const ClockTime(20, 30),
      );
      expect(evening.start, at('2026-06-09 19:00'));
      expect(evening.end, at('2026-06-09 20:30'));
    });

    test('a changed start stays close to the old one', () {
      final s = session('2026-06-09 19:02', '2026-06-10 07:00');
      expect(
        SessionRules.moveStart(s, hour: 18, minute: 30, now: now),
        at('2026-06-09 18:30'),
      );
    });

    test('a forgotten stop can be moved back more than twelve hours', () {
      final evening = at('2026-06-10 20:00');
      final s = session('2026-06-09 19:00', '2026-06-10 20:00');
      expect(
        SessionRules.moveEnd(s, hour: 7, minute: 0, now: evening),
        at('2026-06-10 07:00'),
      );
    });

    test('a running session gets its end in the past', () {
      final s = session('2026-06-09 19:00');
      expect(
        SessionRules.moveEnd(s, hour: 7, minute: 0, now: now),
        at('2026-06-10 07:00'),
      );
    });
  });
}
