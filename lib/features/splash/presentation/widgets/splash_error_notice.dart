import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Shown only if splash bootstrap work fails.
class SplashErrorNotice extends StatelessWidget {
  const SplashErrorNotice({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.error_outline_rounded,
          color: AppColors.onSplashError,
          size: 24.r,
        ),
        SizedBox(height: 8.sp),
        Text(
          strings.splashError,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.onSplashError, fontSize: 13.sp),
        ),
        TextButton.icon(
          onPressed: onRetry,
          icon: Icon(Icons.refresh_rounded, size: 18.r),
          label: Text(strings.retry),
          style: TextButton.styleFrom(foregroundColor: AppColors.accent),
        ),
      ],
    );
  }
}
