import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/brace_day.dart';
import '../../domain/day_result.dart';
import '../../l10n/generated/l10n.dart';
import '../../ui/formats.dart';
import '../../ui/outcome_style.dart';

/// Hours or points per day as bars. Touching a bar shows its exact values.
class WornChart extends StatefulWidget {
  const WornChart({super.key, required this.days, required this.showPoints});

  final List<DayResult> days;
  final bool showPoints;

  @override
  State<WornChart> createState() => _WornChartState();
}

class _WornChartState extends State<WornChart> {
  static const _height = 190.0;

  BraceDay? _picked;

  void _pick(double x, double width) {
    final slot = (width - _BarPainter.axisWidth) / max(widget.days.length, 1);
    final index = ((x - _BarPainter.axisWidth) / slot).floor();
    if (index < 0 || index >= widget.days.length) return;
    final day = widget.days[index].day;
    if (day == _picked) return;
    HapticFeedback.selectionClick();
    setState(() => _picked = day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final picked = widget.days.firstWhere(
      (d) => d.day == _picked,
      orElse: () => widget.days.last,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${l10n.shortDate(picked.day)}  ',
                style: AppText.body(15, color: AppColors.textDim),
              ),
              TextSpan(
                text: widget.showPoints
                    ? l10n.pointsAmount(picked.points.total)
                    : l10n.duration(picked.worn),
                style: AppText.number(18),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          label: [
            for (final day in widget.days)
              if (!day.isBeforeStart)
                '${l10n.shortDate(day.day)}: '
                    '${widget.showPoints ? l10n.pointsAmount(day.points.total) : l10n.spoken(day.worn)}',
          ].join(', '),
          child: LayoutBuilder(
            builder: (context, constraints) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _pick(d.localPosition.dx, constraints.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  _pick(d.localPosition.dx, constraints.maxWidth),
              child: TweenAnimationBuilder(
                key: ValueKey((widget.days.length, widget.showPoints)),
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                builder: (context, grow, _) => CustomPaint(
                  size: Size(constraints.maxWidth, _height),
                  painter: _BarPainter(
                    days: widget.days,
                    showPoints: widget.showPoints,
                    picked: picked.day,
                    grow: grow,
                    l10n: l10n,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.days,
    required this.showPoints,
    required this.picked,
    required this.grow,
    required this.l10n,
  });

  final List<DayResult> days;
  final bool showPoints;
  final BraceDay picked;
  final double grow;
  final L10n l10n;

  static const axisWidth = 34.0;
  static const _labelHeight = 24.0;

  double get _top {
    if (showPoints) return 200;
    final longest = days.map((d) => max(_hours(d.worn), _hours(d.goal)));
    return longest.reduce(max) <= 17 ? 18 : 24;
  }

  static double _hours(Duration value) => value.inMinutes / 60;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      axisWidth,
      14,
      size.width,
      size.height - _labelHeight,
    );
    final top = _top;
    double y(double value) => plot.bottom - plot.height * value / top;

    final step = showPoints ? 50 : 6;
    for (var tick = 0; tick <= top; tick += step) {
      canvas.drawLine(
        Offset(plot.left, y(tick.toDouble())),
        Offset(plot.right, y(tick.toDouble())),
        Paint()
          ..color = AppColors.line.withValues(alpha: tick == 0 ? 1 : 0.55)
          ..strokeWidth = 1,
      );
      _text(
        canvas,
        showPoints ? '$tick' : '${tick}u',
        Offset(plot.left - 8, y(tick.toDouble())),
        anchor: const Alignment(1, 0),
      );
    }

    final slot = plot.width / days.length;
    final width = min(24.0, slot - (days.length > 10 ? 2 : 8));
    for (final (index, day) in days.indexed) {
      final center = plot.left + slot * (index + 0.5);
      final isPicked = day.day == picked;
      final value = showPoints ? day.points.total.toDouble() : _hours(day.worn);
      if (isPicked) {
        canvas.drawRRect(
          RRect.fromLTRBR(
            center - max(slot, 12) / 2,
            plot.top - 8,
            center + max(slot, 12) / 2,
            plot.bottom,
            const Radius.circular(8),
          ),
          Paint()..color = AppColors.cardRaised,
        );
      }
      if (value > 0) {
        // Bars come up one after the other.
        final delay = index / days.length * 0.45;
        final up = Curves.easeOutBack.transform(
          ((grow - delay) / 0.55).clamp(0.0, 1.0),
        );
        final color = showPoints ? AppColors.sun : day.outcome.color;
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(
              center - width / 2,
              min(y(value * up), plot.bottom),
              center + width / 2,
              plot.bottom,
            ),
            topLeft: Radius.circular(min(6, width / 2)),
            topRight: Radius.circular(min(6, width / 2)),
          ),
          Paint()..color = color,
        );
      }
      final everySeventh = (days.length - 1 - index) % 7 == 0;
      if (days.length <= 7 || everySeventh) {
        _text(
          canvas,
          days.length <= 7
              ? l10n.tinyWeekday(day.day)
              : '${day.day.dayOfMonth}/${day.day.month}',
          Offset(center, plot.bottom + 13),
          color: isPicked ? AppColors.text : AppColors.textDim,
        );
      }
    }
    if (!showPoints) _goalLine(canvas, plot, slot, y);
  }

  /// Dashed, and stepping along when the goal was changed.
  void _goalLine(
    Canvas canvas,
    Rect plot,
    double slot,
    double Function(double) y,
  ) {
    final paint = Paint()
      ..color = AppColors.text
      ..strokeWidth = 1.5;
    for (final (index, day) in days.indexed) {
      final height = y(_hours(day.goal));
      final left = plot.left + slot * index;
      for (var x = left; x < left + slot; x += 10) {
        canvas.drawLine(
          Offset(x, height),
          Offset(min(x + 6, left + slot), height),
          paint,
        );
      }
    }
    _text(
      canvas,
      '${l10n.chartGoalLine} ${l10n.duration(days.last.goal)}',
      Offset(plot.right, y(_hours(days.last.goal)) - 10),
      anchor: const Alignment(1, 0),
      color: AppColors.text,
    );
  }

  static void _text(
    Canvas canvas,
    String text,
    Offset at, {
    Alignment anchor = Alignment.center,
    Color color = AppColors.textDim,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: AppText.body(12, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(
        canvas,
        at -
            Offset(
              painter.width * (anchor.x + 1) / 2,
              painter.height * (anchor.y + 1) / 2,
            ),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.days != days ||
      old.showPoints != showPoints ||
      old.picked != picked ||
      old.grow != grow;
}
