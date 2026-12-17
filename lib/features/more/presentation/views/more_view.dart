import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/features/abuse_reports/presentation/views/admin_abuse_reports_view.dart';
import 'package:wasl/features/activity_log/presentation/views/activity_log_view.dart';
import 'package:wasl/features/staff/presentation/views/staff_view.dart';
import 'package:wasl/features/in_kind/presentation/views/in_kind_board_view.dart';
import 'package:wasl/features/in_kind/presentation/views/my_in_kind_offers_view.dart';
import 'package:wasl/features/edit_requests/presentation/view_model/states/edit_requests_state.dart';
import 'package:wasl/features/edit_requests/presentation/views/edit_requests_view.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/more_strings.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';
import 'package:wasl/features/more/presentation/widgets/more_about_card.dart';
import 'package:wasl/features/more/presentation/widgets/more_account_sections.dart';
import 'package:wasl/features/more/presentation/widgets/more_identity_card.dart';
import 'package:wasl/features/more/presentation/widgets/more_preferences_card.dart';
import 'package:wasl/features/more/presentation/widgets/more_sign_out_button.dart';
import 'package:wasl/features/notifications/presentation/views/notifications_view.dart';
import 'package:wasl/features/org_profile/presentation/views/org_profile_edit_view.dart';
import 'package:wasl/features/profile/presentation/views/profile_view.dart';

/// The "More" tab, built from the account type: who is signed in, charity
/// management (charities) or giving (donors), language, about and sign out.
class MoreView extends StatelessWidget {
  const MoreView({
    required this.user,
    this.onNavigate,
    this.onSignOut,
    this.onUserUpdated,
    this.isSigningOut = false,
    this.signOutErrorCode,
    super.key,
  });

  final AppUser user;
  final ValueChanged<BottomNavItem>? onNavigate;
  final VoidCallback? onSignOut;

  /// Receives the refreshed profile after the charity edits it.
  final ValueChanged<AppUser>? onUserUpdated;
  final bool isSigningOut;
  final String? signOutErrorCode;

  void _editCharity(BuildContext context) => Navigator.of(
    context,
  ).push(OrgProfileEditView.route(onSaved: onUserUpdated));

  void _openNotifications(BuildContext context) {
    if (context.read<NotificationsCubit?>() == null) return;
    final navigate = onNavigate;
    Navigator.of(context).push(
      NotificationsView.route(
        context,
        onOpenDonations: navigate == null
            ? null
            : () => navigate(
                user.worksForCharity
                    ? BottomNavItem.donationReview
                    : BottomNavItem.donations,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            context.pagePadding,
            18.r,
            context.pagePadding,
            28.r,
          ),
          children: [
            _MoreHeader(
              title: strings.moreTitle,
              subtitle: strings.moreSubtitle,
            ),
            SizedBox(height: 16.r),
            MoreIdentityCard(user: user),
            SizedBox(height: 22.r),
            MoreAccountSections(
              user: user,
              onNavigate: onNavigate,
              onEditCharity: () => _editCharity(context),
              onOpenEditRequests: () => Navigator.of(context).push(
                EditRequestsView.route(
                  mode: user.isAppAdmin
                      ? EditRequestsMode.admin
                      : EditRequestsMode.charity,
                ),
              ),
              onOpenAbuseReports: () =>
                  Navigator.of(context).push(AdminAbuseReportsView.route()),
              onOpenStaff: () => Navigator.of(context).push(StaffView.route()),
              onOpenActivity: () =>
                  Navigator.of(context).push(ActivityLogView.route()),
              onOpenInKind: () => Navigator.of(context).push(
                user.worksForCharity
                    ? InKindBoardView.route()
                    : MyInKindOffersView.route(user: user),
              ),
              onOpenNotifications: () => _openNotifications(context),
              onOpenProfile: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProfileView(user: user),
                ),
              ),
            ),
            SizedBox(height: 22.r),
            const MorePreferencesCard(),
            SizedBox(height: 22.r),
            const MoreAboutCard(),
            SizedBox(height: 24.r),
            MoreSignOutButton(
              onSignOut: onSignOut,
              isSigningOut: isSigningOut,
              errorCode: signOutErrorCode,
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreHeader extends StatelessWidget {
  const _MoreHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 23.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(height: 4.r),
        Text(
          subtitle,
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 12.5.sp,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
