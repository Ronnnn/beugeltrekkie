import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The time source. Tests replace it with a fixed one.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The current time, refreshed every second while the app is on screen.
final nowProvider = NotifierProvider<NowNotifier, DateTime>(NowNotifier.new);

class NowNotifier extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    final lifecycle = AppLifecycleListener(onShow: _resume, onHide: _pause);
    ref.onDispose(() {
      lifecycle.dispose();
      _pause();
    });
    _startTimer();
    return ref.watch(clockProvider)();
  }

  /// Catches up with the clock without waiting for the next tick.
  void sync() => state = ref.read(clockProvider)();

  void _resume() {
    sync();
    _startTimer();
  }

  void _pause() {
    _timer?.cancel();
    _timer = null;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => sync());
  }
}
