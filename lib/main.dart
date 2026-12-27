import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'data/content.dart';
import 'state/app_controller.dart';
import 'ui/art.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicenses);

  // The native splash screen stays up while the drawings are decoded.
  final (art, content) = await (
    Art.load(rootBundle),
    Content.load(rootBundle),
  ).wait;

  runApp(
    ProviderScope(
      // A database that will not open does not get better by trying again.
      retry: (_, _) => null,
      overrides: [
        artProvider.overrideWithValue(art),
        contentProvider.overrideWithValue(content),
      ],
      child: const BeugeltrekkieApp(),
    ),
  );
}

Stream<LicenseEntry> _fontLicenses() async* {
  for (final (font, file) in [
    ('Bagel Fat One', 'BagelFatOne'),
    ('Nunito', 'Nunito'),
  ]) {
    final text = await rootBundle.loadString('assets/fonts/$file-OFL.txt');
    yield LicenseEntryWithLineBreaks([font], text);
  }
}
