import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/brace_day.dart';
import '../../domain/brace_report.dart';
import '../../l10n/generated/l10n.dart';
import '../../ui/art.dart';
import '../../ui/formats.dart';
import '../../ui/outcome_style.dart';

/// Five weeks of days, each one a tooth that shows how the day went.
class ToothCalendar extends StatelessWidget {
  const ToothCalendar({super.key, required this.report, required this.onTap});

  static const _weeks = 5;

  final BraceReport report;
  final ValueChanged<BraceDay> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final today = report.today.day;
    final monday = today.addDays(1 - today.weekday - 7 * (_weeks - 1));
    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    l10n.tinyWeekday(monday.addDays(i)),
                    textAlign: TextAlign.center,
                    style: AppText.body(13, color: AppColors.textDim),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < _weeks; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: _cell(l10n, monday.addDays(week * 7 + i))),
            ],
          ),
      ],
    );
  }

  Widget _cell(L10n l10n, BraceDay day) {
    final result = report.resultFor(day);
    final isToday = day == report.today.day;
    return Semantics(
      button: result != null,
      label:
          '${l10n.longDate(day)}'
          '${result == null ? '' : ': ${result.outcome.label(l10n)}'}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: result == null ? null : () => onTap(day),
        child: Container(
          margin: const EdgeInsets.all(2),
          padding: const EdgeInsets.only(top: 5, bottom: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              width: 2,
              color: isToday ? AppColors.textDim : Colors.transparent,
            ),
          ),
          child: Column(
            children: [
              if (result == null)
                const Opacity(
                  opacity: 0.3,
                  child: SvgArt('icons/day_none', width: 28),
                )
              else
                SvgArt(result.outcome.art, width: 28),
              Text(
                '${day.dayOfMonth}',
                textScaler: TextScaler.noScaling,
                style: AppText.body(
                  12,
                  color: result == null ? AppColors.line : AppColors.textDim,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
