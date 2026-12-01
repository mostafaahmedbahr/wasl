import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/org_more_cubit.dart';
import '../states/org_more_state.dart';
import '../../data/repos_impl/in_memory_org_more_repository.dart';

class OrgMoreView extends StatelessWidget {
  const OrgMoreView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrgMoreCubit(InMemoryOrgMoreRepository())..load(),
      child: const _OrgMoreViewBody(),
    );
  }
}

class _OrgMoreViewBody extends StatelessWidget {
  const _OrgMoreViewBody();

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return BlocBuilder<OrgMoreCubit, OrgMoreState>(
      builder: (context, state) {
        if (state.status == OrgMoreStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: Text(
            ui.orgMoreTitle,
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
