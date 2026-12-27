import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../app/theme.dart';
import '../../l10n/generated/l10n.dart';
import '../../state/app_controller.dart';
import '../../ui/art.dart';
import '../../ui/chunky_button.dart';
import '../../ui/motion.dart';
import '../prizes/badge_grid.dart';
import 'party_scene.dart';

/// The party for reaching the goal: a different scene every time.
class CelebrationScreen extends ConsumerStatefulWidget {
  const CelebrationScreen({super.key, required this.moment});

  final CelebrationMoment moment;

  static Future<void> show(BuildContext context, CelebrationMoment moment) =>
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 350),
          pageBuilder: (_, _, _) => CelebrationScreen(moment: moment),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );

  /// Shows today's party once more.
  static Future<void> replay(BuildContext context, WidgetRef ref) {
    final today = ref.read(reportProvider).today;
    final prefs = ref.read(appControllerProvider).requireValue.prefs;
    return show(
      context,
      CelebrationMoment(
        day: today.day,
        points: today.points.total,
        streak: today.streakLength,
        partyIndex: max(0, prefs.celebrationCount - 1),
        newBadges: const {},
        newRank: null,
      ),
    );
  }

  @override
  ConsumerState<CelebrationScreen> createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends ConsumerState<CelebrationScreen>
    with SingleTickerProviderStateMixin {
  /// A moment at which every scene is in full swing, for a still picture.
  static const _stillAt = 2.6;

  final _time = ValueNotifier(0.0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _time.value = elapsed.inMicroseconds / 1e6,
  );
  late final Sprites _sprites = Sprites(ref.read(artProvider));
  late final PartyScene _scene = PartyScene.of(widget.moment.party);

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (prefersStillness(context)) {
      _ticker.stop();
      _time.value = _stillAt;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _sprites.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: const Alignment(0, 0.2),
          colors: _scene.sky,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _ScenePainter(
                scene: _scene,
                time: _time,
                sprites: _sprites,
                outfit: ref.watch(outfitProvider),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) => Padding(
              padding: EdgeInsets.only(top: constraints.maxHeight * 0.6),
              child: _Result(moment: widget.moment),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.scene,
    required this.time,
    required this.sprites,
    required this.outfit,
  }) : super(repaint: time);

  final PartyScene scene;
  final ValueNotifier<double> time;
  final Sprites sprites;
  final int outfit;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = PartyFrame(canvas, size, time.value, sprites, outfit: outfit);
    _gums(canvas, size, frame.floor);
    scene.paint(frame);
  }

  /// The planet everyone is standing on.
  static void _gums(Canvas canvas, Size size, double floor) {
    Path hill(double top) => Path()
      ..moveTo(0, top + 14)
      ..quadraticBezierTo(size.width / 2, top - 22, size.width, top + 14)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(hill(floor), Paint()..color = AppColors.gumLight)
      ..drawPath(hill(floor + 9), Paint()..color = AppColors.gum);
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.scene != scene || old.outfit != outfit;
}

/// What was won, on the pink part of the screen.
class _Result extends ConsumerWidget {
  const _Result({required this.moment});

  final CelebrationMoment moment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final content = ref.watch(contentProvider);
    final text = content.party(moment.party);
    // Varies per day, but a replay shows the same words again.
    final pick = moment.day.dayOfMonth;
    final rank = moment.newRank;
    return SafeArea(
      top: false,
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: prefersStillness(context)
            ? Duration.zero
            : const Duration(milliseconds: 1500),
        builder: (context, t, child) => Opacity(
          opacity: during(t, 0.45, 0.8),
          child: Transform.translate(
            offset: Offset(
              0,
              40 * (1 - during(t, 0.45, 1, Curves.easeOutBack)),
            ),
            child: child,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Text(
                          text.titles[pick % text.titles.length],
                          textAlign: TextAlign.center,
                          style: AppText.display(32, color: AppColors.ink),
                        ),
                        // Prizes matter more than the joke when space is tight.
                        if (rank == null && moment.newBadges.isEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            text.lines[pick ~/ 3 % text.lines.length],
                            textAlign: TextAlign.center,
                            style: AppText.body(
                              16,
                              color: AppColors.ink,
                              weight: 800,
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          l10n.celebrationPoints(moment.points),
                          style: AppText.number(34, color: AppColors.ink),
                        ),
                        if (moment.streak > 0)
                          Text(
                            l10n.celebrationStreak(moment.streak),
                            textAlign: TextAlign.center,
                            style: AppText.body(15, color: AppColors.ink),
                          ),
                        if (rank != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              l10n.celebrationNewRank(content.ranks[rank].name),
                              textAlign: TextAlign.center,
                              style: AppText.display(20, color: AppColors.ink),
                            ),
                          ),
                        if (moment.newBadges.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            l10n.celebrationNewBadge(moment.newBadges.length),
                            style: AppText.body(15, color: AppColors.ink),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final badge in moment.newBadges)
                                BadgeArt(badge: badge, earned: true, size: 50),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ChunkyButton(
                onPressed: () => Navigator.of(context).pop(),
                color: AppColors.sun,
                edgeColor: AppColors.sunDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: 44,
                  vertical: 12,
                ),
                child: Text(l10n.celebrationButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
