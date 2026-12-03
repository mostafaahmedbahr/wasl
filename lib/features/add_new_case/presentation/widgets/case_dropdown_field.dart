import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_input_style.dart';

/// Dropdown that shares the light case-field styling.
class CaseDropdownField<T> extends StatelessWidget {
  const CaseDropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.prefixIcon,
    this.validator,
    this.enabled = true,
    super.key,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? hint;
  final IconData? prefixIcon;
  final FormFieldValidator<T>? validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return DropdownButtonFormField<T>(
      key: ValueKey('$label-$value-$enabled'),
      initialValue: value,
      items: items,
      onChanged: enabled ? onChanged : null,
      isExpanded: true,
      menuMaxHeight: screen.scale(360),
      borderRadius: BorderRadius.circular(screen.scale(14)),
      icon: Icon(
        Icons.expand_more_rounded,
        color: AppColors.muted,
        size: screen.scale(20),
      ),
      style: TextStyle(
        color: AppColors.text,
        fontSize: screen.sp(14),
        height: 1.4,
      ),
      hint: hint == null
          ? null
          : Text(
              hint!,
              style: TextStyle(
                color: AppColors.muted.withValues(alpha: 0.55),
                fontSize: screen.sp(13),
              ),
            ),
      decoration: caseInputDecoration(
        context: context,
        label: label,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: screen.scale(19)),
      ),
      validator: validator,
    );
  }
}
