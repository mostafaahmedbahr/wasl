import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/lang/abuse_reports_strings.dart';
import 'package:wasl/core/lang/activity_log_strings.dart';
import 'package:wasl/core/lang/staff_strings.dart';
import 'package:wasl/core/auth/data/models/role_permissions.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/edit_requests_strings.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/lang/more_strings.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/section_card.dart';
import 'package:wasl/core/widgets/settings_tiles.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';

/// The account-specific rows of the "More" tab: charity management for
/// charities, giving for donors, and the account rows everyone has.
///
/// Cases, donation review and reports are bottom-nav tabs, so they are
/// not repeated here.
class MoreAccountSections extends StatelessWidget {
  const MoreAccountSections({
    required this.user,
    required this.onOpenProfile,
    required this.onOpenNotifications,
    this.onEditCharity,
    this.onOpenEditRequests,
    this.onOpenStaff,
    this.onOpenActivity,
    this.onOpenInKind,
    this.onOpenAbuseReports,
    this.onNavigate,
    super.key,
  });

  /// In-kind donations (docs v1.10): the donor's own, or the charity's
  /// board.
  final VoidCallback? onOpenInKind;

  /// The charity's staff (docs v1.9); for the charity and its ORG_ADMIN.
  final VoidCallback? onOpenStaff;

  /// Who did what in the charity (docs v1.9); same audience as staff.
  final VoidCallback? onOpenActivity;

  /// Donor reports (docs v1.11); app admin only.
  final VoidCallback? onOpenAbuseReports;

  /// Edit requests between charities; the overdue queue for the app admin.
  final VoidCallback? onOpenEditRequests;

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

    if (user.worksForCharity) {
      return SectionCard(
        title: strings.moreManageSection,
        children: [
          // One entry: details, logo and bank info share one form. Only the
          // charity account edits its own profile.
          if (user.isCharity)
            SettingsActionTile(
              icon: Icons.apartment_rounded,
              title: strings.moreCharityData,
              subtitle: strings.moreCharityDataHint,
              onTap: onEditCharity,
            ),
          if (user.can(CasePermission.manageMembers))
            SettingsActionTile(
              key: const ValueKey('more-staff'),
              icon: Icons.groups_rounded,
              title: strings.staffTitle,
              subtitle: strings.staffMoreHint,
              onTap: onOpenStaff,
            ),
          if (user.can(CasePermission.manageMembers))
            SettingsActionTile(
              key: const ValueKey('more-activity'),
              icon: Icons.history_rounded,
              title: strings.activityTitle,
              subtitle: strings.activitySubtitle,
              onTap: onOpenActivity,
            ),
          SettingsActionTile(
            icon: Icons.rate_review_outlined,
            title: strings.editRequestsTitle,
            subtitle: strings.editRequestsMoreHint,
            onTap: onOpenEditRequests,
          ),
          SettingsActionTile(
            key: const ValueKey('more-in-kind'),
            icon: Icons.checkroom_rounded,
            title: strings.inKindBoardTitle,
            subtitle: strings.inKindBoardHint,
            onTap: onOpenInKind,
          ),
          notifications,
          profile,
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
        if (user.isDonor)
          SettingsActionTile(
            key: const ValueKey('more-in-kind'),
            icon: Icons.checkroom_rounded,
            title: strings.inKindMyTitle,
            subtitle: strings.inKindMyHint,
            onTap: onOpenInKind,
          ),
        if (user.isAppAdmin)
          SettingsActionTile(
            icon: Icons.rate_review_outlined,
            title: strings.editRequestsAdminTitle,
            subtitle: strings.editRequestsAdminMoreHint,
            onTap: onOpenEditRequests,
          ),
        if (user.isAppAdmin)
          SettingsActionTile(
            key: const ValueKey('more-abuse-reports'),
            icon: Icons.flag_outlined,
            title: strings.reportsAdminTitle,
            subtitle: strings.reportsAdminMoreHint,
            onTap: onOpenAbuseReports,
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
