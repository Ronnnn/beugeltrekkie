import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../domain/day_result.dart';
import '../l10n/generated/l10n.dart';
import 'art.dart';

/// One look per outcome, used by every chart. The three colours stay apart
/// with colour blindness, and each has its own tooth as a second cue.
extension OutcomeStyle on DayOutcome {
  Color get color => switch (this) {
    DayOutcome.reached => AppColors.mint,
    DayOutcome.near => AppColors.sun,
    DayOutcome.low => AppColors.violet,
    DayOutcome.none => AppColors.line,
  };

  String get art => switch (this) {
    DayOutcome.reached => 'icons/day_reached',
    DayOutcome.near => 'icons/day_near',
    DayOutcome.low => 'icons/day_low',
    DayOutcome.none => 'icons/day_none',
  };

  String label(L10n l10n) => switch (this) {
    DayOutcome.reached => l10n.legendReached,
    DayOutcome.near => l10n.legendNear,
    DayOutcome.low => l10n.legendLow,
    DayOutcome.none => l10n.legendNone,
  };
}

class OutcomeLegend extends StatelessWidget {
  const OutcomeLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final outcome in DayOutcome.values.reversed)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgArt(outcome.art, width: 20),
              const SizedBox(width: 4),
              Text(
                outcome.label(l10n),
                style: AppText.body(13, color: AppColors.textDim),
              ),
            ],
          ),
      ],
    );
  }
}
