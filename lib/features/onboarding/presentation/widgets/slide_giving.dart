import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import 'onboarding_slide.dart';

/// Slide 1 — one platform that connects charity work.
class SlideGiving extends StatelessWidget {
  const SlideGiving({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return OnboardingSlide(
      imagePath: 'assets/images/onboarding_giving.png',
      icon: Icons.volunteer_activism_outlined,
      title: strings.onboardingTitle1,
      body: strings.onboardingBody1,
      step: 1,
      total: 3,
    );
  }
}
