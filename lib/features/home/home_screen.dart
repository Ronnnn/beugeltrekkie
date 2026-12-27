import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/content.dart';
import '../../domain/today_status.dart';
import '../../l10n/generated/l10n.dart';
import '../../state/app_controller.dart';
import '../../state/clock.dart';
import '../../ui/art.dart';
import '../../ui/chunky_button.dart';
import '../../ui/formats.dart';
import '../../ui/mascot.dart';
import '../celebration/celebration_screen.dart';
import '../settings/settings_screen.dart';
import 'balloon.dart';
import 'bedtime_question.dart';
import 'bubble_mood.dart';
import 'progress_ring.dart';
import 'speech_bubble.dart';

/// Roughly what everything except the ring needs; the ring gets the rest.
const _fixedHeight = 306;
const _bubbleHeight = 114;
const _resize = Duration(milliseconds: 320);

/// Nothing was worn on any day before today.
final _isFirstDayProvider = Provider<bool>(
  (ref) => ref.watch(reportProvider).days.length == 1,
);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static final _random = Random();

  final _lines = <BubbleMood, String>{};

  BalloonController get _balloon => ref.read(balloonProvider.notifier);

  /// Between a press on the button and the answer to the bedtime question.
  bool _busy = false;

  Future<void> _toggle() async {
    if (_busy) return;
    _busy = true;
    setState(_lines.clear);
    final controller = ref.read(appControllerProvider.notifier);
    final today = ref.read(todayProvider);
    try {
      if (today.isWearing) {
        _balloon.clear();
        await controller.stop();
      } else {
        await _start(controller, askBedtime: today.mayBeBedtime);
      }
    } finally {
      _busy = false;
    }
  }

  /// The clock starts right away; the answer only decides which day it is for.
  Future<void> _start(
    AppController controller, {
    required bool askBedtime,
  }) async {
    final pressedAt = ref.read(clockProvider)();
    await controller.start();
    if (askBedtime && mounted && await showBedtimeQuestion(context)) {
      await controller.sleep(pressedAt);
      _balloon.sayGoodNight();
    } else {
      await _balloon.tellJoke();
    }
  }

  String _lineFor(BubbleMood mood) => _lines.putIfAbsent(mood, () {
    final options = ref.read(contentProvider).bubbles(mood);
    return options[_random.nextInt(options.length)];
  });

  /// With the brace in there is no balloon, except for a joke, a good night,
  /// or the question whether STOP was forgotten.
  SpeechBubble? _bubble(L10n l10n, TodayStatus today, Balloon? balloon) {
    if (today.stopMayBeForgotten) return SpeechBubble(text: l10n.homeStillIn);
    return switch (balloon) {
      JokeBalloon(:final joke, :final revealed) => SpeechBubble(
        text: revealed ? joke.punchline : joke.setup,
        hint: revealed ? null : l10n.homeJokeHint,
        onTap: _balloon.tap,
      ),
      GoodNightBalloon(:final text) => SpeechBubble(text: text),
      null when today.isWearing => null,
      null => SpeechBubble(text: _lineFor(bubbleMoodFor(today))),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final today = ref.watch(todayProvider);
    final balloon = ref.watch(balloonProvider);
    final bubble = _bubble(l10n, today, balloon);

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final others = _fixedHeight + (bubble == null ? 0 : _bubbleHeight);
          final ringSize = min(
            constraints.maxWidth - 48,
            constraints.maxHeight - others * textScale,
          ).clamp(180.0, 330.0);
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 480,
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const _TopBar(),
                        AnimatedSize(
                          duration: _resize,
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child:
                                bubble ??
                                const SizedBox(width: double.infinity),
                          ),
                        ),
                        // Knars grows into the space the balloon leaves.
                        TweenAnimationBuilder(
                          tween: Tween(end: ringSize),
                          duration: _resize,
                          curve: Curves.easeOutCubic,
                          builder: (context, size, _) => GestureDetector(
                            onTap: balloon is JokeBalloon ? _balloon.tap : null,
                            child: ProgressRing(
                              progress: today.progress,
                              goal: today.goal,
                              size: size,
                              semanticsLabel: l10n.homeRingSemantics(
                                (today.progress * 100).floor(),
                              ),
                              child: Mascot(
                                wearing: today.isWearing,
                                mood: _moodOf(today, balloon),
                                outfit: ref.watch(outfitProvider),
                                size: size * 0.76,
                              ),
                            ),
                          ),
                        ),
                        _TimeBlock(today: today),
                        const SizedBox(height: 10),
                        _BraceButton(
                          wearing: today.isWearing,
                          onPressed: _toggle,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  MascotMood _moodOf(TodayStatus today, Balloon? balloon) {
    if (balloon case JokeBalloon(:final revealed)) {
      return revealed ? MascotMood.happy : MascotMood.awake;
    }
    if (isAsleep(today)) return MascotMood.asleep;
    return today.isReached ? MascotMood.happy : MascotMood.awake;
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final report = ref.watch(reportProvider);
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ArtChip(
                icon: 'icons/flame',
                label: '${report.streak}',
                semanticsLabel: l10n.streakDays(report.streak),
              ),
              ArtChip(
                icon: 'icons/coin',
                label: l10n.number(report.points),
                semanticsLabel: l10n.pointsAmount(report.points),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.navSettings,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
          ),
          icon: const SvgArt('icons/gear', width: 28),
        ),
      ],
    );
  }
}

/// How long the brace was worn, how long is left, and what that means.
class _TimeBlock extends ConsumerWidget {
  const _TimeBlock({required this.today});

  final TodayStatus today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final seconds = today.worn.inSeconds.remainder(60);
    return Column(
      children: [
        Text(
          today.countsForTomorrow
              ? l10n.homeDayTomorrow(l10n.weekday(today.day))
              : l10n.homeDayToday,
          style: AppText.body(15, color: AppColors.textDim),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                l10n.duration(today.worn),
                semanticsLabel: '${l10n.spoken(today.worn)} ${l10n.homeWorn}',
                style: AppText.number(52),
              ),
              if (today.isWearing)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ExcludeSemantics(
                    child: SizedBox(
                      width: 34,
                      child: Text(
                        '$seconds'.padLeft(2, '0'),
                        style: AppText.number(24, color: AppColors.textDim),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (today.isReached)
          _Reached(today: today)
        else ...[
          Text(
            l10n.homeRemaining(l10n.durationLeft(today.remaining)),
            style: AppText.number(23, color: AppColors.sun),
          ),
          const SizedBox(height: 2),
          Text(
            _outlook(l10n, isFirstDay: ref.watch(_isFirstDayProvider)),
            textAlign: TextAlign.center,
            style: AppText.body(15, color: AppColors.textDim),
          ),
        ],
      ],
    );
  }

  String _outlook(L10n l10n, {required bool isFirstDay}) {
    if (today.since == null) return l10n.homeNeverWorn;
    // They may fall asleep like this, so do not promise a time any more.
    if (today.isWearing &&
        isEvening(today) &&
        (today.isPastBedtime || !today.canStillReach)) {
      return l10n.homeNightHint;
    }
    if (today.finishAt case final finish?) {
      return finish.day == today.now.day
          ? l10n.homeFinishAt(l10n.clock(finish))
          : l10n.homeFinishTomorrowAt(l10n.clock(finish));
    }
    if (today.countsForTomorrow && !today.isWearing) {
      return l10n.homeOutSince(l10n.clock(today.since!));
    }
    if (today.latestStart case final latest?) {
      return l10n.homeLatestStart(l10n.clock(latest));
    }
    return isFirstDay ? l10n.homeWarmup : l10n.homeUnreachable;
  }
}

class _Reached extends ConsumerWidget {
  const _Reached({required this.today});

  final TodayStatus today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    return Column(
      children: [
        Text(
          l10n.homeGoalReached,
          style: AppText.display(22, color: AppColors.sun),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (today.extra.inMinutes > 0)
              Text(
                l10n.homeExtra(l10n.durationShort(today.extra)),
                style: AppText.body(15, color: AppColors.textDim),
              ),
            TextButton(
              onPressed: () => CelebrationScreen.replay(context, ref),
              child: Text(l10n.homeReplayParty),
            ),
          ],
        ),
      ],
    );
  }
}

class _BraceButton extends StatelessWidget {
  const _BraceButton({required this.wearing, required this.onPressed});

  final bool wearing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return SizedBox(
      width: double.infinity,
      child: ChunkyButton(
        onPressed: onPressed,
        color: wearing ? AppColors.coral : AppColors.mint,
        edgeColor: wearing ? AppColors.coralDark : AppColors.mintDark,
        depth: 9,
        radius: 30,
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              wearing ? l10n.homeStop : l10n.homeStart,
              style: AppText.display(36, color: AppColors.ink),
            ),
            Text(
              wearing ? l10n.homeStopHint : l10n.homeStartHint,
              style: AppText.body(15, color: AppColors.ink, weight: 800),
            ),
          ],
        ),
      ),
    );
  }
}
