import 'dart:io';

import 'package:beugeltrekkie/data/brace_store.dart';
import 'package:beugeltrekkie/data/sqlite_brace_store.dart';
import 'package:beugeltrekkie/domain/goal_schedule.dart';
import 'package:beugeltrekkie/domain/wear_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../support/builders.dart';

void main() {
  sqfliteFfiInit();
  late SqliteBraceStore store;

  setUp(() async {
    store = await SqliteBraceStore.open(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
  });
  tearDown(() => store.close());

  test('starts empty', () async {
    final data = await store.load();
    expect(data.sessions, isEmpty);
    expect(data.goals, isEmpty);
    expect(data.prefs, const Prefs());
  });

  test('stores sessions with an id and reads them back in order', () async {
    final late = await store.saveSession(
      WearSession(id: null, start: at('2026-06-10 10:00'), end: null),
    );
    final early = await store.saveSession(
      WearSession(
        id: null,
        start: at('2026-06-09 19:00'),
        end: at('2026-06-10 07:00'),
      ),
    );
    expect(late.id, isNotNull);
    expect((await store.load()).sessions, [early, late]);
  });

  test('updates and deletes, and can put a deleted session back', () async {
    final open = await store.saveSession(
      WearSession(id: null, start: at('2026-06-10 10:00'), end: null),
    );
    final closed = await store.saveSession(
      open.closedAt(at('2026-06-10 11:00')),
    );
    expect(closed.id, open.id);
    expect((await store.load()).sessions, [closed]);

    await store.deleteSession(closed.id!);
    expect((await store.load()).sessions, isEmpty);

    await store.saveSession(closed);
    expect((await store.load()).sessions, [closed]);
  });

  test('remembers whether a session belongs to the night', () async {
    final saved = await store.saveSession(
      WearSession(
        id: null,
        start: at('2026-06-10 20:00'),
        end: null,
        isNight: true,
      ),
    );
    expect(saved.isNight, isTrue);
    expect((await store.load()).sessions.single.isNight, isTrue);
  });

  test('keeps the data of the first version of the app', () async {
    final folder = await Directory.systemTemp.createTemp('beugeltrekkie');
    addTearDown(() => folder.delete(recursive: true));
    final path = '${folder.path}/old.db';
    final old = await databaseFactoryFfiNoIsolate.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE sessions (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'start_ms INTEGER NOT NULL, end_ms INTEGER '
            'CHECK (end_ms IS NULL OR end_ms > start_ms))',
          );
          await db.execute(
            'CREATE UNIQUE INDEX one_running_session '
            'ON sessions (end_ms IS NULL) WHERE end_ms IS NULL',
          );
          await db.execute(
            'CREATE TABLE goals '
            '(from_day TEXT PRIMARY KEY, minutes INTEGER NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE prefs (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
          );
          await db.insert('sessions', {
            'start_ms': at('2026-06-09 19:00').millisecondsSinceEpoch,
            'end_ms': at('2026-06-10 07:00').millisecondsSinceEpoch,
          });
          await db.insert('sessions', {
            'start_ms': at('2026-06-10 16:00').millisecondsSinceEpoch,
            'end_ms': null,
          });
          await db.insert('goals', {'from_day': '2026-06-09', 'minutes': 780});
          await db.insert('prefs', {'key': 'onboarded', 'value': 'true'});
        },
      ),
    );
    await old.close();

    final upgraded = await SqliteBraceStore.open(
      factory: databaseFactoryFfiNoIsolate,
      path: path,
    );
    addTearDown(upgraded.close);
    final data = await upgraded.load();
    expect(data.sessions, [
      WearSession(
        id: 1,
        start: at('2026-06-09 19:00'),
        end: at('2026-06-10 07:00'),
      ),
      WearSession(id: 2, start: at('2026-06-10 16:00'), end: null),
    ]);
    expect(data.goals.single.goal, const Duration(hours: 13));
    expect(data.prefs.onboarded, isTrue);
  });

  test('refuses a second running session', () async {
    await store.saveSession(
      WearSession(id: null, start: at('2026-06-10 10:00'), end: null),
    );
    expect(
      store.saveSession(
        WearSession(id: null, start: at('2026-06-10 11:00'), end: null),
      ),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('keeps one goal per day', () async {
    await store.saveGoal(
      GoalEntry(day('2026-06-10'), const Duration(hours: 12)),
    );
    await store.saveGoal(
      GoalEntry(day('2026-06-10'), const Duration(hours: 14)),
    );
    await store.saveGoal(
      GoalEntry(day('2026-06-12'), const Duration(hours: 15)),
    );
    final goals = GoalSchedule((await store.load()).goals);
    expect(goals.entries, hasLength(2));
    expect(goals.goalFor(day('2026-06-11')), const Duration(hours: 14));
  });

  test('remembers the preferences', () async {
    final prefs = Prefs(
      onboarded: true,
      lastCelebrated: day('2026-06-10'),
      celebrationCount: 3,
      seenRank: 2,
      seenBadges: const {'firstStart', 'streak3'},
      outfit: 1,
      jokeCount: 7,
      lastJokeAt: at('2026-06-10 12:34'),
    );
    await store.savePrefs(prefs);
    expect((await store.load()).prefs, prefs);
    await store.savePrefs(const Prefs());
    expect((await store.load()).prefs, const Prefs());
  });

  test('wipes everything', () async {
    await store.saveSession(
      WearSession(id: null, start: at('2026-06-10 10:00'), end: null),
    );
    await store.saveGoal(
      GoalEntry(day('2026-06-10'), const Duration(hours: 12)),
    );
    await store.savePrefs(const Prefs(onboarded: true));
    await store.wipe();
    final data = await store.load();
    expect(data.sessions, isEmpty);
    expect(data.goals, isEmpty);
    expect(data.prefs, const Prefs());
  });
}
