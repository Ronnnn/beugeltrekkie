import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import '../../../app/theme.dart';
import '../../../ui/mascot.dart';
import '../party_scene.dart';

/// Fireworks that burst into teeth and smileys.
class FireworksScene extends PartyScene {
  const FireworksScene();

  static const _interval = 0.62;
  static const _rise = 0.75;
  static const _burn = 1.7;
  static const _sprites = ['tooth', 'smiley', 'star', 'bracket'];
  static const _colors = [
    AppColors.sun,
    AppColors.mint,
    AppColors.coral,
    AppColors.violet,
  ];

  @override
  List<Color> get sky => const [Color(0xFF0A1130), AppColors.spaceLight];

  @override
  void paint(PartyFrame frame) {
    final newest = (frame.t / _interval).floor();
    for (var i = max(0, newest - 4); i <= newest; i++) {
      _rocket(frame, i, frame.t - i * _interval);
    }
    // Amazed at every bang, delighted in between.
    final sinceBang = (frame.t - _rise) % (_interval * 2);
    frame.knars(
      Offset(frame.width / 2, frame.floor + 6),
      scale: 0.9,
      mood: frame.t > _rise && sinceBang < 0.35
          ? MascotMood.amazed
          : MascotMood.happy,
    );
  }

  void _rocket(PartyFrame frame, int index, double time) {
    if (time > _rise + _burn) return;
    final color = _colors[index % 4];
    final target = Offset(
      frame.width * (0.16 + 0.68 * chance(index)),
      frame.floor * (0.12 + 0.38 * chance(index, 1)),
    );
    if (time < _rise) {
      final up = Curves.easeOutQuad.transform(time / _rise);
      final from = Offset(
        frame.width / 2 + (index.isEven ? -60 : 60),
        frame.floor,
      );
      final at = Offset.lerp(from, target, up)!;
      final tail = Offset.lerp(from, target, max(0, up - 0.12))!;
      frame.canvas.drawLine(
        tail,
        at,
        Paint()
          ..color = color
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
      return;
    }

    final life = (time - _rise) / _burn;
    final spread = Curves.easeOutCubic.transform(life);
    final fade = 1 - during(life, 0.55, 1);
    final radius = frame.unit * (0.34 + 0.14 * chance(index, 2)) * spread;
    final sink = Offset(0, 46 * life * life);

    if (life < 0.12) {
      frame.canvas.drawCircle(
        target,
        14 + 60 * life / 0.12,
        Paint()..color = color.withValues(alpha: 0.55 * (1 - life / 0.12)),
      );
    }
    for (var i = 0; i < 28; i++) {
      final angle = i / 28 * 2 * pi;
      final reach = i.isEven ? 1.0 : 0.66;
      final at = target + sink + Offset.fromDirection(angle, radius * reach);
      final twinkle = 0.6 + 0.4 * sin(frame.t * 22 + i);
      frame.canvas.drawLine(
        at,
        at - Offset.fromDirection(angle, 9 * (1 - life)),
        Paint()
          ..color = _colors[(index + (i.isEven ? 0 : 1)) % 4].withValues(
            alpha: fade * twinkle,
          )
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
    }
    for (var i = 0; i < 8; i++) {
      final angle = i / 8 * 2 * pi + index;
      frame.sprite(
        'sprites/${_sprites[index % 4]}',
        target + sink + Offset.fromDirection(angle, radius * 0.84),
        34 * min(1, spread * 1.6),
        angle: angle + time * 2,
        opacity: fade,
      );
    }
  }
}
