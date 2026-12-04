import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/presentation/widgets/case_status_badge.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Branded top of the details screen: back, the head of household, the case
/// code and status. [householdCase] is `null` while nothing is loaded yet.
class CaseDetailsHeader extends StatelessWidget {
  const CaseDetailsHeader({
    required this.householdCase,
    required this.onRefresh,
    this.isRefreshing = false,
    super.key,
  });

  final HouseholdCase? householdCase;
  final VoidCallback? onRefresh;
  final bool isRefreshing;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final item = householdCase;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(8.r, 6.r, 8.r, 20.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.splashMiddle, AppColors.primary],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28.r)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                BackButton(color: AppColors.onSplash),
                Expanded(
                  child: Text(
                    strings.caseDetailsTitle,
                    style: TextStyle(
                      color: AppColors.onSplashMuted,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isRefreshing)
                  Padding(
                    padding: EdgeInsets.all(12.r),
                    child: const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.onSplash,
                      ),
                    ),
                  )
                else
                  IconButton(
                    onPressed: onRefresh,
                    tooltip: strings.refresh,
                    color: AppColors.onSplash,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
              ],
            ),
            if (item != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.r),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.headFullName,
                            style: TextStyle(
                              color: AppColors.onSplash,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4.r),
                          Text(
                            item.caseCode,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              color: AppColors.accent,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: CaseStatusBadge(status: item.status),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
