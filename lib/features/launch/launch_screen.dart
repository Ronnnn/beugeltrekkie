import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/generated/l10n.dart';
import '../../state/app_controller.dart';
import '../../ui/mascot.dart';
import '../../ui/motion.dart';
import '../../ui/space_background.dart';

/// Takes over from the native splash screen: Knars is already in the middle,
/// then his name plate gets its brackets. A tap skips it.
class LaunchScreen extends ConsumerStatefulWidget {
  const LaunchScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends ConsumerState<LaunchScreen>
    with SingleTickerProviderStateMixin {
  late final _intro =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1700),
      )..addStatusListener((status) {
        if (status.isCompleted) widget.onDone();
      });

  late final _line = () {
    final lines = ref.read(contentProvider).launchLines;
    return lines[Random().nextInt(lines.length)];
  }();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_intro.isAnimating || _intro.isCompleted) return;
    _intro.forward(from: prefersStillness(context) ? 0.6 : 0);
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: widget.onDone,
    child: Scaffold(
      body: SpaceBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Same size and place as in the native splash screen.
            const Center(child: Mascot(wearing: true, size: 204)),
            Align(
              alignment: const Alignment(0, 0.52),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      child: Wordmark(
                        text: L10n.of(context).appTitle,
                        progress: CurvedAnimation(
                          parent: _intro,
                          curve: const Interval(0, 0.62),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _intro,
                        curve: const Interval(0.35, 0.6),
                      ),
                      child: Text(
                        _line,
                        textAlign: TextAlign.center,
                        style: AppText.body(17, color: AppColors.textDim),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The app name as a row of teeth: every letter drops in and gets a bracket,
/// then the wire is pulled through.
class Wordmark extends StatelessWidget {
  const Wordmark({
    super.key,
    required this.text,
    required this.progress,
    this.size = 46,
  });

  final String text;
  final Animation<double> progress;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: text,
    child: ExcludeSemantics(
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [for (var i = 0; i < text.length; i++) _letter(i)],
        ),
      ),
    ),
  );

  Widget _letter(int index) {
    final start = index / text.length * 0.5;
    double phase(double from, double length) =>
        ((progress.value - from) / length).clamp(0.0, 1.0);
    final drop = Curves.easeOutBack.transform(phase(start, 0.28));
    final wire = phase(0.72 + index / text.length * 0.24, 0.05);
    return Transform.translate(
      offset: Offset(0, -46 * (1 - drop)),
      child: Opacity(
        opacity: phase(start, 0.12),
        child: CustomPaint(
          painter: _WirePainter(
            wire: wire,
            bracket: Curves.easeOutBack.transform(phase(start + 0.2, 0.2)),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(text[index], style: AppText.display(size)),
          ),
        ),
      ),
    );
  }
}

/// The bracket and piece of wire under one letter.
class _WirePainter extends CustomPainter {
  const _WirePainter({required this.wire, required this.bracket});

  final double wire;
  final double bracket;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 7);
    if (wire > 0) {
      canvas.drawLine(
        Offset(0, center.dy),
        Offset(size.width * wire, center.dy),
        Paint()
          ..color = AppColors.wire
          ..strokeWidth = 2.5,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: 9 * bracket,
          height: 10 * bracket,
        ),
        const Radius.circular(3),
      ),
      Paint()..color = AppColors.mint,
    );
  }

  @override
  bool shouldRepaint(_WirePainter old) =>
      old.wire != wire || old.bracket != bracket;
}

class LoadErrorScreen extends StatelessWidget {
  const LoadErrorScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SpaceBackground(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Mascot(wearing: false, mood: MascotMood.amazed),
            const SizedBox(height: 24),
            Text(
              L10n.of(context).loadError,
              textAlign: TextAlign.center,
              style: AppText.body(17),
            ),
          ],
        ),
      ),
    ),
  );
}
