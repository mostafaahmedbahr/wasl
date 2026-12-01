import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/org_home_cubit.dart';
import '../states/org_home_state.dart';
import '../../data/repos_impl/in_memory_org_home_repository.dart';

class OrgHomeView extends StatelessWidget {
  const OrgHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrgHomeCubit(InMemoryOrgHomeRepository())..load(),
      child: const _OrgHomeViewBody(),
    );
  }
}

class _OrgHomeViewBody extends StatelessWidget {
  const _OrgHomeViewBody();

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return BlocBuilder<OrgHomeCubit, OrgHomeState>(
      builder: (context, state) {
        if (state.status == OrgHomeStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: Text(
            ui.orgHomeTitle,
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
