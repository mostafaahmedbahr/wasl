import 'package:flutter/material.dart';

import '../../../../core/config/app_assets.dart';
import '../../../../core/lang/app_strings.dart';
import 'onboarding_page_data.dart';

/// Builds the localized page list for the carousel.
List<OnboardingPageData> buildOnboardingPages(AppStrings strings) {
  return [
    OnboardingPageData(
      imagePath: AppAssets.onboardingGiving,
      icon: Icons.volunteer_activism_outlined,
      title: strings.onboardingTitle1,
      body: strings.onboardingBody1,
    ),
    OnboardingPageData(
      imagePath: AppAssets.onboardingPrivacy,
      icon: Icons.privacy_tip_outlined,
      title: strings.onboardingTitle2,
      body: strings.onboardingBody2,
    ),
    OnboardingPageData(
      imagePath: AppAssets.onboardingImpact,
      icon: Icons.verified_outlined,
      title: strings.onboardingTitle3,
      body: strings.onboardingBody3,
    ),
  ];
}
