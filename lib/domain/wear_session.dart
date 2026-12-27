import 'package:meta/meta.dart';

import 'brace_day.dart';

/// The stretch of a session that counts for one day.
typedef WearPart = ({BraceDay day, DateTime from, DateTime to});

/// One stretch of time with the brace in. Without [end] it is still in.
///
/// A session counts for the day on which the brace comes out again. That way
/// a night counts completely for the next day, whatever the bedtime was, while
/// an evening without the night simply counts for the evening's own day.
@immutable
class WearSession {
  const WearSession({
    required this.id,
    required this.start,
    required this.end,
    this.isNight = false,
  });

  /// Null as long as the session has not been stored.
  final int? id;
  final DateTime start;
  final DateTime? end;

  /// Went to bed at START: counts for the next day from the beginning, without
  /// having to wait for midnight.
  final bool isNight;

  bool get isActive => end == null;

  WearSession closedAt(DateTime moment) =>
      WearSession(id: id, start: start, end: moment, isNight: isNight);

  WearSession reopened() =>
      WearSession(id: id, start: start, end: null, isNight: isNight);

  WearSession asNight(bool isNight) =>
      WearSession(id: id, start: start, end: end, isNight: isNight);

  Duration duration(DateTime now) {
    final until = end ?? now;
    return until.isAfter(start) ? until.difference(start) : Duration.zero;
  }

  /// The day this session counts for. Changes at midnight while it runs.
  BraceDay dayAt(DateTime now) {
    final until = end ?? now;
    return _dayOf(
      start,
      until.isAfter(start) ? until : start,
      isNight: isNight,
    );
  }

  /// How the session is divided over days. That is a single part, unless the
  /// brace stayed in for more than 24 hours: then a new day begins at the time
  /// of day at which it once went in.
  Iterable<WearPart> parts(DateTime now) sync* {
    final until = end ?? now;
    var from = start;
    while (from.isBefore(until)) {
      final nextDay = DateTime(
        from.year,
        from.month,
        from.day + 1,
        from.hour,
        from.minute,
        from.second,
        from.millisecond,
        from.microsecond,
      );
      final to = until.isBefore(nextDay) ? until : nextDay;
      yield (
        day: _dayOf(from, to, isNight: isNight && from == start),
        from: from,
        to: to,
      );
      from = to;
    }
  }

  /// The time in this session that counts for [day].
  Duration wornOn(BraceDay day, DateTime now) => parts(now)
      .where((part) => part.day == day)
      .fold(Duration.zero, (sum, part) => sum + part.to.difference(part.from));

  static BraceDay _dayOf(DateTime from, DateTime to, {required bool isNight}) {
    final first = BraceDay.of(from);
    // Coming out at the stroke of midnight is not a night yet.
    final last = to.isAfter(from)
        ? BraceDay.of(to.subtract(const Duration(microseconds: 1)))
        : first;
    return isNight && last == first ? first.next : last;
  }

  @override
  bool operator ==(Object other) =>
      other is WearSession &&
      other.id == id &&
      other.start == start &&
      other.end == end &&
      other.isNight == isNight;

  @override
  int get hashCode => Object.hash(id, start, end, isNight);

  @override
  String toString() =>
      'WearSession($id, $start – ${end ?? 'nu'}${isNight ? ', nacht' : ''})';
}

/// The day that is being filled right now: today, or already tomorrow once
/// the night has begun.
BraceDay currentDay(Iterable<WearSession> sessions, DateTime now) {
  final today = BraceDay.of(now);
  final nightHasBegun = sessions.any(
    (s) => s.isNight && !s.start.isAfter(now) && s.dayAt(now) == today.next,
  );
  return nightHasBegun ? today.next : today;
}

/// Uninterrupted stretches of wearing: sessions that follow each other without
/// a gap, for example because one was split at bedtime, are taken together.
List<({DateTime from, DateTime to})> stretches(
  Iterable<WearSession> sessions,
  DateTime now,
) {
  final result = <({DateTime from, DateTime to})>[];
  final sorted = [...sessions]..sort((a, b) => a.start.compareTo(b.start));
  for (final session in sorted) {
    final to = session.end ?? now;
    if (!to.isAfter(session.start)) continue;
    if (result.isNotEmpty && result.last.to == session.start) {
      result.add((from: result.removeLast().from, to: to));
    } else {
      result.add((from: session.start, to: to));
    }
  }
  return result;
}

/// Nobody goes to bed before this hour. From then on the app asks at START, as
/// it cannot know by itself whether an evening is going to be the night.
const earliestBedtimeHour = 17;

/// Used until there are nights to learn from.
const defaultBedtime = Duration(hours: 20, minutes: 30);

/// The time of day at which the night usually starts, from the last seven.
///
/// Only used for advice like "put it back in before 17:00". It never decides
/// which day something counts for.
Duration usualBedtime(Iterable<WearSession> sessions, DateTime now) {
  final nights = [
    for (final s in sessions)
      if (s.start.hour >= earliestBedtimeHour &&
          s.dayAt(now).isAfter(BraceDay.of(s.start)))
        s.start,
  ]..sort();
  if (nights.isEmpty) return defaultBedtime;
  final times = [
    for (final start in nights.reversed.take(7))
      Duration(hours: start.hour, minutes: start.minute),
  ]..sort();
  return times[times.length ~/ 2];
}
