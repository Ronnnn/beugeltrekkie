import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/generated/l10n.dart';

/// A score as a tooth that fills up with fresh mint.
class ScoreTooth extends StatelessWidget {
  const ScoreTooth({super.key, required this.score, required this.label});

  final int? score;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: ${score == null ? L10n.of(context).scoresNone : '$score%'}',
    excludeSemantics: true,
    child: TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: (score ?? 0).toDouble()),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Column(
        children: [
          SizedBox(
            width: 118,
            height: 124,
            child: CustomPaint(
              painter: _ToothPainter(value / 100),
              child: Align(
                alignment: const Alignment(0, -0.28),
                child: MediaQuery.withNoTextScaling(
                  child: Text(
                    score == null ? '?' : '${value.floor()}%',
                    style: AppText.number(
                      30,
                      // Dark on mint, light on the empty tooth.
                      color: value >= 66 ? AppColors.ink : AppColors.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.body(14, color: AppColors.textDim),
          ),
        ],
      ),
    ),
  );
}

class _ToothPainter extends CustomPainter {
  const _ToothPainter(this.fill);

  /// 0 is empty, 1 is full.
  final double fill;

  /// Outline of the mascot's body on a grid of 134 by 158.
  static final _outline = Path()
    ..moveTo(7, 48)
    ..cubicTo(2, 16, 27, 1, 46, 9)
    ..cubicTo(59, 14, 75, 14, 88, 9)
    ..cubicTo(107, 1, 132, 16, 127, 48)
    ..cubicTo(124, 73, 117, 84, 115, 106)
    ..cubicTo(113, 128, 110, 152, 96, 152)
    ..cubicTo(83, 152, 86, 124, 67, 124)
    ..cubicTo(48, 124, 51, 152, 38, 152)
    ..cubicTo(24, 152, 21, 128, 19, 106)
    ..cubicTo(17, 84, 10, 73, 7, 48)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 134, size.height / 158)
      ..drawPath(_outline, Paint()..color = AppColors.space)
      ..save()
      ..clipPath(_outline);
    if (fill > 0) {
      final level = 156 - 154 * fill;
      for (final (shift, color) in [
        (-5.0, AppColors.mint.withValues(alpha: 0.45)),
        (0.0, AppColors.mint),
      ]) {
        final wave = Path()..moveTo(0, 158);
        for (var x = 0.0; x <= 134; x += 3) {
          wave.lineTo(
            x,
            level + shift + 3.5 * sin(x / 134 * 2 * pi * 1.5 + shift),
          );
        }
        wave
          ..lineTo(134, 158)
          ..close();
        canvas.drawPath(wave, Paint()..color = color);
      }
    }
    canvas
      ..restore()
      ..drawPath(
        _outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.enamel,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ToothPainter old) => old.fill != fill;
}
