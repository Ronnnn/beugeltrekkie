import 'package:meta/meta.dart';

import 'brace_day.dart';
import 'goal_schedule.dart';
import 'session_rules.dart';
import 'wear_session.dart';

/// The day that is being filled, seen from one moment in time.
@immutable
class TodayStatus {
  const TodayStatus._({
    required this.now,
    required this.day,
    required this.worn,
    required this.goal,
    required this.active,
    required this.since,
    required this._bedtime,
  });

  factory TodayStatus.at({
    required List<WearSession> sessions,
    required GoalSchedule goals,
    required DateTime now,
  }) {
    final day = currentDay(sessions, now);
    final active = SessionRules.activeOf(sessions);
    return TodayStatus._(
      now: now,
      day: day,
      worn: sessions.fold(
        Duration.zero,
        (sum, session) => sum + session.wornOn(day, now),
      ),
      goal: goals.goalFor(day),
      active: active,
      since: active?.start ?? SessionRules.lastClosedOf(sessions)?.end,
      bedtime: usualBedtime(sessions, now),
    );
  }

  final DateTime now;
  final BraceDay day;
  final Duration worn;
  final Duration goal;
  final WearSession? active;
  final Duration _bedtime;

  /// When the brace last went in or came out. Null if it was never worn.
  final DateTime? since;

  bool get isWearing => active != null;
  bool get isReached => worn >= goal;

  /// The brace has been in for so long that STOP was probably forgotten.
  bool get stopMayBeForgotten =>
      active != null && active!.duration(now) >= const Duration(hours: 16);

  /// The night has begun before midnight, so tomorrow is being filled.
  bool get countsForTomorrow => day != BraceDay.of(now);

  /// Late enough to go to bed, and the night has not begun yet.
  bool get mayBeBedtime =>
      now.hour >= earliestBedtimeHour && !countsForTomorrow;

  /// Later than usual: the brace may well stay in until the morning.
  bool get isPastBedtime => !now.isBefore(_usualBedtime);

  Duration get remaining => isReached ? Duration.zero : goal - worn;
  Duration get extra => isReached ? worn - goal : Duration.zero;

  double get progress =>
      (worn.inMicroseconds / goal.inMicroseconds).clamp(0.0, 1.0);

  /// Until when time can still be added to [day]: the usual bedtime, or
  /// midnight for who is up later than that.
  DateTime get _deadline => isPastBedtime ? day.end : _usualBedtime;

  DateTime get _usualBedtime => day.at(0, _bedtime.inMinutes);

  /// Whether the goal can probably still be made.
  bool get canStillReach => !now.add(remaining).isAfter(_deadline);

  /// When the goal will be reached if the brace stays in from now on.
  DateTime? get finishAt =>
      isWearing && !isReached && canStillReach ? now.add(remaining) : null;

  /// The last moment to put the brace back in and still make the goal.
  DateTime? get latestStart => !isWearing && !isReached && canStillReach
      ? _deadline.subtract(remaining)
      : null;
}
