import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

/// Animated pagination dots for the onboarding pages.
class OnboardingIndicator extends StatelessWidget {
  const OnboardingIndicator({
    required this.index,
    required this.count,
    super.key,
  });

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (dotIndex) {
        final active = dotIndex == index;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.symmetric(horizontal: 4.r),
          width: active ? 24.r : 7.r,
          height: 7.r,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: active
                ? AppColors.accent
                : Colors.white.withValues(alpha: 0.22),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.45),
                      blurRadius: 10.r,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}
