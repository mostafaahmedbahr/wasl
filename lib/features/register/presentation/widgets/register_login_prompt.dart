import 'package:flutter/material.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// "Already have an account?" footer used on both sign-up steps.
class RegisterLoginPrompt extends StatelessWidget {
  const RegisterLoginPrompt({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          strings.authHaveAccount,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.8),
            fontSize: screen.sp(13),
          ),
        ),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.accent,
            textStyle: TextStyle(
              fontSize: screen.sp(13),
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(strings.authSignIn),
        ),
      ],
    );
  }
}
