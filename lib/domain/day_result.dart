import 'package:meta/meta.dart';

import 'brace_day.dart';

enum DayOutcome {
  none,
  low,
  near,
  reached;

  static const nearPercent = 80;

  static DayOutcome of({required Duration worn, required Duration goal}) {
    if (worn >= goal) return reached;
    if (worn * 100 >= goal * nearPercent) return near;
    if (worn > Duration.zero) return low;
    return none;
  }
}

@immutable
class DayPoints {
  const DayPoints({this.base = 0, this.extra = 0, this.streak = 0});

  final int base;
  final int extra;
  final int streak;

  int get total => base + extra + streak;
}

/// How one brace day went.
@immutable
class DayResult {
  const DayResult({
    required this.day,
    required this.worn,
    required this.goal,
    this.points = const DayPoints(),
    this.streakLength = 0,
    this.isWarmup = false,
    this.isBeforeStart = false,
  });

  final BraceDay day;
  final Duration worn;
  final Duration goal;
  final DayPoints points;

  /// Number of days in a row that were reached, up to and including this one.
  final int streakLength;

  /// The first day, which is only part of a day and does not hurt the score.
  final bool isWarmup;

  /// A day from before the first session, only there to fill up a chart.
  final bool isBeforeStart;

  DayOutcome get outcome => DayOutcome.of(worn: worn, goal: goal);

  bool get isReached => outcome == DayOutcome.reached;

  double get ratio => worn.inMicroseconds / goal.inMicroseconds;

  Duration get extra => isReached ? worn - goal : Duration.zero;

  /// Rounded down, so 100 only ever means the goal was really reached.
  int get percent => worn.inMicroseconds * 100 ~/ goal.inMicroseconds;
}
