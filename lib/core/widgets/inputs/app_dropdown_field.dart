import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/widgets/inputs/app_input_style.dart';

/// Dropdown that shares [AppInputStyle] with the text fields.
///
/// `DropdownButtonFormField` only reads [initialValue] once; set
/// [syncWithValue] when the value can change from outside (for example a
/// parent clearing a dependent field) so the field is rebuilt.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    required this.initialValue,
    required this.items,
    required this.onChanged,
    required this.label,
    this.tone = AppInputTone.dark,
    this.hint,
    this.validator,
    this.prefixIcon,
    this.enabled = true,
    this.syncWithValue = false,
    super.key,
  });

  final T? initialValue;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String label;
  final AppInputTone tone;
  final String? hint;
  final FormFieldValidator<T>? validator;
  final IconData? prefixIcon;
  final bool enabled;
  final bool syncWithValue;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      key: syncWithValue ? ValueKey('$label-$initialValue-$enabled') : null,
      initialValue: initialValue,
      items: items,
      onChanged: enabled ? onChanged : null,
      isExpanded: true,
      menuMaxHeight: 360.r,
      dropdownColor: AppInputStyle.menuColor(tone),
      borderRadius: BorderRadius.circular(AppInputStyle.radius(tone)),
      icon: Icon(
        Icons.expand_more_rounded,
        color: AppInputStyle.iconColor(tone),
        size: 20.r,
      ),
      style: AppInputStyle.textStyle(tone),
      hint: hint == null
          ? null
          : Text(hint!, style: AppInputStyle.hintStyle(tone)),
      decoration: AppInputStyle.decoration(
        tone: tone,
        label: label,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 19.r),
      ),
      validator: validator,
    );
  }
}
