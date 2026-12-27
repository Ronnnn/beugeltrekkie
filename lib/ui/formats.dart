import 'package:intl/intl.dart';

import '../domain/brace_day.dart';
import '../l10n/generated/l10n.dart';

const _locale = 'nl';

extension Formats on L10n {
  /// `9u 05m`. Seconds are dropped, so time never seems longer than it is.
  String duration(Duration value) => durationHm(
    value.inHours,
    value.inMinutes.remainder(60).toString().padLeft(2, '0'),
  );

  /// Same, but `45 min` when it is less than an hour. For running text.
  String durationShort(Duration value) =>
      value.inHours == 0 ? durationM(value.inMinutes) : duration(value);

  /// Time that is left, rounded up so that `0 min` really means done.
  String durationLeft(Duration value) =>
      durationShort(value + const Duration(seconds: 59));

  String spoken(Duration value) =>
      durationSpoken(value.inHours, value.inMinutes.remainder(60));

  String clock(DateTime moment) => DateFormat.Hm(_locale).format(moment);

  String weekday(BraceDay day) => DateFormat.EEEE(_locale).format(day.noon);

  /// `di 9 jun`.
  String shortDate(BraceDay day) =>
      DateFormat('E d MMM', _locale).format(day.noon).replaceAll('.', '');

  /// `dinsdag 9 juni`.
  String longDate(BraceDay day) =>
      DateFormat('EEEE d MMMM', _locale).format(day.noon);

  /// `Dinsdag 9 juni`, for above a page.
  String longDateTitle(BraceDay day) {
    final date = longDate(day);
    return date[0].toUpperCase() + date.substring(1);
  }

  /// One or two letters for under a chart: `ma`.
  String tinyWeekday(BraceDay day) =>
      DateFormat.E(_locale).format(day.noon).replaceAll('.', '');

  String number(int value) =>
      NumberFormat.decimalPattern(_locale).format(value);
}
