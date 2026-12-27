import 'package:beugeltrekkie/data/brace_store.dart';
import 'package:beugeltrekkie/domain/goal_schedule.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';
import 'package:beugeltrekkie/ui/mascot.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';
import '../support/fake_store.dart';
import '../support/pump_app.dart';

void main() {
  setUpAll(loadTestAssets);

  Future<FakeStore> open(
    WidgetTester tester, {
    List<WearSession> sessions = const [],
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
      clock: TestClock(at('2026-06-10 12:00')),
      size: size,
      textScale: textScale,
    );
    return store;
  }

  final threeDays = [
    wornOn('2026-06-07', 10),
    wornOn('2026-06-08', 10),
    wornOn('2026-06-09', 10),
  ];

  group('prizes', () {
    testWidgets('shows rank, points, streak and badges', (tester) async {
      await open(tester, sessions: threeDays);
      await tester.tap(find.bySemanticsLabel('Prijzen'));
      await tester.pumpAndSettle();
      expect(find.text('Ruimtekadet'), findsOneWidget);
      expect(find.text('330 punten'), findsOneWidget);
      expect(find.text('Nog 420 punten tot Sterrenpoetser'), findsOneWidget);
      expect(find.text('3 dagen op rij'), findsOneWidget);
    });

    testWidgets('an earned outfit can be put on, a locked one cannot', (
      tester,
    ) async {
      final store = await open(tester, sessions: threeDays);
      await tester.tap(find.bySemanticsLabel('Prijzen'));
      await tester.pumpAndSettle();
      Mascot knars() => tester.widget(find.byType(Mascot).first);
      expect(knars().outfit, 1);

      await tester.scrollUntilVisible(
        find.text('Blote kies'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Blote kies'));
      await tester.pumpAndSettle();
      expect(store.prefs.outfit, 0);

      await tester.tap(find.text('Sterrenbril'));
      await tester.pumpAndSettle();
      expect(store.prefs.outfit, 0);
      expect(find.text('Vanaf rang Sterrenpoetser'), findsOneWidget);
    });

    testWidgets('fits with large text on a small screen', (tester) async {
      await open(
        tester,
        sessions: threeDays,
        size: const Size(320, 568),
        textScale: 1.5,
      );
      await tester.tap(find.bySemanticsLabel('Prijzen'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('settings', () {
    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Instellingen'));
      await tester.pumpAndSettle();
    }

    testWidgets('changes the goal from today on', (tester) async {
      final store = await open(tester);
      await openSettings(tester);
      await tester.tap(find.bySemanticsLabel('15 minuten meer'));
      await tester.pumpAndSettle();
      expect(find.text('10u 15m'), findsOneWidget);
      expect(
        store.goals[day('2026-06-10')]!.goal,
        const Duration(hours: 10, minutes: 15),
      );
    });

    testWidgets('wipes only after confirmation', (tester) async {
      final store = await open(tester, sessions: threeDays);
      await openSettings(tester);
      await tester.scrollUntilVisible(find.text('Alles wissen'), 200);
      await tester.tap(find.text('Alles wissen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annuleren'));
      await tester.pumpAndSettle();
      expect(store.sessions, isNotEmpty);

      await tester.tap(find.text('Alles wissen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alles wissen').last);
      await tester.pumpAndSettle();
      expect(store.sessions, isEmpty);
      expect(find.text('Welkom aan boord!'), findsOneWidget);
    });
  });
}
