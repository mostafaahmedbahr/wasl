import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/register/presentation/states/register_state.dart';

/// Horizontal progress rail for the sign-up steps.
///
/// Individual donors finish at the details step (3 steps); charity organizers
/// continue into the confirmation step (4 steps).
class RegisterStepper extends StatelessWidget {
  const RegisterStepper({
    required this.currentStep,
    this.accountType,
    super.key,
  });

  final RegisterStep currentStep;
  final AccountType? accountType;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final labels = <String>[
      strings.authStepType,
      strings.authStepAccount,
      strings.authStepExtra,
      if (accountType == AccountType.charityOrg) strings.authStepConfirmation,
    ];
    final current = currentStep.index;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < labels.length; index++) ...[
          if (index != 0)
            Expanded(
              child: _StepConnector(isActive: index <= current, spacing: 13.r),
            ),
          _StepNode(
            number: index + 1,
            label: labels[index],
            state: index < current
                ? _StepNodeState.done
                : index == current
                ? _StepNodeState.current
                : _StepNodeState.upcoming,
          ),
        ],
      ],
    );
  }
}

enum _StepNodeState { done, current, upcoming }

class _StepConnector extends StatelessWidget {
  const _StepConnector({required this.isActive, required this.spacing});

  final bool isActive;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: spacing),
      child: Container(
        height: 2.r,
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.accent.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(2.r),
        ),
      ),
    );
  }
}

class _StepNode extends StatelessWidget {
  const _StepNode({
    required this.number,
    required this.label,
    required this.state,
  });

  final int number;
  final String label;
  final _StepNodeState state;

  @override
  Widget build(BuildContext context) {
    final isDone = state == _StepNodeState.done;
    final isCurrent = state == _StepNodeState.current;
    final isActive = isDone || isCurrent;

    return SizedBox(
      width: 76.r,
      child: Column(
        children: [
          Container(
            width: 28.r,
            height: 28.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone ? AppColors.accent : Colors.transparent,
              border: Border.all(
                color: isActive
                    ? AppColors.accent
                    : Colors.white.withValues(alpha: 0.22),
                width: 1.6,
              ),
              boxShadow: isCurrent
                  ? [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.35),
                        blurRadius: 10.r,
                      ),
                    ]
                  : null,
            ),
            child: isDone
                ? Icon(
                    Icons.check_rounded,
                    size: 16.r,
                    color: AppColors.onAccent,
                  )
                : Text(
                    '$number',
                    style: TextStyle(
                      color: isActive
                          ? AppColors.accent
                          : AppColors.onSplashMuted.withValues(alpha: 0.6),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          SizedBox(height: 6.r),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive
                  ? AppColors.onSplash
                  : AppColors.onSplashMuted.withValues(alpha: 0.55),
              fontSize: 10.5.sp,
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
