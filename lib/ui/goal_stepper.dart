import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../domain/goal_schedule.dart';
import '../l10n/generated/l10n.dart';
import 'art.dart';
import 'chunky_button.dart';
import 'formats.dart';

/// Picks the daily goal in steps of a quarter of an hour.
class GoalStepper extends StatelessWidget {
  const GoalStepper({super.key, required this.goal, required this.onChanged});

  final Duration goal;
  final ValueChanged<Duration> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    Widget button(String icon, String label, Duration change) {
      final next = GoalSchedule.clampGoal(goal + change);
      return ChunkyButton(
        semanticLabel: label,
        onPressed: next == goal ? null : () => onChanged(next),
        color: AppColors.sun,
        edgeColor: AppColors.sunDark,
        radius: 18,
        padding: const EdgeInsets.all(12),
        child: SvgArt(icon, width: 28),
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            button('icons/minus', l10n.settingsLess, -GoalSchedule.step),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    l10n.duration(goal),
                    semanticsLabel: l10n.spoken(goal),
                    style: AppText.number(40),
                  ),
                ),
              ),
            ),
            button('icons/plus', l10n.settingsMore, GoalSchedule.step),
          ],
        ),
        const SizedBox(height: 6),
        Slider(
          value: goal.inMinutes.toDouble(),
          min: GoalSchedule.minGoal.inMinutes.toDouble(),
          max: GoalSchedule.maxGoal.inMinutes.toDouble(),
          divisions:
              (GoalSchedule.maxGoal - GoalSchedule.minGoal).inMinutes ~/
              GoalSchedule.step.inMinutes,
          semanticFormatterCallback: (value) =>
              l10n.spoken(Duration(minutes: value.round())),
          onChanged: (value) => onChanged(
            GoalSchedule.clampGoal(Duration(minutes: value.round())),
          ),
        ),
      ],
    );
  }
}
