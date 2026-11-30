import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import 'onboarding_slide.dart';

/// Slide 3 — transparent, receipt-backed impact.
class SlideImpact extends StatelessWidget {
  const SlideImpact({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return OnboardingSlide(
      imagePath: 'assets/images/onboarding_impact.png',
      icon: Icons.verified_outlined,
      title: strings.onboardingTitle3,
      body: strings.onboardingBody3,
      step: 3,
      total: 3,
    );
  }
}
