import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/states/add_case_state.dart';

/// Branded header with the six-stage progress rail.
class CaseHeader extends StatelessWidget {
  const CaseHeader({required this.step, super.key});

  final CaseFormStep step;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final screen = context.screen;
    final stepNumber = step.index + 1;
    final stepTitle = switch (step) {
      CaseFormStep.basics => strings.addCaseStepBasics,
      CaseFormStep.address => strings.addCaseStepAddress,
      CaseFormStep.family => strings.addCaseStepFamily,
      CaseFormStep.assessment => strings.addCaseStepAssessment,
      CaseFormStep.needs => strings.addCaseStepNeeds,
      CaseFormStep.review => strings.addCaseStepReview,
    };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        screen.scale(20),
        screen.scale(12),
        screen.scale(20),
        screen.scale(18),
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF0C2A1D), AppColors.primary],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(screen.scale(28)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: screen.scale(42),
                  height: screen.scale(42),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(screen.scale(13)),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Icon(
                    Icons.assignment_ind_outlined,
                    color: AppColors.accent,
                    size: screen.scale(22),
                  ),
                ),
                SizedBox(width: screen.scale(10)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.addCaseEyebrow,
                        style: TextStyle(
                          color: AppColors.accent,
                          fontSize: screen.sp(10.5),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      SizedBox(height: screen.scale(2)),
                      Text(
                        strings.addCaseTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.onSplash,
                          fontSize: screen.sp(20),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screen.scale(8),
                    vertical: screen.scale(4),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(screen.scale(20)),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: screen.scale(12),
                        color: AppColors.accent,
                      ),
                      SizedBox(width: screen.scale(4)),
                      Text(
                        strings.addCaseAutoCode,
                        style: TextStyle(
                          color: AppColors.accent,
                          fontSize: screen.sp(10),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: screen.scale(16)),
            Row(
              children: [
                for (var index = 0; index < AddCaseState.totalSteps; index++) ...[
                  if (index > 0) SizedBox(width: screen.scale(4)),
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: screen.scale(4),
                      decoration: BoxDecoration(
                        color: index <= step.index
                            ? AppColors.accent
                            : Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(screen.scale(4)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: screen.scale(9)),
            Row(
              children: [
                Text(
                  strings.addCaseStepOf(stepNumber, AddCaseState.totalSteps),
                  style: TextStyle(
                    color: AppColors.onSplashMuted.withValues(alpha: 0.8),
                    fontSize: screen.sp(10.5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: screen.scale(8)),
                Container(
                  width: screen.scale(3),
                  height: screen.scale(3),
                  decoration: BoxDecoration(
                    color: AppColors.onSplashMuted.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: screen.scale(8)),
                Expanded(
                  child: Text(
                    stepTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.onSplash,
                      fontSize: screen.sp(12),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
