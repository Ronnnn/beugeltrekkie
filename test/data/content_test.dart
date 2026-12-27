import 'package:beugeltrekkie/data/content.dart';
import 'package:beugeltrekkie/domain/badges.dart';
import 'package:beugeltrekkie/domain/celebration_plan.dart';
import 'package:beugeltrekkie/domain/ranks.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Content content;

  setUpAll(() async => content = await Content.load(rootBundle));

  test('there is a text for everything the code can ask for', () {
    expect(content.ranks, hasLength(rankThresholds.length));
    for (final badge in Badge.values) {
      expect(content.badge(badge).title, isNotEmpty);
    }
    for (final party in Party.values) {
      expect(content.party(party).titles, isNotEmpty);
      expect(content.party(party).lines, isNotEmpty);
    }
    for (final mood in BubbleMood.values) {
      expect(content.bubbles(mood), isNotEmpty, reason: '$mood');
    }
    expect(content.jokes.length, greaterThanOrEqualTo(40));
    expect(content.launchLines, isNotEmpty);
  });

  test('the verdict follows the score', () {
    expect(content.verdicts(100), content.verdicts(95));
    expect(content.verdicts(94), content.verdicts(80));
    expect(content.verdicts(79), content.verdicts(60));
    expect(content.verdicts(59), content.verdicts(0));
    expect(content.verdicts(95), isNot(content.verdicts(94)));
    expect(content.verdicts(80), isNot(content.verdicts(79)));
    expect(content.verdicts(60), isNot(content.verdicts(59)));
  });
}
