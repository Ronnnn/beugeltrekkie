import 'package:beugeltrekkie/domain/brace_report.dart';
import 'package:beugeltrekkie/domain/day_result.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';

BraceReport report(
  List<WearSession> sessions, {
  int goalHours = 10,
  String now = '2026-06-10 12:00',
}) => BraceReport.build(
  sessions: sessions,
  goals: goalOf(goalHours),
  now: at(now),
);

void main() {
  group('days', () {
    test('without sessions there is only an empty today', () {
      final r = report([]);
      expect(r.days, hasLength(1));
      expect(r.today.day, day('2026-06-10'));
      expect(r.today.outcome, DayOutcome.none);
      expect(r.points, 0);
      expect(r.streak, 0);
      expect(r.weekScore, isNull);
    });

    test('fills the gaps between the first session and today', () {
      final r = report([wornOn('2026-06-07', 10)]);
      expect(r.days.map((d) => d.day.toString()), [
        '2026-06-07',
        '2026-06-08',
        '2026-06-09',
        '2026-06-10',
      ]);
      expect(r.days[1].worn, Duration.zero);
    });

    test('adds up several sessions and the night before', () {
      final r = report([
        session('2026-06-09 19:00', '2026-06-10 07:00'),
        session('2026-06-10 10:00'),
      ], goalHours: 14);
      expect(r.today.worn, const Duration(hours: 14));
      expect(r.today.outcome, DayOutcome.reached);
    });

    test('the evening belongs to today, the night to tomorrow', () {
      final sessions = [
        session('2026-06-09 21:00', '2026-06-10 07:00'),
        session('2026-06-10 19:00', '2026-06-10 20:30'),
      ];
      final evening = report(sessions, now: '2026-06-10 20:45');
      expect(evening.today.day, day('2026-06-10'));
      expect(evening.today.worn, const Duration(hours: 11, minutes: 30));

      final inBed = report([
        ...sessions,
        session('2026-06-10 21:00', null, true),
      ], now: '2026-06-10 22:00');
      expect(inBed.today.day, day('2026-06-11'));
      expect(inBed.today.worn, const Duration(hours: 1));
      expect(inBed.resultFor(day('2026-06-10'))!.isReached, isTrue);
    });

    test('forgetting to say good night is put right at midnight', () {
      final sessions = [session('2026-06-09 20:00')];
      expect(
        report(sessions, now: '2026-06-09 23:00').today.worn,
        const Duration(hours: 3),
      );
      final morning = report(sessions, now: '2026-06-10 07:00');
      expect(morning.today.worn, const Duration(hours: 11));
      expect(morning.days, hasLength(1));
    });
  });

  group('outcome', () {
    DayOutcome outcome(double hours) =>
        report([wornOn('2026-06-10', hours)]).today.outcome;

    test('has steps at 80 and 100 percent', () {
      expect(outcome(0), DayOutcome.none);
      expect(outcome(7.9), DayOutcome.low);
      expect(outcome(8), DayOutcome.near);
      expect(outcome(9.9), DayOutcome.near);
      expect(outcome(10), DayOutcome.reached);
    });

    test('99.9 percent is not shown as 100', () {
      final d = DayResult(
        day: day('2026-06-10'),
        worn: const Duration(hours: 9, minutes: 59, seconds: 59),
        goal: const Duration(hours: 10),
      );
      expect(d.percent, 99);
      expect(d.outcome, DayOutcome.near);
    });
  });

  group('streak', () {
    test('an unfinished today does not break it', () {
      final r = report([
        wornOn('2026-06-07', 10),
        wornOn('2026-06-08', 11),
        wornOn('2026-06-09', 10),
        wornOn('2026-06-10', 2),
      ]);
      expect(r.streak, 3);
      expect(r.bestStreak, 3);
    });

    test('grows as soon as today is reached', () {
      final r = report([wornOn('2026-06-09', 10), wornOn('2026-06-10', 10)]);
      expect(r.streak, 2);
    });

    test('ends after a missed day, the best one stays', () {
      final r = report([
        wornOn('2026-06-05', 10),
        wornOn('2026-06-06', 10),
        wornOn('2026-06-07', 10),
        wornOn('2026-06-08', 9.9),
        wornOn('2026-06-09', 10),
      ]);
      expect(r.streak, 1);
      expect(r.bestStreak, 3);
    });
  });

  group('points', () {
    test('goal 100, near 50, less nothing', () {
      expect(report([wornOn('2026-06-10', 10)]).points, 100);
      expect(report([wornOn('2026-06-10', 8)]).points, 50);
      expect(report([wornOn('2026-06-10', 7)]).points, 0);
    });

    test('every extra half hour gives 10, at most five times', () {
      expect(report([wornOn('2026-06-10', 10.4)]).points, 100);
      expect(report([wornOn('2026-06-10', 10.5)]).points, 110);
      expect(report([wornOn('2026-06-10', 12.5)]).points, 150);
      expect(report([wornOn('2026-06-10', 16)]).points, 150);
    });

    test('a streak gives a bonus that grows to 50', () {
      final week = [for (var i = 1; i <= 8; i++) wornOn('2026-06-0$i', 10)];
      final r = report(week, now: '2026-06-08 12:00');
      expect(
        [for (final d in r.days) d.points.streak],
        [0, 10, 20, 30, 40, 50, 50, 50],
      );
      expect(r.points, 800 + 250);
    });
  });

  group('score', () {
    test('averages finished days and caps a day at 100 percent', () {
      final r = report([
        wornOn('2026-06-07', 10),
        wornOn('2026-06-08', 15),
        wornOn('2026-06-09', 5),
        wornOn('2026-06-10', 1),
      ]);
      expect(r.weekScore, 83);
    });

    test('today joins once the goal is reached', () {
      final r = report([
        wornOn('2026-06-08', 10),
        wornOn('2026-06-09', 5),
        wornOn('2026-06-10', 10),
      ]);
      expect(r.weekScore, 83);
    });

    test('days without the brace count as zero', () {
      final r = report([wornOn('2026-06-08', 10)]);
      expect(r.weekScore, 50);
    });

    test('week looks at 7 days, month at 30', () {
      // 31 days, so the warm-up day at the far end falls outside the month.
      final r = report([
        for (var i = 0; i < 31; i++)
          WearSession(
            id: i,
            start: day('2026-06-09').addDays(-i).start,
            end: day('2026-06-09')
                .addDays(-i)
                .start
                .add(Duration(hours: i < 7 ? 10 : 5)),
          ),
      ]);
      expect(r.weekScore, 100);
      expect(r.monthScore, (7 * 100 + 23 * 50) ~/ 30);
    });

    test('the first, partial day is a warm-up unless it was reached', () {
      final r = report([wornOn('2026-06-09', 2)]);
      expect(r.days.first.isWarmup, isTrue);
      expect(r.weekScore, isNull);

      final reached = report([wornOn('2026-06-09', 10)]);
      expect(reached.days.first.isWarmup, isFalse);
      expect(reached.weekScore, 100);
    });
  });

  test('records: total, longest and average', () {
    final r = report([
      session('2026-06-07 20:00', '2026-06-08 07:30'),
      session('2026-06-08 19:00', '2026-06-09 04:00'),
      session('2026-06-10 11:00'),
    ]);
    expect(r.totalWorn, const Duration(hours: 21, minutes: 30));
    expect(r.longestSession, const Duration(hours: 11, minutes: 30));
    expect(r.averagePerDay, const Duration(hours: 10, minutes: 15));
  });

  test('a session that was split by the app is still one long stretch', () {
    final r = report([
      session('2026-06-10 01:00', '2026-06-10 06:00'),
      session('2026-06-10 06:00', '2026-06-10 08:00'),
    ]);
    expect(r.longestSession, const Duration(hours: 7));
  });

  test('looks up the last n days, padded with days before the start', () {
    final r = report([wornOn('2026-06-09', 10)]);
    final week = r.lastDays(7);
    expect(week, hasLength(7));
    expect(week.last.day, day('2026-06-10'));
    expect(week.first.day, day('2026-06-04'));
    expect(week.first.isBeforeStart, isTrue);
    expect(week[5].isBeforeStart, isFalse);
    expect(r.resultFor(day('2026-06-09'))!.worn, const Duration(hours: 10));
    expect(r.resultFor(day('2020-06-09')), isNull);
  });

  test('stays fast with three years of history', () {
    final start = day('2023-06-10');
    final sessions = [
      for (var i = 0; i < 1090; i++)
        for (var j = 0; j < 3; j++)
          WearSession(
            id: i * 3 + j,
            start: start.addDays(i).start.add(Duration(hours: j * 5)),
            end: start.addDays(i).start.add(Duration(hours: j * 5 + 4)),
          ),
    ];
    final watch = Stopwatch()..start();
    final r = report(sessions, now: '2026-06-04 12:00');
    expect(r.days.length, greaterThan(1080));
    expect(watch.elapsedMilliseconds, lessThan(200));
  });
}
