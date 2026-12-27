import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/generated/l10n.dart';
import '../../state/app_controller.dart';
import '../../ui/art.dart';
import '../../ui/mascot.dart';

/// All outfits. Unlocked ones can be worn, locked ones say what they need.
class DressingRoom extends ConsumerWidget {
  const DressingRoom({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final ranks = ref.watch(contentProvider).ranks;
    final rank = ref.watch(rankProvider).index;
    final worn = ref.watch(outfitProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 130).floor().clamp(2, 5);
        final width = (constraints.maxWidth - 10 * (columns - 1)) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (index, text) in ranks.indexed)
              SizedBox(
                width: width,
                child: _Outfit(
                  index: index,
                  name: text.outfit,
                  lockedText: index > rank
                      ? l10n.outfitLocked(text.name)
                      : null,
                  worn: index == worn,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref
                        .read(appControllerProvider.notifier)
                        .chooseOutfit(index);
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Outfit extends ConsumerWidget {
  const _Outfit({
    required this.index,
    required this.name,
    required this.lockedText,
    required this.worn,
    required this.onTap,
  });

  final int index;
  final String name;
  final String? lockedText;
  final bool worn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locked = lockedText != null;
    final knars = CustomPaint(
      size: const Size.square(84),
      painter: MascotPainter(
        art: ref.watch(artProvider),
        ambient: const AlwaysStoppedAnimation(0),
        brace: const AlwaysStoppedAnimation(0),
        mood: worn ? MascotMood.happy : MascotMood.awake,
        outfit: index,
      ),
    );
    return Semantics(
      selected: worn,
      button: !locked,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: AppColors.cardRaised,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            width: 3,
            color: worn ? AppColors.mint : AppColors.cardRaised,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: locked ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 14, 6, 10),
            child: Column(
              children: [
                if (locked)
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Only the silhouette, so there is something to guess.
                      ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                          AppColors.space,
                          BlendMode.srcATop,
                        ),
                        child: knars,
                      ),
                      const SvgArt('icons/lock', width: 30),
                    ],
                  )
                else
                  knars,
                const SizedBox(height: 6),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: AppText.body(14, weight: 800),
                ),
                if (lockedText case final text?)
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: AppText.body(12, color: AppColors.textDim),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
