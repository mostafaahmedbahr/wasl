import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/dashboard_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_ready_case.dart';

/// Fully funded cases whose aid has not been delivered yet. Hidden when
/// there are none; each row opens the case, where "Aid delivered" lives.
class DashboardReadyToDeliver extends StatelessWidget {
  const DashboardReadyToDeliver({
    required this.cases,
    required this.onOpenCase,
    super.key,
  });

  static const int _shown = 3;

  final List<DashboardReadyCase> cases;
  final ValueChanged<HouseholdCase> onOpenCase;

  @override
  Widget build(BuildContext context) {
    if (cases.isEmpty) return const SizedBox.shrink();
    final strings = context.strings;
    final shown = cases.take(_shown).toList();
    final hidden = cases.length - shown.length;

    return Padding(
      padding: EdgeInsets.only(bottom: 14.r),
      child: Container(
        key: const ValueKey('dashboard-ready-to-deliver'),
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_shipping_rounded,
                  size: 20.r,
                  color: AppColors.primary,
                ),
                SizedBox(width: 8.r),
                Expanded(
                  child: Text(
                    strings.dashboardReadyTitle(cases.length),
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.r),
            Text(
              strings.dashboardReadyHint,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12.sp,
                height: 1.4,
              ),
            ),
            SizedBox(height: 10.r),
            for (var i = 0; i < shown.length; i++) ...[
              if (i > 0) SizedBox(height: 8.r),
              _ReadyRow(
                ready: shown[i],
                onTap: () => onOpenCase(shown[i].householdCase),
              ),
            ],
            if (hidden > 0) ...[
              SizedBox(height: 8.r),
              Text(
                strings.dashboardReadyMore(hidden),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReadyRow extends StatelessWidget {
  const _ReadyRow({required this.ready, required this.onTap});

  final DashboardReadyCase ready;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final publicCase = ready.item.publicCase;
    final title = publicCase.title.isEmpty
        ? ready.householdCase.caseCode
        : publicCase.title;
    final radius = BorderRadius.circular(14.r);

    return Material(
      color: AppColors.surface,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 10.r),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.r),
                    Text(
                      strings.dashboardReadyCollected(
                        formatMoney(ready.item.funding.collectedAmount),
                        formatMoney(publicCase.requiredAmount),
                      ),
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11.5.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                size: 20.r,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
