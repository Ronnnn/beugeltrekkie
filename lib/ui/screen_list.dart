import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// Scrolling page with a big title and blocks underneath each other.
class ScreenList extends StatelessWidget {
  const ScreenList({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 14),
              child: Semantics(
                header: true,
                child: Text(title, style: AppText.display(32)),
              ),
            ),
            for (final child in children)
              Padding(padding: const EdgeInsets.only(bottom: 14), child: child),
          ],
        ),
      ),
    ),
  );
}
