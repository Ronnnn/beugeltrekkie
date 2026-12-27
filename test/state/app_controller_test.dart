import 'package:beugeltrekkie/data/brace_store.dart';
import 'package:beugeltrekkie/domain/goal_schedule.dart';
import 'package:beugeltrekkie/domain/session_rules.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';
import 'package:beugeltrekkie/state/app_controller.dart';
import 'package:beugeltrekkie/state/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';
import '../support/fake_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeStore store;
  late DateTime now;

  setUp(() {
    store = FakeStore();
    now = at('2026-06-10 12:00');
  });

  Future<ProviderContainer> open() async {
    final container = ProviderContainer.test(
      overrides: [
        storeProvider.overrideWith((ref) async => store),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    container.listen(appControllerProvider, (_, _) {});
    await container.read(appControllerProvider.future);
    return container;
  }

  AppData dataOf(ProviderContainer c) =>
      c.read(appControllerProvider).requireValue;
  AppController controllerOf(ProviderContainer c) =>
      c.read(appControllerProvider.notifier);

  test('a fresh install has a default goal and is not onboarded', () async {
    final c = await open();
    expect(dataOf(c).prefs.onboarded, isFalse);
    expect(
      dataOf(c).goals.goalFor(day('2026-06-10')),
      GoalSchedule.defaultGoal,
    );
  });

  test('onboarding stores the goal', () async {
    final c = await open();
    await controllerOf(c).finishOnboarding(const Duration(hours: 13));
    expect(dataOf(c).prefs.onboarded, isTrue);
    expect(
      dataOf(c).goals.goalFor(day('2026-06-10')),
      const Duration(hours: 13),
    );
    expect(store.goals.values.single.goal, const Duration(hours: 13));
    expect(store.prefs.onboarded, isTrue);
  });

  test('start and stop are stored and survive a restart', () async {
    final c = await open();
    await controllerOf(c).start();
    expect(dataOf(c).active?.start, now);

    now = at('2026-06-10 14:00');
    final again = await open();
    expect(dataOf(again).active?.start, at('2026-06-10 12:00'));
    await controllerOf(again).stop();
    expect(dataOf(again).active, isNull);
    expect(store.sessions.values.single.end, now);
  });

  test('two quick presses on start make one session', () async {
    final c = await open();
    await Future.wait([controllerOf(c).start(), controllerOf(c).start()]);
    expect(dataOf(c).sessions, hasLength(1));
  });

  test('a slip of the finger leaves no trace', () async {
    final c = await open();
    await controllerOf(c).start();
    now = now.add(const Duration(seconds: 20));
    await controllerOf(c).stop();
    expect(dataOf(c).sessions, isEmpty);
    expect(store.sessions, isEmpty);
  });

  test('a new goal counts for the day that is being filled', () async {
    store = FakeStore(
      goals: [GoalEntry(day('2026-06-01'), const Duration(hours: 12))],
    );
    now = at('2026-06-10 20:00');
    final c = await open();
    await controllerOf(c).setGoal(const Duration(hours: 13));
    expect(
      dataOf(c).goals.goalFor(day('2026-06-10')),
      const Duration(hours: 13),
    );

    await controllerOf(c).start();
    await controllerOf(c).sleep(now);
    await controllerOf(c).setGoal(const Duration(hours: 15));
    expect(
      dataOf(c).goals.goalFor(day('2026-06-10')),
      const Duration(hours: 13),
    );
    expect(
      dataOf(c).goals.goalFor(day('2026-06-11')),
      const Duration(hours: 15),
    );
  });

  test('the night starts at START, also when the answer comes late', () async {
    now = at('2026-06-10 20:00');
    final c = await open();
    await controllerOf(c).start();
    now = at('2026-06-10 20:10');
    await controllerOf(c).sleep(at('2026-06-10 20:00'));
    final night = dataOf(c).sessions.single;
    expect(night.start, at('2026-06-10 20:00'));
    expect(night.isNight, isTrue);
    expect(store.sessions.values.single, night);
    expect(c.read(todayProvider).day, day('2026-06-11'));
    expect(c.read(todayProvider).worn, const Duration(minutes: 10));
  });

  test('saving by hand validates, deleting can be undone', () async {
    final c = await open();
    final bad = await controllerOf(c).saveSession(
      WearSession(
        id: null,
        start: at('2026-06-10 11:00'),
        end: at('2026-06-10 13:00'),
      ),
    );
    expect(bad, SessionProblem.future);
    expect(dataOf(c).sessions, isEmpty);

    final good = await controllerOf(c).saveSession(
      WearSession(
        id: null,
        start: at('2026-06-10 09:00'),
        end: at('2026-06-10 11:00'),
      ),
    );
    expect(good, isNull);
    final saved = dataOf(c).sessions.single;
    await controllerOf(c).deleteSession(saved);
    expect(dataOf(c).sessions, isEmpty);
    await controllerOf(c).saveSession(saved);
    expect(dataOf(c).sessions.single, saved);
  });

  group('celebration', () {
    setUp(() {
      store = FakeStore(
        sessions: [wornOn('2026-06-10', 15)],
        goals: [GoalEntry(day('2026-06-01'), const Duration(hours: 14))],
        prefs: const Prefs(onboarded: true, celebrationCount: 2),
      );
    });

    test('is due once, with points, streak and new badges', () async {
      final c = await open();
      final moment = c.read(celebrationProvider)!;
      expect(moment.day, day('2026-06-10'));
      expect(moment.points, 120);
      expect(moment.streak, 1);
      expect(moment.newBadges.map((b) => b.name), contains('firstGoal'));
      expect(moment.partyIndex, 2);

      await controllerOf(c).markCelebrated(moment);
      expect(c.read(celebrationProvider), isNull);
      expect(store.prefs.celebrationCount, 3);
      expect(store.prefs.lastCelebrated, day('2026-06-10'));
      expect(store.prefs.seenBadges, contains('firstGoal'));
    });

    test('a celebrated day keeps its hours through the night', () async {
      now = at('2026-06-10 19:00');
      store = FakeStore(
        sessions: [
          session('2026-06-10 00:00', '2026-06-10 12:00'),
          session('2026-06-10 16:30'),
        ],
        goals: [GoalEntry(day('2026-06-01'), const Duration(hours: 14))],
      );
      final c = await open();
      await controllerOf(c).markCelebrated(c.read(celebrationProvider)!);

      now = at('2026-06-11 07:00');
      c.read(nowProvider.notifier).sync();
      final report = c.read(reportProvider);
      expect(report.resultFor(day('2026-06-10'))!.isReached, isTrue);
      expect(report.today.worn, const Duration(hours: 12));
      expect(report.streak, 1);
    });

    test('reports a new rank once', () async {
      store = FakeStore(
        sessions: [
          for (final d in ['2026-06-08', '2026-06-09', '2026-06-10'])
            wornOn(d, 14),
        ],
        goals: [GoalEntry(day('2026-06-01'), const Duration(hours: 14))],
      );
      final c = await open();
      final moment = c.read(celebrationProvider)!;
      expect(moment.newRank, 1);
      await controllerOf(c).markCelebrated(moment);
      expect(store.prefs.seenRank, 1);
      expect(store.prefs.outfit, isNull);
    });
  });

  test('outfit follows the rank until one is chosen', () async {
    store = FakeStore(
      sessions: [
        for (final d in ['2026-06-08', '2026-06-09', '2026-06-10'])
          wornOn(d, 14),
      ],
      goals: [GoalEntry(day('2026-06-01'), const Duration(hours: 14))],
    );
    final c = await open();
    expect(c.read(outfitProvider), 1);
    await controllerOf(c).chooseOutfit(0);
    expect(c.read(outfitProvider), 0);
    // Locked outfits cannot be worn.
    await controllerOf(c).chooseOutfit(7);
    expect(c.read(outfitProvider), 0);
  });

  test('wiping brings back the fresh install', () async {
    store = FakeStore(
      sessions: [wornOn('2026-06-10', 14)],
      prefs: const Prefs(onboarded: true),
    );
    final c = await open();
    await controllerOf(c).wipe();
    expect(dataOf(c).sessions, isEmpty);
    expect(dataOf(c).prefs.onboarded, isFalse);
    expect(store.sessions, isEmpty);
  });
}
