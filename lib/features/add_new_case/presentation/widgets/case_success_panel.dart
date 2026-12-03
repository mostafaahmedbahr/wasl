import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';

/// Confirmation shown after a case is written to Firestore.
class CaseSuccessPanel extends StatelessWidget {
  const CaseSuccessPanel({
    required this.createdCase,
    required this.fullName,
    required this.onAddAnother,
    super.key,
  });

  final CreatedCase createdCase;
  final String fullName;
  final VoidCallback onAddAnother;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78.r,
              height: 78.r,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                size: 40.r,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 18.r),
            Text(
              strings.addCaseSuccessTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 21.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8.r),
            Text(
              strings.addCaseSuccessBody(createdCase.caseCode),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 13.sp,
                height: 1.6,
              ),
            ),
            SizedBox(height: 22.r),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                children: [
                  _SuccessRow(
                    label: strings.addCaseSuccessCodeLabel,
                    value: createdCase.caseCode,
                    highlight: true,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.r),
                    child: Divider(
                      height: 1,
                      color: Theme.of(
                        context,
                      ).colorScheme.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
                  _SuccessRow(
                    label: strings.addCaseSuccessStatusLabel,
                    value: createdCase.status.label(strings.isArabic),
                  ),
                  if (fullName.trim().isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 10.r),
                      child: Divider(
                        height: 1,
                        color: Theme.of(
                          context,
                        ).colorScheme.outlineVariant.withValues(alpha: 0.7),
                      ),
                    ),
                    _SuccessRow(
                      label: strings.addCaseFullName,
                      value: fullName.trim(),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 20.r),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAddAnother,
                icon: Icon(Icons.add_circle_outline_rounded, size: 18.r),
                label: Text(strings.addCaseAddAnother),
                style: FilledButton.styleFrom(
                  minimumSize: Size.fromHeight(52.r),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  textStyle: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessRow extends StatelessWidget {
  const _SuccessRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
          ),
        ),
        Text(
          value,
          textAlign: TextAlign.end,
          style: TextStyle(
            color: highlight ? AppColors.primary : AppColors.text,
            fontSize: (highlight ? 15 : 12.5).sp,
            fontWeight: FontWeight.w800,
            letterSpacing: highlight ? 0.6 : 0,
          ),
        ),
      ],
    );
  }
}
