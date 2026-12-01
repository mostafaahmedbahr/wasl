import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/widgets/donation_card.dart';
import '../../../shared/presentation/widgets/empty_state.dart';
import '../../../shared/presentation/widgets/filter_chips.dart';
import '../../../shared/presentation/widgets/section_header.dart';
import '../cubit/donor_donations_cubit.dart';
import '../widgets/donation_details_sheet.dart';
import '../widgets/donor_donation_summary.dart';

/// Donation history: summary first, then a clean receipt-led list.
class DonorDonationsView extends StatelessWidget {
  const DonorDonationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final state = context.watch<DonorDonationsCubit>().state;
    final cubit = context.read<DonorDonationsCubit>();
    final donations = DemoCatalog.donations;
    final total = donations.fold<double>(0, (sum, item) => sum + item.amount);
    final verified = donations.where((item) => item.status == 'verified').length;
    final visible = state.filter == 'all'
        ? donations
        : donations.where((item) => item.status == state.filter).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
            child: SectionHeader(title: ui.donationsTitle, subtitle: ui.donationsSubtitle),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: DonorDonationSummary(total: total, count: donations.length, verified: verified),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
            child: FilterChips(
              values: const ['all', 'verified', 'pending'],
              selected: state.filter,
              onSelected: cubit.filterChanged,
              labelFor: (value) => value == 'all' ? ui.all : ui.label(value),
            ),
          ),
        ),
        if (visible.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: EmptyState(icon: Icons.volunteer_activism_outlined, message: ui.donationsEmpty),
            ),
          )
        else
          SliverList.builder(
            itemCount: visible.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
              child: DonationCard(
                item: visible[index],
                onDetails: () => DonationDetailsSheet.show(context: context, item: visible[index]),
                onReceipt: () => DonationDetailsSheet.show(context: context, item: visible[index]),
              ),
            ),
          ),
      ],
    );
  }
}
