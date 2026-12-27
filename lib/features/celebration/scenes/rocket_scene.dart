import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import '../../../app/theme.dart';
import '../party_scene.dart';

/// Knars rides a toothbrush rocket past stars and planets.
class RocketScene extends PartyScene {
  const RocketScene();

  @override
  void paint(PartyFrame frame) {
    final t = frame.t;
    _speedLines(frame);
    _passing(frame, 'scene/planet', 0.8, 0.17, 150, 6.5);
    _passing(frame, 'scene/moon', 3.6, 0.42, 84, 6.5);

    // In from below, then cruising up and down in the middle.
    final enter = during(t, 0, 1.4, Curves.easeOutBack);
    final width = frame.unit * 0.76;
    final cruise = during(t, 0.9, 1.8);
    final center = Offset(
      -width +
          (frame.width * 0.57 + width) * enter +
          sin(t * 1.3) * 18 * cruise,
      frame.floor * 0.98 -
          frame.floor * 0.36 * enter +
          sin(t * 2.1) * 20 * cruise,
    );
    final angle = -0.32 * (1 - during(t, 0.4, 1.5)) + sin(t * 2.1 + 1.2) * 0.07;

    _foam(frame, center, width);
    frame.canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle);
    frame.sprite('sprites/brushrocket', Offset.zero, width);
    // The seat is just behind the bristles.
    frame.knars(
      Offset(-width * 0.02, -width * 0.02 + sin(t * 9) * 1.5),
      scale: 0.76,
      angle: 0.06,
    );
    frame.canvas.restore();
  }

  void _speedLines(PartyFrame frame) {
    for (var i = 0; i < 26; i++) {
      final speed = 260 + chance(i) * 620;
      final span = frame.width + 160;
      final x = span - (frame.t * speed + chance(i, 1) * span) % span - 80;
      final y = chance(i, 2) * (frame.floor - 30);
      frame.canvas.drawLine(
        Offset(x, y),
        Offset(x + speed * 0.07, y),
        Paint()
          ..color = AppColors.enamel.withValues(
            alpha: 0.12 + chance(i, 3) * 0.4,
          )
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _passing(
    PartyFrame frame,
    String name,
    double start,
    double height,
    double width,
    double cycle,
  ) {
    if (frame.t < start) return;
    final way = (frame.t - start) % cycle / 4;
    if (way > 1) return;
    frame.sprite(
      name,
      Offset(
        frame.width + width - (frame.width + 2 * width) * way,
        frame.floor * height * 1.6,
      ),
      width,
    );
  }

  /// Bubbles of toothpaste foam from the exhaust.
  void _foam(PartyFrame frame, Offset rocket, double width) {
    const colors = [AppColors.enamel, AppColors.mint, AppColors.wire];
    for (var i = 0; i < 46; i++) {
      final life = (frame.t * 1.15 + i / 46) % 1;
      final at =
          rocket +
          Offset(
            -width * 0.46 - life * frame.width * 0.5,
            width * 0.03 +
                (chance(i) - 0.5) * 70 * life +
                sin(i + life * 9) * 6,
          );
      frame.canvas.drawCircle(
        at,
        6 + 20 * life * (0.5 + chance(i, 1)),
        Paint()..color = colors[i % 3].withValues(alpha: 0.75 * (1 - life)),
      );
    }
  }
}
