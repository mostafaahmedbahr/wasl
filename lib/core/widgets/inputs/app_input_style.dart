import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';

/// Surface a form sits on: the dark branded auth canvas or the light app
/// canvas used by operational screens (add case, …).
enum AppInputTone { dark, light }

/// Single source of truth for form-field styling across features.
abstract final class AppInputStyle {
  static InputDecoration decoration({
    required AppInputTone tone,
    required String label,
    String? hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? helperText,
    bool isDense = false,
  }) {
    final palette = _Palette.of(tone);

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      helperText: helperText,
      helperMaxLines: 2,
      isDense: isDense,
      filled: true,
      fillColor: palette.fill,
      contentPadding: EdgeInsets.symmetric(
        horizontal: palette.horizontalPadding.r,
        vertical: palette.verticalPadding.r,
      ),
      border: _border(palette.border, palette.radius),
      enabledBorder: _border(palette.border, palette.radius),
      focusedBorder: _border(palette.focus, palette.radius, width: 1.4),
      errorBorder: _border(palette.error, palette.radius),
      focusedErrorBorder: _border(palette.error, palette.radius, width: 1.4),
      labelStyle: TextStyle(color: palette.label, fontSize: 13.5.sp),
      floatingLabelStyle: TextStyle(
        color: palette.focusText,
        fontSize: 12.5.sp,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: hintStyle(tone),
      helperStyle: TextStyle(color: palette.label, fontSize: 11.sp),
      errorStyle: TextStyle(
        color: palette.errorText,
        fontSize: 11.5.sp,
        height: 1.35,
      ),
      errorMaxLines: 3,
      prefixIconColor: palette.icon,
      suffixIconColor: palette.icon,
    );
  }

  static TextStyle textStyle(AppInputTone tone) =>
      TextStyle(color: _Palette.of(tone).text, fontSize: 14.5.sp, height: 1.35);

  static TextStyle hintStyle(AppInputTone tone) =>
      TextStyle(color: _Palette.of(tone).hint, fontSize: 13.5.sp);

  static Color cursorColor(AppInputTone tone) => _Palette.of(tone).focusText;

  static Color iconColor(AppInputTone tone) => _Palette.of(tone).icon;

  static double radius(AppInputTone tone) => _Palette.of(tone).radius.r;

  /// Popup colour for dropdown menus (`null` keeps the theme surface).
  static Color? menuColor(AppInputTone tone) =>
      tone == AppInputTone.dark ? const Color(0xFF0E2418) : null;

  static OutlineInputBorder _border(
    Color color,
    double radius, {
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius.r),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class _Palette {
  const _Palette({
    required this.fill,
    required this.border,
    required this.focus,
    required this.focusText,
    required this.error,
    required this.errorText,
    required this.label,
    required this.hint,
    required this.text,
    required this.icon,
    required this.radius,
    required this.horizontalPadding,
    required this.verticalPadding,
  });

  factory _Palette.of(AppInputTone tone) =>
      tone == AppInputTone.dark ? _dark : _light;

  static final _Palette _dark = _Palette(
    fill: Colors.white.withValues(alpha: 0.045),
    border: Colors.white.withValues(alpha: 0.12),
    focus: AppColors.accent.withValues(alpha: 0.85),
    focusText: AppColors.accent,
    error: AppColors.onSplashError.withValues(alpha: 0.8),
    errorText: AppColors.onSplashError,
    label: AppColors.onSplashMuted.withValues(alpha: 0.82),
    hint: AppColors.onSplashMuted.withValues(alpha: 0.38),
    text: AppColors.onSplash,
    icon: AppColors.onSplashMuted.withValues(alpha: 0.72),
    radius: 16,
    horizontalPadding: 16,
    verticalPadding: 15,
  );

  static final _Palette _light = _Palette(
    fill: AppColors.background,
    border: AppColors.border,
    focus: AppColors.primary,
    focusText: AppColors.primary,
    error: AppColors.error,
    errorText: AppColors.error,
    label: AppColors.muted,
    hint: AppColors.muted.withValues(alpha: 0.55),
    text: AppColors.text,
    icon: AppColors.primary.withValues(alpha: 0.8),
    radius: 14,
    horizontalPadding: 14,
    verticalPadding: 14,
  );

  final Color fill;
  final Color border;
  final Color focus;
  final Color focusText;
  final Color error;
  final Color errorText;
  final Color label;
  final Color hint;
  final Color text;
  final Color icon;
  final double radius;
  final double horizontalPadding;
  final double verticalPadding;
}
