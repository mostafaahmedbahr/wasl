import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import 'onboarding_slide.dart';

/// Slide 2 — privacy and secure matching.
class SlidePrivacy extends StatelessWidget {
  const SlidePrivacy({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return OnboardingSlide(
      imagePath: 'assets/images/onboarding_privacy.png',
      icon: Icons.privacy_tip_outlined,
      title: strings.onboardingTitle2,
      body: strings.onboardingBody2,
      step: 2,
      total: 3,
    );
  }
}
