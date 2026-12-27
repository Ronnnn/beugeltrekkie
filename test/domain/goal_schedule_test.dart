import 'package:beugeltrekkie/domain/goal_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';

void main() {
  test('a new goal applies from its day on and leaves the past alone', () {
    final goals = GoalSchedule.single(
      from: day('2026-06-01'),
      goal: const Duration(hours: 12),
    ).withGoal(from: day('2026-06-10'), goal: const Duration(hours: 14));

    expect(goals.goalFor(day('2026-06-09')), const Duration(hours: 12));
    expect(goals.goalFor(day('2026-06-10')), const Duration(hours: 14));
    expect(goals.goalFor(day('2026-07-01')), const Duration(hours: 14));
  });

  test('days before the first goal use the first goal', () {
    expect(goalOf(13).goalFor(day('2025-01-01')), const Duration(hours: 13));
  });

  test('changing twice on one day keeps only the last goal', () {
    final goals = goalOf(12)
        .withGoal(from: day('2026-06-10'), goal: const Duration(hours: 14))
        .withGoal(from: day('2026-06-10'), goal: const Duration(hours: 15));
    expect(goals.entries, hasLength(2));
    expect(goals.goalFor(day('2026-06-10')), const Duration(hours: 15));
  });

  test('keeps the goal between 1 and 23 hours, in steps of 15 minutes', () {
    expect(GoalSchedule.clampGoal(Duration.zero), const Duration(hours: 1));
    expect(
      GoalSchedule.clampGoal(const Duration(hours: 30)),
      const Duration(hours: 23),
    );
    expect(
      GoalSchedule.clampGoal(const Duration(hours: 13, minutes: 20)),
      const Duration(hours: 13, minutes: 15),
    );
  });
}
