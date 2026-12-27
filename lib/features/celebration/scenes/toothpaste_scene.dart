import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import '../../../app/theme.dart';
import '../party_scene.dart';

/// A tube squirts a rainbow and Knars surfs along on the tip.
class ToothpasteScene extends PartyScene {
  const ToothpasteScene();

  static const _stripes = [
    AppColors.coral,
    Color(0xFFFF9A4D),
    AppColors.sun,
    AppColors.mint,
    Color(0xFF5BB8FF),
    AppColors.violet,
  ];
  static const _squirt = 0.7;
  static const _landed = 2.5;

  @override
  void paint(PartyFrame frame) {
    final t = frame.t;
    final thickness = frame.unit * 0.032;
    final tube = Offset(frame.width * 0.15, frame.floor - frame.unit * 0.14);
    final nozzle = tube + Offset(frame.unit * 0.12, -frame.unit * 0.17);
    final landing = Offset(frame.width * 0.93, frame.floor - 4);

    Path arc(double shift) => Path()
      ..moveTo(nozzle.dx + shift * 0.55, nozzle.dy + shift * 0.4)
      ..cubicTo(
        frame.width * 0.3 + shift * 0.5,
        frame.floor * 0.16 + shift,
        frame.width * 0.86 - shift * 0.6,
        frame.floor * 0.1 + shift,
        landing.dx - shift,
        landing.dy + 10,
      );

    final grow = during(t, _squirt, _landed, Curves.easeInOutSine);
    if (grow > 0) {
      for (final (index, color) in _stripes.indexed) {
        final metric = arc(index * thickness).computeMetrics().first;
        frame.canvas.drawPath(
          metric.extractPath(0, metric.length * grow),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = thickness + 1.5
            ..strokeCap = StrokeCap.round
            ..color = color,
        );
      }
    }

    // The tube takes a breath, squeezes, and stays a bit wobbly.
    final squeeze = t < _squirt
        ? -0.12 * during(t, 0.25, _squirt)
        : t < _landed
        ? 0.12 + sin(t * 32) * 0.025
        : sin(t * 5) * 0.03;
    frame.canvas
      ..save()
      ..translate(tube.dx, tube.dy)
      ..rotate(0.5)
      ..scale(1 - squeeze, 1 + squeeze * 0.6);
    frame.sprite('sprites/tube', Offset.zero, frame.unit * 0.42);
    frame.canvas.restore();

    _sparkles(frame, during(t, _landed, _landed + 0.6));

    if (grow <= 0) {
      final hop = sin(t * 9).abs();
      frame.knars(
        Offset(frame.width * 0.62, frame.floor - hop * 12),
        scale: 0.84,
      );
      return;
    }
    if (t < _landed) {
      final metric = arc(-thickness * 0.6).computeMetrics().first;
      final tip = metric.getTangentForOffset(metric.length * grow)!;
      frame.knars(
        // Stays on the screen, also where the rainbow almost leaves it.
        Offset(
          min(tip.position.dx, frame.width - frame.unit * 0.2),
          tip.position.dy,
        ),
        scale: 0.8,
        angle: (-tip.angle).clamp(-0.7, 0.9),
      );
    } else {
      final height = bounceHeight(t - _landed, 26, gravity: 700);
      final dance = during(t, _landed + 1.2, _landed + 1.8);
      frame.knars(
        Offset(
          landing.dx -
              frame.width *
                  0.38 *
                  during(t, _landed, _landed + 0.7, Curves.easeOut),
          frame.floor - height - sin(t * 6).abs() * 26 * dance,
        ),
        scale: 0.94,
        angle: sin(t * 3) * 0.1 * dance,
      );
    }
  }

  void _sparkles(PartyFrame frame, double power) {
    if (power <= 0) return;
    for (var i = 0; i < 16; i++) {
      final pulse = max(0.0, sin(frame.t * 2.6 + i * 1.7));
      frame.sprite(
        'sprites/star',
        Offset(
          frame.width * (0.08 + 0.84 * chance(i)),
          frame.floor * (0.05 + 0.75 * chance(i, 1)),
        ),
        (12 + 16 * chance(i, 2)) * pulse * power,
        angle: frame.t + i,
      );
    }
  }
}
