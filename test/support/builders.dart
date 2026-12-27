import 'package:beugeltrekkie/domain/brace_day.dart';
import 'package:beugeltrekkie/domain/goal_schedule.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';

/// Parses 'yyyy-MM-dd HH:mm' as local time.
DateTime at(String text) => DateTime.parse('$text:00');

BraceDay day(String text) => BraceDay.parse(text);

int _nextId = 1;

WearSession session(String start, [String? end, bool isNight = false]) =>
    WearSession(
      id: _nextId++,
      start: at(start),
      end: end == null ? null : at(end),
      isNight: isNight,
    );

/// One session of [hours] hours that counts for [date].
WearSession wornOn(String date, double hours) {
  final start = BraceDay.parse(date).start;
  return WearSession(
    id: _nextId++,
    start: start,
    end: start.add(Duration(minutes: (hours * 60).round())),
  );
}

GoalSchedule goalOf(int hours) => GoalSchedule.single(
  from: BraceDay(2026, 1, 1),
  goal: Duration(hours: hours),
);
