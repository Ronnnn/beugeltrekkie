import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import 'motion.dart';

/// Night sky with a handful of softly twinkling stars.
class SpaceBackground extends StatefulWidget {
  const SpaceBackground({super.key, required this.child});

  final Widget child;

  @override
  State<SpaceBackground> createState() => _SpaceBackgroundState();
}

class _SpaceBackgroundState extends State<SpaceBackground>
    with SingleTickerProviderStateMixin, AmbientMotion {
  @override
  Duration get ambientDuration => const Duration(seconds: 8);

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.space, Color(0xFF1A2A73)],
      ),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: _Stars(ambient))),
        widget.child,
      ],
    ),
  );
}

class _Stars extends CustomPainter {
  _Stars(this.time) : super(repaint: time);

  final Animation<double> time;

  static final _stars = () {
    final random = Random(7);
    const colors = [AppColors.enamel, Color(0xFFFFE9A8), Color(0xFF8FA0D6)];
    return [
      for (var i = 0; i < 34; i++)
        (
          x: random.nextDouble(),
          y: random.nextDouble(),
          radius: 0.7 + random.nextDouble() * 1.1,
          phase: random.nextDouble(),
          color: colors[random.nextInt(3)],
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final star in _stars) {
      final glow = 0.5 + 0.5 * sin((time.value * 2 + star.phase) * 2 * pi);
      paint.color = star.color.withValues(alpha: 0.35 + 0.65 * glow);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Stars old) => false;
}
