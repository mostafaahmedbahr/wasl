import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/more_strings.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/section_card.dart';
import 'package:wasl/core/widgets/settings_tiles.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';

/// The account-specific rows of the "More" tab: charity management and
/// operations for charities, giving for donors, and the account rows
/// everyone has.
class MoreAccountSections extends StatelessWidget {
  const MoreAccountSections({
    required this.user,
    required this.onOpenProfile,
    required this.onOpenNotifications,
    this.onEditCharity,
    this.onNavigate,
    super.key,
  });

  final AppUser user;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenNotifications;
  final VoidCallback? onEditCharity;
  final ValueChanged<BottomNavItem>? onNavigate;

  VoidCallback? _go(BottomNavItem item) {
    final navigate = onNavigate;
    return navigate == null ? null : () => navigate(item);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    // Optional so the tab still renders without the shell (tests).
    final unread = context.select<NotificationsCubit?, int>(
      (cubit) => cubit?.state.unreadCount ?? 0,
    );
    final pending = context.select<NotificationsCubit?, int>(
      (cubit) => cubit?.state.pendingDonations ?? 0,
    );

    final notifications = SettingsActionTile(
      icon: Icons.notifications_none_rounded,
      title: strings.moreNotifications,
      subtitle: strings.moreNotificationsHint(unread),
      trailing: unread > 0 ? _Count(unread) : null,
      onTap: onOpenNotifications,
    );
    final profile = SettingsActionTile(
      icon: Icons.person_outline_rounded,
      title: strings.moreProfileLinkTitle,
      subtitle: strings.moreProfileLinkHint,
      onTap: onOpenProfile,
    );

    if (user.isCharity) {
      return Column(
        children: [
          SectionCard(
            title: strings.moreManageSection,
            children: [
              SettingsActionTile(
                icon: Icons.apartment_rounded,
                title: strings.moreCharityData,
                subtitle: strings.moreCharityDataHint,
                onTap: onEditCharity,
              ),
              SettingsActionTile(
                icon: Icons.account_balance_outlined,
                title: strings.moreBankData,
                subtitle: strings.moreBankDataHint,
                onTap: onEditCharity,
              ),
              notifications,
              profile,
            ],
          ),
          SizedBox(height: 22.r),
          SectionCard(
            title: strings.moreOperationsSection,
            children: [
              SettingsActionTile(
                icon: Icons.assignment_rounded,
                title: strings.moreCases,
                subtitle: strings.moreCasesHint,
                onTap: _go(BottomNavItem.cases),
              ),
              SettingsActionTile(
                icon: Icons.volunteer_activism_rounded,
                title: strings.moreDonations,
                subtitle: strings.moreDonationsHint(pending),
                trailing: pending > 0 ? _Count(pending) : null,
                onTap: _go(BottomNavItem.donationReview),
              ),
              SettingsActionTile(
                icon: Icons.insert_chart_outlined_rounded,
                title: strings.moreReports,
                subtitle: strings.moreReportsHint,
                onTap: _go(BottomNavItem.reports),
              ),
            ],
          ),
        ],
      );
    }

    return SectionCard(
      title: strings.moreAccountSection,
      children: [
        if (user.isDonor)
          SettingsActionTile(
            icon: Icons.volunteer_activism_rounded,
            title: strings.moreMyDonations,
            subtitle: strings.moreMyDonationsHint,
            onTap: _go(BottomNavItem.donations),
          ),
        if (!user.isAppAdmin) notifications,
        profile,
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 3.r),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: TextStyle(
          color: Colors.white,
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
