import 'package:flutter/material.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_input_style.dart';

/// Dark, branded text field with optional LTR input (email, phone, password).
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.obscureText = false,
    this.onFieldSubmitted,
    this.onToggleObscure,
    this.enabled = true,
    this.ltr = false,
    this.readOnly = false,
    this.onTap,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.minLines,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final VoidCallback? onToggleObscure;
  final bool enabled;
  final bool ltr;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextCapitalization textCapitalization;
  final int maxLines;
  final int? minLines;
  final void Function(String)? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return TextFormField(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: controller,
      style: authInputTextStyle(context),
      cursorColor: AppColors.accent,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      validator: validator,
      enabled: enabled,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      obscureText: obscureText,
      autocorrect: !obscureText,
      enableSuggestions: !obscureText,
      textCapitalization: textCapitalization,
      textDirection: ltr ? TextDirection.ltr : null,
      textAlign: TextAlign.start,
      maxLines: maxLines,
      minLines: minLines,
      onFieldSubmitted: onFieldSubmitted,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: authInputDecoration(
        context: context,
        label: label,
        hint: hint,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: screen.scale(19)),
        suffixIcon: _buildSuffix(context),
      ),
    );
  }

  Widget? _buildSuffix(BuildContext context) {
    if (onToggleObscure != null) {
      return IconButton(
        onPressed: onToggleObscure,
        tooltip: obscureText
            ? context.strings.authShowPassword
            : context.strings.authHidePassword,
        icon: Icon(
          obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          size: context.screen.scale(19),
        ),
      );
    }
    return suffixIcon;
  }
}
