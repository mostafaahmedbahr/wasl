import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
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
    final screen = context.screen;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: screen.scale(22), height: 1, color: AppColors.accent),
        SizedBox(width: screen.sp(10)),
        Text(
          '${_twoDigits(step)} / ${_twoDigits(total)}',
          style: TextStyle(
            color: AppColors.accent.withValues(alpha: 0.9),
            fontSize: screen.sp(11),
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
