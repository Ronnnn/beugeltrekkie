/// Jokes stay funny when there are not too many of them.
abstract final class JokeRules {
  static const pause = Duration(hours: 1);

  /// Whether a START at [now] may come with a joke.
  static bool mayTell(DateTime? lastJokeAt, DateTime now) {
    if (lastJokeAt == null) return true;
    final since = now.difference(lastJokeAt);
    return since.isNegative || since >= pause;
  }
}
