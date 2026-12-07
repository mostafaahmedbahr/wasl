import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/donations_strings.dart';
import 'package:wasl/core/lang/public_cases_strings.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/core/widgets/app_list_page.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';
import 'package:wasl/features/donations/presentation/view_model/cubit/my_donations_cubit.dart';
import 'package:wasl/features/donations/presentation/view_model/states/my_donations_state.dart';
import 'package:wasl/features/donations/presentation/widgets/my_donation_card.dart';

/// The donor's «My donations» tab: each donation and whether the charity
/// confirmed or rejected it (DONOR-13).
class DonationsView extends StatelessWidget {
  const DonationsView({this.repository, super.key});

  /// Optional injection for tests; the app resolves from `sl`.
  final DonationsRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          MyDonationsCubit(repository ?? sl<DonationsRepository>())..load(),
      child: BlocBuilder<MyDonationsCubit, MyDonationsState>(
        builder: (context, state) {
          final strings = context.strings;
          final cubit = context.read<MyDonationsCubit>();
          final total = state.confirmedTotal;
          // Live from the shell's notification center; optional so the tab
          // still renders without it (tests).
          final delivered = context.select<NotificationsCubit?, Set<String>>(
            (cubit) => cubit?.state.completedCaseIds ?? const <String>{},
          );
          return AppListPage(
            title: strings.myDonationsTitle,
            subtitle: strings.myDonationsSubtitle(state.items.length),
            icon: Icons.volunteer_activism_rounded,
            status: state.status,
            errorMessage: strings.donationError(state.errorCode),
            onRefresh: cubit.refresh,
            onLoadMore: state.hasMore ? cubit.loadMore : null,
            isLoadingMore: state.isLoadingMore,
            emptyMessage: strings.myDonationsEmpty,
            headerFooter: total > 0
                ? Text(
                    strings.myDonationsConfirmedTotal(
                      strings.donationAmount(formatMoney(total), 'EGP'),
                    ),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
            itemCount: state.items.length,
            itemBuilder: (context, index) {
              final donation = state.items[index];
              return MyDonationCard(
                donation: donation,
                caseDelivered: delivered.contains(donation.caseId),
              );
            },
          );
        },
      ),
    );
  }
}
