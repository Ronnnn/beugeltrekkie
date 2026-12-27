import 'brace_day.dart';
import 'brace_report.dart';
import 'wear_session.dart';

/// The names double as keys in `assets/content/badges.json`.
enum Badge {
  firstStart,
  firstGoal,
  streak3,
  streak7,
  streak14,
  streak30,
  nightShift,
  hours100,
  hours500,
  comeback,
  overachiever,
  weekend,
}

Set<Badge> earnedBadges(
  BraceReport report,
  List<WearSession> sessions,
  DateTime now,
) {
  final days = report.days;
  final hours = report.totalWorn.inHours;

  bool pair(bool Function(int index) test) =>
      [for (var i = 1; i < days.length; i++) i].any(test);

  return {
    if (sessions.isNotEmpty) Badge.firstStart,
    if (days.any((d) => d.isReached)) Badge.firstGoal,
    if (report.bestStreak >= 3) Badge.streak3,
    if (report.bestStreak >= 7) Badge.streak7,
    if (report.bestStreak >= 14) Badge.streak14,
    if (report.bestStreak >= 30) Badge.streak30,
    if (stretches(sessions, now).any(_coversNight)) Badge.nightShift,
    if (hours >= 100) Badge.hours100,
    if (hours >= 500) Badge.hours500,
    if (pair(
      (i) =>
          days[i].isReached && !days[i - 1].isReached && !days[i - 1].isWarmup,
    ))
      Badge.comeback,
    if (days.any((d) => d.extra >= const Duration(hours: 2)))
      Badge.overachiever,
    if (pair(
      (i) =>
          days[i].day.weekday == DateTime.sunday &&
          days[i].isReached &&
          days[i - 1].isReached,
    ))
      Badge.weekend,
  };
}

/// In from 22:00 until 07:00 without a break.
bool _coversNight(({DateTime from, DateTime to}) stretch) {
  for (
    var day = BraceDay.of(stretch.from);
    day.at(22).isBefore(stretch.to);
    day = day.next
  ) {
    if (!stretch.from.isAfter(day.at(22)) &&
        !stretch.to.isBefore(day.next.at(7))) {
      return true;
    }
  }
  return false;
}
