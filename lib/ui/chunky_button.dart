import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// A thick button that really goes down when you press it.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.color = AppColors.mint,
    this.edgeColor = AppColors.mintDark,
    this.depth = 6,
    this.radius = 22,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    this.semanticLabel,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Color color;
  final Color edgeColor;
  final double depth;
  final double radius;
  final EdgeInsets padding;
  final String? semanticLabel;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;

  void _setDown(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  void _press() {
    HapticFeedback.mediumImpact();
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final shape = BorderRadius.circular(widget.radius);
    final sink = _down && enabled ? widget.depth - 1 : 0.0;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: enabled ? _press : null,
      child: FocusableActionDetector(
        enabled: enabled,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _press(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: (_) => _setDown(true),
          onTapUp: (_) => _setDown(false),
          onTapCancel: () => _setDown(false),
          onTap: enabled ? _press : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: enabled ? widget.edgeColor : AppColors.line,
              borderRadius: shape,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              margin: EdgeInsets.only(bottom: widget.depth),
              transform: Matrix4.translationValues(0, sink, 0),
              child: Container(
                decoration: BoxDecoration(
                  color: enabled ? widget.color : AppColors.cardRaised,
                  borderRadius: shape,
                ),
                padding: widget.padding,
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: DefaultTextStyle(
                    style: AppText.display(
                      20,
                      color: enabled ? AppColors.ink : AppColors.textDim,
                    ),
                    textAlign: TextAlign.center,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
