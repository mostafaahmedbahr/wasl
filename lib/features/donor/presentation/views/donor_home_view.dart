import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/widgets/brand_hero.dart';
import '../../../shared/presentation/widgets/section_header.dart';
import '../cubit/donor_nav_cubit.dart';
import '../states/donor_nav_state.dart';
import '../widgets/donor_category_grid.dart';
import '../widgets/donor_featured_strip.dart';
import '../widgets/donor_impact_stats.dart';
import '../widgets/donor_urgent_banner.dart';

/// Donor home: calm, generous whitespace, one idea per section.
class DonorHomeView extends StatelessWidget {
  const DonorHomeView({required this.displayName, super.key});

  final String displayName;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final nav = context.read<DonorNavCubit>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrandHero(
            greeting: '${ui.homeGreeting}، $displayName',
            subtitle: ui.homeSubtitle,
            badge: ui.homeHeroBadge,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                onPressed: () => nav.open(DonorTab.cases),
                icon: const Icon(Icons.explore_outlined, size: 17),
                label: Text(ui.homeBrowseCases),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1E5F27),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const DonorImpactStats(),
          const SizedBox(height: 26),
          SectionHeader(
            title: ui.homeFeatured,
            actionLabel: ui.viewAll,
            onAction: () => nav.open(DonorTab.cases),
          ),
          const SizedBox(height: 4),
          const DonorFeaturedStrip(),
          const SizedBox(height: 20),
          SectionHeader(title: ui.homeMostNeedy),
          const SizedBox(height: 2),
          const DonorUrgentBanner(),
          const SizedBox(height: 24),
          SectionHeader(title: ui.homeCategories),
          const SizedBox(height: 2),
          const DonorCategoryGrid(),
          const SizedBox(height: 24),
          Text(
            ui.homeImpactNote,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, color: Colors.grey, height: 1.5),
          ),
        ],
      ),
    );
  }
}
