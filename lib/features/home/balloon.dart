import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';

import '../../data/content.dart';
import '../../state/app_controller.dart';

/// Something the mascot says once, right after a button was pressed.
@immutable
sealed class Balloon {
  const Balloon();
}

class JokeBalloon extends Balloon {
  const JokeBalloon(this.joke, {this.revealed = false});

  final Joke joke;

  /// Whether the punchline has been given away.
  final bool revealed;
}

class GoodNightBalloon extends Balloon {
  const GoodNightBalloon(this.text);
  final String text;
}

/// Lives outside the home screen, so that a joke survives a look at the
/// scores.
final balloonProvider = NotifierProvider<BalloonController, Balloon?>(
  BalloonController.new,
);

class BalloonController extends Notifier<Balloon?> {
  static const _patience = Duration(seconds: 30);
  static const _readingTime = Duration(seconds: 8);

  Timer? _timer;

  @override
  Balloon? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  /// A joke after START, unless there was one less than an hour ago.
  Future<void> tellJoke() async {
    clear();
    final number = await ref.read(appControllerProvider.notifier).takeJoke();
    // STOP may have been pressed in the meantime.
    final active = ref.read(appControllerProvider).value?.active;
    if (number == null || active == null) return;
    final jokes = ref.read(contentProvider).jokes;
    state = JokeBalloon(jokes[number % jokes.length]);
    _timer = Timer(_patience, tap);
  }

  void sayGoodNight() {
    clear();
    final lines = ref.read(contentProvider).bubbles(BubbleMood.night);
    state = GoodNightBalloon(lines[Random().nextInt(lines.length)]);
    _timer = Timer(_readingTime, clear);
  }

  /// First the punchline, then the balloon goes away.
  void tap() {
    if (state case JokeBalloon(:final joke, revealed: false)) {
      _timer?.cancel();
      state = JokeBalloon(joke, revealed: true);
      _timer = Timer(_readingTime, clear);
    } else {
      clear();
    }
  }

  void clear() {
    _timer?.cancel();
    state = null;
  }
}
