import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// Two or more options next to each other, one of them chosen.
class PillToggle<T> extends StatelessWidget {
  const PillToggle({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.space,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        for (final MapEntry(key: option, value: label) in options.entries)
          Expanded(child: _pill(option, label)),
      ],
    ),
  );

  Widget _pill(T option, String label) {
    final chosen = option == value;
    void choose() {
      HapticFeedback.selectionClick();
      onChanged(option);
    }

    return Semantics(
      button: true,
      selected: chosen,
      onTap: choose,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: choose,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: chosen ? AppColors.sun : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppText.body(
                15,
                weight: 800,
                color: chosen ? AppColors.ink : AppColors.textDim,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
