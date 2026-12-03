import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';

/// Inline, localized failure notice; optionally dismissible.
class AppErrorBanner extends StatelessWidget {
  const AppErrorBanner({
    required this.message,
    this.tone = AppInputTone.dark,
    this.onDismiss,
    this.margin,
    super.key,
  });

  final String message;
  final AppInputTone tone;
  final VoidCallback? onDismiss;
  final EdgeInsetsGeometry? margin;

  bool get _isDark => tone == AppInputTone.dark;

  @override
  Widget build(BuildContext context) {
    final accent = _isDark ? AppColors.onSplashError : AppColors.error;

    return Container(
      width: double.infinity,
      margin: margin,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: _isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, size: 18.r, color: accent),
          SizedBox(width: 8.r),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: _isDark ? AppColors.onSplashError : AppColors.text,
                fontSize: 12.5.sp,
                height: 1.45,
              ),
            ),
          ),
          if (onDismiss != null)
            IconButton(
              onPressed: onDismiss,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: BoxConstraints(minWidth: 26.r, minHeight: 26.r),
              icon: Icon(
                Icons.close_rounded,
                size: 16.r,
                color: _isDark ? AppColors.onSplashMuted : AppColors.muted,
              ),
            ),
        ],
      ),
    );
  }
}
