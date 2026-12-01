import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/donor_donations_cubit.dart';
import '../states/donor_donations_state.dart';
import '../../data/repos_impl/in_memory_donor_donations_repository.dart';

class DonorDonationsView extends StatelessWidget {
  const DonorDonationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DonorDonationsCubit(InMemoryDonorDonationsRepository())..load(),
      child: const _DonorDonationsViewBody(),
    );
  }
}

class _DonorDonationsViewBody extends StatelessWidget {
  const _DonorDonationsViewBody();

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return BlocBuilder<DonorDonationsCubit, DonorDonationsState>(
      builder: (context, state) {
        if (state.status == DonorDonationsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: Text(
            ui.donorDonationsTitle,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: WaslColors.text,
            ),
          ),
        );
      },
    );
  }
}
