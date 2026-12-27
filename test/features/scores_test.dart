import 'package:beugeltrekkie/data/brace_store.dart';
import 'package:beugeltrekkie/domain/goal_schedule.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';
import 'package:beugeltrekkie/features/scores/day_list.dart';
import 'package:beugeltrekkie/features/scores/worn_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';
import '../support/fake_store.dart';
import '../support/pump_app.dart';

void main() {
  setUpAll(loadTestAssets);

  Future<FakeStore> openScores(
    WidgetTester tester,
    List<WearSession> sessions, {
    String now = '2026-06-10 12:00',
    Size size = const Size(384, 832),
    double textScale = 1,
  }) async {
    final store = FakeStore(
      sessions: sessions,
      goals: [GoalEntry(day('2026-01-01'), const Duration(hours: 10))],
      prefs: Prefs(onboarded: true, lastCelebrated: day('2026-12-31')),
    );
    await pumpApp(
      tester,
      store: store,
      clock: TestClock(at(now)),
      size: size,
      textScale: textScale,
    );
    await tester.tap(find.bySemanticsLabel('Scores'));
    await tester.pumpAndSettle();
    return store;
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the score of the week and the month', (tester) async {
    await openScores(tester, [
      wornOn('2026-06-07', 10),
      wornOn('2026-06-08', 10),
      wornOn('2026-06-09', 5),
    ]);
    expect(find.text('83%'), findsNWidgets(2));
    expect(find.text('Laatste 7 dagen'), findsOneWidget);
    expect(find.text('Laatste 30 dagen'), findsOneWidget);
    expect(
      testContent.verdicts(83).any((v) => find.text(v).evaluate().isNotEmpty),
      isTrue,
    );
  });

  testWidgets('explains itself when there is nothing yet', (tester) async {
    await openScores(tester, []);
    expect(find.textContaining('Nog geen score'), findsOneWidget);
    await scrollTo(tester, find.textContaining('leger dan de ruimte'));
  });

  testWidgets('switches the chart between week and month, hours and points', (
    tester,
  ) async {
    await openScores(tester, [wornOn('2026-06-09', 10)]);
    WornChart chart() => tester.widget(find.byType(WornChart));
    expect(chart().days, hasLength(7));
    expect(chart().showPoints, isFalse);

    await scrollTo(tester, find.text('30 dagen'));
    await tester.tap(find.text('30 dagen'));
    await tester.tap(find.text('Punten'));
    await tester.pumpAndSettle();
    expect(chart().days, hasLength(30));
    expect(chart().showPoints, isTrue);
  });

  testWidgets('a day opens its sessions and a time can be corrected', (
    tester,
  ) async {
    final forgotten = session('2026-06-08 19:00', '2026-06-09 18:00');
    final store = await openScores(tester, [forgotten]);
    await scrollTo(tester, find.text('Gisteren'));
    await tester.tap(find.text('Gisteren'));
    await tester.pumpAndSettle();
    expect(find.text('23u 00m van 10u 00m gedragen'), findsOneWidget);

    await tester.tap(find.text('19:00 – 18:00'));
    await tester.pumpAndSettle();
    expect(find.text('Draagtijd aanpassen'), findsOneWidget);

    await tester.tap(find.text('Verwijderen'));
    await tester.pumpAndSettle();
    expect(store.sessions, isEmpty);
    expect(find.text('Geen beugeltijd op deze dag.'), findsOneWidget);
  });

  testWidgets('a forgotten session can be added', (tester) async {
    final store = await openScores(tester, [
      session('2026-06-08 19:00', '2026-06-09 07:00'),
    ]);
    await scrollTo(tester, find.text('Gisteren'));
    await tester.tap(find.text('Gisteren'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Draagtijd toevoegen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Opslaan'));
    await tester.pumpAndSettle();
    // The proposal starts after the last session of that day.
    expect(store.sessions, hasLength(2));
    final added = store.sessions.values.last;
    expect(added.start, at('2026-06-09 07:00'));
    expect(added.end!.isAfter(added.start), isTrue);
  });

  testWidgets('an evening can be marked as night afterwards', (tester) async {
    final store = await openScores(tester, [
      session('2026-06-09 20:00', '2026-06-09 23:00'),
    ]);
    await scrollTo(tester, find.text('Gisteren'));
    await tester.tap(find.text('Gisteren'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20:00 – 23:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoort bij de nacht'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Opslaan'));
    await tester.pumpAndSettle();
    expect(store.sessions.values.single.isNight, isTrue);
    expect(find.text('Geen beugeltijd op deze dag.'), findsOneWidget);
  });

  testWidgets('the running night is listed under tomorrow', (tester) async {
    await openScores(tester, [
      session('2026-06-09 20:00', '2026-06-10 07:00'),
      session('2026-06-10 19:00', null, true),
    ], now: '2026-06-10 20:00');
    await scrollTo(tester, find.text('Morgen'));
    expect(find.widgetWithText(DayRow, 'Vandaag'), findsOneWidget);
  });

  testWidgets('older days appear on request', (tester) async {
    await openScores(tester, [
      for (var i = 10; i < 30; i++) wornOn('2026-05-$i', 10),
    ]);
    await scrollTo(tester, find.text('Meer dagen tonen'));
    expect(find.byType(DayRow), findsNWidgets(7));
    await tester.tap(find.text('Meer dagen tonen'));
    await tester.pumpAndSettle();
    expect(tester.widgetList(find.byType(DayRow)).length, greaterThan(7));
  });

  for (final (size, scale) in [
    (const Size(384, 832), 1.6),
    (const Size(320, 568), 1.0),
    (const Size(900, 480), 1.0),
  ]) {
    testWidgets('fits on $size with text x$scale', (tester) async {
      await openScores(
        tester,
        [for (var i = 1; i < 10; i++) wornOn('2026-06-0$i', i.toDouble() + 2)],
        size: size,
        textScale: scale,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
