import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/donor_more_cubit.dart';
import '../states/donor_more_state.dart';
import '../../data/repos_impl/in_memory_donor_more_repository.dart';

class DonorMoreView extends StatelessWidget {
  const DonorMoreView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DonorMoreCubit(InMemoryDonorMoreRepository())..load(),
      child: const _DonorMoreViewBody(),
    );
  }
}

class _DonorMoreViewBody extends StatelessWidget {
  const _DonorMoreViewBody();

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return BlocBuilder<DonorMoreCubit, DonorMoreState>(
      builder: (context, state) {
        if (state.status == DonorMoreStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: Text(
            ui.donorMoreTitle,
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
