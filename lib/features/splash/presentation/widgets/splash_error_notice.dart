import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Shown only if splash bootstrap work fails.
class SplashErrorNotice extends StatelessWidget {
  const SplashErrorNotice({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.error_outline_rounded,
          color: AppColors.onSplashError,
          size: screen.scale(24),
        ),
        SizedBox(height: screen.sp(8)),
        Text(
          strings.splashError,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplashError,
            fontSize: screen.sp(13),
          ),
        ),
        TextButton.icon(
          onPressed: onRetry,
          icon: Icon(Icons.refresh_rounded, size: screen.scale(18)),
          label: Text(strings.retry),
          style: TextButton.styleFrom(foregroundColor: AppColors.accent),
        ),
      ],
    );
  }
}
