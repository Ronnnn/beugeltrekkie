import 'package:sqflite/sqflite.dart';

import '../domain/brace_day.dart';
import '../domain/goal_schedule.dart';
import '../domain/wear_session.dart';
import 'brace_store.dart';

class SqliteBraceStore implements BraceStore {
  SqliteBraceStore._(this._db);

  final Database _db;

  static Future<SqliteBraceStore> open({
    DatabaseFactory? factory,
    String path = 'beugeltrekkie.db',
  }) async {
    final db = await (factory ?? databaseFactory).openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: _create,
        onUpgrade: _upgrade,
      ),
    );
    return SqliteBraceStore._(db);
  }

  static Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        start_ms INTEGER NOT NULL,
        end_ms INTEGER CHECK (end_ms IS NULL OR end_ms > start_ms),
        is_night INTEGER NOT NULL DEFAULT 0
      )''');
    // A child has one brace, so at most one session can be running.
    await db.execute('''
      CREATE UNIQUE INDEX one_running_session
      ON sessions (end_ms IS NULL) WHERE end_ms IS NULL''');
    await db.execute('''
      CREATE TABLE goals (
        from_day TEXT PRIMARY KEY,
        minutes INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE prefs (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )''');
  }

  static Future<void> _upgrade(Database db, int from, int to) async {
    if (from < 2) {
      await db.execute(
        'ALTER TABLE sessions ADD COLUMN is_night INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  @override
  Future<StoredData> load() async {
    final sessions = await _db.query('sessions', orderBy: 'start_ms');
    final goals = await _db.query('goals', orderBy: 'from_day');
    final prefs = await _db.query('prefs');
    return StoredData(
      sessions: [for (final row in sessions) _toSession(row)],
      goals: [
        for (final row in goals)
          GoalEntry(
            BraceDay.parse(row['from_day']! as String),
            Duration(minutes: row['minutes']! as int),
          ),
      ],
      prefs: _toPrefs({
        for (final row in prefs) row['key']! as String: row['value']! as String,
      }),
    );
  }

  @override
  Future<WearSession> saveSession(WearSession session) async {
    final row = {
      'id': session.id,
      'start_ms': session.start.millisecondsSinceEpoch,
      'end_ms': session.end?.millisecondsSinceEpoch,
      'is_night': session.isNight ? 1 : 0,
    };
    final id = session.id;
    if (id != null) {
      final changed = await _db.update(
        'sessions',
        row,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (changed == 1) return _toSession(row);
    }
    final newId = await _db.insert('sessions', row);
    return _toSession({...row, 'id': newId});
  }

  @override
  Future<void> deleteSession(int id) =>
      _db.delete('sessions', where: 'id = ?', whereArgs: [id]);

  @override
  Future<void> saveGoal(GoalEntry entry) => _db.insert('goals', {
    'from_day': '${entry.from}',
    'minutes': entry.goal.inMinutes,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> savePrefs(Prefs prefs) => _db.transaction((txn) async {
    await txn.delete('prefs');
    for (final MapEntry(:key, :value) in _fromPrefs(prefs).entries) {
      await txn.insert('prefs', {'key': key, 'value': value});
    }
  });

  @override
  Future<void> wipe() => _db.transaction((txn) async {
    await txn.delete('sessions');
    await txn.delete('goals');
    await txn.delete('prefs');
  });

  @override
  Future<void> close() => _db.close();

  static WearSession _toSession(Map<String, Object?> row) {
    final end = row['end_ms'] as int?;
    return WearSession(
      id: row['id']! as int,
      start: DateTime.fromMillisecondsSinceEpoch(row['start_ms']! as int),
      end: end == null ? null : DateTime.fromMillisecondsSinceEpoch(end),
      isNight: row['is_night'] == 1,
    );
  }

  static Map<String, String> _fromPrefs(Prefs prefs) => {
    'onboarded': '${prefs.onboarded}',
    if (prefs.lastCelebrated case final day?) 'last_celebrated': '$day',
    'celebration_count': '${prefs.celebrationCount}',
    'seen_rank': '${prefs.seenRank}',
    'seen_badges': prefs.seenBadges.join(','),
    if (prefs.outfit case final outfit?) 'outfit': '$outfit',
    'joke_count': '${prefs.jokeCount}',
    if (prefs.lastJokeAt case final moment?)
      'last_joke_ms': '${moment.millisecondsSinceEpoch}',
  };

  static Prefs _toPrefs(Map<String, String> values) => Prefs(
    onboarded: values['onboarded'] == 'true',
    lastCelebrated: switch (values['last_celebrated']) {
      final day? => BraceDay.parse(day),
      null => null,
    },
    celebrationCount: int.parse(values['celebration_count'] ?? '0'),
    seenRank: int.parse(values['seen_rank'] ?? '0'),
    seenBadges: {
      for (final badge in (values['seen_badges'] ?? '').split(','))
        if (badge.isNotEmpty) badge,
    },
    outfit: switch (values['outfit']) {
      final outfit? => int.parse(outfit),
      null => null,
    },
    jokeCount: int.parse(values['joke_count'] ?? '0'),
    lastJokeAt: switch (values['last_joke_ms']) {
      final ms? => DateTime.fromMillisecondsSinceEpoch(int.parse(ms)),
      null => null,
    },
  );
}
