import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import 'brand_name.dart';
import 'splash_eyebrow.dart';
import 'splash_motion.dart';
import 'splash_tagline.dart';

/// Eyebrow, brand name and tagline revealed one after the other.
class SplashWordmark extends StatelessWidget {
  const SplashWordmark({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SplashFadeSlide(
          progress: splashWindow(progress, 0.16, 0.56),
          child: const SplashEyebrow(),
        ),
        SizedBox(height: context.screen.sp(8)),
        SplashFadeSlide(
          progress: splashWindow(progress, 0.22, 0.62),
          child: BrandName(
            name: strings.appName,
            letterSpacing: strings.isArabic ? 0 : 5,
          ),
        ),
        SizedBox(height: context.screen.sp(12)),
        SplashFadeSlide(
          progress: splashWindow(progress, 0.36, 0.74),
          child: SplashTagline(text: strings.tagline),
        ),
      ],
    );
  }
}
