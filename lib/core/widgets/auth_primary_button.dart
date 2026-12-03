import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Gold primary action with an inline loading state.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(screen.scale(54)),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.38),
        disabledForegroundColor: AppColors.onAccent.withValues(alpha: 0.7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(screen.scale(16)),
        ),
        textStyle: TextStyle(
          fontSize: screen.sp(15),
          fontWeight: FontWeight.w700,
        ),
      ),
      child: isLoading
          ? SizedBox(
              width: screen.scale(20),
              height: screen.scale(20),
              child: const CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppColors.onAccent,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: screen.scale(18)),
                  SizedBox(width: screen.scale(8)),
                ],
                Text(label),
              ],
            ),
    );
  }
}
