import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

/// Tagline framed by two short gold rules.
class SplashTagline extends StatelessWidget {
  const SplashTagline({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _GoldRule(width: 18.r),
        SizedBox(width: 10.sp),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.onSplashMuted,
              fontSize: 14.sp,
              letterSpacing: 0.4,
            ),
          ),
        ),
        SizedBox(width: 10.sp),
        _GoldRule(width: 18.r),
      ],
    );
  }
}

class _GoldRule extends StatelessWidget {
  const _GoldRule({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 1,
      color: AppColors.accent.withValues(alpha: 0.55),
    );
  }
}
