import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/wasl_toast.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/form_field_spec.dart';
import '../../../shared/presentation/widgets/demo_form_sheet.dart';
import '../../../shared/presentation/widgets/empty_state.dart';
import '../../../shared/presentation/widgets/filter_chips.dart';
import '../../../shared/presentation/widgets/household_card.dart';
import '../../../shared/presentation/widgets/search_field.dart';
import '../widgets/org_page_header.dart';
import '../cubit/households_cubit.dart';
import '../widgets/household_details_sheet.dart';

class HouseholdsView extends StatelessWidget {
  const HouseholdsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final state = context.watch<HouseholdsCubit>().state;
    final cubit = context.read<HouseholdsCubit>();
    final query = state.query.toLowerCase();
    final items = state.items.where((item) {
      final matchesQuery = query.isEmpty ||
          item.headName.toLowerCase().contains(query) ||
          item.idLast4.contains(query) ||
          item.reference.toLowerCase().contains(query);
      return matchesQuery && (state.status == 'all' || item.status == state.status);
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 18, 18, 10),
            child: OrgPageHeader(
              title: ui.navHouseholds,
              subtitle: ui.householdsSubtitle,
              count: items.length,
              actionLabel: ui.householdsAdd,
              onAction: () => DemoFormSheet.show(
                context: context,
                title: ui.householdsAddTitle,
                submitLabel: ui.add,
                fields: [
                  FormFieldSpec(key: 'name', label: ui.fieldName),
                  FormFieldSpec(
                    key: 'idLast4',
                    label: ui.fieldIdLast4,
                    keyboardType: TextInputType.number,
                  ),
                  FormFieldSpec(key: 'city', label: ui.fieldCity),
                  FormFieldSpec(
                    key: 'members',
                    label: ui.fieldMembers,
                    keyboardType: TextInputType.number,
                  ),
                  FormFieldSpec(key: 'phone', label: ui.fieldPhone),
                ],
                onSubmit: (values) {
                  cubit.addHousehold(values);
                  showWaslToast(context, ui.householdsCreated);
                },
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: SearchField(
              hint: ui.householdsSearchHint,
              onChanged: cubit.queryChanged,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 18, 8),
            child: FilterChips(
              values: const ['all', 'verified', 'pending'],
              selected: state.status,
              onSelected: cubit.statusChanged,
              labelFor: (value) => switch (value) {
                'all' => ui.all,
                'verified' => ui.householdsVerified,
                _ => ui.householdsPending,
              },
            ),
          ),
        ),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: EmptyState(
                icon: Icons.family_restroom_outlined,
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
              child: HouseholdCard(
                item: items[index],
                onTap: () => HouseholdDetailsSheet.show(context: context, item: items[index]),
              ),
            ),
          ),
      ],
    );
  }
}
