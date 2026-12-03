import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';

/// Selectable account-type card used on the first sign-up step.
class AuthAccountTypeCard extends StatelessWidget {
  const AuthAccountTypeCard({
    required this.title,
    required this.hint,
    required this.icon,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String title;
  final String hint;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20.r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.accent.withValues(alpha: 0.12)
                  : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: selected
                    ? AppColors.accent.withValues(alpha: 0.75)
                    : Colors.white.withValues(alpha: 0.1),
                width: selected ? 1.4 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent.withValues(
                      alpha: selected ? 0.2 : 0.1,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 22.r,
                    color: selected
                        ? AppColors.accent
                        : AppColors.onSplashMuted.withValues(alpha: 0.75),
                  ),
                ),
                SizedBox(width: 12.r),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: AppColors.onSplash,
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4.sp),
                      Text(
                        hint,
                        style: TextStyle(
                          color: AppColors.onSplashMuted.withValues(
                            alpha: 0.78,
                          ),
                          fontSize: 12.5.sp,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.r),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: selected
                      ? Icon(
                          Icons.check_circle_rounded,
                          key: const ValueKey('selected'),
                          size: 22.r,
                          color: AppColors.accent,
                        )
                      : Icon(
                          Icons.radio_button_unchecked_rounded,
                          key: const ValueKey('unselected'),
                          size: 22.r,
                          color: AppColors.onSplashMuted.withValues(
                            alpha: 0.35,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
