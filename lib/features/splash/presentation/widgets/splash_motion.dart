import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';

/// Eased 0→1 progress inside a slice of the shared splash timeline.
double splashWindow(double progress, double start, double end) {
  final linear = ((progress - start) / (end - start)).clamp(0.0, 1.0);
  return Curves.easeOutCubic.transform(linear);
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
        offset: Offset(0, (1 - progress) * context.screen.sp(16)),
        child: child,
      ),
    );
  }
}
