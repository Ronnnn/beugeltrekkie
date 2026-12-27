import 'package:flutter/widgets.dart';

/// Whether the user asked Android to keep things still.
bool prefersStillness(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// A repeating controller that stands still when animations are switched off.
mixin AmbientMotion<T extends StatefulWidget> on State<T>
    implements TickerProvider {
  late final AnimationController ambient = AnimationController(
    vsync: this,
    duration: ambientDuration,
  );

  Duration get ambientDuration;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (prefersStillness(context)) {
      ambient
        ..stop()
        ..value = 0;
    } else if (!ambient.isAnimating) {
      ambient.repeat();
    }
  }

  @override
  void dispose() {
    ambient.dispose();
    super.dispose();
  }
}
