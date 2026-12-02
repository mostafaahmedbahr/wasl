import 'package:flutter/material.dart';

/// Everything one onboarding page needs to render.
@immutable
class OnboardingPageData {
  const OnboardingPageData({
    required this.imagePath,
    required this.icon,
    required this.title,
    required this.body,
  });

  final String imagePath;
  final IconData icon;
  final String title;
  final String body;
}
