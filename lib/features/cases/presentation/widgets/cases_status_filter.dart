import 'package:flutter/material.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/widgets/app_filter_chips.dart';

/// "All" plus one chip per status present in the loaded cases, each with
/// its count.
class CasesStatusFilter extends StatelessWidget {
  const CasesStatusFilter({
    required this.counts,
    required this.total,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final Map<CaseStatus, int> counts;
  final int total;
  final CaseStatus? selected;
  final ValueChanged<CaseStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return AppFilterChips<CaseStatus?>(
      options: [null, ...counts.keys],
      selected: selected,
      labelOf: (status) => status == null
          ? '${strings.casesAll} ($total)'
          : '${status.label(strings.isArabic)} (${counts[status]})',
      onSelected: onSelected,
    );
  }
}
