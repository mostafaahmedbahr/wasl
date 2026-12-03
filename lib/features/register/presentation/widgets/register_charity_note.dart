import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';

/// Explains that a charity profile stays pending until admin approval.
class RegisterCharityNote extends StatelessWidget {
  const RegisterCharityNote({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(11.r),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(13.r),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 16.r, color: AppColors.accent),
          SizedBox(width: 7.r),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.onSplashMuted.withValues(alpha: 0.82),
                fontSize: 11.5.sp,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
