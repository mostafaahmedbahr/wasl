import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/context_extensions.dart';
import 'splash_motion.dart';

/// Quiet version stamp at the bottom of the splash.
class SplashFooter extends StatelessWidget {
  const SplashFooter({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Opacity(
      opacity: splashWindow(progress, 0.7, 1),
      child: Text(
        '${strings.appName}  ·  ${strings.versionLabel}',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.34),
          fontSize: 10.sp,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
