import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../cubit/donor_cases_cubit.dart';
import '../cubit/donor_nav_cubit.dart';
import '../states/donor_nav_state.dart';

/// A single lightweight line for "most in need" instead of a stack of cards.
class DonorUrgentBanner extends StatelessWidget {
  const DonorUrgentBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: WaslColors.error.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: WaslColors.error.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.priority_high_rounded, color: WaslColors.error, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ui.homeMostNeedy,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: WaslColors.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  ui.casesUrgentOnly,
                  style: const TextStyle(fontSize: 11.5, color: WaslColors.muted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<DonorCasesCubit>().urgentChanged(true);
              context.read<DonorNavCubit>().open(DonorTab.cases);
            },
            child: Text(ui.viewAll),
          ),
        ],
      ),
    );
  }
}
