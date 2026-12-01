import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/org_cases_cubit.dart';
import '../states/org_cases_state.dart';
import '../../data/repos_impl/in_memory_org_cases_repository.dart';

class OrgCasesView extends StatelessWidget {
  const OrgCasesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrgCasesCubit(InMemoryOrgCasesRepository())..load(),
      child: const _OrgCasesViewBody(),
    );
  }
}

class _OrgCasesViewBody extends StatelessWidget {
  const _OrgCasesViewBody();

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return BlocBuilder<OrgCasesCubit, OrgCasesState>(
      builder: (context, state) {
        if (state.status == OrgCasesStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: Text(
            ui.orgCasesTitle,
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
