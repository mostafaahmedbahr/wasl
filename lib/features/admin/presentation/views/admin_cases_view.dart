import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cases/presentation/widgets/case_summary_card.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/admin_strings.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/case_details/presentation/views/case_details_view.dart';
import 'package:wasl/features/admin/presentation/view_model/cubit/admin_cases_cubit.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_list_state.dart';
import 'package:wasl/core/widgets/app_list_page.dart';

/// App admin: the latest cases of every charity.
class AdminCasesView extends StatelessWidget {
  const AdminCasesView({this.repository, super.key});

  /// Optional injection for tests; the app provides the Firestore adapter.
  final AdminRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AdminCasesCubit(repository ?? sl<AdminRepository>())..load(),
      child: const _AdminCasesScreen(),
    );
  }
}

class _AdminCasesScreen extends StatefulWidget {
  const _AdminCasesScreen();

  @override
  State<_AdminCasesScreen> createState() => _AdminCasesScreenState();
}

/// Stateful only to own the search controller.
class _AdminCasesScreenState extends State<_AdminCasesScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(AdminCaseRow row, String query) {
    if (query.isEmpty) return true;
    final item = row.householdCase;
    return [
      item.caseCode,
      item.headFullName,
      row.charityName ?? '',
    ].any((text) => text.toLowerCase().contains(query));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocBuilder<AdminCasesCubit, AdminListState<AdminCaseRow>>(
      builder: (context, state) {
        final query = _search.text.trim().toLowerCase();
        final visible = state.items
            .where((row) => _matches(row, query))
            .toList(growable: false);

        return AppListPage(
          title: strings.adminCasesTitle,
          subtitle: strings.adminCasesSubtitle,
          icon: Icons.folder_shared_rounded,
          status: state.status,
          errorMessage: strings.adminError(state.errorCode),
          onRefresh: context.read<AdminCasesCubit>().load,
          emptyMessage: state.items.isEmpty
              ? strings.adminNoCases
              : strings.adminNoResults,
          controls: [
            AppTextField(
              tone: AppInputTone.light,
              controller: _search,
              label: strings.adminCasesSearchHint,
              prefixIcon: Icons.search_rounded,
              onChanged: (_) => setState(() {}),
            ),
          ],
          itemCount: visible.length,
          itemBuilder: (context, index) {
            final row = visible[index];
            return CaseSummaryCard(
              householdCase: row.householdCase,
              charityName: row.charityName ?? strings.adminUnknownCharity,
              onTap: () => Navigator.of(context).push(
                CaseDetailsView.route(
                  caseId: row.householdCase.id,
                  initial: row.householdCase,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
