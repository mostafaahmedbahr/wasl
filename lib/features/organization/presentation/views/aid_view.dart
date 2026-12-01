import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/wasl_toast.dart';
import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/form_field_spec.dart';
import '../../../shared/presentation/widgets/aid_card.dart';
import '../../../shared/presentation/widgets/demo_form_sheet.dart';
import '../../../shared/presentation/widgets/empty_state.dart';
import '../../../shared/presentation/widgets/filter_chips.dart';
import '../../../shared/presentation/widgets/search_field.dart';
import '../widgets/org_page_header.dart';
import '../cubit/aid_cubit.dart';
import '../widgets/aid_details_sheet.dart';

class AidView extends StatelessWidget {
  const AidView({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final state = context.watch<AidCubit>().state;
    final cubit = context.read<AidCubit>();
    final query = state.query.toLowerCase();
    final items = state.items.where((item) {
      final matchesQuery = query.isEmpty ||
          '${item.id} ${item.householdRef} ${item.value}'
              .toLowerCase()
              .contains(query);
      return matchesQuery && (state.filter == 'all' || item.status == state.filter);
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 18, 18, 10),
            child: OrgPageHeader(
              title: ui.navAid,
              subtitle: ui.aidSubtitle,
              actionLabel: ui.aidRecord,
              onAction: () => DemoFormSheet.show(
                context: context,
                title: ui.aidAddTitle,
                submitLabel: ui.add,
                fields: [
                  FormFieldSpec(
                    key: 'type',
                    label: ui.fieldType,
                    options: {
                      for (final category in DemoCatalog.categories
                          .where((item) => item.key != 'all'))
                      ui.label(category.key): category.key,
                    },
                  ),
                  FormFieldSpec(key: 'household', label: ui.fieldHouseholdRef),
                  FormFieldSpec(key: 'value', label: ui.fieldValue),
                  FormFieldSpec(
                    key: 'beneficiaries',
                    label: ui.aidBeneficiaries,
                    keyboardType: TextInputType.number,
                  ),
                ],
                onSubmit: (values) {
                  cubit.addAid(values);
                  showWaslToast(context, ui.aidCreated);
                },
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: SearchField(hint: ui.search, onChanged: cubit.queryChanged),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 18, 8),
            child: FilterChips(
              values: const ['all', 'delivered', 'inProgress', 'planned'],
              selected: state.filter,
              onSelected: cubit.filterChanged,
              labelFor: (value) => value == 'all' ? ui.all : ui.label(value),
            ),
          ),
        ),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: EmptyState(
                icon: Icons.volunteer_activism_outlined,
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
              child: AidCard(
                item: items[index],
                onTap: () => AidDetailsSheet.show(context: context, item: items[index]),
              ),
            ),
          ),
      ],
    );
  }
}
