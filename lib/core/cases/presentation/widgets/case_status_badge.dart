import 'package:flutter/material.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_card.dart';

/// Colour of a case status: amber while it waits, red when closed without
/// aid, green once accepted.
Color caseStatusColor(CaseStatus status) => switch (status) {
  CaseStatus.rejected || CaseStatus.archived => AppColors.error,
  CaseStatus.newCase ||
  CaseStatus.underReview ||
  CaseStatus.needsCompletion => AppColors.warning,
  CaseStatus.accepted ||
  CaseStatus.approved ||
  CaseStatus.completed => AppColors.primary,
};

class CaseStatusBadge extends StatelessWidget {
  const CaseStatusBadge({required this.status, super.key});

  final CaseStatus status;

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      label: status.label(context.strings.isArabic),
      color: caseStatusColor(status),
    );
  }
}
