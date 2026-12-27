import 'dart:math';

import 'day_result.dart';

/// How a day is turned into points.
abstract final class PointRules {
  static const reached = 100;
  static const near = 50;

  static const extraStep = Duration(minutes: 30);
  static const perExtraStep = 10;
  static const maxExtraSteps = 5;

  static const perStreakDay = 10;
  static const maxStreakDays = 5;

  /// [streakLength] includes the day itself.
  static DayPoints forDay({
    required Duration worn,
    required Duration goal,
    required int streakLength,
  }) => switch (DayOutcome.of(worn: worn, goal: goal)) {
    DayOutcome.none || DayOutcome.low => const DayPoints(),
    DayOutcome.near => const DayPoints(base: near),
    DayOutcome.reached => DayPoints(
      base: reached,
      extra:
          min((worn - goal).inMinutes ~/ extraStep.inMinutes, maxExtraSteps) *
          perExtraStep,
      streak: min(max(streakLength - 1, 0), maxStreakDays) * perStreakDay,
    ),
  };
}
