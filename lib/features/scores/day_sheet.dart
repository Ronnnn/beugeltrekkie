import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/brace_day.dart';
import '../../domain/wear_session.dart';
import '../../l10n/generated/l10n.dart';
import '../../state/app_controller.dart';
import '../../state/clock.dart';
import '../../ui/art.dart';
import '../../ui/chunky_button.dart';
import '../../ui/formats.dart';
import '../../ui/outcome_style.dart';
import 'session_editor.dart';

Future<void> showDaySheet(BuildContext context, BraceDay day) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => DaySheet(day: day),
    );

/// The sessions of one day, with a way to correct them.
class DaySheet extends ConsumerStatefulWidget {
  const DaySheet({super.key, required this.day});

  final BraceDay day;

  @override
  ConsumerState<DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends ConsumerState<DaySheet> {
  WearSession? _deleted;

  Future<void> _edit(WearSession? session) async {
    final deleted = await showSessionEditor(context, widget.day, session);
    if (mounted) setState(() => _deleted = deleted);
  }

  Future<void> _undo() async {
    await ref.read(appControllerProvider.notifier).saveSession(_deleted!);
    if (mounted) setState(() => _deleted = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final now = ref.watch(nowProvider);
    final result = ref.watch(reportProvider).resultFor(widget.day);
    final sessions = [
      for (final session
          in ref.watch(appControllerProvider).requireValue.sessions)
        if (session.wornOn(widget.day, now) > Duration.zero) session,
    ];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (result != null) ...[
                SvgArt(
                  result.outcome.art,
                  width: 52,
                  label: result.outcome.label(l10n),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.longDateTitle(widget.day),
                      style: AppText.display(22),
                    ),
                    if (result != null)
                      Text(
                        l10n.dayDetailWorn(
                          l10n.duration(result.worn),
                          l10n.duration(result.goal),
                        ),
                        style: AppText.body(15, color: AppColors.textDim),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (sessions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(l10n.dayDetailEmpty, style: AppText.body(16)),
            ),
          for (final session in sessions)
            _SessionTile(
              times:
                  '${l10n.clock(session.start)} – '
                  '${session.end == null ? l10n.sessionNow : l10n.clock(session.end!)}',
              worn: l10n.durationShort(session.wornOn(widget.day, now)),
              onTap: () => _edit(session),
            ),
          if (_deleted != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.sessionDeleted,
                    style: AppText.body(15, color: AppColors.textDim),
                  ),
                ),
                TextButton(onPressed: _undo, child: Text(l10n.undo)),
              ],
            ),
          const SizedBox(height: 6),
          Text(
            l10n.dayDetailHint,
            style: AppText.body(14, color: AppColors.textDim),
          ),
          const SizedBox(height: 16),
          ChunkyButton(
            onPressed: () => _edit(null),
            color: AppColors.sun,
            edgeColor: AppColors.sunDark,
            child: Text(l10n.sessionAdd),
          ),
        ],
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.times,
    required this.worn,
    required this.onTap,
  });

  final String times;
  final String worn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: AppColors.cardRaised,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(child: Text(times, style: AppText.number(19))),
              Text(worn, style: AppText.body(15, color: AppColors.textDim)),
              const SizedBox(width: 10),
              const SvgArt('icons/pencil', width: 22),
            ],
          ),
        ),
      ),
    ),
  );
}
