import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/widgets/donor_case_card.dart';
import '../../../shared/presentation/widgets/empty_state.dart';
import '../../../shared/presentation/widgets/filter_chips.dart';
import '../../../shared/presentation/widgets/search_field.dart';
import '../../../shared/presentation/widgets/section_header.dart';
import '../cubit/donor_cases_cubit.dart';
import '../widgets/donor_case_details_sheet.dart';

class DonorCasesView extends StatelessWidget {
  const DonorCasesView({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final state = context.watch<DonorCasesCubit>().state;
    final cubit = context.read<DonorCasesCubit>();
    final query = state.query.toLowerCase();
    final cases = DemoCatalog.donorCases.where((item) {
      final matchesQuery = query.isEmpty ||
          '${item.title} ${item.city} ${item.organization}'
              .toLowerCase()
              .contains(query);
      final matchesCategory = state.category == 'all' || item.category == state.category;
      return matchesQuery && matchesCategory && (!state.urgentOnly || item.urgent);
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
            child: SectionHeader(title: ui.casesTitle, subtitle: ui.casesSubtitle),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: SearchField(
              hint: ui.casesSearchHint,
              onChanged: cubit.queryChanged,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
            child: Row(
              children: [
                Expanded(
                  child: FilterChips(
                    values: DemoCatalog.categories.map((item) => item.key).toList(),
                    selected: state.category,
                    onSelected: cubit.categorySelected,
                    labelFor: ui.label,
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(ui.casesUrgentOnly),
                  selected: state.urgentOnly,
                  onSelected: (_) => cubit.urgentToggled(),
                  selectedColor: Colors.red.withValues(alpha: 0.12),
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    color: state.urgentOnly ? Colors.red : const Color(0xFF6B756F),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (cases.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: EmptyState(
                icon: Icons.search_off_outlined,
                message: ui.noResults,
                hint: ui.noResultsHint,
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: cases.length,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                index == 0 ? 4 : 6,
                18,
                index == cases.length - 1 ? 28 : 6,
              ),
              child: DonorCaseCard(
                item: cases[index],
                onTap: () => DonorCaseDetailsSheet.show(context: context, item: cases[index]),
              ),
            ),
          ),
      ],
    );
  }
}
