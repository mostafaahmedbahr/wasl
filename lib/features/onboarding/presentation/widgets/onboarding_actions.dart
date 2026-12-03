import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Back / next (or get-started) actions for the carousel.
class OnboardingActions extends StatelessWidget {
  const OnboardingActions({
    required this.canGoBack,
    required this.isLast,
    required this.onBack,
    required this.onAdvance,
    required this.onFinish,
    super.key,
  });

  final bool canGoBack;
  final bool isLast;
  final VoidCallback onBack;
  final VoidCallback onAdvance;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding,
        14.sp,
        context.pagePadding,
        20.sp,
      ),
      child: Row(
        children: [
          if (canGoBack)
            OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                minimumSize: Size(96.r, 54.r),
                foregroundColor: AppColors.onSplash,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
              ),
              child: Text(strings.back),
            ),
          const Spacer(),
          FilledButton(
            onPressed: isLast ? onFinish : onAdvance,
            style: FilledButton.styleFrom(
              minimumSize: Size(148.r, 54.r),
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.onAccent,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                isLast ? strings.onboardingGetStarted : strings.onboardingNext,
                key: ValueKey(isLast),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
