import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';

/// Branded text field shared by every form; [tone] picks dark or light.
///
/// Pass [onToggleObscure] to get a show/hide password button.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    required this.label,
    this.tone = AppInputTone.dark,
    this.hint,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.obscureText = false,
    this.onToggleObscure,
    this.enabled = true,
    this.readOnly = false,
    this.ltr = false,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.minLines,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final AppInputTone tone;
  final String? hint;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onTap;
  final bool obscureText;
  final VoidCallback? onToggleObscure;
  final bool enabled;
  final bool readOnly;
  final bool ltr;
  final TextCapitalization textCapitalization;
  final int maxLines;
  final int? minLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: AppInputStyle.textStyle(tone),
      cursorColor: AppInputStyle.cursorColor(tone),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      validator: validator,
      enabled: enabled,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      obscureText: obscureText,
      autocorrect: !obscureText,
      enableSuggestions: !obscureText,
      textCapitalization: textCapitalization,
      textDirection: ltr ? TextDirection.ltr : null,
      textAlign: TextAlign.start,
      maxLines: maxLines,
      minLines: minLines,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: AppInputStyle.decoration(
        tone: tone,
        label: label,
        hint: hint,
        helperText: helperText,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 19.r),
        suffixIcon: _buildSuffix(context),
      ),
    );
  }

  Widget? _buildSuffix(BuildContext context) {
    if (onToggleObscure == null) return suffixIcon;
    return IconButton(
      onPressed: onToggleObscure,
      tooltip: obscureText
          ? context.strings.authShowPassword
          : context.strings.authHidePassword,
      icon: Icon(
        obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 19.r,
      ),
    );
  }
}
