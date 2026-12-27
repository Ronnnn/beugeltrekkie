import 'package:beugeltrekkie/app/app.dart';
import 'package:beugeltrekkie/data/brace_store.dart';
import 'package:beugeltrekkie/data/content.dart';
import 'package:beugeltrekkie/data/sqlite_brace_store.dart';
import 'package:beugeltrekkie/domain/brace_day.dart';
import 'package:beugeltrekkie/domain/celebration_plan.dart';
import 'package:beugeltrekkie/features/celebration/celebration_screen.dart';
import 'package:beugeltrekkie/state/app_controller.dart';
import 'package:beugeltrekkie/state/clock.dart';
import 'package:beugeltrekkie/ui/art.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

/// Runs on a real phone, with the real database and real animations. Start it
/// with `tool/phone_test.sh`, never with a plain `flutter drive`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  const database = 'integration_test.db';
  late Art art;
  late Content content;

  setUpAll(() async {
    art = await Art.load(rootBundle);
    content = await Content.load(rootBundle);
  });

  Future<void> run(Duration time) => Future<void>.delayed(time);

  /// The time runs on normally, but starts at [hour] o'clock.
  DateTime Function() clockFrom(int hour) {
    final real = DateTime.now();
    final shift = DateTime(
      real.year,
      real.month,
      real.day,
      hour,
    ).difference(real);
    return () => DateTime.now().add(shift);
  }

  Future<BraceStore> pumpApp(WidgetTester tester, {int hour = 12}) async {
    await deleteDatabase(database);
    final store = await SqliteBraceStore.open(path: database);
    await store.savePrefs(const Prefs(onboarded: true));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          artProvider.overrideWithValue(art),
          contentProvider.overrideWithValue(content),
          storeProvider.overrideWith((ref) async => store),
          clockProvider.overrideWithValue(clockFrom(hour)),
        ],
        child: const BeugeltrekkieApp(),
      ),
    );
    await run(const Duration(seconds: 3));
    await tester.pump();
    return store;
  }

  /// Prints how long frames took, and returns the share that came too late.
  Future<double> measure(String name, Duration time) async {
    final frames = <FrameTiming>[];
    void collect(List<FrameTiming> timings) => frames.addAll(timings);
    SchedulerBinding.instance.addTimingsCallback(collect);
    await run(time);
    SchedulerBinding.instance.removeTimingsCallback(collect);

    double p90(Duration Function(FrameTiming) part) {
      final sorted = [for (final f in frames) part(f).inMicroseconds]..sort();
      return sorted[(sorted.length * 0.9).floor()] / 1000;
    }

    const budget = Duration(microseconds: 16667);
    final late = frames.where(
      (f) => f.buildDuration > budget || f.rasterDuration > budget,
    );
    final share = late.length / frames.length;
    debugPrint(
      'PERF $name: ${(frames.length / time.inSeconds).round()} fps, '
      'p90 build ${p90((f) => f.buildDuration).toStringAsFixed(1)} ms, '
      'p90 raster ${p90((f) => f.rasterDuration).toStringAsFixed(1)} ms, '
      '${(share * 100).toStringAsFixed(1)}% too late',
    );
    return share;
  }

  testWidgets('START and STOP end up in the database', (tester) async {
    final store = await pumpApp(tester);
    await tester.tap(find.text('START'));
    await run(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('STOP'), findsOneWidget);
    expect((await store.load()).sessions.single.isActive, isTrue);

    await measure('home', const Duration(seconds: 4));

    // Stopping within a minute counts as a slip of the finger.
    await tester.tap(find.text('STOP'));
    await run(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('START'), findsOneWidget);
    expect((await store.load()).sessions, isEmpty);
  });

  testWidgets('going to bed is stored as the night', (tester) async {
    final store = await pumpApp(tester, hour: 20);
    await tester.tap(find.text('START'));
    await run(const Duration(seconds: 1));
    await tester.pump();
    await tester.tap(find.text('Ja, naar bed'));
    await run(const Duration(seconds: 1));
    await tester.pump();
    final night = (await store.load()).sessions.single;
    expect(night.isNight, isTrue);
    expect(night.isActive, isTrue);
    expect(find.textContaining('Telt al voor'), findsOneWidget);
  });

  testWidgets('every party runs smoothly', (tester) async {
    await pumpApp(tester);
    final context = tester.element(find.text('START'));
    for (final party in Party.values) {
      CelebrationScreen.show(
        context,
        CelebrationMoment(
          day: BraceDay(2026, 6, 10),
          points: 120,
          streak: 3,
          partyIndex: party.index,
          newBadges: const {},
          newRank: null,
        ),
      ).ignore();
      await run(const Duration(seconds: 1));
      final late = await measure(party.name, const Duration(seconds: 5));
      expect(late, lessThan(0.1), reason: '${party.name} stutters');
      await tester.pump();
      await tester.tap(find.text('Verder'));
      await run(const Duration(milliseconds: 600));
    }
  });
}
