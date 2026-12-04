import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/presentation/widgets/case_summary_card.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Four glass tiles in the list header: total, waiting for review,
/// accepted, and cases with an urgent need (over the loaded cases).
class CasesStatsStrip extends StatelessWidget {
  const CasesStatsStrip({required this.items, super.key});

  final List<HouseholdCase> items;

  static const _waiting = {
    CaseStatus.newCase,
    CaseStatus.underReview,
    CaseStatus.needsCompletion,
  };
  static const _accepted = {
    CaseStatus.accepted,
    CaseStatus.approved,
    CaseStatus.completed,
  };

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    int count(bool Function(HouseholdCase) test) => items.where(test).length;
    final tiles = [
      (strings.casesStatTotal, items.length, AppColors.onSplash),
      (
        strings.casesStatWaiting,
        count((c) => _waiting.contains(c.status)),
        const Color(0xFFF6D58E),
      ),
      (
        strings.casesStatAccepted,
        count((c) => _accepted.contains(c.status)),
        AppColors.secondary,
      ),
      (
        strings.casesStatUrgent,
        count((c) => urgentNeedsOf(c) > 0),
        AppColors.onSplashError,
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) SizedBox(width: 8.r),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 10.r, horizontal: 6.r),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Column(
                children: [
                  Text(
                    '${tiles[i].$2}',
                    style: TextStyle(
                      color: tiles[i].$3,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(height: 3.r),
                  Text(
                    tiles[i].$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.onSplashMuted,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
