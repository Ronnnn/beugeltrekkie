import 'package:meta/meta.dart';

/// Points needed for each rank. A good day is worth 100 to 200 points, so the
/// first steps come quickly and the last one takes more than half a year.
const rankThresholds = [
  0,
  250,
  750,
  1500,
  3000,
  5000,
  8000,
  13000,
  20000,
  30000,
];

@immutable
class RankProgress {
  const RankProgress._(this.index, this.points);

  factory RankProgress.forPoints(int points) => RankProgress._(
    rankThresholds.lastIndexWhere((threshold) => points >= threshold),
    points,
  );

  /// Zero-based position in [rankThresholds].
  final int index;
  final int points;

  bool get isMax => index == rankThresholds.length - 1;

  int get pointsToNext => isMax ? 0 : rankThresholds[index + 1] - points;

  /// How far along the way to the next rank, from 0 to 1.
  double get fraction {
    if (isMax) return 1;
    final from = rankThresholds[index];
    return (points - from) / (rankThresholds[index + 1] - from);
  }
}
