import '../../data/content.dart';
import '../../domain/today_status.dart';

/// Less than this left, and it is time to hurry.
const _close = Duration(minutes: 90);

/// What the mascot has to say while the brace is out.
BubbleMood bubbleMoodFor(TodayStatus today) {
  if (today.since == null) return BubbleMood.welcome;
  if (isEvening(today)) return BubbleMood.evening;
  if (today.countsForTomorrow) return BubbleMood.out;
  if (today.isReached) return BubbleMood.reached;
  final latestStart = today.latestStart;
  if (latestStart == null) return BubbleMood.unreachable;
  return latestStart.difference(today.now) <= _close
      ? BubbleMood.hurry
      : BubbleMood.out;
}

/// The brace is in for the night, so the mascot sleeps too.
bool isAsleep(TodayStatus today) =>
    today.isWearing && (today.countsForTomorrow || today.now.hour < 6);

/// Bedtime may be near, but the night has not begun yet.
bool isEvening(TodayStatus today) => today.mayBeBedtime && today.now.hour >= 19;
