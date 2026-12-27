import 'package:meta/meta.dart';

import 'brace_day.dart';

@immutable
class GoalEntry {
  const GoalEntry(this.from, this.goal);

  final BraceDay from;
  final Duration goal;
}

/// The daily goal through time: a new goal never rewrites older days.
@immutable
class GoalSchedule {
  GoalSchedule(Iterable<GoalEntry> entries)
    : entries = List.unmodifiable(
        <GoalEntry>[...entries]..sort((a, b) => a.from.compareTo(b.from)),
      ),
      assert(entries.isNotEmpty, 'There is always a goal');

  GoalSchedule.single({required BraceDay from, required Duration goal})
    : this([GoalEntry(from, goal)]);

  static const defaultGoal = Duration(hours: 14);
  static const minGoal = Duration(hours: 1);
  static const maxGoal = Duration(hours: 23);
  static const step = Duration(minutes: 15);

  final List<GoalEntry> entries;

  Duration goalFor(BraceDay day) {
    for (final entry in entries.reversed) {
      if (!entry.from.isAfter(day)) return entry.goal;
    }
    return entries.first.goal;
  }

  GoalSchedule withGoal({required BraceDay from, required Duration goal}) =>
      GoalSchedule([
        for (final entry in entries)
          if (entry.from != from) entry,
        GoalEntry(from, goal),
      ]);

  static Duration clampGoal(Duration goal) {
    final snapped = step * (goal.inMinutes ~/ step.inMinutes);
    if (snapped < minGoal) return minGoal;
    if (snapped > maxGoal) return maxGoal;
    return snapped;
  }
}
