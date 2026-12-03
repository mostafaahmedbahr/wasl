import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Brand eyebrow and skip action above the carousel.
class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({required this.onSkip, super.key});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.pagePadding,
        vertical: 6.sp,
      ),
      child: Row(
        children: [
          Text(
            'W A S L',
            style: TextStyle(
              color: AppColors.accent.withValues(alpha: 0.75),
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.onSplashMuted,
              textStyle: const TextStyle(fontWeight: FontWeight.w600),
            ),
            child: Text(context.strings.onboardingSkip),
          ),
        ],
      ),
    );
  }
}
