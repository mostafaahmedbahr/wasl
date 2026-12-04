import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/add_case_state.dart';

/// Branded header with the step progress rail.
class CaseHeader extends StatelessWidget {
  const CaseHeader({required this.step, super.key});

  final CaseFormStep step;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final stepNumber = step.index + 1;
    final stepTitle = switch (step) {
      CaseFormStep.basics => strings.addCaseStepBasics,
      CaseFormStep.address => strings.addCaseStepAddress,
      CaseFormStep.family => strings.addCaseStepFamily,
      CaseFormStep.assessment => strings.addCaseStepAssessment,
      CaseFormStep.needs => strings.addCaseStepNeeds,
      CaseFormStep.documents => strings.addCaseStepDocuments,
      CaseFormStep.review => strings.addCaseStepReview,
    };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.r, 12.r, 20.r, 18.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF0C2A1D), AppColors.primary],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28.r)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Opened as a page (from the dashboard or the cases list).
                if (Navigator.of(context).canPop()) ...[
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    color: AppColors.onSplash,
                    icon: const Icon(Icons.close_rounded),
                  ),
                  SizedBox(width: 2.r),
                ],
                Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(13.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Icon(
                    Icons.assignment_ind_outlined,
                    color: AppColors.accent,
                    size: 22.r,
                  ),
                ),
                SizedBox(width: 10.r),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.addCaseEyebrow,
                        style: TextStyle(
                          color: AppColors.accent,
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      SizedBox(height: 2.r),
                      Text(
                        strings.addCaseTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.onSplash,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 4.r),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 12.r,
                        color: AppColors.accent,
                      ),
                      SizedBox(width: 4.r),
                      Text(
                        strings.addCaseAutoCode,
                        style: TextStyle(
                          color: AppColors.accent,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.r),
            Row(
              children: [
                for (
                  var index = 0;
                  index < AddCaseState.totalSteps;
                  index++
                ) ...[
                  if (index > 0) SizedBox(width: 4.r),
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: 4.r,
                      decoration: BoxDecoration(
                        color: index <= step.index
                            ? AppColors.accent
                            : Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 9.r),
            Row(
              children: [
                Text(
                  strings.addCaseStepOf(stepNumber, AddCaseState.totalSteps),
                  style: TextStyle(
                    color: AppColors.onSplashMuted.withValues(alpha: 0.8),
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 8.r),
                Container(
                  width: 3.r,
                  height: 3.r,
                  decoration: BoxDecoration(
                    color: AppColors.onSplashMuted.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.r),
                Expanded(
                  child: Text(
                    stepTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.onSplash,
                      fontSize: 12.sp,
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
