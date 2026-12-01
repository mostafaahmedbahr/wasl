import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/wasl_toast.dart';
import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/form_field_spec.dart';
import '../../../shared/presentation/widgets/demo_form_sheet.dart';
import '../../../shared/presentation/widgets/empty_state.dart';
import '../../../shared/presentation/widgets/filter_chips.dart';
import '../../../shared/presentation/widgets/need_card.dart';
import '../widgets/org_page_header.dart';
import '../cubit/needs_cubit.dart';
import '../widgets/need_details_sheet.dart';

class NeedsView extends StatelessWidget {
  const NeedsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final state = context.watch<NeedsCubit>().state;
    final cubit = context.read<NeedsCubit>();
    final items = state.items.where((item) {
      final matchesCategory = state.category == 'all' || item.category == state.category;
      final matchesPriority = state.priority == 'all' || item.priority == state.priority;
      return matchesCategory && matchesPriority;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 18, 18, 10),
            child: OrgPageHeader(
              title: ui.navNeeds,
              subtitle: ui.needsSubtitle,
              actionLabel: ui.needsAdd,
              onAction: () => DemoFormSheet.show(
                context: context,
                title: ui.needsAddTitle,
                submitLabel: ui.add,
                fields: [
                  FormFieldSpec(key: 'title', label: ui.fieldTitle),
                  FormFieldSpec(
                    key: 'category',
                    label: ui.fieldCategory,
                    options: {
                      for (final category in DemoCatalog.categories
                          .where((item) => item.key != 'all'))
                      ui.label(category.key): category.key,
                    },
                  ),
                  FormFieldSpec(
                    key: 'priority',
                    label: ui.fieldPriority,
                    options: {
                      ui.label('high'): 'high',
                      ui.label('medium'): 'medium',
                      ui.label('low'): 'low',
                    },
                  ),
                  FormFieldSpec(
                    key: 'required',
                    label: ui.fieldRequired,
                    keyboardType: TextInputType.number,
                  ),
                  FormFieldSpec(key: 'household', label: ui.fieldHouseholdRef),
                ],
                onSubmit: (values) {
                  cubit.addNeed(values);
                  showWaslToast(context, ui.needsCreated);
                },
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: FilterChips(
              values: DemoCatalog.categories.map((item) => item.key).toList(),
              selected: state.category,
              onSelected: cubit.categoryChanged,
              labelFor: ui.label,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 18, 8),
            child: FilterChips(
              values: const ['all', 'high', 'medium', 'low'],
              selected: state.priority,
              onSelected: cubit.priorityChanged,
              labelFor: (value) => value == 'all' ? ui.all : ui.label(value),
            ),
          ),
        ),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: EmptyState(
                icon: Icons.inventory_2_outlined,
                message: ui.noResults,
                hint: ui.noResultsHint,
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: items.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              child: NeedCard(
                item: items[index],
                onTap: () => NeedDetailsSheet.show(context: context, item: items[index]),
              ),
            ),
          ),
      ],
    );
  }
}
