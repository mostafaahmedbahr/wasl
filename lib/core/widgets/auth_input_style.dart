import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Shared dark input styling for text fields and dropdowns.
InputDecoration authInputDecoration({
  required BuildContext context,
  required String label,
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  final screen = context.screen;
  final muted = AppColors.onSplashMuted;

  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.045),
    contentPadding: EdgeInsets.symmetric(
      horizontal: screen.scale(16),
      vertical: screen.scale(15),
    ),
    border: _border(Colors.white.withValues(alpha: 0.12)),
    enabledBorder: _border(Colors.white.withValues(alpha: 0.12)),
    focusedBorder: _border(
      AppColors.accent.withValues(alpha: 0.85),
      width: 1.4,
    ),
    errorBorder: _border(AppColors.onSplashError.withValues(alpha: 0.7)),
    focusedErrorBorder: _border(
      AppColors.onSplashError.withValues(alpha: 0.9),
      width: 1.4,
    ),
    labelStyle: TextStyle(
      color: muted.withValues(alpha: 0.82),
      fontSize: screen.sp(13.5),
    ),
    floatingLabelStyle: TextStyle(
      color: AppColors.accent,
      fontSize: screen.sp(12.5),
      fontWeight: FontWeight.w600,
    ),
    hintStyle: TextStyle(
      color: muted.withValues(alpha: 0.38),
      fontSize: screen.sp(13.5),
    ),
    errorStyle: TextStyle(
      color: AppColors.onSplashError,
      fontSize: screen.sp(11.5),
    ),
    prefixIconColor: muted.withValues(alpha: 0.72),
    suffixIconColor: muted.withValues(alpha: 0.72),
  );
}

TextStyle authInputTextStyle(BuildContext context) {
  return TextStyle(
    color: AppColors.onSplash,
    fontSize: context.screen.sp(14.5),
    height: 1.35,
  );
}

OutlineInputBorder _border(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: width),
  );
}
