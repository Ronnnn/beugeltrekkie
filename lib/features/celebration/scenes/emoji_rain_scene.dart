import 'dart:math';

import 'package:flutter/painting.dart';

import '../party_scene.dart';

/// It rains emoji, and they bounce.
class EmojiRainScene extends PartyScene {
  const EmojiRainScene();

  static const _count = 34;
  static const _cycle = 4.2;
  static const _emoji = [
    '😁', '🦷', '🤩', '😎', '🪥', '😂', '⭐', '🥳', '😜', '🚀', '😆', '💙', //
  ];

  static final _painters = <String, TextPainter>{};

  static TextPainter _painterOf(String emoji) =>
      _painters[emoji] ??= TextPainter(
        text: TextSpan(text: emoji, style: const TextStyle(fontSize: 44)),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  void paint(PartyFrame frame) {
    _rain(frame, behind: true);
    // He bounces along, a little later than the big drops.
    final height = bounceHeight(frame.t % 2.1, 60, gravity: 900);
    frame.knars(
      Offset(frame.width / 2, frame.floor - height),
      squash: height < 4 ? 0.07 : 0,
      angle: sin(frame.t * 2.6) * 0.07,
    );
    _rain(frame, behind: false);
  }

  void _rain(PartyFrame frame, {required bool behind}) {
    for (var i = 0; i < _count; i++) {
      // Only a few in front, so that Knars stays visible.
      if ((i % 4 != 0) != behind) continue;
      final start = chance(i, 1) * _cycle;
      if (frame.t < start) continue;
      final round = (frame.t - start) ~/ _cycle;
      final time = (frame.t - start) % _cycle;
      final ground = frame.floor + (chance(i, 2) - 0.25) * 46;
      final height = bounceHeight(time, ground + 60);
      final drift = (chance(i, 3) - 0.5) * 46 * time;
      final x = frame.width * chance(i + round * _count, 4) + drift;
      final size = 0.62 + chance(i, 5) * 0.6;
      final shrink = 1 - during(time, _cycle - 0.4, _cycle);
      final emoji = _painterOf(_emoji[(i + round * 5) % _emoji.length]);
      frame.canvas
        ..save()
        ..translate(x, ground - height - 20 * size)
        ..rotate(sin(time * 3 + i) * 0.5)
        ..scale(size * shrink);
      emoji.paint(frame.canvas, Offset(-emoji.width / 2, -emoji.height / 2));
      frame.canvas.restore();
    }
  }
}
