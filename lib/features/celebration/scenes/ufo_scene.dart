import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import '../../../app/theme.dart';
import '../../../ui/mascot.dart';
import '../party_scene.dart';

/// A UFO beams up the sugar monster and takes it far away.
class UfoScene extends PartyScene {
  const UfoScene();

  static const _arrives = 1.5;
  static const _beamOn = 1.7;
  static const _lifted = 3.7;
  static const _leaves = 4.2;

  @override
  void paint(PartyFrame frame) {
    final t = frame.t;
    final width = frame.unit * 0.56;
    final hover = Offset(frame.width * 0.68, frame.floor * 0.24);

    final arrive = during(t, 0.2, _arrives, Curves.easeOutBack);
    final leave = during(t, _leaves, _leaves + 0.9, Curves.easeInBack);
    final ufo = Offset(
      -width + (hover.dx + width) * arrive + leave * frame.width,
      hover.dy + sin(t * 3) * 7 - leave * frame.floor * 0.5,
    );
    final tilt = (1 - arrive) * 0.35 + sin(t * 3.4) * 0.05 - leave * 0.5;

    final beam =
        during(t, _beamOn, _beamOn + 0.25) - during(t, _lifted, _lifted + 0.25);
    final lift = during(t, _beamOn + 0.35, _lifted, Curves.easeInQuad);

    if (beam > 0) {
      final ground = frame.floor + 8;
      final flicker = 0.42 + 0.1 * sin(t * 30);
      frame.canvas.drawPath(
        Path()
          ..moveTo(ufo.dx - width * 0.14, ufo.dy + width * 0.2)
          ..lineTo(ufo.dx + width * 0.14, ufo.dy + width * 0.2)
          ..lineTo(ufo.dx + width * 0.42, ground)
          ..quadraticBezierTo(
            ufo.dx,
            ground + 26,
            ufo.dx - width * 0.42,
            ground,
          )
          ..close(),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.sun.withValues(alpha: beam * (flicker + 0.3)),
              AppColors.sun.withValues(alpha: beam * flicker * 0.5),
            ],
          ).createShader(Rect.fromLTRB(0, ufo.dy, frame.width, ground)),
      );
    }

    if (lift < 1) {
      final start = Offset(hover.dx, frame.floor - width * 0.36);
      final panic = lift > 0 ? 1.0 : during(t, _arrives, _beamOn);
      final at = Offset.lerp(start, ufo + Offset(0, width * 0.14), lift)!;
      frame.sprite(
        'sprites/sugarmonster',
        at + Offset(sin(t * 34) * 3 * panic, 0),
        max(4, width * 0.72 * (1 - lift * 0.86)),
        angle: lift * 5 + sin(t * 26) * 0.05 * panic,
      );
    }

    frame.sprite('sprites/ufo', ufo, width, angle: tilt);

    final free = t > _leaves + 0.5;
    if (free) _stars(frame, t - _leaves - 0.5);
    final hop = free ? sin(t * 6.5).abs() : 0.0;
    frame.knars(
      Offset(
        frame.width *
            (0.27 +
                0.23 *
                    during(t, _leaves + 0.5, _leaves + 1.3, Curves.easeInOut)),
        frame.floor - hop * 30,
      ),
      scale: 0.86,
      angle: free ? sin(t * 3.2) * 0.1 : -0.03,
      mood: free
          ? MascotMood.happy
          : t > _beamOn
          ? MascotMood.amazed
          : MascotMood.awake,
    );
  }

  /// Glitter that keeps coming down once the monster is gone.
  void _stars(PartyFrame frame, double time) {
    for (var i = 0; i < 26; i++) {
      final start = chance(i) * 2.6;
      if (time < start) continue;
      final fall = (time - start) % 2.6 / 2.6;
      frame.sprite(
        i % 3 == 0 ? 'sprites/tooth_plain' : 'sprites/star',
        Offset(
          frame.width * chance(i, 1) + sin(time * 2 + i) * 14,
          -30 + (frame.floor + 70) * fall,
        ),
        16 + chance(i, 2) * 18,
        angle: time * 2 + i,
        opacity: 1 - during(fall, 0.8, 1),
      );
    }
  }
}
