import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/wasl_toast.dart';
import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/widgets/filter_chips.dart';
import '../../../shared/presentation/widgets/report_bars.dart';
import '../widgets/org_page_header.dart';
import '../cubit/reports_cubit.dart';

class ReportsView extends StatelessWidget {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final state = context.watch<ReportsCubit>().state;
    final cubit = context.read<ReportsCubit>();
    final data = DemoCatalog.reportData[state.type] ?? const [];
    final total = data.fold<double>(0, (sum, item) => sum + item.value);
    final typeLabel = switch (state.type) {
      'families' => ui.reportsFamilies,
      'aid' => ui.reportsAid,
      'needs' => ui.reportsNeeds,
      _ => ui.reportsDonations,
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 18, 18, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrgPageHeader(title: ui.navReports, subtitle: ui.reportsSubtitle),
          const SizedBox(height: 16),
          FilterChips(
            values: const ['families', 'aid', 'needs', 'donations'],
            selected: state.type,
            onSelected: cubit.typeChanged,
            labelFor: (value) => switch (value) {
              'families' => ui.reportsFamilies,
              'aid' => ui.reportsAid,
              'needs' => ui.reportsNeeds,
              _ => ui.reportsDonations,
            },
          ),
          const SizedBox(height: 12),
          FilterChips(
            values: const ['week', 'month', 'year'],
            selected: state.period,
            onSelected: cubit.periodChanged,
            labelFor: ui.label,
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.insights_outlined, color: WaslColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        '$typeLabel · ${ui.label(state.period)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ReportBars(data: data),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              title: Text(ui.reportsSummary),
              subtitle: Text('$typeLabel · ${ui.reportsTotal}: ${total.toStringAsFixed(0)}'),
              trailing: FilledButton.icon(
                onPressed: () => showWaslToast(context, ui.reportsGenerated),
                icon: const Icon(Icons.file_download_outlined, size: 17),
                label: Text(ui.export),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(110, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
