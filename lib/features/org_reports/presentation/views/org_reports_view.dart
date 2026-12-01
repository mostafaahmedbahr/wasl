import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/org_reports_cubit.dart';
import '../states/org_reports_state.dart';
import '../../data/repos_impl/in_memory_org_reports_repository.dart';

class OrgReportsView extends StatelessWidget {
  const OrgReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrgReportsCubit(InMemoryOrgReportsRepository())..load(),
      child: const _OrgReportsViewBody(),
    );
  }
}

class _OrgReportsViewBody extends StatelessWidget {
  const _OrgReportsViewBody();

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return BlocBuilder<OrgReportsCubit, OrgReportsState>(
      builder: (context, state) {
        if (state.status == OrgReportsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: Text(
            ui.orgReportsTitle,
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
