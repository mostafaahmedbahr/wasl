import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_brand_mark.dart';

/// Brand mark, title and subtitle above the sign-in form.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      children: [
        const AuthBrandMark(size: 84),
        SizedBox(height: 18.sp),
        Text(
          strings.authLoginTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: 26.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 8.sp),
        Text(
          strings.authLoginSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.8),
            fontSize: 13.5.sp,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}
