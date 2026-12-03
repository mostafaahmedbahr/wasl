import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_brand_mark.dart';

/// Brand mark, title and subtitle above the reset form.
class ResetPasswordHeader extends StatelessWidget {
  const ResetPasswordHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      children: [
        const AuthBrandMark(size: 80),
        SizedBox(height: 18.sp),
        Text(
          strings.authResetTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: 24.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 8.sp),
        Text(
          strings.authResetSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.8),
            fontSize: 13.sp,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}
