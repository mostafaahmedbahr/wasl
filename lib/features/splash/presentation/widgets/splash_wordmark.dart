import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import 'brand_name.dart';
import 'splash_motion.dart';
import 'tag_line.dart';

/// App eyebrow ("W A S L"), brand name and tagline revealed one after the other.
class SplashWordmark extends StatelessWidget {
  const SplashWordmark({
    required this.progress,
    required this.scale,
    required this.name,
    required this.tagline,
    required this.letterSpacing,
    super.key,
  });

  final double progress;
  final double scale;
  final String name;
  final String tagline;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SplashFadeSlide(
          progress: splashWindow(progress, 0.16, 0.56),
          child: Text(
            'W A S L',
            style: TextStyle(
              color: WaslColors.accent.withValues(alpha: 0.75),
              fontSize: 10 * scale,
              fontWeight: FontWeight.w600,
              letterSpacing: 3.5,
            ),
          ),
        ),
        SizedBox(height: 8 * scale),
        SplashFadeSlide(
          progress: splashWindow(progress, 0.22, 0.62),
          child: BrandName(
            name: name,
            scale: scale,
            letterSpacing: letterSpacing,
          ),
        ),
        SizedBox(height: 12 * scale),
        SplashFadeSlide(
          progress: splashWindow(progress, 0.36, 0.74),
          child: Tagline(
            text: tagline,
            scale: scale,
          ),
        ),
      ],
    );
  }
}
