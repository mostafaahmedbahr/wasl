import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/role_permissions.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/cases/data/services/case_change_notifier.dart';
import 'package:wasl/core/cases/presentation/widgets/case_summary_card.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/lang/dashboard_strings.dart';
import 'package:wasl/core/widgets/app_list_page.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/add_new_case/presentation/views/add_new_case_view.dart';
import 'package:wasl/features/case_details/presentation/views/case_details_view.dart';
import 'package:wasl/features/cases/data/repos/cases_repository.dart';
import 'package:wasl/features/cases/presentation/view_model/cubit/cases_cubit.dart';
import 'package:wasl/features/cases/presentation/view_model/states/cases_state.dart';
import 'package:wasl/features/cases/presentation/widgets/cases_stats_strip.dart';
import 'package:wasl/features/cases/presentation/widgets/cases_status_filter.dart';
import 'package:wasl/features/public_cases/presentation/views/public_cases_view.dart';

/// Cases tab. A charity (or org staff) sees its own cases; a donor sees the
/// published cases (PublicCasesView).
class CasesView extends StatelessWidget {
  const CasesView({
    required this.user,
    this.repository,
    this.changes,
    super.key,
  });

  final AppUser user;

  /// Optional injection for tests; the app provides the Firestore adapter.
  final CasesRepository? repository;
  final Stream<String>? changes;

  @override
  Widget build(BuildContext context) {
    if (!user.worksForCharity) return PublicCasesView(user: user);

    return BlocProvider(
      create: (_) => CasesCubit(
        repository ?? sl<CasesRepository>(),
        changes:
            changes ??
            (sl.isRegistered<CaseChangeNotifier>()
                ? sl<CaseChangeNotifier>().changes
                : null),
      )..load(),
      child: _CasesScreen(user: user),
    );
  }
}

class _CasesScreen extends StatefulWidget {
  const _CasesScreen({required this.user});

  final AppUser user;

  @override
  State<_CasesScreen> createState() => _CasesScreenState();
}

/// Stateful only to own the search controller.
class _CasesScreenState extends State<_CasesScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocBuilder<CasesCubit, CasesState>(
      builder: (context, state) {
        final cubit = context.read<CasesCubit>();
        final visible = state.visible;

        final page = AppListPage(
          title: strings.casesTitle,
          subtitle: strings.casesSubtitle(state.items.length),
          icon: Icons.folder_copy_rounded,
          status: state.status,
          errorMessage: strings.casesError(state.errorCode),
          onRefresh: cubit.refresh,
          onLoadMore: state.hasMore ? cubit.loadMore : null,
          isLoadingMore: state.isLoadingMore,
          emptyMessage: state.items.isEmpty
              ? strings.casesEmpty
              : strings.casesNoResults,
          headerFooter: state.items.isEmpty
              ? null
              : CasesStatsStrip(items: state.items),
          controls: [
            AppTextField(
              tone: AppInputTone.light,
              controller: _search,
              label: strings.casesSearchHint,
              prefixIcon: Icons.search_rounded,
              onChanged: cubit.search,
            ),
            if (state.items.isNotEmpty)
              CasesStatusFilter(
                counts: state.statusCounts,
                total: state.items.length,
                selected: state.statusFilter,
                onSelected: cubit.filterBy,
              ),
          ],
          itemCount: visible.length,
          itemBuilder: (context, index) {
            final item = visible[index];
            return CaseSummaryCard(
              householdCase: item,
              onTap: () => Navigator.of(context).push(
                CaseDetailsView.route(
                  caseId: item.id,
                  initial: item,
                  canManage: true,
                ),
              ),
            );
          },
        );

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: page,
          floatingActionButton: widget.user.can(CasePermission.create)
              ? FloatingActionButton.extended(
                  heroTag: 'add-case',
                  onPressed: () => Navigator.of(
                    context,
                  ).push(AddNewCaseView.route(widget.user)),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(strings.dashboardActionAddCase),
                )
              : null,
        );
      },
    );
  }
}
