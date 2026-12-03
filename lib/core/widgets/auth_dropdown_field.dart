import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_input_style.dart';

/// Dark dropdown that shares the text-field decoration.
class AuthDropdownField<T> extends StatelessWidget {
  const AuthDropdownField({
    required this.initialValue,
    required this.items,
    required this.onChanged,
    required this.label,
    this.hint,
    this.validator,
    this.prefixIcon,
    this.enabled = true,
    super.key,
  });

  final T? initialValue;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String label;
  final String? hint;
  final FormFieldValidator<T>? validator;
  final IconData? prefixIcon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: initialValue,
      items: items,
      onChanged: enabled ? onChanged : null,
      isExpanded: true,
      dropdownColor: const Color(0xFF0E2418),
      borderRadius: BorderRadius.circular(16.r),
      icon: Icon(
        Icons.expand_more_rounded,
        color: AppColors.onSplashMuted.withValues(alpha: 0.7),
        size: 20.r,
      ),
      style: authInputTextStyle(context),
      hint: hint == null
          ? null
          : Text(
              hint!,
              style: TextStyle(
                color: AppColors.onSplashMuted.withValues(alpha: 0.38),
                fontSize: 13.5.sp,
              ),
            ),
      decoration: authInputDecoration(
        context: context,
        label: label,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 19.r),
      ),
      validator: validator,
    );
  }
}
