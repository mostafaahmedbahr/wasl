import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    final strings = context.strings;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 9.r),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17.r, color: AppColors.accent),
          SizedBox(width: 8.r),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.onSplash,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onChange,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accent,
              minimumSize: Size(0, 30.r),
              padding: EdgeInsets.symmetric(horizontal: 6.r),
              textStyle: TextStyle(
                fontSize: 11.5.sp,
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
