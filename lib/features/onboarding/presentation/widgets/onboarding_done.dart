import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Closing panel shown when the intro is finished and no next screen exists.
class OnboardingDone extends StatelessWidget {
  const OnboardingDone({required this.onReplay, super.key});

  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Center(
      child: SingleChildScrollView(
        padding: context.pageInsets,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CheckBadge(size: 96.r),
            SizedBox(height: 26.sp),
            Text(
              strings.onboardingDoneTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.onSplash,
                fontSize: 26.sp,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            SizedBox(height: 10.sp),
            Text(
              strings.onboardingDoneBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.onSplashMuted.withValues(alpha: 0.78),
                fontSize: 14.5.sp,
                height: 1.65,
              ),
            ),
            SizedBox(height: 28.sp),
            OutlinedButton.icon(
              onPressed: onReplay,
              icon: Icon(Icons.replay_rounded, size: 18.r),
              label: Text(strings.onboardingReplay),
              style: OutlinedButton.styleFrom(
                minimumSize: Size(180.r, 50.r),
                foregroundColor: AppColors.onSplash,
                side: BorderSide(
                  color: AppColors.accent.withValues(alpha: 0.55),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckBadge extends StatelessWidget {
  const _CheckBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.splashMiddle,
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.65),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.28),
            blurRadius: size * 0.45,
          ),
        ],
      ),
      child: Icon(
        Icons.check_rounded,
        size: size * 0.46,
        color: AppColors.accent,
      ),
    );
  }
}
