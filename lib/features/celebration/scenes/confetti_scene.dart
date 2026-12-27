import 'dart:math';

import 'package:flutter/painting.dart';

import '../../../app/theme.dart';
import '../party_scene.dart';

/// Two cannons fire teeth, brackets, stars and paper from the corners.
class ConfettiScene extends PartyScene {
  const ConfettiScene();

  static const _count = 130;
  static const _cycle = 3.6;
  static const _sprites = ['tooth', 'bracket', 'star', 'smiley', 'coin'];
  static const _paper = [
    AppColors.mint,
    AppColors.sun,
    AppColors.coral,
    AppColors.violet,
    AppColors.enamel,
  ];

  @override
  void paint(PartyFrame frame) {
    final hop = sin(frame.t * 7).abs();
    frame.aboveGround(() => _confetti(frame, behind: true));
    frame.knars(
      Offset(frame.width / 2, frame.floor - hop * 34),
      squash: hop < 0.15 ? 0.06 : -0.03,
      angle: sin(frame.t * 3.5) * 0.08,
    );
    frame.aboveGround(() => _confetti(frame, behind: false));
  }

  void _confetti(PartyFrame frame, {required bool behind}) {
    for (var i = behind ? 0 : 1; i < _count; i += 2) {
      final shot = (i % 6) * 0.6 + chance(i, 9) * 0.3;
      if (frame.t < shot) continue;
      final time = (frame.t - shot) % _cycle;
      final fromLeft = i % 4 < 2;
      final angle = (fromLeft ? -1.12 : -pi + 1.12) + (chance(i) - 0.5) * 0.75;
      final speed = frame.height * (1.15 + chance(i, 1) * 0.75);
      // Air slows the paper down, gravity does the rest.
      final travelled = (1 - exp(-1.7 * time)) / 1.7;
      final at = Offset(
        (fromLeft ? -10 : frame.width + 10) +
            cos(angle) * speed * travelled * 0.62,
        frame.height * 0.72 +
            sin(angle) * speed * travelled +
            frame.height * 0.13 * time * time,
      );
      final spin = time * (2 + chance(i, 2) * 5) + i;
      final fade = during(time, _cycle, _cycle - 0.5);
      if (i % 5 < 2) {
        final size = 20 + chance(i, 3) * 20;
        frame.sprite(
          'sprites/${_sprites[i ~/ 5 % _sprites.length]}',
          at,
          size,
          angle: spin * 0.6,
          opacity: fade,
        );
      } else {
        frame.canvas
          ..save()
          ..translate(at.dx, at.dy)
          ..rotate(spin)
          ..scale(1, cos(spin * 1.7))
          ..drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-5, -8, 10, 16),
              const Radius.circular(2),
            ),
            Paint()
              ..color = _paper[i ~/ 5 % _paper.length].withValues(alpha: fade),
          )
          ..restore();
      }
    }
  }
}
