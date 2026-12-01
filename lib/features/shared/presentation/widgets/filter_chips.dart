import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

class FilterChips extends StatelessWidget {
  const FilterChips({
    required this.values,
    required this.selected,
    required this.onSelected,
    this.labelFor,
    super.key,
  });

  final List<String> values;
  final String selected;
  final ValueChanged<String> onSelected;
  final String Function(String)? labelFor;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: values
            .map(
              (value) => Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(labelFor?.call(value) ?? value),
                  selected: selected == value,
                  onSelected: (_) => onSelected(value),
                  selectedColor: WaslColors.primary.withValues(alpha: 0.14),
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    color: selected == value
                        ? WaslColors.primary
                        : WaslColors.muted,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
