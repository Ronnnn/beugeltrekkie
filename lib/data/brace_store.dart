import 'package:flutter/foundation.dart';

import '../domain/brace_day.dart';
import '../domain/goal_schedule.dart';
import '../domain/wear_session.dart';

/// Small things to remember that cannot be derived from the sessions.
@immutable
class Prefs {
  const Prefs({
    this.onboarded = false,
    this.lastCelebrated,
    this.celebrationCount = 0,
    this.seenRank = 0,
    this.seenBadges = const {},
    this.outfit,
    this.jokeCount = 0,
    this.lastJokeAt,
  });

  final bool onboarded;
  final BraceDay? lastCelebrated;
  final int celebrationCount;
  final int seenRank;
  final Set<String> seenBadges;

  /// Index of the chosen outfit. Null follows the highest rank.
  final int? outfit;

  /// Number of jokes told so far, so that they come in turn.
  final int jokeCount;
  final DateTime? lastJokeAt;

  Prefs copyWith({
    bool? onboarded,
    BraceDay? lastCelebrated,
    int? celebrationCount,
    int? seenRank,
    Set<String>? seenBadges,
    int? outfit,
    int? jokeCount,
    DateTime? lastJokeAt,
  }) => Prefs(
    onboarded: onboarded ?? this.onboarded,
    lastCelebrated: lastCelebrated ?? this.lastCelebrated,
    celebrationCount: celebrationCount ?? this.celebrationCount,
    seenRank: seenRank ?? this.seenRank,
    seenBadges: seenBadges ?? this.seenBadges,
    outfit: outfit ?? this.outfit,
    jokeCount: jokeCount ?? this.jokeCount,
    lastJokeAt: lastJokeAt ?? this.lastJokeAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Prefs &&
      other.onboarded == onboarded &&
      other.lastCelebrated == lastCelebrated &&
      other.celebrationCount == celebrationCount &&
      other.seenRank == seenRank &&
      setEquals(other.seenBadges, seenBadges) &&
      other.outfit == outfit &&
      other.jokeCount == jokeCount &&
      other.lastJokeAt == lastJokeAt;

  @override
  int get hashCode => Object.hash(
    onboarded,
    lastCelebrated,
    celebrationCount,
    seenRank,
    Object.hashAllUnordered(seenBadges),
    outfit,
    jokeCount,
    lastJokeAt,
  );
}

@immutable
class StoredData {
  const StoredData({
    required this.sessions,
    required this.goals,
    required this.prefs,
  });

  /// Ordered by start.
  final List<WearSession> sessions;
  final List<GoalEntry> goals;
  final Prefs prefs;
}

abstract interface class BraceStore {
  Future<StoredData> load();

  /// Inserts or updates, and returns the session with its id.
  Future<WearSession> saveSession(WearSession session);
  Future<void> deleteSession(int id);
  Future<void> saveGoal(GoalEntry entry);
  Future<void> savePrefs(Prefs prefs);
  Future<void> wipe();
  Future<void> close();
}
