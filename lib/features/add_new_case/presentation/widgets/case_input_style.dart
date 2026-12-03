import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Light-theme decoration shared by the case form fields.
InputDecoration caseInputDecoration({
  required BuildContext context,
  required String label,
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
  String? helperText,
  bool isDense = false,
}) {
  final screen = context.screen;

  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    helperText: helperText,
    helperMaxLines: 2,
    isDense: isDense,
    filled: true,
    fillColor: AppColors.background,
    contentPadding: EdgeInsets.symmetric(
      horizontal: screen.scale(14),
      vertical: screen.scale(14),
    ),
    border: _border(AppColors.border),
    enabledBorder: _border(AppColors.border),
    focusedBorder: _border(AppColors.primary, width: 1.5),
    errorBorder: _border(AppColors.error),
    focusedErrorBorder: _border(AppColors.error, width: 1.5),
    labelStyle: TextStyle(
      color: AppColors.muted,
      fontSize: screen.sp(13),
    ),
    floatingLabelStyle: TextStyle(
      color: AppColors.primary,
      fontSize: screen.sp(12.5),
      fontWeight: FontWeight.w700,
    ),
    hintStyle: TextStyle(
      color: AppColors.muted.withValues(alpha: 0.55),
      fontSize: screen.sp(13),
    ),
    helperStyle: TextStyle(
      color: AppColors.muted,
      fontSize: screen.sp(11),
      height: 1.4,
    ),
    errorStyle: TextStyle(
      color: AppColors.error,
      fontSize: screen.sp(11),
      height: 1.35,
    ),
    errorMaxLines: 3,
    prefixIconColor: AppColors.primary.withValues(alpha: 0.8),
    suffixIconColor: AppColors.muted,
  );
}

OutlineInputBorder _border(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: width),
  );
}
