import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';

import '../data/brace_store.dart';
import '../data/content.dart';
import '../data/sqlite_brace_store.dart';
import '../domain/badges.dart';
import '../domain/brace_day.dart';
import '../domain/brace_report.dart';
import '../domain/celebration_plan.dart';
import '../domain/goal_schedule.dart';
import '../domain/joke_rules.dart';
import '../domain/ranks.dart';
import '../domain/session_rules.dart';
import '../domain/today_status.dart';
import '../domain/wear_session.dart';
import 'clock.dart';

final storeProvider = FutureProvider<BraceStore>((ref) async {
  final store = await SqliteBraceStore.open();
  ref.onDispose(store.close);
  return store;
});

/// Filled in by `main` before the first frame.
final contentProvider = Provider<Content>((ref) => throw UnimplementedError());

/// Everything that is stored, held in memory.
@immutable
class AppData {
  const AppData({
    required this.sessions,
    required this.goals,
    required this.prefs,
  });

  final List<WearSession> sessions;
  final GoalSchedule goals;
  final Prefs prefs;

  WearSession? get active => SessionRules.activeOf(sessions);

  AppData copyWith({
    List<WearSession>? sessions,
    GoalSchedule? goals,
    Prefs? prefs,
  }) => AppData(
    sessions: sessions ?? this.sessions,
    goals: goals ?? this.goals,
    prefs: prefs ?? this.prefs,
  );
}

final appControllerProvider = AsyncNotifierProvider<AppController, AppData>(
  AppController.new,
);

typedef _SessionRule = List<SessionChange> Function(
  List<WearSession>,
  DateTime,
);

/// The only place that changes stored data.
class AppController extends AsyncNotifier<AppData> {
  Future<void> _queue = Future.value();

  @override
  Future<AppData> build() async {
    final store = await ref.watch(storeProvider.future);
    return _read(store);
  }

  Future<void> start() => _change(SessionRules.start);

  Future<void> stop() => _change(SessionRules.stop);

  /// The START at [pressedAt] was to go to bed, so it counts for tomorrow.
  Future<void> sleep(DateTime pressedAt) =>
      _change((sessions, _) => SessionRules.sleep(sessions, pressedAt));

  /// Stores a session that was typed in by hand, unless it cannot be right.
  Future<SessionProblem?> saveSession(WearSession session) =>
      _inOrder((store) async {
        final data = state.requireValue;
        final problem = SessionRules.validate(session, data.sessions, _now());
        if (problem != null) return problem;
        _replace(await store.saveSession(session));
        return null;
      });

  Future<void> deleteSession(WearSession session) => _inOrder((store) async {
    await store.deleteSession(session.id!);
    _remove(session);
  });

  Future<void> setGoal(Duration goal) =>
      _inOrder((store) => _goal(store, goal));

  Future<void> finishOnboarding(Duration goal) => _inOrder((store) async {
    await _goal(store, goal);
    await _prefs(store, (prefs) => prefs.copyWith(onboarded: true));
  });

  Future<void> markCelebrated(CelebrationMoment moment) =>
      _inOrder((store) async {
        if (moment.day == BraceDay.of(_now())) {
          await _apply(store, SessionRules.settle);
        }
        await _prefs(
          store,
          (prefs) => prefs.copyWith(
            lastCelebrated: moment.day,
            celebrationCount: moment.partyIndex + 1,
            seenRank: moment.newRank,
            seenBadges: {
              ...prefs.seenBadges,
              for (final badge in moment.newBadges) badge.name,
            },
          ),
        );
      });

  Future<void> chooseOutfit(int index) => _inOrder((store) async {
    final data = state.requireValue;
    final report = BraceReport.build(
      sessions: data.sessions,
      goals: data.goals,
      now: _now(),
    );
    if (index > RankProgress.forPoints(report.points).index) return;
    await _prefs(store, (prefs) => prefs.copyWith(outfit: index));
  });

  /// The number of the joke to tell now, or null if it is too soon.
  Future<int?> takeJoke() => _inOrder((store) async {
    final prefs = state.requireValue.prefs;
    if (!JokeRules.mayTell(prefs.lastJokeAt, _now())) return null;
    await _prefs(
      store,
      (prefs) =>
          prefs.copyWith(jokeCount: prefs.jokeCount + 1, lastJokeAt: _now()),
    );
    return prefs.jokeCount;
  });

  Future<void> wipe() => _inOrder((store) async {
    await store.wipe();
    state = AsyncData(await _read(store));
  });

  DateTime _now() => ref.read(clockProvider)();

  Future<AppData> _read(BraceStore store) async {
    final stored = await store.load();
    return AppData(
      sessions: stored.sessions,
      goals: stored.goals.isEmpty
          ? GoalSchedule.single(
              from: BraceDay.of(_now()),
              goal: GoalSchedule.defaultGoal,
            )
          : GoalSchedule(stored.goals),
      prefs: stored.prefs,
    );
  }

  Future<void> _change(_SessionRule rule) =>
      _inOrder((store) => _apply(store, rule));

  Future<void> _apply(BraceStore store, _SessionRule rule) async {
    for (final change in rule(state.requireValue.sessions, _now())) {
      switch (change) {
        case OpenSession(:final start, :final isNight):
          _replace(
            await store.saveSession(
              WearSession(id: null, start: start, end: null, isNight: isNight),
            ),
          );
        case SaveSession(:final session):
          _replace(await store.saveSession(session));
        case DropSession(:final session):
          await store.deleteSession(session.id!);
          _remove(session);
      }
    }
  }

  Future<void> _goal(BraceStore store, Duration goal) async {
    final data = state.requireValue;
    final from = currentDay(data.sessions, _now());
    final clamped = GoalSchedule.clampGoal(goal);
    await store.saveGoal(GoalEntry(from, clamped));
    state = AsyncData(
      data.copyWith(
        goals: data.goals.withGoal(from: from, goal: clamped),
      ),
    );
  }

  Future<void> _prefs(BraceStore store, Prefs Function(Prefs) change) async {
    final data = state.requireValue;
    final prefs = change(data.prefs);
    await store.savePrefs(prefs);
    state = AsyncData(data.copyWith(prefs: prefs));
  }

  void _replace(WearSession session) => _setSessions([
    for (final other in state.requireValue.sessions)
      if (other.id != session.id) other,
    session,
  ]);

  void _remove(WearSession session) => _setSessions([
    for (final other in state.requireValue.sessions)
      if (other.id != session.id) other,
  ]);

  void _setSessions(List<WearSession> sessions) {
    ref.read(nowProvider.notifier).sync();
    state = AsyncData(
      state.requireValue.copyWith(
        sessions: sessions..sort((a, b) => a.start.compareTo(b.start)),
      ),
    );
  }

  /// Runs changes one after the other, so quick taps cannot overtake
  /// each other.
  Future<T> _inOrder<T>(Future<T> Function(BraceStore store) change) {
    final result = _queue.then(
      (_) async => change(await ref.read(storeProvider.future)),
    );
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}

/// The day that is being filled, up to date to the second.
final todayProvider = Provider<TodayStatus>((ref) {
  final data = ref.watch(appControllerProvider).requireValue;
  return TodayStatus.at(
    sessions: data.sessions,
    goals: data.goals,
    now: ref.watch(nowProvider),
  );
});

/// All days, points and streaks. Refreshed when a minute of wearing is added,
/// the goal is reached, or a new day begins.
final reportProvider = Provider<BraceReport>((ref) {
  final data = ref.watch(appControllerProvider).requireValue;
  ref.watch(
    todayProvider.select((t) => (t.day, t.worn.inMinutes, t.isReached)),
  );
  return BraceReport.build(
    sessions: data.sessions,
    goals: data.goals,
    now: ref.read(nowProvider),
  );
});

final rankProvider = Provider<RankProgress>(
  (ref) => RankProgress.forPoints(ref.watch(reportProvider).points),
);

final badgesProvider = Provider<Set<Badge>>(
  (ref) => earnedBadges(
    ref.watch(reportProvider),
    ref.watch(appControllerProvider).requireValue.sessions,
    ref.read(nowProvider),
  ),
);

/// Index of the outfit the mascot wears.
final outfitProvider = Provider<int>((ref) {
  final rank = ref.watch(rankProvider).index;
  final chosen = ref.watch(
    appControllerProvider.select((data) => data.requireValue.prefs.outfit),
  );
  return chosen == null || chosen > rank ? rank : chosen;
});

/// A goal that was reached and has not been celebrated yet.
@immutable
class CelebrationMoment {
  const CelebrationMoment({
    required this.day,
    required this.points,
    required this.streak,
    required this.partyIndex,
    required this.newBadges,
    required this.newRank,
  });

  final BraceDay day;
  final int points;
  final int streak;

  /// Counts up with every celebration, see [partyFor].
  final int partyIndex;
  final Set<Badge> newBadges;

  /// Index of a rank that has not been shown before, if any.
  final int? newRank;

  Party get party => partyFor(partyIndex);
}

final celebrationProvider = Provider<CelebrationMoment?>((ref) {
  final prefs = ref.watch(
    appControllerProvider.select((data) => data.requireValue.prefs),
  );
  final report = ref.watch(reportProvider);
  final day = dayToCelebrate(report, lastCelebrated: prefs.lastCelebrated);
  if (day == null) return null;
  final result = report.resultFor(day)!;
  final rank = ref.watch(rankProvider).index;
  return CelebrationMoment(
    day: day,
    points: result.points.total,
    streak: result.streakLength,
    partyIndex: prefs.celebrationCount,
    newBadges: {
      for (final badge in ref.watch(badgesProvider))
        if (!prefs.seenBadges.contains(badge.name)) badge,
    },
    newRank: rank > prefs.seenRank ? rank : null,
  );
});
