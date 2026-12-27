import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/day_result.dart';
import '../../domain/wear_session.dart';
import '../../l10n/generated/l10n.dart';
import '../../ui/art.dart';
import '../../ui/formats.dart';

/// One strip per day, with the night before it: from 18:00 the evening before
/// until midnight. Coloured when the brace was in and it counted for that day.
class RhythmChart extends StatelessWidget {
  const RhythmChart({
    super.key,
    required this.days,
    required this.sessions,
    required this.now,
  });

  final List<DayResult> days;
  final List<WearSession> sessions;
  final DateTime now;

  static const _labelWidth = 34.0;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.only(left: _labelWidth),
          child: SizedBox(
            height: 24,
            child: Stack(
              children: [
                // Midnight and noon, 6 and 18 hours after the start.
                Align(
                  alignment: Alignment(6 / 30 * 2 - 1, 0),
                  child: SvgArt('scene/moon', width: 20),
                ),
                Align(alignment: Alignment(18 / 30 * 2 - 1, 0), child: _Sun()),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        for (final day in days)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Semantics(
              label: '${l10n.weekday(day.day)}: ${l10n.spoken(day.worn)}',
              excludeSemantics: true,
              child: Row(
                children: [
                  SizedBox(
                    width: _labelWidth,
                    child: Text(
                      l10n.tinyWeekday(day.day),
                      style: AppText.body(14, color: AppColors.textDim),
                    ),
                  ),
                  Expanded(
                    child: TweenAnimationBuilder(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeInOutCubic,
                      builder: (context, reveal, _) => CustomPaint(
                        size: const Size(double.infinity, 18),
                        painter: _StripPainter(day, sessions, now, reveal),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 4),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(left: _labelWidth),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final hour in ['18', '00', '06', '12', '18', '24'])
                  Text(
                    '$hour:00',
                    textScaler: TextScaler.noScaling,
                    style: AppText.body(12, color: AppColors.textDim),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Sun extends StatelessWidget {
  const _Sun();

  @override
  Widget build(BuildContext context) => Container(
    width: 16,
    height: 16,
    decoration: const BoxDecoration(
      color: AppColors.sun,
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: AppColors.sun, blurRadius: 6)],
    ),
  );
}

class _StripPainter extends CustomPainter {
  const _StripPainter(this.day, this.sessions, this.now, this.reveal);

  final DayResult day;
  final List<WearSession> sessions;
  final DateTime now;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final start = day.day.previous.at(18);
    final length = day.day.end.difference(start).inSeconds;
    double x(DateTime moment) =>
        (moment.difference(start).inSeconds / length).clamp(0.0, 1.0) *
        size.width;

    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(7)),
      )
      ..drawRect(Offset.zero & size, Paint()..color = AppColors.space);
    for (final session in sessions) {
      for (final part in session.parts(now)) {
        if (part.day != day.day) continue;
        final from = x(part.from);
        final to = x(part.to) * reveal;
        if (to <= from) continue;
        canvas.drawRRect(
          RRect.fromLTRBR(from, 0, to, size.height, const Radius.circular(5)),
          Paint()..color = AppColors.mint,
        );
      }
    }
    final grid = Paint()
      ..color = AppColors.card.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (final hour in [6, 12, 18, 24]) {
      canvas.drawLine(
        Offset(size.width * hour / 30, 0),
        Offset(size.width * hour / 30, size.height),
        grid,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.day != day ||
      old.sessions != sessions ||
      old.now != now ||
      old.reveal != reveal;
}
