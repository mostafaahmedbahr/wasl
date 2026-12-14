import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/dashboard_strings.dart';
import 'package:wasl/core/notifications/presentation/widgets/notifications_bell.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_summary.dart';

/// Deep emerald gradient header for the charity dashboard: organization
/// greeting, review status pill, refresh button, and four headline KPI tiles.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    required this.user,
    required this.summary,
    required this.onRefresh,
    this.onOpenNotifications,
    super.key,
  });

  final AppUser? user;
  final DashboardSummary? summary;
  final VoidCallback? onRefresh;
  final VoidCallback? onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final charityName = _resolveCharityName(user, strings);
    final statusBadge = _statusPillData(user, strings);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColors.splashTop,
            AppColors.splashMiddle,
            AppColors.primary,
          ],
          stops: [0, 0.45, 1],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32.r)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.r, 12.r, 12.r, 18.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44.r,
                    height: 44.r,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Icon(
                      Icons.dashboard_rounded,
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
                          strings.dashboardGreeting(charityName),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.onSplash,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2.r),
                        Text(
                          strings.dashboardSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.onSplashMuted,
                            fontSize: 11.sp,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onOpenNotifications != null)
                    NotificationsBell(onPressed: onOpenNotifications!),
                  IconButton(
                    onPressed: onRefresh,
                    tooltip: strings.refresh,
                    color: AppColors.onSplash,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              if (statusBadge != null) ...[
                SizedBox(height: 10.r),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _HeaderPill(
                    label: statusBadge.$1,
                    dotColor: statusBadge.$2,
                  ),
                ),
              ],
              if (summary != null) ...[
                SizedBox(height: 14.r),
                _KpiGrid(summary: summary!, strings: strings),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _resolveCharityName(AppUser? user, AppStrings strings) {
    if (user == null) return strings.dashboardFallbackCharity;
    if (user.isStaff) {
      final org = user.staffOrgName?.trim() ?? '';
      return org.isEmpty ? strings.dashboardFallbackCharity : org;
    }
    final primary = strings.isArabic
        ? user.organizationNameAr
        : user.organizationNameEn;
    if (primary != null && primary.trim().isNotEmpty) return primary.trim();
    if (user.displayName.trim().isNotEmpty) return user.displayName.trim();
    return strings.dashboardFallbackCharity;
  }

  (String, Color)? _statusPillData(AppUser? user, AppStrings strings) {
    final role = user?.staffRole;
    if (user != null && user.isStaff && role != null) {
      return (role.label(strings.isArabic), AppColors.secondary);
    }
    if (user == null || !user.isCharity) return null;
    return switch (user.organizationStatus) {
      'approved' => (strings.dashboardStatusApproved, AppColors.secondary),
      'rejected' => (strings.dashboardStatusRejected, AppColors.onSplashError),
      _ => (strings.dashboardStatusPending, AppColors.accent),
    };
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({required this.label, required this.dotColor});

  final String label;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 5.r),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7.r,
            height: 7.r,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          SizedBox(width: 6.r),
          Text(
            label,
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.summary, required this.strings});

  final DashboardSummary summary;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      (
        Icons.folder_copy_rounded,
        '${summary.totalCases}',
        strings.dashboardKpiTotal,
        AppColors.onSplash,
      ),
      (
        Icons.hourglass_top_rounded,
        '${summary.waitingReviewCount}',
        strings.dashboardKpiWaiting,
        const Color(0xFFF6D58E),
      ),
      (
        Icons.verified_rounded,
        '${summary.approvedActiveCount}',
        strings.dashboardKpiApproved,
        AppColors.secondary,
      ),
      (
        Icons.priority_high_rounded,
        '${summary.urgentCasesCount}',
        strings.dashboardKpiUrgent,
        AppColors.onSplashError,
      ),
    ];

    return Padding(
      padding: EdgeInsetsDirectional.only(end: 6.r),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gap = 8.r;
          final width = (constraints.maxWidth - gap) / 2;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final (icon, value, label, valueColor) in tiles)
                Container(
                  width: width,
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(icon, color: AppColors.accent, size: 20.r),
                      SizedBox(width: 10.r),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              value,
                              style: TextStyle(
                                color: valueColor,
                                fontSize: 19.sp,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.onSplashMuted,
                                fontSize: 10.5.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
