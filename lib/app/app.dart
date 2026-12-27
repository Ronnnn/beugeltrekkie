import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/launch/launch_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../l10n/generated/l10n.dart';
import '../state/app_controller.dart';
import 'shell.dart';
import 'theme.dart';

class BeugeltrekkieApp extends StatelessWidget {
  const BeugeltrekkieApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => L10n.of(context).appTitle,
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    navigatorObservers: [shellObserver],
    locale: const Locale('nl'),
    supportedLocales: L10n.supportedLocales,
    localizationsDelegates: L10n.localizationsDelegates,
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: child!,
    ),
    home: const _Gate(),
  );
}

/// Launch screen first, then onboarding or the app itself.
class _Gate extends ConsumerStatefulWidget {
  const _Gate();

  @override
  ConsumerState<_Gate> createState() => _GateState();
}

class _GateState extends ConsumerState<_Gate> {
  bool _launched = false;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appControllerProvider);
    final Widget screen;
    if (data.hasError) {
      screen = const LoadErrorScreen();
    } else if (!_launched || !data.hasValue) {
      screen = LaunchScreen(onDone: () => setState(() => _launched = true));
    } else if (!data.requireValue.prefs.onboarded) {
      screen = const OnboardingScreen();
    } else {
      screen = const Shell();
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      // The old screen stays put underneath while the new one fades in.
      switchOutCurve: const Threshold(0),
      child: screen,
    );
  }
}
