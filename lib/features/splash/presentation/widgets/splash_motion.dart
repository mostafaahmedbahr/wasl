import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

/// Eased 0→1 progress inside a slice of the shared splash timeline.
double splashWindow(double progress, double start, double end) {
  final linear = ((progress - start) / (end - start)).clamp(0.0, 1.0);
  return Curves.easeOutCubic.transform(linear.toDouble());
}

/// Fades and lifts its child as [progress] goes from 0 to 1.
class SplashFadeSlide extends StatelessWidget {
  const SplashFadeSlide({
    required this.progress,
    required this.child,
    super.key,
  });

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: progress,
      child: Transform.translate(
        offset: Offset(0, (1 - progress) * 16),
        child: child,
      ),
    );
  }
}

/// Short gold divider used around the tagline.
class SplashGoldRule extends StatelessWidget {
  const SplashGoldRule({required this.width, super.key});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 1,
      color: WaslColors.accent.withValues(alpha: 0.55),
    );
  }
}
