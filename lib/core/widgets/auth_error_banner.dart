import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Inline, localized failure notice used above auth form actions.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screen.scale(12)),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(screen.scale(14)),
        border: Border.all(
          color: AppColors.onSplashError.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: screen.scale(18),
            color: AppColors.onSplashError,
          ),
          SizedBox(width: screen.scale(8)),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.onSplashError,
                fontSize: screen.sp(12.5),
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
