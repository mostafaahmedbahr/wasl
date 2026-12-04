import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/donor_home_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/features/home/data/models/donor_home_data.dart';

/// Emerald header like the charity dashboard: greeting and four live KPIs.
class DonorHomeHeader extends StatelessWidget {
  const DonorHomeHeader({required this.user, required this.data, super.key});

  final AppUser user;

  /// `null` while loading.
  final DonorHomeData? data;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final name = user.displayName.trim().isEmpty
        ? strings.donorHomeFallbackName
        : user.displayName.trim().split(' ').first;
    final data = this.data;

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
          padding: EdgeInsets.fromLTRB(18.r, 14.r, 18.r, 18.r),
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
                      Icons.volunteer_activism_rounded,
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
                          strings.donorHomeGreeting(name),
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
                          strings.donorHomeSubtitle,
                          style: TextStyle(
                            color: AppColors.onSplashMuted,
                            fontSize: 11.5.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (data != null) ...[
                SizedBox(height: 16.r),
                Row(
                  children: [
                    Expanded(
                      child: _Kpi(
                        key: const ValueKey('home-kpi-total'),
                        value:
                            '${formatMoney(data.confirmedTotal)} ${strings.donorHomeEgp}',
                        label: strings.donorHomeConfirmedTotal,
                        icon: Icons.verified_rounded,
                      ),
                    ),
                    SizedBox(width: 10.r),
                    Expanded(
                      child: _Kpi(
                        key: const ValueKey('home-kpi-pending'),
                        value: '${data.pending.length}',
                        label: strings.donorHomePending,
                        icon: Icons.hourglass_top_rounded,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.r),
                Row(
                  children: [
                    Expanded(
                      child: _Kpi(
                        key: const ValueKey('home-kpi-helped'),
                        value: '${data.casesHelped}',
                        label: strings.donorHomeCasesHelped,
                        icon: Icons.family_restroom_rounded,
                      ),
                    ),
                    SizedBox(width: 10.r),
                    Expanded(
                      child: _Kpi(
                        key: const ValueKey('home-kpi-funded'),
                        value: '${data.casesFunded}',
                        label: strings.donorHomeCasesFunded,
                        icon: Icons.celebration_rounded,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.value,
    required this.label,
    required this.icon,
    super.key,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accent, size: 20.r),
          SizedBox(width: 8.r),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.onSplash,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.onSplashMuted,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
