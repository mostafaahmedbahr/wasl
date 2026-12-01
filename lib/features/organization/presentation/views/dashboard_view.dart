import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/stat_item.dart';
import '../../../shared/presentation/utils/wasl_format.dart';
import '../../../shared/presentation/widgets/activity_tile.dart';
import '../../../shared/presentation/widgets/brand_hero.dart';
import '../../../shared/presentation/widgets/filter_chips.dart';
import '../widgets/org_page_header.dart';
import '../../../shared/presentation/widgets/stat_card.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/org_nav_cubit.dart';
import '../states/org_nav_state.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final period = context.watch<DashboardCubit>().state.period;
    final nav = context.read<OrgNavCubit>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 18, 18, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrandHero(
            greeting: ui.navDashboard,
            subtitle: ui.dashSubtitle,
            badge: ui.orgSpaceLabel,
          ),
          const SizedBox(height: 14),
          FilterChips(
            values: const ['week', 'month', 'year'],
            selected: period,
            onSelected: context.read<DashboardCubit>().periodChanged,
            labelFor: ui.label,
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: [
              StatItem(
                label: ui.dashFamilies,
                value: '128',
                icon: Icons.family_restroom_outlined,
                tone: WaslColors.primary,
              ),
              StatItem(
                label: ui.dashActiveCases,
                value: '34',
                icon: Icons.folder_open_outlined,
                tone: const Color(0xFF2A6F97),
              ),
              StatItem(
                label: ui.dashOpenNeeds,
                value: '27',
                icon: Icons.inventory_2_outlined,
                tone: WaslColors.accent,
              ),
              StatItem(
                label: ui.dashTotalAid,
                value: WaslFormat.money(182400, arabic: ui.isArabic),
                icon: Icons.volunteer_activism_outlined,
                tone: WaslColors.secondary,
              ),
            ].map((item) => StatCard(item: item)).toList(),
          ),
          const SizedBox(height: 24),
          OrgPageHeader(title: ui.dashQuickActions),
          const SizedBox(height: 10),
          Row(
            children: [
              _QuickAction(
                icon: Icons.family_restroom_outlined,
                label: ui.navHouseholds,
                onTap: () => nav.open(OrgSection.households),
              ),
              const SizedBox(width: 10),
              _QuickAction(
                icon: Icons.folder_open_outlined,
                label: ui.navCases,
                onTap: () => nav.open(OrgSection.cases),
              ),
              const SizedBox(width: 10),
              _QuickAction(
                icon: Icons.inventory_2_outlined,
                label: ui.navNeeds,
                onTap: () => nav.open(OrgSection.needs),
              ),
            ],
          ),
          const SizedBox(height: 24),
          OrgPageHeader(title: ui.dashLatestActivity),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
                children: DemoCatalog.activities
                    .map((item) => ActivityTile(item: item))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            ui.dashTrendNote,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: WaslColors.muted),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: WaslColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, color: WaslColors.primary),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
