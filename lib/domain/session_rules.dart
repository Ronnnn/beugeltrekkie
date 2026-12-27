import 'package:meta/meta.dart';

import 'brace_day.dart';
import 'wear_session.dart';

/// What has to happen to the stored sessions after a press on the button.
@immutable
sealed class SessionChange {
  const SessionChange();
}

class OpenSession extends SessionChange {
  const OpenSession(this.start, {this.isNight = false});
  final DateTime start;
  final bool isNight;

  @override
  bool operator ==(Object other) =>
      other is OpenSession && other.start == start && other.isNight == isNight;

  @override
  int get hashCode => Object.hash(start, isNight);
}

class SaveSession extends SessionChange {
  const SaveSession(this.session);
  final WearSession session;

  @override
  bool operator ==(Object other) =>
      other is SaveSession && other.session == session;

  @override
  int get hashCode => session.hashCode;
}

class DropSession extends SessionChange {
  const DropSession(this.session);
  final WearSession session;

  @override
  bool operator ==(Object other) =>
      other is DropSession && other.session == session;

  @override
  int get hashCode => session.hashCode;
}

/// A time of day as picked on a clock.
@immutable
class ClockTime {
  const ClockTime(this.hour, this.minute);

  factory ClockTime.of(DateTime moment) =>
      ClockTime(moment.hour, moment.minute);

  final int hour;
  final int minute;
}

enum SessionProblem { endBeforeStart, future, overlap }

abstract final class SessionRules {
  /// Presses this close together are treated as a slip of the finger.
  static const slip = Duration(minutes: 1);

  static WearSession? activeOf(Iterable<WearSession> sessions) =>
      sessions.where((s) => s.isActive).firstOrNull;

  static WearSession? lastClosedOf(Iterable<WearSession> sessions) {
    WearSession? last;
    for (final s in sessions) {
      if (s.isActive) continue;
      if (last == null || s.end!.isAfter(last.end!)) last = s;
    }
    return last;
  }

  /// The brace goes in. Once the night has begun it stays night, so a break
  /// before midnight does not matter.
  static List<SessionChange> start(List<WearSession> sessions, DateTime now) {
    if (activeOf(sessions) != null) return const [];
    final last = lastClosedOf(sessions);
    if (last != null) {
      final pause = now.difference(last.end!);
      if (!pause.isNegative && pause < slip) {
        return [SaveSession(last.reopened())];
      }
    }
    final nightHasBegun = currentDay(sessions, now).isAfter(BraceDay.of(now));
    return [OpenSession(now, isNight: nightHasBegun)];
  }

  /// The brace comes out.
  static List<SessionChange> stop(List<WearSession> sessions, DateTime now) {
    final active = activeOf(sessions);
    if (active == null) return const [];
    if (now.difference(active.start) < slip) return [DropSession(active)];
    return [SaveSession(active.closedAt(now))];
  }

  /// The brace went in at [now] to go to bed, so from then on it counts for
  /// tomorrow. If START continued an older session, that part stays with today.
  static List<SessionChange> sleep(List<WearSession> sessions, DateTime now) {
    final active = activeOf(sessions);
    if (active == null || active.dayAt(now).isAfter(BraceDay.of(now))) {
      return const [];
    }
    if (now.difference(active.start) < slip) {
      return [SaveSession(active.asNight(true))];
    }
    return [SaveSession(active.closedAt(now)), OpenSession(now, isNight: true)];
  }

  /// Fixes what was worn so far today, so that it stays with today even if
  /// the brace is still in at midnight. Done when the goal is celebrated: a
  /// party can never be taken back.
  static List<SessionChange> settle(List<WearSession> sessions, DateTime now) {
    final active = activeOf(sessions);
    if (active == null ||
        active.isNight ||
        BraceDay.of(active.start) != BraceDay.of(now) ||
        now.difference(active.start) < slip) {
      return const [];
    }
    return [SaveSession(active.closedAt(now)), OpenSession(now)];
  }

  /// Checks a session that was typed in by hand. Null means it is fine.
  static SessionProblem? validate(
    WearSession candidate,
    Iterable<WearSession> all,
    DateTime now,
  ) {
    final end = candidate.end;
    if (candidate.start.isAfter(now)) return SessionProblem.future;
    if (end != null) {
      if (!end.isAfter(candidate.start)) return SessionProblem.endBeforeStart;
      if (end.isAfter(now)) return SessionProblem.future;
    }
    for (final other in all) {
      if (other.id == candidate.id) continue;
      final startsBeforeOtherEnds =
          other.end == null || candidate.start.isBefore(other.end!);
      final endsAfterOtherStarts = end == null || end.isAfter(other.start);
      if (startsBeforeOtherEnds && endsAfterOtherStarts) {
        return SessionProblem.overlap;
      }
    }
    return null;
  }

  /// A session that counts for [day]: if it does not fit within the day, it
  /// started the evening before.
  static WearSession onDay(
    BraceDay day, {
    required ClockTime from,
    required ClockTime to,
  }) {
    final end = day.at(to.hour, to.minute);
    final sameDay = day.at(from.hour, from.minute);
    return WearSession(
      id: null,
      start: sameDay.isBefore(end)
          ? sameDay
          : day.previous.at(from.hour, from.minute),
      end: end,
    );
  }

  static DateTime moveStart(
    WearSession session, {
    required int hour,
    required int minute,
    required DateTime now,
  }) {
    final limit = session.end ?? now;
    return _nearest(
      session.start,
      hour,
      minute,
      (moment) => moment.isBefore(limit) && !moment.isAfter(now),
    );
  }

  static DateTime moveEnd(
    WearSession session, {
    required int hour,
    required int minute,
    required DateTime now,
  }) => _nearest(
    session.end ?? now,
    hour,
    minute,
    (moment) => moment.isAfter(session.start) && !moment.isAfter(now),
  );

  /// Of the days around [anchor], the closest moment that is allowed. When
  /// none is allowed the closest one is returned and [validate] explains why.
  static DateTime _nearest(
    DateTime anchor,
    int hour,
    int minute,
    bool Function(DateTime) allowed,
  ) {
    final options =
        [
          for (var shift = -1; shift <= 1; shift++)
            _onDate(anchor, shift, hour, minute),
        ]..sort(
          (a, b) =>
              a.difference(anchor).abs().compareTo(b.difference(anchor).abs()),
        );
    return options.where(allowed).firstOrNull ?? options.first;
  }

  static DateTime _onDate(DateTime date, int shift, int hour, int minute) =>
      DateTime(date.year, date.month, date.day + shift, hour, minute);
}
