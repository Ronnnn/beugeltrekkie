import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../app/theme.dart';
import '../../domain/badges.dart';
import '../../l10n/generated/l10n.dart';
import '../../state/app_controller.dart';
import '../../ui/art.dart';

/// Every badge, dimmed until it is earned. A tap tells how to get it.
class BadgeGrid extends ConsumerWidget {
  const BadgeGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earned = ref.watch(badgesProvider);
    final content = ref.watch(contentProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 96).floor().clamp(2, 6);
        final width = constraints.maxWidth / columns;
        return Wrap(
          runSpacing: 14,
          children: [
            for (final badge in Badge.values)
              SizedBox(
                width: width,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _show(context, ref, badge),
                  child: Column(
                    children: [
                      BadgeArt(
                        badge: badge,
                        earned: earned.contains(badge),
                        size: 76,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        content.badge(badge).title,
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          13,
                          weight: 800,
                          color: earned.contains(badge)
                              ? AppColors.text
                              : AppColors.textDim,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _show(BuildContext context, WidgetRef ref, Badge badge) {
    final text = ref.read(contentProvider).badge(badge);
    final earned = ref.read(badgesProvider).contains(badge);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: BadgeArt(badge: badge, earned: earned, size: 132),
        title: Text(text.title, textAlign: TextAlign.center),
        content: Text(
          earned ? text.earned : text.hint,
          textAlign: TextAlign.center,
          style: AppText.body(16),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(L10n.of(context).close),
          ),
        ],
      ),
    );
  }
}

class BadgeArt extends StatelessWidget {
  const BadgeArt({
    super.key,
    required this.badge,
    required this.earned,
    required this.size,
  });

  final Badge badge;
  final bool earned;
  final double size;

  static const _grey = ColorFilter.matrix([
    0.12, 0.24, 0.06, 0, 38, //
    0.12, 0.24, 0.06, 0, 52, //
    0.12, 0.24, 0.06, 0, 108, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final art = SvgArt('badges/${badge.name}', width: size);
    return earned ? art : ColorFiltered(colorFilter: _grey, child: art);
  }
}
