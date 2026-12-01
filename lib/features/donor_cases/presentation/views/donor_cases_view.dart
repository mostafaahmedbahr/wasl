import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/donor_cases_cubit.dart';
import '../states/donor_cases_state.dart';
import '../../data/repos_impl/in_memory_donor_cases_repository.dart';

class DonorCasesView extends StatelessWidget {
  const DonorCasesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DonorCasesCubit(InMemoryDonorCasesRepository())..load(),
      child: const _DonorCasesViewBody(),
    );
  }
}

class _DonorCasesViewBody extends StatelessWidget {
  const _DonorCasesViewBody();

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return BlocBuilder<DonorCasesCubit, DonorCasesState>(
      builder: (context, state) {
        if (state.status == DonorCasesStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: Text(
            ui.donorCasesTitle,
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
