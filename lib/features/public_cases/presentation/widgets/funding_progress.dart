import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/donations_strings.dart';
import 'package:wasl/core/lang/public_cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/features/public_cases/data/models/public_case_item.dart';

/// Collected / required bar with the remaining amount (DONOR-4).
class FundingProgress extends StatelessWidget {
  const FundingProgress({required this.item, super.key});

  final PublicCaseItem item;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    String money(num value) =>
        strings.donationAmount(formatMoney(value), 'EGP');
    final funded = item.isFunded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: LinearProgressIndicator(
            value: item.progress,
            minHeight: 8.r,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            color: funded ? AppColors.accent : AppColors.primary,
          ),
        ),
        SizedBox(height: 6.r),
        Row(
          children: [
            Expanded(
              child: Text(
                strings.publicCasesCollected(
                  money(item.funding.collectedAmount),
                  money(item.publicCase.requiredAmount),
                ),
                style: TextStyle(color: AppColors.muted, fontSize: 11.5.sp),
              ),
            ),
            Text(
              funded
                  ? strings.publicCasesFunded
                  : strings.publicCasesRemaining(money(item.remaining)),
              style: TextStyle(
                color: funded ? AppColors.warning : AppColors.primary,
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
