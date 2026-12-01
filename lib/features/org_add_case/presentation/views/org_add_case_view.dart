import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/org_add_case_cubit.dart';
import '../states/org_add_case_state.dart';
import '../../data/repos_impl/in_memory_org_add_case_repository.dart';

class OrgAddCaseView extends StatelessWidget {
  const OrgAddCaseView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrgAddCaseCubit(InMemoryOrgAddCaseRepository())..load(),
      child: const _OrgAddCaseViewBody(),
    );
  }
}

class _OrgAddCaseViewBody extends StatelessWidget {
  const _OrgAddCaseViewBody();

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return BlocBuilder<OrgAddCaseCubit, OrgAddCaseState>(
      builder: (context, state) {
        if (state.status == OrgAddCaseStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: Text(
            ui.orgAddCaseTitle,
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
