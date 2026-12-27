import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/brace_day.dart';
import '../../domain/day_result.dart';
import '../../l10n/generated/l10n.dart';
import '../../ui/art.dart';
import '../../ui/formats.dart';
import '../../ui/outcome_style.dart';

/// All days, newest first, a week at a time.
class DayList extends StatefulWidget {
  const DayList({
    super.key,
    required this.days,
    required this.today,
    required this.onTap,
  });

  /// Oldest first.
  final List<DayResult> days;

  /// The calendar date. The last day is tomorrow once the night has begun.
  final BraceDay today;
  final ValueChanged<BraceDay> onTap;

  @override
  State<DayList> createState() => _DayListState();
}

class _DayListState extends State<DayList> {
  int _shown = 7;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final days = widget.days.reversed.take(_shown).toList();
    return Column(
      children: [
        for (final day in days)
          DayRow(
            result: day,
            name: switch (day.day.daysSince(widget.today)) {
              1 => l10n.historyTomorrow,
              0 => l10n.historyToday,
              -1 => l10n.historyYesterday,
              _ => l10n.shortDate(day.day),
            },
            onTap: () => widget.onTap(day.day),
          ),
        if (_shown < widget.days.length)
          TextButton(
            onPressed: () => setState(() => _shown += 14),
            child: Text(l10n.historyMore),
          ),
      ],
    );
  }
}

class DayRow extends StatelessWidget {
  const DayRow({
    super.key,
    required this.result,
    required this.name,
    required this.onTap,
  });

  final DayResult result;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        child: Row(
          children: [
            SvgArt(
              result.outcome.art,
              width: 32,
              label: result.outcome.label(l10n),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppText.body(16, weight: 800)),
                  if (result.isWarmup)
                    Text(
                      l10n.dayWarmup,
                      style: AppText.body(13, color: AppColors.textDim),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(l10n.duration(result.worn), style: AppText.number(17)),
                if (result.points.total > 0)
                  Text(
                    l10n.pointsAmount(result.points.total),
                    style: AppText.body(13, color: AppColors.sun),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
