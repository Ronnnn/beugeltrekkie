import 'package:beugeltrekkie/data/brace_store.dart';
import 'package:beugeltrekkie/domain/brace_day.dart';
import 'package:beugeltrekkie/domain/goal_schedule.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';

/// Keeps everything in memory, with the same behaviour as the real store.
class FakeStore implements BraceStore {
  FakeStore({
    Iterable<WearSession> sessions = const [],
    Iterable<GoalEntry> goals = const [],
    this.prefs = const Prefs(),
  }) {
    for (final s in sessions) {
      this.sessions[s.id!] = s;
    }
    for (final g in goals) {
      this.goals[g.from] = g;
    }
  }

  final sessions = <int, WearSession>{};
  final goals = <BraceDay, GoalEntry>{};
  Prefs prefs;
  int _id = 1000000;

  @override
  Future<StoredData> load() async => StoredData(
    sessions: sessions.values.toList()
      ..sort((a, b) => a.start.compareTo(b.start)),
    goals: goals.values.toList(),
    prefs: prefs,
  );

  @override
  Future<WearSession> saveSession(WearSession session) async {
    final saved = WearSession(
      id: session.id ?? _id++,
      start: session.start,
      end: session.end,
      isNight: session.isNight,
    );
    return sessions[saved.id!] = saved;
  }

  @override
  Future<void> deleteSession(int id) async => sessions.remove(id);

  @override
  Future<void> saveGoal(GoalEntry entry) async => goals[entry.from] = entry;

  @override
  Future<void> savePrefs(Prefs prefs) async => this.prefs = prefs;

  @override
  Future<void> wipe() async {
    sessions.clear();
    goals.clear();
    prefs = const Prefs();
  }

  @override
  Future<void> close() async {}
}
