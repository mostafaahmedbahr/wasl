import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/dashboard_strings.dart';
import 'package:wasl/core/lang/donations_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';

/// Quick navigation strip allowing charity staff to jump straight to adding
/// a case, browsing the cases list, reviewing donations, or viewing
/// aggregated reports.
class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({
    required this.onNavigate,
    this.onOpenDonations,
    super.key,
  });

  final ValueChanged<BottomNavItem>? onNavigate;

  /// Opens the donation review screen (it is not a tab).
  final VoidCallback? onOpenDonations;

  VoidCallback? _onTap(BottomNavItem target) {
    if (target == BottomNavItem.donations) return onOpenDonations;
    final navigate = onNavigate;
    return navigate == null ? null : () => navigate(target);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final actions = [
      (
        icon: Icons.add_circle_rounded,
        label: strings.dashboardActionAddCase,
        target: BottomNavItem.addNewCase,
        primary: true,
      ),
      (
        icon: Icons.assignment_rounded,
        label: strings.dashboardActionAllCases,
        target: BottomNavItem.cases,
        primary: false,
      ),
      (
        icon: Icons.volunteer_activism_rounded,
        label: strings.donationActionLabel,
        target: BottomNavItem.donations,
        primary: false,
      ),
      (
        icon: Icons.bar_chart_rounded,
        label: strings.dashboardActionReports,
        target: BottomNavItem.reports,
        primary: false,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(start: 4.r, bottom: 8.r),
          child: Text(
            strings.dashboardQuickActions,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Row(
          children: [
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) SizedBox(width: 8.r),
              Expanded(
                child: _QuickActionCard(
                  icon: actions[i].icon,
                  label: actions[i].label,
                  primary: actions[i].primary,
                  onTap: _onTap(actions[i].target),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.primary,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18.r);
    final bgColor = primary ? AppColors.primary : AppColors.surface;
    final fgColor = primary ? Colors.white : AppColors.text;
    final iconBg = primary
        ? Colors.white.withValues(alpha: 0.16)
        : AppColors.primary.withValues(alpha: 0.09);
    final iconColor = primary ? Colors.white : AppColors.primary;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        border: primary ? null : Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: (primary ? AppColors.primary : AppColors.text).withValues(
              alpha: primary ? 0.2 : 0.04,
            ),
            blurRadius: 12.r,
            offset: Offset(0, 4.r),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.r, horizontal: 8.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36.r,
                  height: 36.r,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(11.r),
                  ),
                  child: Icon(icon, size: 20.r, color: iconColor),
                ),
                SizedBox(height: 8.r),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: fgColor,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
