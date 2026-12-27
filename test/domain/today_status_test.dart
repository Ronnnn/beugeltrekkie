import 'package:beugeltrekkie/domain/today_status.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';

TodayStatus status(List<WearSession> sessions, String now, {int goal = 14}) =>
    TodayStatus.at(sessions: sessions, goals: goalOf(goal), now: at(now));

void main() {
  // Usual bedtime becomes 20:00 with this night.
  final night = session('2026-06-09 20:00', '2026-06-10 07:00');

  test('shows how much is left after the night', () {
    final s = status([night], '2026-06-10 12:00');
    expect(s.worn, const Duration(hours: 11));
    expect(s.remaining, const Duration(hours: 3));
    expect(s.isWearing, isFalse);
    expect(s.countsForTomorrow, isFalse);
    expect(s.progress, closeTo(11 / 14, 0.0001));
  });

  test('knows the latest moment to make it before bedtime', () {
    final s = status([night], '2026-06-10 12:00');
    expect(s.latestStart, at('2026-06-10 17:00'));
    expect(s.finishAt, isNull);
    expect(s.canStillReach, isTrue);
  });

  test('knows when the goal will be reached while wearing', () {
    final s = status([night, session('2026-06-10 13:00')], '2026-06-10 14:00');
    expect(s.isWearing, isTrue);
    expect(s.finishAt, at('2026-06-10 16:00'));
    expect(s.latestStart, isNull);
  });

  test('says so when the goal will not be made before bedtime', () {
    final out = status([night], '2026-06-10 17:01');
    expect(out.canStillReach, isFalse);
    expect(out.latestStart, isNull);
    final wearing = status([
      night,
      session('2026-06-10 17:30'),
    ], '2026-06-10 18:00');
    expect(wearing.canStillReach, isFalse);
    expect(wearing.finishAt, isNull);
  });

  test('whoever is up late has until midnight', () {
    final s = status([night, session('2026-06-10 18:00')], '2026-06-10 20:30');
    expect(s.canStillReach, isTrue);
    expect(s.finishAt, at('2026-06-10 21:00'));
    expect(status([night], '2026-06-10 21:30').canStillReach, isFalse);
  });

  test('an evening with the brace in still counts for today', () {
    final s = status([
      night,
      session('2026-06-10 19:00', '2026-06-10 20:30'),
    ], '2026-06-10 20:45');
    expect(s.day, day('2026-06-10'));
    expect(s.countsForTomorrow, isFalse);
    expect(s.worn, const Duration(hours: 12, minutes: 30));
  });

  test('after saying good night everything counts for tomorrow', () {
    final s = status([
      night,
      session('2026-06-10 18:15', null, true),
    ], '2026-06-10 20:15');
    expect(s.day, day('2026-06-11'));
    expect(s.countsForTomorrow, isTrue);
    expect(s.worn, const Duration(hours: 2));
    expect(s.finishAt, at('2026-06-11 08:15'));
    expect(s.canStillReach, isTrue);
  });

  test('without saying good night it happens at midnight', () {
    final sessions = [night, session('2026-06-10 21:00')];
    final before = status(sessions, '2026-06-10 23:30');
    expect(before.day, day('2026-06-10'));
    final after = status(sessions, '2026-06-11 00:30');
    expect(after.day, day('2026-06-11'));
    expect(after.countsForTomorrow, isFalse);
    expect(after.worn, const Duration(hours: 3, minutes: 30));
  });

  test('it may be bedtime from five o clock until the night begins', () {
    expect(status([night], '2026-06-10 16:59').mayBeBedtime, isFalse);
    expect(status([night], '2026-06-10 17:00').mayBeBedtime, isTrue);
    expect(status([night], '2026-06-10 23:59').mayBeBedtime, isTrue);
    expect(
      status([
        session('2026-06-10 18:00', null, true),
      ], '2026-06-10 19:00').mayBeBedtime,
      isFalse,
    );
    expect(status([night], '2026-06-11 00:30').mayBeBedtime, isFalse);
  });

  test('knows when the usual bedtime has passed', () {
    expect(status([night], '2026-06-10 19:59').isPastBedtime, isFalse);
    expect(status([night], '2026-06-10 20:00').isPastBedtime, isTrue);
  });

  test('reached: nothing left, extra time is counted', () {
    final s = status([night], '2026-06-10 12:00', goal: 10);
    expect(s.isReached, isTrue);
    expect(s.remaining, Duration.zero);
    expect(s.extra, const Duration(hours: 1));
    expect(s.progress, 1);
    expect(s.latestStart, isNull);
  });

  test('since tells when the brace last went in or out', () {
    expect(status([], '2026-06-10 12:00').since, isNull);
    expect(status([night], '2026-06-10 12:00').since, night.end);
    final running = session('2026-06-10 13:00');
    expect(status([night, running], '2026-06-10 14:00').since, running.start);
  });

  test('suspects a forgotten stop after sixteen hours in one go', () {
    final long = session('2026-06-09 19:00');
    expect(status([long], '2026-06-10 10:59').stopMayBeForgotten, isFalse);
    expect(status([long], '2026-06-10 11:00').stopMayBeForgotten, isTrue);
    expect(status([night], '2026-06-10 18:00').stopMayBeForgotten, isFalse);
  });
}
