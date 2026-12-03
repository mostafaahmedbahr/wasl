import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/features/add_new_case/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';

/// Confirmation shown after a case is written to Firestore.
class CaseSuccessPanel extends StatelessWidget {
  const CaseSuccessPanel({
    required this.createdCase,
    required this.fullName,
    required this.onAddAnother,
    super.key,
  });

  final CreatedCase createdCase;
  final String fullName;
  final VoidCallback onAddAnother;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final screen = context.screen;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(screen.scale(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: screen.scale(78),
              height: screen.scale(78),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                size: screen.scale(40),
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: screen.scale(18)),
            Text(
              strings.addCaseSuccessTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.text,
                fontSize: screen.sp(21),
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: screen.scale(8)),
            Text(
              strings.addCaseSuccessBody(createdCase.caseCode),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: screen.sp(13),
                height: 1.6,
              ),
            ),
            SizedBox(height: screen.scale(22)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(screen.scale(16)),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(screen.scale(20)),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                children: [
                  _SuccessRow(
                    label: strings.addCaseSuccessCodeLabel,
                    value: createdCase.caseCode,
                    highlight: true,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: screen.scale(10)),
                    child: Divider(
                      height: 1,
                      color: Theme.of(
                        context,
                      ).colorScheme.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
                  _SuccessRow(
                    label: strings.addCaseSuccessStatusLabel,
                    value: createdCase.status.label(strings.isArabic),
                  ),
                  if (fullName.trim().isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: screen.scale(10)),
                      child: Divider(
                        height: 1,
                        color: Theme.of(
                          context,
                        ).colorScheme.outlineVariant.withValues(alpha: 0.7),
                      ),
                    ),
                    _SuccessRow(
                      label: strings.addCaseFullName,
                      value: fullName.trim(),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: screen.scale(20)),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAddAnother,
                icon: Icon(
                  Icons.add_circle_outline_rounded,
                  size: screen.scale(18),
                ),
                label: Text(strings.addCaseAddAnother),
                style: FilledButton.styleFrom(
                  minimumSize: Size.fromHeight(screen.scale(52)),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screen.scale(15)),
                  ),
                  textStyle: TextStyle(
                    fontSize: screen.sp(14),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessRow extends StatelessWidget {
  const _SuccessRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: screen.sp(12),
            ),
          ),
        ),
        Text(
          value,
          textAlign: TextAlign.end,
          style: TextStyle(
            color: highlight ? AppColors.primary : AppColors.text,
            fontSize: screen.sp(highlight ? 15 : 12.5),
            fontWeight: FontWeight.w800,
            letterSpacing: highlight ? 0.6 : 0,
          ),
        ),
      ],
    );
  }
}
