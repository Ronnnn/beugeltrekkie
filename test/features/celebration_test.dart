import 'dart:ui';

import 'package:beugeltrekkie/data/brace_store.dart';
import 'package:beugeltrekkie/domain/celebration_plan.dart';
import 'package:beugeltrekkie/domain/goal_schedule.dart';
import 'package:beugeltrekkie/features/celebration/celebration_screen.dart';
import 'package:beugeltrekkie/features/celebration/party_scene.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';
import '../support/fake_store.dart';
import '../support/pump_app.dart';

void main() {
  setUpAll(loadTestAssets);

  FakeStore storeWith({Prefs prefs = const Prefs(onboarded: true)}) =>
      FakeStore(
        sessions: [session('2026-06-09 19:00')],
        goals: [GoalEntry(day('2026-01-01'), const Duration(hours: 14))],
        prefs: prefs,
      );

  testWidgets('the party starts the moment the goal is reached, once', (
    tester,
  ) async {
    final clock = TestClock(
      at('2026-06-10 08:59').add(const Duration(seconds: 58)),
    );
    final store = storeWith();
    await pumpApp(tester, store: store, clock: clock);
    expect(find.byType(CelebrationScreen), findsNothing);

    clock.advance(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(CelebrationScreen), findsOneWidget);
    expect(find.text('+100 punten'), findsOneWidget);
    expect(store.prefs.lastCelebrated, day('2026-06-10'));
    expect(store.prefs.celebrationCount, 1);

    await tester.tap(find.text('Verder'));
    await tester.pumpAndSettle();
    expect(find.byType(CelebrationScreen), findsNothing);

    clock.advance(const Duration(minutes: 5));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(CelebrationScreen), findsNothing);
  });

  testWidgets('waits for the launch screen when the goal was reached earlier', (
    tester,
  ) async {
    await pumpApp(
      tester,
      store: storeWith(),
      clock: TestClock(at('2026-06-10 10:00')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CelebrationScreen), findsOneWidget);
  });

  testWidgets('the next goal gets the next party', (tester) async {
    await pumpApp(
      tester,
      store: storeWith(
        prefs: const Prefs(onboarded: true, celebrationCount: 1),
      ),
      clock: TestClock(at('2026-06-10 10:00')),
    );
    await tester.pumpAndSettle();
    final screen = tester.widget<CelebrationScreen>(
      find.byType(CelebrationScreen),
    );
    expect(screen.moment.party, Party.rocket);
  });

  test('every party paints from start to end without trouble', () {
    final sprites = Sprites(testArt);
    addTearDown(sprites.dispose);
    for (final party in Party.values) {
      final scene = PartyScene.of(party);
      for (final size in [const Size(384, 832), const Size(900, 480)]) {
        for (var t = 0.0; t < 9; t += 0.37) {
          final recorder = PictureRecorder();
          scene.paint(PartyFrame(Canvas(recorder), size, t, sprites));
          recorder.endRecording().dispose();
        }
      }
    }
  });
}
