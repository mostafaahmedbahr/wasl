import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/donor_home_cubit.dart';
import '../states/donor_home_state.dart';
import '../../data/repos_impl/in_memory_donor_home_repository.dart';

class DonorHomeView extends StatelessWidget {
  const DonorHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DonorHomeCubit(InMemoryDonorHomeRepository())..load(),
      child: const _DonorHomeViewBody(),
    );
  }
}

class _DonorHomeViewBody extends StatelessWidget {
  const _DonorHomeViewBody();

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return BlocBuilder<DonorHomeCubit, DonorHomeState>(
      builder: (context, state) {
        if (state.status == DonorHomeStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: Text(
            ui.donorHomeTitle,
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
