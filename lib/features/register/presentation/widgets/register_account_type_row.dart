import 'package:flutter/material.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Selected account type banner with a "change" action.
class RegisterAccountTypeRow extends StatelessWidget {
  const RegisterAccountTypeRow({
    required this.label,
    required this.icon,
    required this.onChange,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screen.scale(12),
        vertical: screen.scale(9),
      ),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(screen.scale(14)),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, size: screen.scale(17), color: AppColors.accent),
          SizedBox(width: screen.scale(8)),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.onSplash,
                fontSize: screen.sp(13),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onChange,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accent,
              minimumSize: Size(0, screen.scale(30)),
              padding: EdgeInsets.symmetric(horizontal: screen.scale(6)),
              textStyle: TextStyle(
                fontSize: screen.sp(11.5),
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(strings.authChangeType),
          ),
        ],
      ),
    );
  }
}
