import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/widgets/app_selectable_chip.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';

/// Horizontally scrolling single-choice filter chips.
class AppFilterChips<T> extends StatelessWidget {
  const AppFilterChips({
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    super.key,
  });

  final List<T> options;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in options) ...[
            AppSelectableChip(
              tone: AppInputTone.light,
              label: labelOf(option),
              selected: option == selected,
              fontSize: 12,
              onTap: () => onSelected(option),
            ),
            SizedBox(width: 8.r),
          ],
        ],
      ),
    );
  }
}
