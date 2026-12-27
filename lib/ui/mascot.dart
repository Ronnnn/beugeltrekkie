import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'motion.dart';

enum MascotMood { awake, happy, asleep, amazed }

/// The drawings that belong to each rank, in the order of `ranks.json`.
const mascotOutfits = [
  null,
  'propeller',
  'starglasses',
  'headphones',
  'cape',
  'antennae',
  'wizard',
  'helmet',
  'crown',
  'golden',
];

/// Knars, built from separate SVG layers so that every part can move.
///
/// When [wearing] changes the brace flies in or out of his mouth.
class Mascot extends ConsumerStatefulWidget {
  const Mascot({
    super.key,
    required this.wearing,
    this.mood = MascotMood.awake,
    this.outfit = 0,
    this.size = 220,
  });

  final bool wearing;
  final MascotMood mood;
  final int outfit;
  final double size;

  @override
  ConsumerState<Mascot> createState() => _MascotState();
}

class _MascotState extends ConsumerState<Mascot>
    with TickerProviderStateMixin, AmbientMotion {
  late final AnimationController _brace = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
    value: widget.wearing ? 1 : 0,
  );

  @override
  Duration get ambientDuration => const Duration(seconds: 6);

  @override
  void didUpdateWidget(Mascot old) {
    super.didUpdateWidget(old);
    if (old.wearing == widget.wearing) return;
    if (prefersStillness(context)) {
      _brace.value = widget.wearing ? 1 : 0;
    } else if (widget.wearing) {
      _brace.forward(from: 0);
    } else {
      _brace.reverse(from: 1);
    }
  }

  @override
  void dispose() {
    _brace.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(widget.size),
      painter: MascotPainter(
        art: ref.watch(artProvider),
        ambient: ambient,
        brace: _brace,
        mood: widget.mood,
        outfit: widget.outfit,
      ),
    ),
  );
}

class MascotPainter extends CustomPainter {
  MascotPainter({
    required this.art,
    required this.ambient,
    required this.brace,
    required this.mood,
    required this.outfit,
  }) : super(repaint: Listenable.merge([ambient, brace]));

  final Art art;
  final Animation<double> ambient;

  /// 0 is out, 1 is in. The snap happens at [_snap].
  final Animation<double> brace;
  final MascotMood mood;
  final int outfit;

  static const _snap = 0.55;
  static const _box = Rect.fromLTWH(0, 0, 240, 240);

  @override
  void paint(Canvas canvas, Size size) {
    final time = ambient.value * 2 * pi;
    final isIn = brace.value >= _snap;
    final asleep = mood == MascotMood.asleep;
    final outfitName = mascotOutfits[outfit];

    canvas
      ..save()
      ..scale(size.width / 240)
      ..translate(0, 5 * sin(time * 2));

    // Squash and stretch right after the brace snaps in.
    if (isIn && brace.value < 1) {
      final t = (brace.value - _snap) / (1 - _snap);
      final bounce = sin(t * 3 * pi) * (1 - t) * 0.09;
      _around(
        canvas,
        const Offset(120, 209),
        scaleX: 1 + bounce,
        scaleY: 1 - bounce,
      );
    }
    final breath = sin(time * (asleep ? 2 : 3)) * (asleep ? 0.018 : 0.008);
    _around(
      canvas,
      const Offset(120, 209),
      scaleX: 1 - breath,
      scaleY: 1 + breath,
    );

    if (outfitName != null && art.has('outfits/${outfitName}_back')) {
      _layer(canvas, 'outfits/${outfitName}_back');
    }
    _withBrace(canvas, () => _layer(canvas, 'mascot/bow_back'));

    final wave = asleep ? 0.0 : sin(time * 3) * 0.09;
    final cheer = mood == MascotMood.happy ? 1.9 : 0.0;
    _arm(canvas, 'mascot/arm_left', const Offset(70, 134), wave + cheer);
    _arm(canvas, 'mascot/arm_right', const Offset(170, 134), -wave - cheer);

    _layer(canvas, outfitName == 'golden' ? 'mascot/body_gold' : 'mascot/body');
    _eyes(canvas);
    _layer(canvas, switch (mood) {
      MascotMood.amazed => 'mascot/mouth_wow',
      _ => isIn ? 'mascot/mouth_brace' : 'mascot/mouth_smile',
    });
    if (outfitName == 'starglasses') _layer(canvas, 'outfits/starglasses');
    _withBrace(canvas, () => _layer(canvas, 'mascot/bow_front'));
    if (outfitName != null && outfitName != 'starglasses') {
      _layer(canvas, 'outfits/$outfitName');
    }
    canvas.restore();
  }

  void _layer(Canvas canvas, String name) => art.paint(canvas, name, _box);

  /// The outer bow drops in from above and flies off the same way.
  void _withBrace(Canvas canvas, VoidCallback paint) {
    if (brace.value == 0) return;
    final t = (brace.value / _snap).clamp(0.0, 1.0);
    if (t == 1) return paint();
    canvas
      ..saveLayer(
        _box.inflate(160),
        Paint()..color = Colors.white.withValues(alpha: min(1, t * 2.5)),
      )
      ..translate(0, -130 * (1 - Curves.easeInQuad.transform(t)));
    _around(canvas, const Offset(120, 110), angle: (1 - t) * 0.5);
    paint();
    canvas.restore();
  }

  void _arm(Canvas canvas, String name, Offset shoulder, double angle) {
    canvas.save();
    _around(canvas, shoulder, angle: angle);
    _layer(canvas, name);
    canvas.restore();
  }

  void _eyes(Canvas canvas) {
    switch (mood) {
      case MascotMood.happy:
        _layer(canvas, 'mascot/eyes_happy');
      case MascotMood.asleep:
        _layer(canvas, 'mascot/eyes_closed');
      case MascotMood.awake || MascotMood.amazed:
        // Two blinks per round, the second one shortly after the first.
        final blink = max(_blinkAt(0.45), _blinkAt(0.49));
        canvas.save();
        _around(canvas, const Offset(120, 96), scaleY: 1 - blink * 0.92);
        _layer(canvas, 'mascot/eyes_open');
        canvas.restore();
    }
  }

  double _blinkAt(double moment) =>
      max(0, 1 - (ambient.value - moment).abs() / 0.014);

  static void _around(
    Canvas canvas,
    Offset center, {
    double angle = 0,
    double scaleX = 1,
    double scaleY = 1,
  }) => canvas
    ..translate(center.dx, center.dy)
    ..rotate(angle)
    ..scale(scaleX, scaleY)
    ..translate(-center.dx, -center.dy);

  @override
  bool shouldRepaint(MascotPainter old) =>
      old.mood != mood || old.outfit != outfit || old.art != art;
}
