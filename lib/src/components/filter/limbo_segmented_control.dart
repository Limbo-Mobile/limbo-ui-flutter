import 'package:flutter/material.dart';
import 'package:limbo_ui_flutter/src/core/limbo_colors.dart';
import 'package:limbo_ui_flutter/src/core/limbo_configuration.dart';
import 'package:limbo_ui_flutter/src/core/limbo_tokens.dart';

/// A full-width segmented control with animated selection.
///
/// Renders [options] as equal-width tap targets inside a white pill.
/// The selected segment is a brand-tinted pill with bold brand text;
/// unselected segments are transparent.
///
/// ```dart
/// LimboSegmentedControl<MyEnum>(
///   options: MyEnum.values,
///   selected: currentValue,
///   labelOf: (v) => v.label,
///   onSelected: (v) => setState(() => currentValue = v),
/// )
/// ```
class LimboSegmentedControl<T> extends StatelessWidget {
  final List<T> options;
  final T selected;
  final String Function(T) labelOf;
  final void Function(T) onSelected;

  const LimboSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final pill = BorderRadius.circular(LimboTokens.rPill);

    return Container(
      decoration: BoxDecoration(
        color: LimboColors.white,
        borderRadius: pill,
        border: Border.all(color: LimboColors.backgroundObject),
        boxShadow: [
          BoxShadow(
            color: LimboColors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(LimboTokens.s4),
      child: Row(
        children: options.map((option) {
          final isSelected = option == selected;
          return Expanded(
            child: Semantics(
              button: true,
              selected: isSelected,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(option),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    color: LimboColors.primary
                        .withValues(alpha: isSelected ? 0.14 : 0),
                    borderRadius: pill,
                  ),
                  child: Text(
                    labelOf(option),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LimboConfiguration().textStyle(TextStyle(
                      fontSize: 15,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w400,
                      color: isSelected
                          ? LimboColors.primary
                          : LimboColors.textPrimary,
                      height: 1.3,
                    )),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
