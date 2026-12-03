import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';

/// Shared dark input styling for text fields and dropdowns.
InputDecoration authInputDecoration({
  required BuildContext context,
  required String label,
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  final muted = AppColors.onSplashMuted;

  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.045),
    contentPadding: EdgeInsets.symmetric(horizontal: 16.r, vertical: 15.r),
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
      fontSize: 13.5.sp,
    ),
    floatingLabelStyle: TextStyle(
      color: AppColors.accent,
      fontSize: 12.5.sp,
      fontWeight: FontWeight.w600,
    ),
    hintStyle: TextStyle(
      color: muted.withValues(alpha: 0.38),
      fontSize: 13.5.sp,
    ),
    errorStyle: TextStyle(color: AppColors.onSplashError, fontSize: 11.5.sp),
    prefixIconColor: muted.withValues(alpha: 0.72),
    suffixIconColor: muted.withValues(alpha: 0.72),
  );
}

TextStyle authInputTextStyle(BuildContext context) {
  return TextStyle(color: AppColors.onSplash, fontSize: 14.5.sp, height: 1.35);
}

OutlineInputBorder _border(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: width),
  );
}
