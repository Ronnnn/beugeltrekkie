import 'package:meta/meta.dart';

import 'brace_day.dart';
import 'day_result.dart';
import 'goal_schedule.dart';
import 'points.dart';
import 'wear_session.dart';

/// Everything the app knows about the past, derived from the sessions.
///
/// Nothing in here is stored: correcting a session corrects every number.
@immutable
class BraceReport {
  const BraceReport._({
    required this.days,
    required this.goals,
    required this.points,
    required this.streak,
    required this.bestStreak,
    required this.totalWorn,
    required this.longestSession,
  });

  factory BraceReport.build({
    required List<WearSession> sessions,
    required GoalSchedule goals,
    required DateTime now,
  }) {
    final today = currentDay(sessions, now);
    final worn = <BraceDay, Duration>{};
    var first = today;

    for (final session in sessions) {
      for (final part in session.parts(now)) {
        if (part.day.isAfter(today)) continue;
        if (part.day.isBefore(first)) first = part.day;
        worn[part.day] =
            (worn[part.day] ?? Duration.zero) + part.to.difference(part.from);
      }
    }

    final days = <DayResult>[];
    var streak = 0;
    var best = 0;
    var points = 0;
    var total = Duration.zero;
    for (var day = first; !day.isAfter(today); day = day.next) {
      final dayWorn = worn[day] ?? Duration.zero;
      final goal = goals.goalFor(day);
      final isReached = dayWorn >= goal;
      // An unfinished today keeps the streak alive.
      if (isReached) {
        streak++;
      } else if (day != today) {
        streak = 0;
      }
      if (streak > best) best = streak;
      final result = DayResult(
        day: day,
        worn: dayWorn,
        goal: goal,
        streakLength: isReached ? streak : 0,
        isWarmup: sessions.isNotEmpty && day == first && !isReached,
        points: PointRules.forDay(
          worn: dayWorn,
          goal: goal,
          streakLength: streak,
        ),
      );
      points += result.points.total;
      total += dayWorn;
      days.add(result);
    }

    return BraceReport._(
      days: List.unmodifiable(days),
      goals: goals,
      points: points,
      streak: streak,
      bestStreak: best,
      totalWorn: total,
      longestSession: stretches(sessions, now)
          .map((stretch) => stretch.to.difference(stretch.from))
          .fold(Duration.zero, (a, b) => a > b ? a : b),
    );
  }

  /// From the day of the first session up to and including today.
  final List<DayResult> days;
  final GoalSchedule goals;
  final int points;
  final int streak;
  final int bestStreak;
  final Duration totalWorn;
  final Duration longestSession;

  /// The day that is being filled, see [currentDay].
  DayResult get today => days.last;

  /// Percentage over the last 7 days, or null when no day has finished yet.
  int? get weekScore => _score(7);

  /// Percentage over the last 30 days, or null when no day has finished yet.
  int? get monthScore => _score(30);

  /// Average over the last 30 finished days.
  Duration get averagePerDay {
    final window = _finished(30);
    if (window.isEmpty) return Duration.zero;
    final sum = window.fold(Duration.zero, (sum, d) => sum + d.worn);
    return sum ~/ window.length;
  }

  DayResult? resultFor(BraceDay day) {
    final index = day.daysSince(days.first.day);
    return index < 0 || index >= days.length ? null : days[index];
  }

  /// The last [count] days up to today, padded with days before the start.
  List<DayResult> lastDays(int count) => [
    for (var i = count - 1; i >= 0; i--)
      resultFor(today.day.addDays(-i)) ??
          DayResult(
            day: today.day.addDays(-i),
            worn: Duration.zero,
            goal: goals.goalFor(today.day.addDays(-i)),
            isBeforeStart: true,
          ),
  ];

  /// Days that count for the score. Today joins once its goal is reached, and
  /// the first partial day is left out unless it was reached.
  List<DayResult> _finished(int count) {
    final end = today.isReached ? days.length : days.length - 1;
    final start = end - count < 0 ? 0 : end - count;
    return [
      for (final day in days.sublist(start, end))
        if (!day.isWarmup) day,
    ];
  }

  int? _score(int count) {
    final window = _finished(count);
    if (window.isEmpty) return null;
    final sum = window.fold(0.0, (sum, d) => sum + d.ratio.clamp(0.0, 1.0));
    // The tiny margin keeps 100 percent from becoming 99 by rounding.
    return (sum / window.length * 100 + 1e-9).floor();
  }
}
