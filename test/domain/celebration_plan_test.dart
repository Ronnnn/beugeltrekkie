import 'package:beugeltrekkie/domain/brace_day.dart';
import 'package:beugeltrekkie/domain/brace_report.dart';
import 'package:beugeltrekkie/domain/celebration_plan.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';

BraceDay? due(
  List<WearSession> sessions, {
  String now = '2026-06-10 12:00',
  String? last,
}) => dayToCelebrate(
  BraceReport.build(sessions: sessions, goals: goalOf(10), now: at(now)),
  lastCelebrated: last == null ? null : day(last),
);

void main() {
  test('no party before the goal', () {
    expect(due([wornOn('2026-06-10', 9)]), isNull);
  });

  test('party when today is reached, but only once', () {
    final sessions = [wornOn('2026-06-10', 10)];
    expect(due(sessions), day('2026-06-10'));
    expect(due(sessions, last: '2026-06-10'), isNull);
  });

  test('yesterday is still celebrated when the app was closed', () {
    final sessions = [wornOn('2026-06-10', 10)];
    expect(due(sessions, now: '2026-06-11 08:00'), day('2026-06-10'));
    expect(due(sessions, now: '2026-06-12 08:00'), isNull);
  });

  test('every party differs until all have been shown', () {
    final all = [for (var i = 0; i < Party.values.length; i++) partyFor(i)];
    expect(all.toSet(), Party.values.toSet());
    expect(partyFor(Party.values.length), partyFor(0));
    expect(Party.values, hasLength(8));
  });
}
