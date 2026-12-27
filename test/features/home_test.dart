import 'package:beugeltrekkie/data/brace_store.dart';
import 'package:beugeltrekkie/domain/goal_schedule.dart';
import 'package:beugeltrekkie/features/home/speech_bubble.dart';
import 'package:beugeltrekkie/ui/mascot.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';
import '../support/fake_store.dart';
import '../support/pump_app.dart';

FakeStore storeWith(List<(String, String?)> times, {int goal = 14}) =>
    FakeStore(
      sessions: [for (final (start, end) in times) session(start, end)],
      goals: [GoalEntry(day('2026-01-01'), Duration(hours: goal))],
      prefs: const Prefs(onboarded: true),
    );

void main() {
  setUpAll(loadTestAssets);

  Mascot mascot(WidgetTester tester) =>
      tester.widget(find.byType(Mascot).first);

  testWidgets('onboarding asks for the goal and then shows the timer', (
    tester,
  ) async {
    final store = FakeStore();
    await pumpApp(
      tester,
      store: store,
      clock: TestClock(at('2026-06-10 12:00')),
    );
    expect(find.text('Welkom aan boord!'), findsOneWidget);
    expect(find.text('14u 00m'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('15 minuten meer'));
    await tester.pumpAndSettle();
    expect(find.text('14u 15m'), findsOneWidget);

    await tester.tap(find.text('Aan de slag'));
    await tester.pumpAndSettle();
    expect(find.text('START'), findsOneWidget);
    expect(find.text('Nog 14u 15m te gaan'), findsOneWidget);
    expect(store.prefs.onboarded, isTrue);
  });

  testWidgets('the night before counts for today', (tester) async {
    await pumpApp(
      tester,
      store: storeWith([('2026-06-09 19:00', '2026-06-10 07:00')]),
      clock: TestClock(at('2026-06-10 12:00')),
    );
    expect(find.text('Telt voor vandaag'), findsOneWidget);
    expect(find.text('12u 00m'), findsOneWidget);
    expect(find.text('Nog 2u 00m te gaan'), findsOneWidget);
    // Bedtime was 19:00 yesterday, and there are two hours to go.
    expect(find.text('Beugel in vóór 17:00, dan haal je het'), findsOneWidget);
    expect(mascot(tester).wearing, isFalse);
  });

  testWidgets('START and STOP run the timer', (tester) async {
    final clock = TestClock(at('2026-06-10 12:00'));
    final store = storeWith([('2026-06-09 19:00', '2026-06-10 07:00')]);
    await pumpApp(tester, store: store, clock: clock);

    await tester.tap(find.text('START'));
    await tester.pumpAndSettle();
    expect(find.text('STOP'), findsOneWidget);
    expect(find.text('START'), findsNothing);
    expect(find.text('Om 14:00 haal je je doel'), findsOneWidget);
    expect(mascot(tester).wearing, isTrue);

    clock.advance(const Duration(minutes: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('12u 30m'), findsOneWidget);
    expect(find.text('Nog 1u 30m te gaan'), findsOneWidget);

    await tester.tap(find.text('STOP'));
    await tester.pumpAndSettle();
    expect(find.text('START'), findsOneWidget);
    expect(store.sessions.values.last.end, clock.now);
  });

  group('the bedtime question', () {
    final question = find.text(testL10n.bedtimeQuestion);

    Future<FakeStore> pressStart(WidgetTester tester, String now) async {
      final store = storeWith([('2026-06-09 20:00', '2026-06-10 07:00')]);
      await pumpApp(tester, store: store, clock: TestClock(at(now)));
      await tester.tap(find.text('START'));
      await tester.pumpAndSettle();
      return store;
    }

    testWidgets('is asked at START, from five o clock on', (tester) async {
      await pressStart(tester, '2026-06-10 16:59');
      expect(question, findsNothing);
      expect(find.text('STOP'), findsOneWidget);
    });

    testWidgets('yes: the night counts for tomorrow', (tester) async {
      final store = await pressStart(tester, '2026-06-10 18:00');
      expect(question, findsOneWidget);
      // The clock is running already.
      expect(store.sessions.values.last.isActive, isTrue);

      await tester.tap(find.text(testL10n.bedtimeYes));
      await tester.pumpAndSettle();
      expect(question, findsNothing);
      expect(store.sessions.values.last.isNight, isTrue);
      expect(find.text('Telt al voor donderdag'), findsOneWidget);
      expect(find.text('Morgen om 08:00 haal je je doel'), findsOneWidget);
      expect(mascot(tester).mood, MascotMood.asleep);
      // Good night instead of a joke, and it leaves by itself.
      expect(find.text('Tik voor de clou'), findsNothing);
      expect(find.byType(SpeechBubble), findsOneWidget);
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(find.byType(SpeechBubble), findsNothing);
    });

    testWidgets('no: the evening counts for today', (tester) async {
      final store = await pressStart(tester, '2026-06-10 19:00');
      await tester.tap(find.text(testL10n.bedtimeNo));
      await tester.pumpAndSettle();
      expect(store.sessions.values.last.isNight, isFalse);
      expect(find.text('Telt voor vandaag'), findsOneWidget);
      expect(find.text('11u 00m'), findsOneWidget);
      expect(find.text('Tik voor de clou'), findsOneWidget);
    });

    testWidgets('going back is a no', (tester) async {
      final store = await pressStart(tester, '2026-06-10 19:00');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(question, findsNothing);
      expect(store.sessions.values.last.isActive, isTrue);
      expect(store.sessions.values.last.isNight, isFalse);
    });

    testWidgets('is not repeated after a break in the night', (tester) async {
      final store = storeWith([]);
      store.sessions[1] = session('2026-06-10 20:00', '2026-06-10 22:00', true);
      await pumpApp(
        tester,
        store: store,
        clock: TestClock(at('2026-06-10 22:10')),
      );
      await tester.tap(find.text('START'));
      await tester.pumpAndSettle();
      expect(question, findsNothing);
      expect(store.sessions.values.last.isNight, isTrue);
    });

    testWidgets('fits with large text on a small screen', (tester) async {
      await pumpApp(
        tester,
        store: storeWith([]),
        clock: TestClock(at('2026-06-10 20:00')),
        size: const Size(320, 568),
        textScale: 1.6,
      );
      await tester.ensureVisible(find.text('START'));
      await tester.tap(find.text('START'));
      await tester.pumpAndSettle();
      expect(question, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('an evening that becomes a night moves along at midnight', (
    tester,
  ) async {
    final clock = TestClock(at('2026-06-10 23:59'));
    await pumpApp(
      tester,
      store: storeWith([('2026-06-10 21:00', null)]),
      clock: clock,
    );
    expect(find.text('2u 59m'), findsOneWidget);
    expect(find.text(testL10n.homeNightHint), findsOneWidget);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Telt voor vandaag'), findsOneWidget);
    expect(find.text('3u 01m'), findsOneWidget);
    expect(find.text('Om 11:00 haal je je doel'), findsOneWidget);
  });

  testWidgets('is kind when the goal cannot be made any more', (tester) async {
    await pumpApp(
      tester,
      store: storeWith([
        ('2026-06-08 07:00', '2026-06-08 09:00'),
        ('2026-06-10 07:00', '2026-06-10 09:00'),
      ]),
      clock: TestClock(at('2026-06-10 17:00')),
    );
    expect(find.textContaining('waarschijnlijk krap'), findsOneWidget);
  });

  testWidgets('writes less than an hour in minutes', (tester) async {
    await pumpApp(
      tester,
      store: storeWith([('2026-06-09 19:00', '2026-06-10 08:15')]),
      clock: TestClock(at('2026-06-10 12:00')),
    );
    expect(find.text('Nog 45 min te gaan'), findsOneWidget);
  });

  testWidgets('asks about a forgotten STOP after a very long time', (
    tester,
  ) async {
    await pumpApp(
      tester,
      store: storeWith([('2026-06-09 19:00', null)], goal: 20),
      clock: TestClock(at('2026-06-10 11:30')),
    );
    expect(find.textContaining('STOP vergeten'), findsOneWidget);
  });

  testWidgets('calls the first day a practice day', (tester) async {
    await pumpApp(
      tester,
      store: storeWith([('2026-06-10 16:00', null)]),
      clock: TestClock(at('2026-06-10 16:30')),
    );
    expect(find.textContaining('Oefendag'), findsOneWidget);
    expect(find.textContaining('waarschijnlijk krap'), findsNothing);
  });

  group('jokes', () {
    final jokeHint = find.text('Tik voor de clou');

    testWidgets('one after START, and then the balloon is gone', (
      tester,
    ) async {
      final store = storeWith([]);
      await pumpApp(
        tester,
        store: store,
        clock: TestClock(at('2026-06-10 12:00')),
      );
      expect(find.byType(SpeechBubble), findsOneWidget);
      expect(jokeHint, findsNothing);

      await tester.tap(find.text('START'));
      await tester.pumpAndSettle();
      final joke = testContent.jokes.first;
      expect(find.text(joke.setup), findsOneWidget);
      expect(find.text(joke.punchline), findsNothing);
      expect(jokeHint, findsOneWidget);

      await tester.tap(find.byType(Mascot).first);
      await tester.pumpAndSettle();
      expect(find.text(joke.punchline), findsOneWidget);
      expect(mascot(tester).mood, MascotMood.happy);

      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(find.byType(SpeechBubble), findsNothing);

      // Poking him does not bring a new one.
      await tester.tap(find.byType(Mascot).first);
      await tester.pumpAndSettle();
      expect(find.byType(SpeechBubble), findsNothing);
      expect(store.prefs.jokeCount, 1);
    });

    testWidgets('no other joke within the hour, then the next one', (
      tester,
    ) async {
      final clock = TestClock(at('2026-06-10 12:00'));
      await pumpApp(tester, store: storeWith([]), clock: clock);
      Future<void> press(String label) async {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await press('START');
      expect(jokeHint, findsOneWidget);
      clock.advance(const Duration(minutes: 20));
      await press('STOP');
      expect(jokeHint, findsNothing);

      clock.advance(const Duration(minutes: 20));
      await press('START');
      expect(find.byType(SpeechBubble), findsNothing);

      clock.advance(const Duration(minutes: 5));
      await press('STOP');
      clock.advance(const Duration(minutes: 15));
      await press('START');
      expect(find.text(testContent.jokes[1].setup), findsOneWidget);
    });

    testWidgets('restarting the app does not start the hour again', (
      tester,
    ) async {
      final store = storeWith([]);
      store.prefs = store.prefs.copyWith(
        jokeCount: 4,
        lastJokeAt: at('2026-06-10 11:30'),
      );
      await pumpApp(
        tester,
        store: store,
        clock: TestClock(at('2026-06-10 12:00')),
      );
      await tester.tap(find.text('START'));
      await tester.pumpAndSettle();
      expect(find.byType(SpeechBubble), findsNothing);
    });

    testWidgets('an ignored joke leaves on its own', (tester) async {
      await pumpApp(
        tester,
        store: storeWith([]),
        clock: TestClock(at('2026-06-10 12:00')),
      );
      await tester.tap(find.text('START'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(find.text(testContent.jokes.first.punchline), findsOneWidget);
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(find.byType(SpeechBubble), findsNothing);
    });
  });

  for (final (size, scale) in [
    (const Size(384, 832), 1.0),
    (const Size(384, 832), 1.6),
    (const Size(320, 568), 1.3),
    (const Size(900, 480), 1.0),
  ]) {
    testWidgets('fits on $size with text x$scale', (tester) async {
      await pumpApp(
        tester,
        store: storeWith([('2026-06-10 07:00', '2026-06-10 09:00')]),
        clock: TestClock(at('2026-06-10 17:00')),
        size: size,
        textScale: scale,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('START'), findsOneWidget);
    });
  }
}
