import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/dependencies.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../login/presentation/cubit/login_cubit.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/org_cases_cubit.dart';
import '../../data/models/org_case.dart';
import '../../data/repos_impl/firebase_org_cases_repository.dart';
import '../../data/repos_impl/in_memory_org_cases_repository.dart';
import '../states/org_cases_state.dart';

class OrgCasesView extends StatelessWidget {
  const OrgCasesView({super.key});

  @override
  Widget build(BuildContext context) {
    final authMode = context.read<AuthMode>();
    final user = context.read<LoginCubit>().state.user;
    return BlocProvider(
      create: (_) {
        final repo = authMode.useFirebase
            ? FirebaseOrgCasesRepository(FirebaseFirestore.instance)
            : InMemoryOrgCasesRepository();
        return OrgCasesCubit(repo)..load(orgId: user?.orgId ?? user?.uid);
      },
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
        if (state.status == OrgCasesStatus.error) {
          return Center(child: Text(ui.caseRequiredField));
        }
        if (state.cases.isEmpty) {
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
        }

        // Group cases by status.
        final grouped = <String, List<OrgCase>>{};
        for (final c in state.cases) {
          grouped.putIfAbsent(c.status, () => <OrgCase>[]).add(c);
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final entry in grouped.entries) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  '${entry.key == 'published' ? 'منشورة' : entry.key == 'paused' ? 'متوقفة' : entry.key == 'closed' ? 'مغلقة' : entry.key} (${entry.value.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: WaslColors.primary,
                  ),
                ),
              ),
              for (final c in entry.value)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: WaslColors.primary.withValues(alpha: 0.12),
                      child: Text(
                        c.categoryLabel.isNotEmpty ? c.categoryLabel[0] : '?',
                        style: const TextStyle(color: WaslColors.primary),
                      ),
                    ),
                    title: Text(c.title),
                    subtitle: Text(
                      '${c.categoryLabel} · ${c.governorate} · ${c.area}',
                    ),
                    trailing: c.estimatedCost == null
                        ? null
                        : Text(
                            c.estimatedCost!.toStringAsFixed(0),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}