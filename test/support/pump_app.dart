import 'dart:ui' as ui;

import 'package:beugeltrekkie/app/app.dart';
import 'package:beugeltrekkie/data/content.dart';
import 'package:beugeltrekkie/l10n/generated/l10n_nl.dart';
import 'package:beugeltrekkie/state/app_controller.dart';
import 'package:beugeltrekkie/state/clock.dart';
import 'package:beugeltrekkie/ui/art.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_store.dart';

/// The interface texts, so that tests do not repeat every sentence.
final testL10n = L10nNl();

late Art testArt;
late Content testContent;

/// Call from `setUpAll`: decodes the drawings and texts once.
Future<void> loadTestAssets() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  testArt = await Art.load(rootBundle);
  testContent = await Content.load(rootBundle);
  for (final (family, file) in [
    ('BagelFatOne', 'BagelFatOne-Regular'),
    ('Nunito', 'Nunito-Variable'),
  ]) {
    await (FontLoader(
      family,
    )..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
  }
}

/// A clock that only moves when the test says so.
class TestClock {
  TestClock(this.now);
  DateTime now;
  void advance(Duration by) => now = now.add(by);
}

/// Starts the real app with a fake store on a phone-sized screen, with
/// animations switched off so that `pumpAndSettle` can finish.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeStore store,
  required TestClock clock,
  ui.Size size = const ui.Size(384, 832),
  double textScale = 1,
  bool animate = false,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
      disableAnimations: !animate,
    );
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        artProvider.overrideWithValue(testArt),
        contentProvider.overrideWithValue(testContent),
        storeProvider.overrideWith((ref) async => store),
        clockProvider.overrideWithValue(() => clock.now),
      ],
      child: const BeugeltrekkieApp(),
    ),
  );
  // Past the launch screen.
  await tester.pump(const Duration(seconds: 3));
  if (!animate) await tester.pumpAndSettle();
}
