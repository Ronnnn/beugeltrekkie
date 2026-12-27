import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/brace_day.dart';
import '../../domain/session_rules.dart';
import '../../domain/wear_session.dart';
import '../../l10n/generated/l10n.dart';
import '../../state/app_controller.dart';
import '../../state/clock.dart';
import '../../ui/chunky_button.dart';
import '../../ui/formats.dart';

/// Edits [session], or adds one to [day] when it is null.
///
/// Returns the session if it was deleted, so that the caller can offer undo.
Future<WearSession?> showSessionEditor(
  BuildContext context,
  BraceDay day,
  WearSession? session,
) => showModalBottomSheet<WearSession>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _SessionEditor(day: day, original: session),
);

class _SessionEditor extends ConsumerStatefulWidget {
  const _SessionEditor({required this.day, required this.original});

  final BraceDay day;
  final WearSession? original;

  @override
  ConsumerState<_SessionEditor> createState() => _SessionEditorState();
}

class _SessionEditorState extends ConsumerState<_SessionEditor> {
  late WearSession _draft = widget.original ?? _proposal();
  SessionProblem? _problem;

  DateTime get _now => ref.read(clockProvider)();

  /// A first guess: from the last stop of that day on, or a normal night.
  WearSession _proposal() {
    final last = ref
        .read(appControllerProvider)
        .requireValue
        .sessions
        .where(
          (s) =>
              s.end != null &&
              s.end!.isAfter(widget.day.start) &&
              !s.end!.isAfter(widget.day.end),
        )
        .lastOrNull;
    if (last != null) {
      final end = last.end!.add(const Duration(hours: 1));
      return WearSession(id: null, start: last.end!, end: _notLater(end));
    }
    final sessions = ref.read(appControllerProvider).requireValue.sessions;
    final bedtime = usualBedtime(sessions, _now);
    final night = SessionRules.onDay(
      widget.day,
      from: ClockTime(bedtime.inHours, bedtime.inMinutes % 60),
      to: const ClockTime(7, 0),
    );
    return night.closedAt(_notLater(night.end!));
  }

  DateTime _notLater(DateTime moment) => moment.isAfter(_now) ? _now : moment;

  Future<TimeOfDay?> _ask(DateTime initial, String label) => showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial),
    helpText: label,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: child!,
    ),
  );

  Future<void> _pickStart() async {
    final time = await _ask(_draft.start, L10n.of(context).sessionIn);
    if (time == null) return;
    _change(from: ClockTime(time.hour, time.minute));
  }

  Future<void> _pickEnd() async {
    final time = await _ask(_draft.end ?? _now, L10n.of(context).sessionOut);
    if (time == null) return;
    _change(to: ClockTime(time.hour, time.minute));
  }

  /// A new session is placed on the day of this sheet. An existing one stays
  /// as close as possible to where it was.
  void _change({ClockTime? from, ClockTime? to}) {
    final WearSession moved;
    if (widget.original == null) {
      moved = SessionRules.onDay(
        widget.day,
        from: from ?? ClockTime.of(_draft.start),
        to: to ?? ClockTime.of(_draft.end!),
      );
    } else {
      moved = WearSession(
        id: _draft.id,
        start: from == null
            ? _draft.start
            : SessionRules.moveStart(
                _draft,
                hour: from.hour,
                minute: from.minute,
                now: _now,
              ),
        end: to == null
            ? _draft.end
            : SessionRules.moveEnd(
                _draft,
                hour: to.hour,
                minute: to.minute,
                now: _now,
              ),
      );
    }
    _update(moved.asNight(_draft.isNight));
  }

  /// Only an evening leaves a choice: past midnight it always is the night.
  bool get _mayBeNight =>
      _draft.isNight ||
      _draft.start.hour >= earliestBedtimeHour &&
          _draft.dayAt(_now) == BraceDay.of(_draft.start);

  void _update(WearSession draft) => setState(() {
    _draft = draft;
    _problem = null;
  });

  Future<void> _save() async {
    final problem = await ref
        .read(appControllerProvider.notifier)
        .saveSession(_draft);
    if (!mounted) return;
    if (problem == null) return Navigator.pop(context);
    setState(() => _problem = problem);
  }

  Future<void> _delete() async {
    await ref
        .read(appControllerProvider.notifier)
        .deleteSession(widget.original!);
    if (mounted) Navigator.pop(context, widget.original);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final isNew = widget.original == null;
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
          Text(
            isNew ? l10n.sessionAddTitle : l10n.sessionEditTitle,
            style: AppText.display(22),
          ),
          const SizedBox(height: 14),
          _TimeField(
            label: l10n.sessionIn,
            value: l10n.clock(_draft.start),
            onTap: _pickStart,
          ),
          const SizedBox(height: 8),
          _TimeField(
            label: l10n.sessionOut,
            value: _draft.end == null
                ? l10n.sessionStillIn
                : l10n.clock(_draft.end!),
            onTap: _pickEnd,
          ),
          if (_mayBeNight)
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 18),
              title: Text(l10n.sessionNight, style: AppText.body(16)),
              subtitle: Text(
                l10n.sessionNightHint(
                  l10n.weekday(BraceDay.of(_draft.start).next),
                ),
                style: AppText.body(14, color: AppColors.textDim),
              ),
              value: _draft.isNight,
              onChanged: (isNight) => _update(_draft.asNight(isNight)),
            ),
          if (_problem case final problem?) ...[
            const SizedBox(height: 12),
            Text(switch (problem) {
              SessionProblem.endBeforeStart => l10n.errorEndBeforeStart,
              SessionProblem.future => l10n.errorFuture,
              SessionProblem.overlap => l10n.errorOverlap,
            }, style: AppText.body(15, color: AppColors.gumLight, weight: 800)),
          ],
          const SizedBox(height: 18),
          ChunkyButton(onPressed: _save, child: Text(l10n.sessionSave)),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
              if (!isNew)
                TextButton(
                  onPressed: _delete,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.gumLight,
                  ),
                  child: Text(l10n.sessionDelete),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.cardRaised,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppText.body(16))),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: AppText.number(22, color: AppColors.mint),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
