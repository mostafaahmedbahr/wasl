import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/widgets/empty_state.dart';
import '../../../shared/presentation/widgets/filter_chips.dart';
import '../../../shared/presentation/widgets/organization_case_card.dart';
import '../../../shared/presentation/widgets/search_field.dart';
import '../widgets/org_page_header.dart';
import '../cubit/org_cases_cubit.dart';
import '../widgets/org_case_details_sheet.dart';

class OrgCasesView extends StatelessWidget {
  const OrgCasesView({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final state = context.watch<OrgCasesCubit>().state;
    final cubit = context.read<OrgCasesCubit>();
    final query = state.query.toLowerCase();
    final items = state.items.where((item) {
      final matchesQuery = query.isEmpty ||
          '${item.title} ${item.householdRef} ${item.id}'
              .toLowerCase()
              .contains(query);
      return matchesQuery && (state.status == 'all' || item.status == state.status);
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 18, 18, 10),
            child: OrgPageHeader(
              title: ui.navCases,
              subtitle: ui.orgCasesSubtitle,
              count: items.length,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: SearchField(hint: ui.casesSearchHint, onChanged: cubit.queryChanged),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 18, 8),
            child: FilterChips(
              values: const ['all', 'new', 'review', 'approved', 'published', 'closed'],
              selected: state.status,
              onSelected: cubit.statusChanged,
              labelFor: ui.label,
            ),
          ),
        ),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: EmptyState(
                icon: Icons.folder_off_outlined,
                message: ui.noResults,
                hint: ui.noResultsHint,
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: items.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: OrganizationCaseCard(
                item: items[index],
                onTap: () => OrgCaseDetailsSheet.show(context: context, item: items[index]),
              ),
            ),
          ),
      ],
    );
  }
}
