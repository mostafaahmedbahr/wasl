import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Explains that a charity profile stays pending until admin approval.
class RegisterCharityNote extends StatelessWidget {
  const RegisterCharityNote({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Container(
      padding: EdgeInsets.all(screen.scale(11)),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(screen.scale(13)),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: screen.scale(16),
            color: AppColors.accent,
          ),
          SizedBox(width: screen.scale(7)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.onSplashMuted.withValues(alpha: 0.82),
                fontSize: screen.sp(11.5),
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
