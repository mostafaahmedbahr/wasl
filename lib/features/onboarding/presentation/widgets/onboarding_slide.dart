import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../models/onboarding_page_data.dart';
import 'onboarding_image_card.dart';
import 'onboarding_step_label.dart';

/// One scrollable onboarding page: illustration, step, title and body.
class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({
    required this.page,
    required this.step,
    required this.total,
    super.key,
  });

  final OnboardingPageData page;
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: context.pagePadding,
        vertical: 8.sp,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OnboardingImageCard(imagePath: page.imagePath, icon: page.icon),
          SizedBox(height: 24.sp),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OnboardingStepLabel(step: step, total: total),
          ),
          SizedBox(height: 10.sp),
          Text(
            page.title,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: 26.sp,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          SizedBox(height: 10.sp),
          Text(
            page.body,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: AppColors.onSplashMuted.withValues(alpha: 0.78),
              fontSize: 14.5.sp,
              height: 1.65,
            ),
          ),
          SizedBox(height: 12.sp),
        ],
      ),
    );
  }
}
