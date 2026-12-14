import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/role_permissions.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/services/org_cases_store.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/edit_requests/data/services/identity_lookup_backfill.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/lang/dashboard_strings.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';
import 'package:wasl/features/add_new_case/presentation/views/add_new_case_view.dart';
import 'package:wasl/features/case_details/presentation/views/case_details_view.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_summary.dart';
import 'package:wasl/features/dashboard/data/repos/dashboard_funding_repository.dart';
import 'package:wasl/features/dashboard/presentation/view_model/cubit/dashboard_cubit.dart';
import 'package:wasl/features/dashboard/presentation/view_model/states/dashboard_state.dart';
import 'package:wasl/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:wasl/features/dashboard/presentation/widgets/dashboard_edit_requests_banner.dart';
import 'package:wasl/features/dashboard/presentation/widgets/dashboard_pending_donations_banner.dart';
import 'package:wasl/features/dashboard/presentation/widgets/dashboard_ready_to_deliver.dart';
import 'package:wasl/features/dashboard/presentation/widgets/dashboard_overview_sections.dart';
import 'package:wasl/features/edit_requests/presentation/views/edit_requests_view.dart';
import 'package:wasl/features/notifications/presentation/views/notifications_view.dart';
import 'package:wasl/features/profile/presentation/widgets/profile_status_notice.dart';

/// Operational dashboard tab for charity accounts: headline KPIs, funded
/// cases ready to deliver, urgent/pending cases, top needs, and recent cases. Navigation lives in the
/// bottom nav bar, so the dashboard carries no quick-action shortcuts.
class DashboardView extends StatelessWidget {
  const DashboardView({
    this.user,
    this.onNavigate,
    this.store,
    this.funding,
    this.editRequests,
    this.backfill,
    this.clock,
    super.key,
  });

  final AppUser? user;
  final ValueChanged<BottomNavItem>? onNavigate;

  /// Optional injection for tests; the app resolves from `sl`.
  final OrgCasesStore? store;
  final DashboardFundingRepository? funding;
  final EditRequestsRepository? editRequests;
  final IdentityLookupBackfill? backfill;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardCubit(
        store ?? sl<OrgCasesStore>(),
        funding: funding ?? sl<DashboardFundingRepository>(),
        editRequests: editRequests ?? sl<EditRequestsRepository>(),
        // Writing the identity index needs the "create" role (docs v1.9).
        backfill: (user?.can(CasePermission.create) ?? true)
            ? backfill ?? sl<IdentityLookupBackfill>()
            : null,
        clock: clock,
      )..load(),
      child: _DashboardScreen(user: user, onNavigate: onNavigate),
    );
  }
}

class _DashboardScreen extends StatelessWidget {
  const _DashboardScreen({required this.user, required this.onNavigate});

  final AppUser? user;
  final ValueChanged<BottomNavItem>? onNavigate;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        final cubit = context.read<DashboardCubit>();
        final strings = context.strings;
        final summary = state.summary;

        final Widget body;
        if (state.status == ListLoadStatus.loading && summary == null) {
          body = const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        } else if (state.status == ListLoadStatus.failure && summary == null) {
          body = SliverFillRemaining(
            hasScrollBody: false,
            child: _DashboardMessage(
              icon: Icons.cloud_off_rounded,
              title: strings.casesError(state.errorCode),
              action: FilledButton.icon(
                onPressed: cubit.load,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(strings.retry),
              ),
            ),
          );
        } else {
          body = SliverPadding(
            padding: EdgeInsets.fromLTRB(14.r, 14.r, 14.r, 28.r),
            sliver: SliverList.list(
              children: [
                ..._statusBanner(user, strings),
                DashboardPendingDonationsBanner(
                  onOpen: onNavigate == null
                      ? null
                      : () => onNavigate!(BottomNavItem.donationReview),
                ),
                DashboardEditRequestsBanner(
                  count: state.pendingEditRequests,
                  onOpen: () async {
                    await Navigator.of(context).push(EditRequestsView.route());
                    await cubit.refreshEditRequests();
                  },
                ),
                DashboardReadyToDeliver(
                  cases: state.readyToDeliver,
                  onOpenCase: (item) => _openCase(context, item),
                ),
                if (state.truncated && summary != null && !summary.isEmpty) ...[
                  _TruncatedNote(
                    text: strings.dashboardTruncated(summary.totalCases),
                  ),
                  SizedBox(height: 12.r),
                ],
                if (summary == null || summary.isEmpty)
                  _EmptyDashboardCard(onAddCase: _addCase(context))
                else
                  ..._populatedSections(context, summary, strings),
              ],
            ),
          );
        }

        return ColoredBox(
          color: AppColors.background,
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: cubit.refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: DashboardHeader(
                    user: user,
                    summary: summary,
                    onRefresh: state.status == ListLoadStatus.loading
                        ? null
                        : cubit.refresh,
                    onOpenNotifications: () => _openNotifications(context),
                  ),
                ),
                body,
              ],
            ),
          ),
        );
      },
    );
  }

  void _openCase(BuildContext context, HouseholdCase item) =>
      Navigator.of(context).push(
        CaseDetailsView.route(caseId: item.id, initial: item, canManage: true),
      );

  VoidCallback? _addCase(BuildContext context) {
    final current = user;
    if (current == null || !current.can(CasePermission.create)) return null;
    return () => Navigator.of(context).push(AddNewCaseView.route(current));
  }

  void _openNotifications(BuildContext context) {
    if (context.read<NotificationsCubit?>() == null) return;
    final navigate = onNavigate;
    Navigator.of(context).push(
      NotificationsView.route(
        context,
        onOpenDonations: navigate == null
            ? null
            : () => navigate(BottomNavItem.donationReview),
      ),
    );
  }

  List<Widget> _statusBanner(AppUser? user, AppStrings strings) {
    if (user == null || !user.isCharity) return const [];
    if (user.organizationStatus == 'rejected') {
      return [
        ProfileStatusNotice(
          title: strings.dashboardRejectedNoticeTitle,
          body: strings.dashboardRejectedNoticeBody,
        ),
        SizedBox(height: 14.r),
      ];
    }
    if (user.isCharityPending) {
      return [
        ProfileStatusNotice(
          title: strings.dashboardPendingNoticeTitle,
          body: strings.dashboardPendingNoticeBody,
        ),
        SizedBox(height: 14.r),
      ];
    }
    return const [];
  }

  List<Widget> _populatedSections(
    BuildContext context,
    DashboardSummary summary,
    AppStrings strings,
  ) {
    void openCase(HouseholdCase item) => _openCase(context, item);

    return [
      DashboardImpactStrip(summary: summary),
      SizedBox(height: 14.r),
      DashboardCasesSection(
        title: strings.dashboardAttentionTitle,
        icon: Icons.notification_important_outlined,
        cases: summary.attentionCases,
        emptyMessage: strings.dashboardAttentionEmpty,
        onOpenCase: openCase,
        onViewAll: onNavigate == null
            ? null
            : () => onNavigate!(BottomNavItem.cases),
      ),
      SizedBox(height: 14.r),
      if (summary.statusCounts.isNotEmpty) ...[
        DashboardPipelineSection(summary: summary),
        SizedBox(height: 14.r),
      ],
      if (summary.topNeeds.isNotEmpty) ...[
        DashboardTopNeedsSection(summary: summary),
        SizedBox(height: 14.r),
      ],
      DashboardCasesSection(
        title: strings.dashboardRecentCasesTitle,
        icon: Icons.history_rounded,
        cases: summary.recentCases,
        onOpenCase: openCase,
        onViewAll: onNavigate == null
            ? null
            : () => onNavigate!(BottomNavItem.cases),
      ),
    ];
  }
}

class _EmptyDashboardCard extends StatelessWidget {
  const _EmptyDashboardCard({this.onAddCase});

  final VoidCallback? onAddCase;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Container(
      padding: EdgeInsets.all(22.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 54.r,
            height: 54.r,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.09),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.volunteer_activism_rounded,
              size: 28.r,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 12.r),
          Text(
            strings.dashboardEmptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6.r),
          Text(
            strings.dashboardEmptyBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12.5.sp,
              height: 1.5,
            ),
          ),
          if (onAddCase != null) ...[
            SizedBox(height: 16.r),
            FilledButton.icon(
              onPressed: onAddCase,
              icon: const Icon(Icons.add_circle_outline_rounded),
              label: Text(strings.dashboardActionAddCase),
            ),
          ],
        ],
      ),
    );
  }
}

class _TruncatedNote extends StatelessWidget {
  const _TruncatedNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.warning,
            size: 18.r,
          ),
          SizedBox(width: 8.r),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.text, fontSize: 12.sp),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardMessage extends StatelessWidget {
  const _DashboardMessage({
    required this.icon,
    required this.title,
    this.action,
  });

  final IconData icon;
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44.r, color: AppColors.muted),
            SizedBox(height: 10.r),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 13.sp,
                height: 1.5,
              ),
            ),
            if (action != null) ...[SizedBox(height: 14.r), action!],
          ],
        ),
      ),
    );
  }
}
