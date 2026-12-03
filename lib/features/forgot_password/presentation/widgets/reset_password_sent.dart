import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_brand_mark.dart';
import 'package:wasl/core/widgets/auth_panel.dart';
import 'package:wasl/core/widgets/auth_primary_button.dart';

/// Neutral confirmation shown after a reset request (REG-11).
class ResetPasswordSent extends StatelessWidget {
  const ResetPasswordSent({required this.onBackToSignIn, super.key});

  final VoidCallback onBackToSignIn;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      children: [
        const AuthBrandMark(size: 80),
        SizedBox(height: 20.sp),
        AuthPanel(
          child: Column(
            children: [
              Icon(
                Icons.mark_email_read_outlined,
                size: 44.r,
                color: AppColors.accent,
              ),
              SizedBox(height: 14.sp),
              Text(
                strings.authResetSentTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.onSplash,
                  fontSize: 21.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 10.sp),
              Text(
                strings.authResetNeutral,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.onSplashMuted.withValues(alpha: 0.84),
                  fontSize: 13.sp,
                  height: 1.6,
                ),
              ),
              SizedBox(height: 20.sp),
              AuthPrimaryButton(
                label: strings.authBackToSignIn,
                onPressed: onBackToSignIn,
                icon: Icons.login_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
