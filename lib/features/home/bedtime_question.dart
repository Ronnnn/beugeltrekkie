import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/generated/l10n.dart';
import '../../ui/art.dart';
import '../../ui/chunky_button.dart';

/// Asks whether the brace went in to go to bed. Closing it without an answer
/// is a no: if it does become the night, midnight puts that right.
Future<bool> showBedtimeQuestion(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _BedtimeQuestion(),
    ) ??
    false;

class _BedtimeQuestion extends StatelessWidget {
  const _BedtimeQuestion();

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.bedtimeQuestion,
            textAlign: TextAlign.center,
            style: AppText.display(28),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.bedtimeExplain,
            textAlign: TextAlign.center,
            style: AppText.body(16, color: AppColors.textDim),
          ),
          const SizedBox(height: 20),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Answer(
                    label: l10n.bedtimeYes,
                    art: 'icons/moon_dark',
                    color: AppColors.violet,
                    edgeColor: AppColors.violetDark,
                    answer: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Answer(
                    label: l10n.bedtimeNo,
                    art: 'icons/sun_dark',
                    color: AppColors.sun,
                    edgeColor: AppColors.sunDark,
                    answer: false,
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

class _Answer extends StatelessWidget {
  const _Answer({
    required this.label,
    required this.art,
    required this.color,
    required this.edgeColor,
    required this.answer,
  });

  final String label;
  final String art;
  final Color color;
  final Color edgeColor;
  final bool answer;

  @override
  Widget build(BuildContext context) => ChunkyButton(
    onPressed: () => Navigator.pop(context, answer),
    color: color,
    edgeColor: edgeColor,
    depth: 8,
    radius: 26,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgArt(art, width: 44),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: AppText.display(21, color: AppColors.ink)),
        ),
      ],
    ),
  );
}
