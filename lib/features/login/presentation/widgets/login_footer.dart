import 'package:flutter/material.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// "New to WASL?" prompt linking to the register screen.
class LoginFooter extends StatelessWidget {
  const LoginFooter({required this.onRegister, super.key});

  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          strings.authNoAccount,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.8),
            fontSize: screen.sp(13),
          ),
        ),
        TextButton(
          onPressed: onRegister,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.accent,
            textStyle: TextStyle(
              fontSize: screen.sp(13),
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(strings.authCreateAccount),
        ),
      ],
    );
  }
}
