import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';

/// Inline, localized failure notice used above auth form actions.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.onSplashError.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18.r,
            color: AppColors.onSplashError,
          ),
          SizedBox(width: 8.r),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.onSplashError,
                fontSize: 12.5.sp,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
