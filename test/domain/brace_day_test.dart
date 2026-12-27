import 'package:beugeltrekkie/domain/brace_day.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';

void main() {
  test('is the calendar date of a moment', () {
    expect(BraceDay.of(at('2026-06-10 00:00')), day('2026-06-10'));
    expect(BraceDay.of(at('2026-06-10 19:00')), day('2026-06-10'));
    expect(BraceDay.of(at('2026-06-10 23:59')), day('2026-06-10'));
  });

  test('runs from midnight to midnight', () {
    final d = day('2026-06-10');
    expect(d.start, at('2026-06-10 00:00'));
    expect(d.end, at('2026-06-11 00:00'));
  });

  test('moves by days and measures the distance', () {
    final d = day('2026-03-01');
    expect(d.previous, day('2026-02-28'));
    expect(d.next, day('2026-03-02'));
    expect(d.addDays(31), day('2026-04-01'));
    expect(day('2026-12-31').next, day('2027-01-01'));
    expect(day('2026-04-01').daysSince(d), 31);
    expect(d.daysSince(day('2026-04-01')), -31);
  });

  test('orders, prints and parses', () {
    expect(day('2026-06-10').isBefore(day('2026-06-11')), isTrue);
    expect(day('2026-06-10').isAfter(day('2026-06-11')), isFalse);
    expect(day('2026-06-09').toString(), '2026-06-09');
    expect(BraceDay.parse('2026-06-09').hashCode, day('2026-06-09').hashCode);
    expect(day('2026-06-13').weekday, DateTime.saturday);
  });

  group('daylight saving time (Europe/Amsterdam)', () {
    final inAmsterdam =
        DateTime(2026, 1, 1).timeZoneOffset == const Duration(hours: 1) &&
        DateTime(2026, 7, 1).timeZoneOffset == const Duration(hours: 2);

    test('the clock changes make a day 23 or 25 hours long', () {
      final spring = day('2026-03-29');
      final autumn = day('2026-10-25');
      expect(spring.end.difference(spring.start), const Duration(hours: 23));
      expect(autumn.end.difference(autumn.start), const Duration(hours: 25));
      expect(autumn.next, day('2026-10-26'));
      expect(day('2026-10-26').daysSince(day('2026-10-24')), 2);
    }, skip: inAmsterdam ? false : 'needs TZ=Europe/Amsterdam');
  });
}
