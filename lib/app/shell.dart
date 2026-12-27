import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/celebration/celebration_screen.dart';
import '../features/home/home_screen.dart';
import '../features/prizes/prizes_screen.dart';
import '../features/scores/scores_screen.dart';
import '../l10n/generated/l10n.dart';
import '../state/app_controller.dart';
import '../ui/gum_nav_bar.dart';
import '../ui/space_background.dart';

/// Tells the shell when a page or sheet on top of it has been closed.
final shellObserver = RouteObserver<ModalRoute<Object?>>();

/// The three main screens above a row of teeth to switch between them.
class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});

  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> with RouteAware {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    ref.listenManual(celebrationProvider, (_, _) => _celebrate());
    _celebrate();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    shellObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    shellObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() => _celebrate();

  /// Throws the party that is due, unless something else is open. In that
  /// case it starts as soon as that has been closed.
  void _celebrate() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    final moment = ref.read(celebrationProvider);
    if (moment == null) return;
    ref.read(appControllerProvider.notifier).markCelebrated(moment);
    setState(() => _tab = 0);
    CelebrationScreen.show(context, moment);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = 0);
      },
      child: Scaffold(
        body: SpaceBackground(
          child: Column(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: KeyedSubtree(
                    key: ValueKey(_tab),
                    child: switch (_tab) {
                      0 => const HomeScreen(),
                      1 => const ScoresScreen(),
                      _ => const PrizesScreen(),
                    },
                  ),
                ),
              ),
              GumNavBar(
                selected: _tab,
                onSelected: (tab) => setState(() => _tab = tab),
                items: [
                  (icon: 'icons/tab_today', label: l10n.navToday),
                  (icon: 'icons/tab_scores', label: l10n.navScores),
                  (icon: 'icons/tab_prizes', label: l10n.navPrizes),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
