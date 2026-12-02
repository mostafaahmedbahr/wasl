import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Small gold latin eyebrow that anchors the brand before the wordmark.
class SplashEyebrow extends StatelessWidget {
  const SplashEyebrow({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'W A S L',
      style: TextStyle(
        color: AppColors.accent.withValues(alpha: 0.75),
        fontSize: context.screen.sp(10),
        fontWeight: FontWeight.w600,
        letterSpacing: 3.5,
      ),
    );
  }
}
