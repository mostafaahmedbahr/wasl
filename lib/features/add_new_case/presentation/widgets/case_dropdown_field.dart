import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    return DropdownButtonFormField<T>(
      key: ValueKey('$label-$value-$enabled'),
      initialValue: value,
      items: items,
      onChanged: enabled ? onChanged : null,
      isExpanded: true,
      menuMaxHeight: 360.r,
      borderRadius: BorderRadius.circular(14.r),
      icon: Icon(Icons.expand_more_rounded, color: AppColors.muted, size: 20.r),
      style: TextStyle(color: AppColors.text, fontSize: 14.sp, height: 1.4),
      hint: hint == null
          ? null
          : Text(
              hint!,
              style: TextStyle(
                color: AppColors.muted.withValues(alpha: 0.55),
                fontSize: 13.sp,
              ),
            ),
      decoration: caseInputDecoration(
        context: context,
        label: label,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 19.r),
      ),
      validator: validator,
    );
  }
}
