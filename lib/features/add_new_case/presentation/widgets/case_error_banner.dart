import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';

/// Light-theme error notice used above the active case step.
class CaseErrorBanner extends StatelessWidget {
  const CaseErrorBanner({required this.message, this.onDismiss, super.key});

  final String message;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.r),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, size: 18.r, color: AppColors.error),
          SizedBox(width: 8.r),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 12.sp,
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
                color: AppColors.muted,
              ),
            ),
        ],
      ),
    );
  }
}
