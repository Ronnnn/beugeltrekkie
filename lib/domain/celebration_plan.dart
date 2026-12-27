import 'brace_day.dart';
import 'brace_report.dart';

/// The full-screen parties, in the order in which they are shown. The names
/// double as keys in `assets/content/celebrations.json`.
enum Party {
  confetti,
  rocket,
  disco,
  fireworks,
  emojiRain,
  ufo,
  toothpaste,
  fairy,
}

/// Takes turns, so no party returns before all others have been seen.
Party partyFor(int celebrationCount) =>
    Party.values[celebrationCount % Party.values.length];

/// The day that deserves a party now, or null.
///
/// Yesterday is included because the goal may have been reached while the app
/// was closed, or while the night had already begun.
BraceDay? dayToCelebrate(BraceReport report, {BraceDay? lastCelebrated}) {
  for (final result in report.lastDays(2).reversed) {
    if (lastCelebrated != null && !result.day.isAfter(lastCelebrated)) break;
    if (result.isReached) return result.day;
  }
  return null;
}
