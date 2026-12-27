import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Progress to the next rank as a stripe of toothpaste.
class ToothpasteBar extends StatelessWidget {
  const ToothpasteBar({super.key, required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: fraction),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => CustomPaint(
        size: const Size(double.infinity, 26),
        painter: _PastePainter(value),
      ),
    ),
  );
}

class _PastePainter extends CustomPainter {
  const _PastePainter(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.height / 2;
    canvas
      ..clipRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      )
      ..drawRect(Offset.zero & size, Paint()..color = AppColors.space);
    if (fraction <= 0) return;

    final end = max(size.width * fraction, size.height);
    canvas.clipRRect(
      RRect.fromLTRBR(0, 0, end, size.height, Radius.circular(radius)),
    );
    const stripes = [AppColors.mint, AppColors.enamel, AppColors.coral];
    final thickness = size.height / stripes.length;
    for (final (index, color) in stripes.indexed) {
      final path = Path();
      double y(double x) => thickness * (index + 0.5) + 2 * sin(x / 13);
      path.moveTo(-4, y(-4));
      for (var x = 0.0; x <= end + 4; x += 4) {
        path.lineTo(x, y(x));
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = thickness + 4.5
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_PastePainter old) => old.fraction != fraction;
}
