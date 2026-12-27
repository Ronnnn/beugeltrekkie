import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/goal_schedule.dart';
import '../../l10n/generated/l10n.dart';
import '../../state/app_controller.dart';
import '../../ui/chunky_button.dart';
import '../../ui/goal_stepper.dart';
import '../../ui/mascot.dart';
import '../../ui/panel.dart';
import '../../ui/space_background.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  Duration _goal = GoalSchedule.defaultGoal;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Scaffold(
      body: SpaceBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    const Mascot(wearing: true, size: 170),
                    const SizedBox(height: 8),
                    Text(
                      l10n.onboardingTitle,
                      textAlign: TextAlign.center,
                      style: AppText.display(32),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.onboardingBody,
                      textAlign: TextAlign.center,
                      style: AppText.body(16, color: AppColors.textDim),
                    ),
                    const SizedBox(height: 20),
                    Panel(
                      child: Column(
                        children: [
                          Text(
                            l10n.onboardingGoalQuestion,
                            textAlign: TextAlign.center,
                            style: AppText.display(20),
                          ),
                          const SizedBox(height: 14),
                          GoalStepper(
                            goal: _goal,
                            onChanged: (goal) => setState(() => _goal = goal),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.onboardingGoalHint,
                            textAlign: TextAlign.center,
                            style: AppText.body(14, color: AppColors.textDim),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.onboardingNight,
                      textAlign: TextAlign.center,
                      style: AppText.body(14, color: AppColors.textDim),
                    ),
                    const SizedBox(height: 20),
                    ChunkyButton(
                      onPressed: () => ref
                          .read(appControllerProvider.notifier)
                          .finishOnboarding(_goal),
                      child: Text(l10n.onboardingButton),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
