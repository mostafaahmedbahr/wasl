import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// "New to WASL?" prompt linking to the register screen.
class LoginFooter extends StatelessWidget {
  const LoginFooter({required this.onRegister, super.key});

  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          strings.authNoAccount,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.8),
            fontSize: 13.sp,
          ),
        ),
        TextButton(
          onPressed: onRegister,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.accent,
            textStyle: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
          ),
          child: Text(strings.authCreateAccount),
        ),
      ],
    );
  }
}
