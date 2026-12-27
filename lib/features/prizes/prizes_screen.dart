import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../app/theme.dart';
import '../../domain/badges.dart';
import '../../domain/points.dart';
import '../../l10n/generated/l10n.dart';
import '../../state/app_controller.dart';
import '../../ui/art.dart';
import '../../ui/formats.dart';
import '../../ui/mascot.dart';
import '../../ui/panel.dart';
import '../../ui/screen_list.dart';
import 'badge_grid.dart';
import 'dressing_room.dart';
import 'toothpaste_bar.dart';

class PrizesScreen extends ConsumerWidget {
  const PrizesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    return ScreenList(
      title: l10n.prizesTitle,
      children: [
        const _RankPanel(),
        const _StreakPanel(),
        Panel(title: l10n.outfitsTitle, child: const DressingRoom()),
        Panel(
          title: l10n.badgesTitle,
          trailing: Text(
            l10n.badgesCount(
              ref.watch(badgesProvider).length,
              Badge.values.length,
            ),
            style: AppText.body(14, color: AppColors.textDim),
          ),
          child: const BadgeGrid(),
        ),
        const _HowPanel(),
      ],
    );
  }
}

class _RankPanel extends ConsumerWidget {
  const _RankPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final rank = ref.watch(rankProvider);
    final ranks = ref.watch(contentProvider).ranks;
    return Panel(
      child: Column(
        children: [
          Row(
            children: [
              Mascot(
                wearing: ref.watch(
                  todayProvider.select((today) => today.isWearing),
                ),
                outfit: ref.watch(outfitProvider),
                size: 118,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.rankLabel(rank.index + 1),
                      style: AppText.body(15, color: AppColors.textDim),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        ranks[rank.index].name,
                        style: AppText.display(27),
                      ),
                    ),
                    Text(
                      l10n.pointsAmount(rank.points),
                      style: AppText.number(20, color: AppColors.sun),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ToothpasteBar(fraction: rank.fraction),
          const SizedBox(height: 8),
          Text(
            rank.isMax
                ? l10n.rankMax
                : l10n.rankNext(
                    l10n.number(rank.pointsToNext),
                    ranks[rank.index + 1].name,
                  ),
            textAlign: TextAlign.center,
            style: AppText.body(15, color: AppColors.textDim),
          ),
        ],
      ),
    );
  }
}

class _StreakPanel extends ConsumerWidget {
  const _StreakPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final report = ref.watch(reportProvider);
    final streak = report.streak;
    return Panel(
      child: Row(
        children: [
          Opacity(
            opacity: streak == 0 ? 0.35 : 1,
            child: const SvgArt('icons/flame', width: 64),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.streakTitle,
                  style: AppText.body(15, color: AppColors.textDim),
                ),
                if (streak > 0)
                  Text(l10n.streakDays(streak), style: AppText.display(26))
                else
                  Text(l10n.streakNone, style: AppText.body(16, weight: 800)),
                if (report.bestStreak > 0)
                  Text(
                    l10n.streakBest(report.bestStreak),
                    style: AppText.body(15, color: AppColors.textDim),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How points are earned, with the numbers taken from the rules themselves.
class _HowPanel extends StatelessWidget {
  const _HowPanel();

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final rows = [
      (l10n.howReached, PointRules.reached),
      (l10n.howNear, PointRules.near),
      (l10n.howExtra, PointRules.perExtraStep),
      (l10n.howStreak, PointRules.perStreakDay),
    ];
    return Panel(
      title: l10n.howTitle,
      child: Column(
        children: [
          for (final (label, points) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: AppText.body(15))),
                  const SizedBox(width: 10),
                  Text(
                    '+$points',
                    style: AppText.number(18, color: AppColors.sun),
                  ),
                  const SizedBox(width: 6),
                  const SvgArt('icons/coin', width: 22),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
