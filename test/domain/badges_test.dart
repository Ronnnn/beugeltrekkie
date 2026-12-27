import 'package:beugeltrekkie/domain/badges.dart';
import 'package:beugeltrekkie/domain/brace_report.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';

Set<Badge> badges(
  List<WearSession> sessions, {
  String now = '2026-06-30 12:00',
}) => earnedBadges(
  BraceReport.build(sessions: sessions, goals: goalOf(10), now: at(now)),
  sessions,
  at(now),
);

void main() {
  test('nothing to start with', () => expect(badges([]), isEmpty));

  test('first start counts right away', () {
    expect(badges([session('2026-06-30 11:59')]), {Badge.firstStart});
  });

  test('first goal', () {
    expect(badges([wornOn('2026-06-10', 10)]), contains(Badge.firstGoal));
    expect(badges([wornOn('2026-06-10', 9)]), isNot(contains(Badge.firstGoal)));
  });

  test('streak badges look at the best streak ever', () {
    List<WearSession> run(int n) => [
      for (var i = 0; i < n; i++)
        wornOn(day('2026-05-01').addDays(i).toString(), 10),
    ];
    expect(badges(run(2)), isNot(contains(Badge.streak3)));
    expect(badges(run(3)), contains(Badge.streak3));
    expect(badges(run(7)), contains(Badge.streak7));
    expect(badges(run(14)), contains(Badge.streak14));
    expect(badges(run(29)), isNot(contains(Badge.streak30)));
    expect(badges(run(30)), contains(Badge.streak30));
  });

  test('night shift needs 22:00 till 07:00 without a break', () {
    expect(
      badges([session('2026-06-09 22:00', '2026-06-10 07:00')]),
      contains(Badge.nightShift),
    );
    expect(
      badges([
        session('2026-06-09 21:00', '2026-06-10 02:00'),
        session('2026-06-10 02:05', '2026-06-10 08:00'),
      ]),
      isNot(contains(Badge.nightShift)),
    );
    expect(
      badges([session('2026-06-09 08:00', '2026-06-12 08:00')]),
      contains(Badge.nightShift),
    );
    // Split by the app at the moment of going to sleep.
    expect(
      badges([
        session('2026-06-09 20:00', '2026-06-09 22:30'),
        session('2026-06-09 22:30', '2026-06-10 07:30', true),
      ]),
      contains(Badge.nightShift),
    );
  });

  test('hour badges look at the total', () {
    List<WearSession> tens(int n) => [
      for (var i = 0; i < n; i++)
        wornOn(day('2026-05-01').addDays(i).toString(), 10),
    ];
    expect(badges(tens(9)), isNot(contains(Badge.hours100)));
    expect(badges(tens(10)), contains(Badge.hours100));
    expect(badges(tens(50)), contains(Badge.hours500));
  });

  test('comeback right after a missed day, not after the warm-up', () {
    expect(
      badges([
        wornOn('2026-06-01', 10),
        wornOn('2026-06-02', 3),
        wornOn('2026-06-03', 10),
      ]),
      contains(Badge.comeback),
    );
    expect(
      badges([wornOn('2026-06-01', 3), wornOn('2026-06-02', 10)]),
      isNot(contains(Badge.comeback)),
    );
  });

  test('overachiever needs two hours extra', () {
    expect(
      badges([wornOn('2026-06-01', 11.9)]),
      isNot(contains(Badge.overachiever)),
    );
    expect(badges([wornOn('2026-06-01', 12)]), contains(Badge.overachiever));
  });

  test('weekend needs saturday and the sunday after it', () {
    // 2026-06-13 is a saturday.
    expect(
      badges([wornOn('2026-06-13', 10), wornOn('2026-06-14', 10)]),
      contains(Badge.weekend),
    );
    expect(
      badges([wornOn('2026-06-14', 10), wornOn('2026-06-20', 10)]),
      isNot(contains(Badge.weekend)),
    );
  });
}
