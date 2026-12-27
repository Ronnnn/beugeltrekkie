import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import 'art.dart';

typedef GumNavItem = ({String icon, String label});

/// Bottom navigation: a strip of gums in which every tab is a tooth.
class GumNavBar extends StatelessWidget {
  const GumNavBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<GumNavItem> items;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _GumPainter(),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            for (final (index, item) in items.indexed)
              Expanded(
                child: _Tooth(
                  item: item,
                  selected: index == selected,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelected(index);
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Tooth extends StatelessWidget {
  const _Tooth({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final GumNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: item.label,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder(
            tween: Tween(end: selected ? 1.0 : 0.0),
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutBack,
            builder: (context, up, child) => Transform.translate(
              offset: Offset(0, 4 - 4 * up),
              child: Transform.scale(
                scale: 0.8 + 0.2 * up,
                alignment: Alignment.bottomCenter,
                child: Opacity(
                  opacity: (0.72 + 0.28 * up).clamp(0, 1),
                  child: child,
                ),
              ),
            ),
            child: SizedBox.square(
              dimension: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const SvgArt('sprites/tooth_plain', width: 56),
                  Transform.translate(
                    offset: const Offset(0, -6),
                    child: SvgArt(item.icon, width: 23),
                  ),
                ],
              ),
            ),
          ),
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Text(
              item.label,
              maxLines: 1,
              style: AppText.body(14, color: AppColors.ink, weight: 900),
            ),
          ),
        ],
      ),
    ),
  );
}

class _GumPainter extends CustomPainter {
  const _GumPainter();

  @override
  void paint(Canvas canvas, Size size) {
    Path wave(double top, double height) {
      final path = Path()..moveTo(0, top);
      for (var x = 0.0; x <= size.width; x += 4) {
        path.lineTo(x, top - height * cos(x / size.width * 6 * pi));
      }
      return path
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
    }

    // The gums rise a little between the teeth.
    canvas
      ..drawPath(wave(24, 6), Paint()..color = AppColors.gumLight)
      ..drawPath(wave(30, 6), Paint()..color = AppColors.gum);
  }

  @override
  bool shouldRepaint(_GumPainter old) => false;
}
