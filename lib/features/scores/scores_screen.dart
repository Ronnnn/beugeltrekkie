import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/brace_day.dart';
import '../../domain/brace_report.dart';
import '../../l10n/generated/l10n.dart';
import '../../state/app_controller.dart';
import '../../state/clock.dart';
import '../../ui/formats.dart';
import '../../ui/outcome_style.dart';
import '../../ui/panel.dart';
import '../../ui/pill_toggle.dart';
import '../../ui/screen_list.dart';
import 'day_list.dart';
import 'day_sheet.dart';
import 'rhythm_chart.dart';
import 'score_tooth.dart';
import 'tooth_calendar.dart';
import 'worn_chart.dart';

class ScoresScreen extends ConsumerWidget {
  const ScoresScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final report = ref.watch(reportProvider);
    final sessions = ref.watch(appControllerProvider).requireValue.sessions;
    return ScreenList(
      title: l10n.scoresTitle,
      children: [
        _ScorePanel(report: report),
        _ChartPanel(report: report),
        Panel(
          title: l10n.chartCalendarTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToothCalendar(
                report: report,
                onTap: (day) => showDaySheet(context, day),
              ),
              const SizedBox(height: 12),
              const OutcomeLegend(),
            ],
          ),
        ),
        Panel(
          title: l10n.chartRhythmTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RhythmChart(
                days: report.lastDays(7),
                sessions: sessions,
                now: ref.read(nowProvider),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.chartRhythmHint,
                style: AppText.body(14, color: AppColors.textDim),
              ),
            ],
          ),
        ),
        if (sessions.isNotEmpty) _FactsPanel(report: report),
        Panel(
          title: l10n.historyTitle,
          child: sessions.isEmpty
              ? Text(
                  l10n.historyEmpty,
                  style: AppText.body(16, color: AppColors.textDim),
                )
              : DayList(
                  days: report.days,
                  today: BraceDay.of(ref.read(nowProvider)),
                  onTap: (day) => showDaySheet(context, day),
                ),
        ),
      ],
    );
  }
}

class _ScorePanel extends ConsumerWidget {
  const _ScorePanel({required this.report});

  final BraceReport report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final week = report.weekScore;
    final verdicts = week == null
        ? null
        : ref.watch(contentProvider).verdicts(week);
    return Panel(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ScoreTooth(score: week, label: l10n.scoresWeek),
              ),
              Expanded(
                child: ScoreTooth(
                  score: report.monthScore,
                  label: l10n.scoresMonth,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            verdicts == null
                ? l10n.scoresNone
                // A new line every day, but the same one all day long.
                : verdicts[report.today.day.dayOfMonth % verdicts.length],
            textAlign: TextAlign.center,
            style: AppText.body(16, weight: 800),
          ),
        ],
      ),
    );
  }
}

class _ChartPanel extends StatefulWidget {
  const _ChartPanel({required this.report});

  final BraceReport report;

  @override
  State<_ChartPanel> createState() => _ChartPanelState();
}

class _ChartPanelState extends State<_ChartPanel> {
  int _days = 7;
  bool _points = false;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Panel(
      title: l10n.chartWornTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: PillToggle(
                  options: {7: l10n.chartWeek, 30: l10n.chartMonth},
                  value: _days,
                  onChanged: (days) => setState(() => _days = days),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PillToggle(
                  options: {false: l10n.chartHours, true: l10n.chartPoints},
                  value: _points,
                  onChanged: (points) => setState(() => _points = points),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          WornChart(days: widget.report.lastDays(_days), showPoints: _points),
          if (!_points) ...[const SizedBox(height: 10), const OutcomeLegend()],
        ],
      ),
    );
  }
}

class _FactsPanel extends StatelessWidget {
  const _FactsPanel({required this.report});

  final BraceReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final facts = [
      (l10n.factLongest, l10n.duration(report.longestSession)),
      (l10n.factAverage, l10n.duration(report.averagePerDay)),
      (l10n.factTotal, l10n.duration(report.totalWorn)),
      (l10n.factStreak, l10n.streakDays(report.bestStreak)),
    ];
    return Panel(
      title: l10n.factsTitle,
      child: Column(
        children: [
          for (final (label, value) in facts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppText.body(15, color: AppColors.textDim),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: AppText.number(18),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
