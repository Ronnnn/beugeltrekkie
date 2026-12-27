import 'package:beugeltrekkie/domain/joke_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/builders.dart';

void main() {
  test('one joke per hour', () {
    final last = at('2026-06-10 12:00');
    expect(JokeRules.mayTell(null, last), isTrue);
    expect(JokeRules.mayTell(last, at('2026-06-10 12:59')), isFalse);
    expect(JokeRules.mayTell(last, at('2026-06-10 13:00')), isTrue);
  });

  test('does not go silent when the clock was set back', () {
    expect(
      JokeRules.mayTell(at('2026-06-10 12:00'), at('2026-06-09 12:00')),
      isTrue,
    );
  });
}
