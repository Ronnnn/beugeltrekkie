import 'package:beugeltrekkie/data/content.dart';
import 'package:beugeltrekkie/domain/today_status.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';
import 'package:beugeltrekkie/features/home/bubble_mood.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';

BubbleMood mood(List<WearSession> sessions, String now, {int goal = 14}) =>
    bubbleMoodFor(
      TodayStatus.at(sessions: sessions, goals: goalOf(goal), now: at(now)),
    );

void main() {
  final night = session('2026-06-09 20:00', '2026-06-10 07:00');

  test('welcome before the first start', () {
    expect(mood([], '2026-06-10 12:00'), BubbleMood.welcome);
  });

  test('brace out', () {
    expect(mood([night], '2026-06-10 12:00'), BubbleMood.out);
    expect(mood([night], '2026-06-10 16:00'), BubbleMood.hurry);
    expect(mood([night], '2026-06-10 17:30'), BubbleMood.unreachable);
    expect(mood([night], '2026-06-10 19:30'), BubbleMood.evening);
    expect(mood([night], '2026-06-10 12:00', goal: 11), BubbleMood.reached);
    expect(mood([night], '2026-06-10 19:30', goal: 11), BubbleMood.evening);
  });

  test('the mascot sleeps from bedtime till six', () {
    bool asleep(WearSession s, String now) => isAsleep(
      TodayStatus.at(sessions: [s], goals: goalOf(14), now: at(now)),
    );
    final early = session('2026-06-09 18:10', null, true);
    expect(asleep(early, '2026-06-09 18:30'), isTrue);
    expect(asleep(early, '2026-06-10 05:59'), isTrue);
    expect(asleep(early, '2026-06-10 06:00'), isFalse);
    final awake = session('2026-06-09 18:10');
    expect(asleep(awake, '2026-06-09 22:00'), isFalse);
    expect(asleep(awake, '2026-06-10 00:10'), isTrue);
  });

  test('does not ask to go to sleep during a break in the night', () {
    expect(
      mood([
        night,
        session('2026-06-10 20:00', '2026-06-10 22:00', true),
      ], '2026-06-10 22:05'),
      BubbleMood.out,
    );
  });
}
