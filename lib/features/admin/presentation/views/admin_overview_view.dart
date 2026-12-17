import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/core/lang/admin_strings.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/core/widgets/app_list_page.dart';
import 'package:wasl/features/abuse_reports/presentation/views/admin_abuse_reports_view.dart';
import 'package:wasl/features/admin/data/models/platform_stats.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/admin/presentation/view_model/cubit/admin_overview_cubit.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_overview_state.dart';
import 'package:wasl/features/admin/presentation/widgets/admin_parts.dart';
import 'package:wasl/features/admin/presentation/widgets/admin_stat_tiles.dart';

/// App admin: platform-wide figures (docs v1.11, ADM-1..3).
class AdminOverviewView extends StatelessWidget {
  const AdminOverviewView({this.onOpenCharities, this.repository, super.key});

  /// Switches to the Charities tab (from "pending review").
  final VoidCallback? onOpenCharities;

  /// Optional injection for tests; the app provides the Firestore adapter.
  final AdminRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AdminOverviewCubit(repository ?? sl<AdminRepository>())..load(),
      child: _AdminOverviewScreen(onOpenCharities: onOpenCharities),
    );
  }
}

class _AdminOverviewScreen extends StatelessWidget {
  const _AdminOverviewScreen({required this.onOpenCharities});

  final VoidCallback? onOpenCharities;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocBuilder<AdminOverviewCubit, AdminOverviewState>(
      builder: (context, state) {
        final cubit = context.read<AdminOverviewCubit>();
        final stats = state.stats;
        final sections = stats == null
            ? const <Widget>[]
            : _sections(context, strings, stats, cubit);

        return AppListPage(
          title: strings.adminOverviewTitle,
          subtitle: strings.adminOverviewSubtitle,
          icon: Icons.insights_rounded,
          // Figures already shown stay while a refresh runs.
          status: stats != null && state.isLoading
              ? ListLoadStatus.loaded
              : state.status,
          errorMessage: strings.adminError(state.errorCode),
          onRefresh: cubit.load,
          emptyMessage: strings.adminError(state.errorCode),
          itemCount: sections.length,
          itemBuilder: (context, index) => sections[index],
        );
      },
    );
  }

  List<Widget> _sections(
    BuildContext context,
    AppStrings strings,
    PlatformStats stats,
    AdminOverviewCubit cubit,
  ) {
    String n(int value) => formatMoney(value);
    final review = stats.reviewTime;

    return [
      AdminHighlightCard(
        key: const ValueKey('overview-open-reports'),
        icon: Icons.flag_rounded,
        value: n(stats.openReports),
        label: strings.adminStatOpenReports,
        hint: strings.adminStatOpenReportsHint,
        color: stats.openReports > 0 ? AppColors.error : AppColors.muted,
        onTap: () async {
          await Navigator.of(context).push(AdminAbuseReportsView.route());
          // Decisions there change the open count.
          await cubit.load();
        },
      ),
      AdminStatSection(
        title: strings.adminStatCharities,
        icon: Icons.apartment_rounded,
        stats: [
          AdminStat(label: strings.adminStatTotal, value: n(stats.charities)),
          AdminStat(
            label: strings.adminCharityApproved,
            value: n(stats.charitiesApproved),
            color: AdminColors.approved,
          ),
          AdminStat(
            label: strings.adminCharityPending,
            value: n(stats.charitiesPending),
            color: AdminColors.pending,
            onTap: onOpenCharities,
          ),
          AdminStat(
            label: strings.adminCharityRejected,
            value: n(stats.charitiesRejected),
            color: AdminColors.rejected,
          ),
          AdminStat(
            label: strings.adminStatSuspended,
            value: n(stats.charitiesSuspended),
            color: AdminColors.neutral,
          ),
        ],
      ),
      AdminStatSection(
        title: strings.adminStatPeople,
        icon: Icons.people_alt_rounded,
        stats: [
          AdminStat(label: strings.adminStatDonors, value: n(stats.donors)),
          AdminStat(
            label: strings.adminStatStaff,
            value: n(stats.staff),
            color: AppColors.accent,
          ),
        ],
      ),
      AdminStatSection(
        title: strings.adminStatCases,
        icon: Icons.folder_shared_rounded,
        stats: [
          AdminStat(label: strings.adminStatTotal, value: n(stats.cases)),
          AdminStat(
            label: strings.adminStatPublished,
            value: n(stats.casesPublished),
            color: AppColors.accent,
          ),
          AdminStat(
            label: strings.adminStatCompleted,
            value: n(stats.casesCompleted),
            color: AdminColors.approved,
          ),
        ],
      ),
      AdminStatSection(
        title: strings.adminStatDonations,
        icon: Icons.volunteer_activism_rounded,
        stats: [
          AdminStat(
            label: strings.adminStatConfirmedAmount,
            value:
                '${formatMoney(stats.donationsConfirmedAmount)} '
                '${strings.addCaseCurrency}',
          ),
          AdminStat(
            label: strings.adminStatConfirmed,
            value: n(stats.donationsConfirmed),
            color: AdminColors.approved,
          ),
          AdminStat(
            label: strings.adminStatPendingReview,
            value: n(stats.donationsPending),
            color: AdminColors.pending,
          ),
          AdminStat(
            label: strings.adminStatRejected,
            value: n(stats.donationsRejected),
            color: AdminColors.rejected,
          ),
          AdminStat(
            label: review == null
                ? strings.adminStatReviewTime
                : '${strings.adminStatReviewTime}\n'
                      '${strings.adminStatReviewSample(review.sampleSize)}',
            value: review == null
                ? strings.adminStatNoReviews
                : strings.adminDuration(review.average),
            color: AppColors.accent,
          ),
        ],
      ),
      AdminStatSection(
        title: strings.adminStatInKind,
        icon: Icons.checkroom_rounded,
        stats: [
          AdminStat(
            label: strings.adminStatInKindOpen,
            value: n(stats.inKindOpen),
          ),
          AdminStat(
            label: strings.adminStatInKindReceived,
            value: n(stats.inKindReceived),
            color: AdminColors.approved,
          ),
        ],
      ),
    ];
  }
}
