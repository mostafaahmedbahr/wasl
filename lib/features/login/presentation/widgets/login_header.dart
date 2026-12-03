import 'package:flutter/material.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_brand_mark.dart';

/// Brand mark, title and subtitle above the sign-in form.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return Column(
      children: [
        const AuthBrandMark(size: 84),
        SizedBox(height: screen.sp(18)),
        Text(
          strings.authLoginTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: screen.sp(26),
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: screen.sp(8)),
        Text(
          strings.authLoginSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.8),
            fontSize: screen.sp(13.5),
            height: 1.55,
          ),
        ),
      ],
    );
  }
}
