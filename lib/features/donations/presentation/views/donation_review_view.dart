import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/donations_strings.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/core/widgets/app_filter_chips.dart';
import 'package:wasl/core/widgets/app_list_page.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/case_details/presentation/views/case_details_view.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';
import 'package:wasl/features/donations/presentation/view_model/cubit/donation_review_cubit.dart';
import 'package:wasl/features/donations/presentation/view_model/states/donation_review_state.dart';
import 'package:wasl/features/donations/presentation/widgets/donation_receipt_viewer.dart';
import 'package:wasl/features/donations/presentation/widgets/donation_review_card.dart';
import 'package:wasl/features/donations/presentation/widgets/donation_review_dialogs.dart';

/// A charity's donation inbox: it opens each receipt and confirms or rejects
/// the donation by hand (docs/05-user-flows.md §7, no Cloud Functions).
///
/// Used as the charity's "Donations" tab ([showBack] false) or pushed as a
/// page.
class DonationReviewView extends StatelessWidget {
  const DonationReviewView({
    this.repository,
    this.showBack = true,
    this.newDonations,
    super.key,
  });

  /// Optional injection for tests; the app resolves from `sl`.
  final DonationsRepository? repository;
  final bool showBack;

  /// Fires when new receipts arrive, to reload the open tab quietly.
  final Stream<Object?>? newDonations;

  static Route<void> route({DonationsRepository? repository}) =>
      MaterialPageRoute<void>(
        builder: (_) => DonationReviewView(repository: repository),
      );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DonationReviewCubit(
        repository ?? sl<DonationsRepository>(),
        newDonations: newDonations,
      )..load(),
      child: _DonationReviewScreen(showBack: showBack),
    );
  }
}

class _DonationReviewScreen extends StatelessWidget {
  const _DonationReviewScreen({required this.showBack});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      body: BlocConsumer<DonationReviewCubit, DonationReviewState>(
        listenWhen: (previous, current) =>
            current.outcome != null &&
            previous.outcome?.serial != current.outcome!.serial,
        listener: (context, state) => _showOutcome(context, state.outcome!),
        builder: (context, state) {
          final cubit = context.read<DonationReviewCubit>();
          return AppListPage(
            leading: showBack ? const BackButton(color: Colors.white) : null,
            title: strings.donationReviewTitle,
            subtitle: strings.donationReviewSubtitle(state.pendingCount),
            icon: Icons.volunteer_activism_rounded,
            status: state.status,
            errorMessage: strings.donationError(state.errorCode),
            onRefresh: cubit.refresh,
            onLoadMore: state.hasMore ? cubit.loadMore : null,
            isLoadingMore: state.isLoadingMore,
            emptyMessage: strings.donationEmpty(state.tab.backendValue),
            controls: [
              AppFilterChips<DonationStatus>(
                options: DonationReviewState.tabs,
                selected: state.tab,
                labelOf: (tab) => _tabLabel(strings, tab, state),
                onSelected: cubit.selectTab,
              ),
              if (state.items.isNotEmpty)
                Text(
                  strings.donationLoadedTotal(
                    strings.donationAmount(
                      formatMoney(state.loadedTotal),
                      'EGP',
                    ),
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
            itemCount: state.items.length,
            itemBuilder: (context, index) {
              final donation = state.items[index];
              return DonationReviewCard(
                key: ValueKey('donation-${donation.id}'),
                donation: donation,
                busy: state.isBusy(donation.id),
                onViewReceipt: () => Navigator.of(
                  context,
                ).push(DonationReceiptViewer.route(donation.proofUrl)),
                onOpenCase: () => Navigator.of(context).push(
                  CaseDetailsView.route(
                    caseId: donation.caseId,
                    canManage: true,
                  ),
                ),
                onConfirm: () => _confirm(context, donation),
                onReject: () => _reject(context, donation),
              );
            },
          );
        },
      ),
    );
  }

  static String _tabLabel(
    AppStrings strings,
    DonationStatus tab,
    DonationReviewState state,
  ) => switch (tab) {
    DonationStatus.pendingReview =>
      state.pendingCount == null || state.pendingCount == 0
          ? strings.donationTabPending
          : '${strings.donationTabPending} (${state.pendingCount})',
    DonationStatus.confirmed => strings.donationTabConfirmed,
    DonationStatus.rejected => strings.donationTabRejected,
    DonationStatus.cancelled => strings.donationStatusCancelled,
  };

  static Future<void> _confirm(BuildContext context, Donation donation) async {
    final cubit = context.read<DonationReviewCubit>();
    if (await askConfirmDonation(context, donation)) {
      await cubit.confirm(donation);
    }
  }

  static Future<void> _reject(BuildContext context, Donation donation) async {
    final cubit = context.read<DonationReviewCubit>();
    final reason = await askRejectReason(context);
    if (reason != null) await cubit.reject(donation, reason);
  }

  static void _showOutcome(
    BuildContext context,
    DonationReviewOutcome outcome,
  ) {
    final strings = context.stringsNow;
    if (!outcome.isSuccess) {
      AppToast.error(
        context,
        message: strings.donationError(outcome.errorCode),
      );
      return;
    }
    final donation = outcome.donation;
    AppToast.show(
      context,
      message: outcome.decision == DonationStatus.confirmed
          ? strings.donationConfirmedToast(
              strings.donationAmount(
                formatMoney(donation.amount),
                donation.currency,
              ),
            )
          : strings.donationRejectedToast,
      icon: outcome.decision == DonationStatus.confirmed
          ? Icons.verified_rounded
          : Icons.block_rounded,
    );
  }
}
