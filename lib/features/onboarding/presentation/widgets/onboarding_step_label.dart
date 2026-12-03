import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

/// Gold rule and `01 / 03` step marker.
class OnboardingStepLabel extends StatelessWidget {
  const OnboardingStepLabel({
    required this.step,
    required this.total,
    super.key,
  });

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 22.r, height: 1, color: AppColors.accent),
        SizedBox(width: 10.sp),
        Text(
          '${_twoDigits(step)} / ${_twoDigits(total)}',
          style: TextStyle(
            color: AppColors.accent.withValues(alpha: 0.9),
            fontSize: 11.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
