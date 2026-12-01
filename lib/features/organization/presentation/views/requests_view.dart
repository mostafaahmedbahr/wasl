import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/wasl_toast.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/form_field_spec.dart';
import '../../../shared/presentation/widgets/demo_form_sheet.dart';
import '../../../shared/presentation/widgets/empty_state.dart';
import '../../../shared/presentation/widgets/filter_chips.dart';
import '../../../shared/presentation/widgets/modification_request_card.dart';
import '../widgets/org_page_header.dart';
import '../cubit/requests_cubit.dart';
import '../widgets/request_details_sheet.dart';

class RequestsView extends StatelessWidget {
  const RequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final state = context.watch<RequestsCubit>().state;
    final cubit = context.read<RequestsCubit>();
    final items = state.items.where((item) {
      if (state.status == 'all') return true;
      if (state.status == 'incoming' || state.status == 'sent') {
        return item.direction == state.status;
      }
      return item.status == state.status;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 18, 18, 10),
            child: OrgPageHeader(
              title: ui.navRequests,
              subtitle: ui.requestsSubtitle,
              count: items.length,
              actionLabel: ui.requestsCreate,
              onAction: () => DemoFormSheet.show(
                context: context,
                title: ui.requestsCreateTitle,
                submitLabel: ui.add,
                fields: [
                  FormFieldSpec(key: 'household', label: ui.fieldHouseholdRef),
                  FormFieldSpec(key: 'field', label: ui.requestsField),
                  FormFieldSpec(key: 'oldValue', label: ui.fieldOldValue),
                  FormFieldSpec(key: 'newValue', label: ui.fieldNewValue),
                ],
                onSubmit: (values) {
                  cubit.addRequest(values);
                  showWaslToast(context, ui.requestsCreated);
                },
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: FilterChips(
              values: const ['all', 'incoming', 'sent', 'pending', 'approved', 'rejected'],
              selected: state.status,
              onSelected: cubit.statusChanged,
              labelFor: (value) => switch (value) {
                'all' => ui.all,
                'incoming' => ui.requestsIncoming,
                'sent' => ui.requestsSent,
                'pending' => ui.requestsPending,
                'approved' => ui.requestsApprovedLabel,
                _ => ui.requestsRejectedLabel,
              },
            ),
          ),
        ),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: EmptyState(
                icon: Icons.edit_note_outlined,
                message: ui.noResults,
                hint: ui.noResultsHint,
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                child: ModificationRequestCard(
                  item: item,
                  onTap: () => RequestDetailsSheet.show(context: context, item: item),
                  onApprove: () {
                    cubit.decide(item.id, 'approved');
                    showWaslToast(context, ui.requestsApprovedToast);
                  },
                  onReject: () {
                    cubit.decide(item.id, 'rejected');
                    showWaslToast(context, ui.requestsRejectedToast);
                  },
                ),
              );
            },
          ),
      ],
    );
  }
}
