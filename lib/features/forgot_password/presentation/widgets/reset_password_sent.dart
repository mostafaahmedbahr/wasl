import 'package:flutter/material.dart';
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
    final screen = context.screen;
    final strings = context.strings;

    return Column(
      children: [
        const AuthBrandMark(size: 80),
        SizedBox(height: screen.sp(20)),
        AuthPanel(
          child: Column(
            children: [
              Icon(
                Icons.mark_email_read_outlined,
                size: screen.scale(44),
                color: AppColors.accent,
              ),
              SizedBox(height: screen.sp(14)),
              Text(
                strings.authResetSentTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.onSplash,
                  fontSize: screen.sp(21),
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: screen.sp(10)),
              Text(
                strings.authResetNeutral,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.onSplashMuted.withValues(alpha: 0.84),
                  fontSize: screen.sp(13),
                  height: 1.6,
                ),
              ),
              SizedBox(height: screen.sp(20)),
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
