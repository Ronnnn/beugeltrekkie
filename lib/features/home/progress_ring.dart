import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../ui/art.dart';

/// Progress of the day as an archwire with one bracket for every hour.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.goal,
    required this.size,
    required this.child,
    required this.semanticsLabel,
  });

  final double progress;
  final Duration goal;
  final double size;
  final Widget child;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticsLabel,
    child: SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: progress),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => CustomPaint(
          painter: _RingPainter(progress: value, goal: goal),
          child: child,
        ),
        child: Center(child: child),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.goal});

  final double progress;
  final Duration goal;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 14;
    final circle = Rect.fromCircle(center: center, radius: radius);
    final reached = progress >= 1;
    final color = reached ? AppColors.sun : AppColors.mint;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = AppColors.line,
    );
    if (progress > 0) {
      canvas.drawArc(
        circle,
        -pi / 2,
        2 * pi * progress,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 11
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }

    final hours = goal.inMinutes / 60;
    for (var hour = 1; hour <= hours; hour++) {
      final share = hour / hours;
      _bracket(
        canvas,
        center + Offset.fromDirection(-pi / 2 + 2 * pi * share, radius),
        angle: 2 * pi * share,
        color: progress >= share ? color : AppColors.cardRaised,
        border: progress >= share ? AppColors.ink : AppColors.line,
      );
    }
  }

  static void _bracket(
    Canvas canvas,
    Offset at, {
    required double angle,
    required Color color,
    required Color border,
  }) {
    final shape = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 15, height: 19),
      const Radius.circular(5),
    );
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle)
      ..drawRRect(shape, Paint()..color = color)
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = border,
      )
      ..drawLine(
        const Offset(-7, 0),
        const Offset(7, 0),
        Paint()
          ..strokeWidth = 3
          ..color = border,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.goal != goal;
}

/// A chip with a small drawing, such as the streak or the points.
class ArtChip extends StatelessWidget {
  const ArtChip({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticsLabel,
  });

  final String icon;
  final String label;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticsLabel,
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgArt(icon, width: 26),
          const SizedBox(width: 6),
          Text(label, style: AppText.number(18)),
        ],
      ),
    ),
  );
}
