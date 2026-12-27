import 'package:beugeltrekkie/domain/ranks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts at the first rank', () {
    final p = RankProgress.forPoints(0);
    expect(p.index, 0);
    expect(p.pointsToNext, 250);
    expect(p.fraction, 0);
    expect(p.isMax, isFalse);
  });

  test('goes up exactly at the threshold', () {
    expect(RankProgress.forPoints(249).index, 0);
    expect(RankProgress.forPoints(250).index, 1);
    expect(RankProgress.forPoints(500).fraction, 0.5);
  });

  test('stops at the highest rank', () {
    final p = RankProgress.forPoints(99999);
    expect(p.index, rankThresholds.length - 1);
    expect(p.isMax, isTrue);
    expect(p.pointsToNext, 0);
    expect(p.fraction, 1);
  });

  test('has ten ranks that keep climbing', () {
    expect(rankThresholds, hasLength(10));
    expect([...rankThresholds]..sort(), rankThresholds);
  });
}
