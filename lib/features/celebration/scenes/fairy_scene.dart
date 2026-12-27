import 'dart:math';

import 'package:flutter/painting.dart';

import '../../../app/theme.dart';
import '../../../ui/mascot.dart';
import '../party_scene.dart';

/// The tooth fairy flies over and drops coins and stars.
class FairyScene extends PartyScene {
  const FairyScene();

  static const _dropEvery = 0.1;
  static const _life = 2.6;

  static Offset _fairyAt(PartyFrame frame, double t) {
    // In from the left, then lazy eights over the scene.
    final enter = during(t, 0, 1.2);
    return Offset(
      frame.width * (0.5 + 0.36 * sin(t * 1.25 - pi / 2)) -
          (1 - enter) * frame.width * 0.4,
      frame.floor * (0.24 + 0.09 * sin(t * 2.5)),
    );
  }

  @override
  void paint(PartyFrame frame) {
    final t = frame.t;
    final fairy = _fairyAt(frame, t);
    final next = _fairyAt(frame, t + 0.05);
    final goesRight = next.dx >= fairy.dx;

    for (var i = 0; i < 30; i++) {
      final age = i * 0.035;
      if (t < age) break;
      final at = _fairyAt(frame, t - age) + Offset(0, 18 + age * 46);
      frame.canvas.drawCircle(
        at + Offset(sin(i * 5.1) * 15, cos(i * 3.7) * 13),
        1.4 + 3 * (1 - i / 30),
        Paint()
          ..color = (i.isEven ? AppColors.sun : AppColors.enamel).withValues(
            alpha: (1 - i / 30) * (0.5 + 0.5 * sin(t * 18 + i * 2)),
          ),
      );
    }

    final newest = ((t - 0.7) / _dropEvery).floor();
    final oldest = max(0, newest - (_life / _dropEvery).ceil());
    for (var i = oldest; i <= newest; i++) {
      _drop(frame, i, t - 0.7 - i * _dropEvery);
    }

    final looking = (fairy.dx / frame.width - 0.5) * 0.16;
    frame.knars(
      Offset(frame.width / 2, frame.floor - sin(t * 5).abs() * 12),
      scale: 0.92,
      angle: looking,
      mood: t < 1.2 ? MascotMood.amazed : MascotMood.happy,
    );

    final flutter = 1 + sin(t * 24) * 0.035;
    frame.sprite(
      'sprites/fairy',
      fairy,
      frame.unit * 0.42,
      angle: (goesRight ? 1 : -1) * 0.12,
      scaleX: (goesRight ? 1 : -1) * flutter,
    );
  }

  void _drop(PartyFrame frame, int index, double time) {
    if (time < 0 || time > _life) return;
    final from = _fairyAt(frame, 0.7 + index * _dropEvery);
    final ground = frame.floor + 10 + chance(index, 1) * 26;
    final height = bounceHeight(time, ground - from.dy - 30, gravity: 1100);
    final isCoin = index % 3 != 0;
    frame.sprite(
      isCoin ? 'sprites/coin' : 'sprites/star',
      Offset(from.dx + (chance(index) - 0.5) * 70 * time, ground - height - 14),
      26 + chance(index, 2) * 10,
      // Coins spin around their own axis while they fall.
      scaleX: isCoin ? cos(time * 9 + index) : 1,
      angle: isCoin ? 0 : time * 3,
      opacity: 1 - during(time, _life - 0.4, _life),
    );
  }
}
