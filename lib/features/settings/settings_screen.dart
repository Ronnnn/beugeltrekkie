import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app/theme.dart';
import '../../l10n/generated/l10n.dart';
import '../../state/app_controller.dart';
import '../../ui/goal_stepper.dart';
import '../../ui/panel.dart';
import '../../ui/screen_list.dart';
import '../../ui/space_background.dart';

final _versionProvider = FutureProvider<String>(
  (ref) async => (await PackageInfo.fromPlatform()).version,
);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final goal = ref.watch(todayProvider.select((today) => today.goal));
    final version = ref.watch(_versionProvider).value;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.text,
      ),
      body: SpaceBackground(
        child: ScreenList(
          title: l10n.navSettings,
          children: [
            Panel(
              title: l10n.settingsGoalTitle,
              child: Column(
                children: [
                  GoalStepper(
                    goal: goal,
                    onChanged: ref.read(appControllerProvider.notifier).setGoal,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.settingsGoalHint,
                    textAlign: TextAlign.center,
                    style: AppText.body(14, color: AppColors.textDim),
                  ),
                ],
              ),
            ),
            Panel(
              title: l10n.settingsNightTitle,
              child: Text(
                l10n.settingsNightBody,
                style: AppText.body(15, color: AppColors.textDim),
              ),
            ),
            Text(
              l10n.settingsPrivacy,
              textAlign: TextAlign.center,
              style: AppText.body(15, color: AppColors.textDim),
            ),
            Column(
              children: [
                TextButton(
                  onPressed: () => showLicensePage(
                    context: context,
                    applicationName: l10n.appTitle,
                    applicationVersion: version,
                  ),
                  child: Text(l10n.settingsLicenses),
                ),
                TextButton(
                  onPressed: () => _wipe(context, ref),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.gumLight,
                  ),
                  child: Text(l10n.settingsWipe),
                ),
                if (version != null)
                  Text(
                    l10n.settingsVersion(version),
                    style: AppText.body(13, color: AppColors.textDim),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _wipe(BuildContext context, WidgetRef ref) async {
    final l10n = L10n.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsWipeTitle),
        content: Text(l10n.settingsWipeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.gumLight),
            child: Text(l10n.settingsWipeConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(appControllerProvider.notifier).wipe();
    if (context.mounted) Navigator.popUntil(context, (route) => route.isFirst);
  }
}
