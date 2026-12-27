import 'package:meta/meta.dart';

/// A calendar date, from midnight to midnight on the local clock.
///
/// Which day a session counts for is up to `WearSession`: a night belongs to
/// the day on which it ends.
@immutable
class BraceDay implements Comparable<BraceDay> {
  BraceDay(int year, int month, int day)
    : _date = DateTime.utc(year, month, day);

  factory BraceDay.of(DateTime moment) {
    final local = moment.toLocal();
    return BraceDay(local.year, local.month, local.day);
  }

  factory BraceDay.parse(String key) => BraceDay.of(DateTime.parse(key));

  /// Calendar date in UTC, so that day arithmetic ignores clock changes.
  final DateTime _date;

  int get year => _date.year;
  int get month => _date.month;
  int get dayOfMonth => _date.day;

  /// Same numbering as [DateTime.weekday].
  int get weekday => _date.weekday;

  DateTime get start => at();
  DateTime get end => next.start;

  /// Noon on this date, handy for formatting the date.
  DateTime get noon => at(12);

  /// The moment on this date at which the clock shows [hour]:[minute].
  DateTime at([int hour = 0, int minute = 0]) =>
      DateTime(year, month, dayOfMonth, hour, minute);

  BraceDay get next => addDays(1);
  BraceDay get previous => addDays(-1);

  BraceDay addDays(int days) => BraceDay(year, month, dayOfMonth + days);

  int daysSince(BraceDay other) => _date.difference(other._date).inDays;

  bool isBefore(BraceDay other) => _date.isBefore(other._date);
  bool isAfter(BraceDay other) => _date.isAfter(other._date);

  @override
  int compareTo(BraceDay other) => _date.compareTo(other._date);

  @override
  bool operator ==(Object other) => other is BraceDay && other._date == _date;

  @override
  int get hashCode => _date.hashCode;

  /// Stable key, e.g. `2026-06-10`.
  @override
  String toString() =>
      '$year-${'$month'.padLeft(2, '0')}-${'$dayOfMonth'.padLeft(2, '0')}';
}
