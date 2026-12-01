import 'package:flutter/material.dart';

import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/widgets/donor_case_card.dart';
import 'donor_case_details_sheet.dart';

class DonorFeaturedStrip extends StatelessWidget {
  const DonorFeaturedStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final cases = DemoCatalog.donorCases.where((item) => item.featured).toList();
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: 265,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: cases.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, index) => SizedBox(
            width: constraints.maxWidth < 500 ? constraints.maxWidth - 56 : 330,
            child: DonorCaseCard(
              item: cases[index],
              onTap: () => DonorCaseDetailsSheet.show(context: context, item: cases[index]),
            ),
          ),
        ),
      ),
    );
  }
}
