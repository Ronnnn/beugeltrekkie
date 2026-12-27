import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import '../../../app/theme.dart';
import '../party_scene.dart';

/// A disco ball comes down and Knars takes the dance floor.
class DiscoScene extends PartyScene {
  const DiscoScene();

  static const _colors = [
    AppColors.coral,
    AppColors.sun,
    AppColors.mint,
    AppColors.violet,
  ];

  @override
  List<Color> get sky => const [Color(0xFF0B1230), Color(0xFF33206B)];

  @override
  void paint(PartyFrame frame) {
    final t = frame.t;
    final drop = during(t, 0, 1.1, Curves.bounceOut);
    final ball = Offset(frame.width / 2, -80 + drop * (80 + frame.floor * 0.2));

    frame.aboveGround(() => _beams(frame, ball, during(t, 0.9, 1.5)));
    _floor(frame);

    frame.canvas.drawLine(
      Offset(ball.dx, 0),
      ball,
      Paint()
        ..color = AppColors.wire
        ..strokeWidth = 3,
    );
    frame.sprite('sprites/discoball', ball, 96, angle: sin(t * 1.4) * 0.09);

    // Two moves per second, a turn on every eighth beat.
    final beat = t * 2;
    final hop = sin(beat * pi).abs();
    final sideways = sin(beat * pi / 2) * frame.unit * 0.13;
    final feet = Offset(frame.width / 2 + sideways, frame.floor - hop * 20);
    frame.knars(
      feet,
      angle: sin(beat * pi / 2) * 0.2,
      squash: hop < 0.2 ? 0.07 : -0.03,
      mirrored: beat ~/ 8 % 2 == 1,
    );
    for (final side in [-1, 1]) {
      final smallHop = sin((beat + 0.5) * pi).abs();
      frame.sprite(
        side < 0 ? 'sprites/tooth' : 'sprites/smiley',
        Offset(
          frame.width / 2 + side * frame.unit * 0.39,
          frame.floor - 26 - smallHop * 26,
        ),
        52,
        angle: -side * sin(beat * pi / 2) * 0.35,
      );
    }
  }

  void _beams(PartyFrame frame, Offset from, double power) {
    if (power <= 0) return;
    for (var i = 0; i < 8; i++) {
      final angle = frame.t * 0.7 + i * pi / 4;
      final length = frame.height;
      final color = _colors[i % _colors.length];
      frame.canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..lineTo(
            from.dx + cos(angle - 0.1) * length,
            from.dy + sin(angle - 0.1) * length,
          )
          ..lineTo(
            from.dx + cos(angle + 0.1) * length,
            from.dy + sin(angle + 0.1) * length,
          )
          ..close(),
        Paint()..color = color.withValues(alpha: 0.2 * power),
      );
    }
    // Reflections that wander over the walls.
    for (var i = 0; i < 26; i++) {
      final angle = frame.t * 0.5 + i * 2.4;
      final radius = 70 + chance(i) * frame.height * 0.6;
      frame.canvas.drawCircle(
        from + Offset(cos(angle) * radius, sin(angle).abs() * radius),
        3 + chance(i, 1) * 5,
        Paint()
          ..color = _colors[i % 4].withValues(
            alpha: power * (0.25 + 0.35 * sin(frame.t * 5 + i).abs()),
          ),
      );
    }
  }

  /// Tiles in perspective that light up on the beat.
  void _floor(PartyFrame frame) {
    const rows = 2;
    final top = frame.floor - 30;
    double line(int row) => top + 24.0 * row + 4 * row * row;
    frame.canvas.drawRect(
      Rect.fromLTRB(0, top, frame.width, line(rows)),
      Paint()..color = sky.first,
    );
    const columns = 8;
    final step = (frame.t * 2).floor();
    for (var row = 0; row < rows; row++) {
      final y0 = line(row);
      final y1 = line(row + 1);
      double x(int column, double y) =>
          frame.width / 2 +
          (column - columns / 2) * frame.width * (0.13 + (y - top) * 0.0012);
      for (var column = 0; column < columns; column++) {
        final lit = chance(row * 31 + column * 7, step) > 0.45;
        frame.canvas.drawPath(
          Path()
            ..moveTo(x(column, y0) + 1.5, y0 + 1.5)
            ..lineTo(x(column + 1, y0) - 1.5, y0 + 1.5)
            ..lineTo(x(column + 1, y1) - 1.5, y1 - 1.5)
            ..lineTo(x(column, y1) + 1.5, y1 - 1.5)
            ..close(),
          Paint()
            ..color = _colors[(row + column + step) % 4].withValues(
              alpha: lit ? 0.85 : 0.22,
            ),
        );
      }
    }
  }
}
