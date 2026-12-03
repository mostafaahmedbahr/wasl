import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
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
    final screen = context.screen;

    return DropdownButtonFormField<T>(
      initialValue: initialValue,
      items: items,
      onChanged: enabled ? onChanged : null,
      isExpanded: true,
      dropdownColor: const Color(0xFF0E2418),
      borderRadius: BorderRadius.circular(screen.scale(16)),
      icon: Icon(
        Icons.expand_more_rounded,
        color: AppColors.onSplashMuted.withValues(alpha: 0.7),
        size: screen.scale(20),
      ),
      style: authInputTextStyle(context),
      hint: hint == null
          ? null
          : Text(
              hint!,
              style: TextStyle(
                color: AppColors.onSplashMuted.withValues(alpha: 0.38),
                fontSize: screen.sp(13.5),
              ),
            ),
      decoration: authInputDecoration(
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
