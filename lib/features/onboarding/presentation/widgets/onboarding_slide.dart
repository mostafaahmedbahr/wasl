import 'package:flutter/material.dart';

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
    final screen = context.screen;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: screen.pagePadding,
        vertical: screen.sp(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OnboardingImageCard(imagePath: page.imagePath, icon: page.icon),
          SizedBox(height: screen.sp(24)),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OnboardingStepLabel(step: step, total: total),
          ),
          SizedBox(height: screen.sp(10)),
          Text(
            page.title,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: screen.sp(26),
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          SizedBox(height: screen.sp(10)),
          Text(
            page.body,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: AppColors.onSplashMuted.withValues(alpha: 0.78),
              fontSize: screen.sp(14.5),
              height: 1.65,
            ),
          ),
          SizedBox(height: screen.sp(12)),
        ],
      ),
    );
  }
}
