import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';

/// Bordered switch row used for yes/no case questions.
class CaseSwitchField extends StatelessWidget {
  const CaseSwitchField({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    // Wrap SwitchListTile in Material to fix ink splash visibility
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.border),
        ),
        child: SwitchListTile.adaptive(
          value: value,
          onChanged: onChanged,
          contentPadding: EdgeInsets.symmetric(horizontal: 14.r, vertical: 2.r),
          title: Text(
            title,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          subtitle: subtitle == null
              ? null
              : Padding(
                  padding: EdgeInsets.only(top: 2.r),
                  child: Text(
                    subtitle!,
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 11.5.sp,
                      height: 1.4,
                    ),
                  ),
                ),
          activeThumbColor: AppColors.primary,
        ),
      ),
    );
  }
}
