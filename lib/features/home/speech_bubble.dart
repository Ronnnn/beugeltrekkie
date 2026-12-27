import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// What the mascot says. The tail points down, at him.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.text, this.hint, this.onTap});

  final String text;
  final String? hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: CustomPaint(
      painter: const _BubblePainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12 + _tail),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 62,
            minWidth: double.infinity,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutBack,
            // The old line is gone at once, two texts at a time are unreadable.
            switchOutCurve: const Threshold(1),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Column(
              key: ValueKey(text),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: AppText.body(16, color: AppColors.ink, weight: 800),
                ),
                if (hint case final hint?) ...[
                  const SizedBox(height: 3),
                  Text(
                    hint,
                    textAlign: TextAlign.center,
                    style: AppText.body(13, color: AppColors.violetDark),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

const _tail = 14.0;

class _BubblePainter extends CustomPainter {
  const _BubblePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bottom = size.height - _tail;
    final middle = size.width / 2;
    final paint = Paint()..color = AppColors.enamel;
    canvas
      ..drawRRect(
        RRect.fromLTRBR(0, 0, size.width, bottom, const Radius.circular(24)),
        paint,
      )
      ..drawPath(
        Path()
          ..moveTo(middle - 14, bottom - 2)
          ..quadraticBezierTo(middle - 2, bottom + 4, middle + 4, size.height)
          ..quadraticBezierTo(middle + 10, bottom + 6, middle + 14, bottom - 2)
          ..close(),
        paint,
      );
  }

  @override
  bool shouldRepaint(_BubblePainter old) => false;
}
