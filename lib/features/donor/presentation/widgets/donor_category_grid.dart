import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/widgets/category_tile.dart';
import '../cubit/donor_cases_cubit.dart';
import '../cubit/donor_nav_cubit.dart';
import '../states/donor_nav_state.dart';

class DonorCategoryGrid extends StatelessWidget {
  const DonorCategoryGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = DemoCatalog.categories
        .where((category) => category.key != 'all')
        .toList();
    return LayoutBuilder(
      builder: (context, constraints) => GridView.count(
        crossAxisCount: constraints.maxWidth < 420 ? 2 : 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.35,
        children: categories
            .map(
              (category) => CategoryTile(
                categoryKey: category.key,
                onTap: () {
                  context.read<DonorCasesCubit>().categorySelected(category.key);
                  context.read<DonorNavCubit>().open(DonorTab.cases);
                },
              ),
            )
            .toList(),
      ),
    );
  }
}
