import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/data/case_validators.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/features/add_new_case/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/presentation/states/add_case_state.dart';

import '../add_case_strings.dart';

/// Inline duplicate lookup feedback shown under the national-ID field.
class CaseDuplicateBanner extends StatelessWidget {
  const CaseDuplicateBanner({
    required this.status,
    required this.duplicates,
    required this.onRetry,
    this.errorCode,
    super.key,
  });

  final DuplicateStatus status;
  final List<CaseDuplicate> duplicates;
  final VoidCallback onRetry;
  final String? errorCode;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final screen = context.screen;

    if (status == DuplicateStatus.idle) return const SizedBox.shrink();

    if (status == DuplicateStatus.checking) {
      return _BannerShell(
        color: AppColors.primary,
        child: Row(
          children: [
            SizedBox(
              width: screen.scale(16),
              height: screen.scale(16),
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: screen.scale(8)),
            Expanded(
              child: Text(
                strings.addCaseDuplicateChecking,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: screen.sp(12),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (status == DuplicateStatus.clear) {
      return _BannerShell(
        color: AppColors.primary,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.verified_outlined,
              size: screen.scale(18),
              color: AppColors.primary,
            ),
            SizedBox(width: screen.scale(8)),
            Expanded(
              child: Text(
                strings.addCaseDuplicateClear,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: screen.sp(12),
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (status == DuplicateStatus.failure) {
      return _BannerShell(
        color: AppColors.error,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: screen.scale(18),
              color: AppColors.error,
            ),
            SizedBox(width: screen.scale(8)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.addCaseError(errorCode ?? 'case_lookup_failed'),
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: screen.sp(12),
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: screen.scale(4)),
                  TextButton(
                    onPressed: onRetry,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      strings.addCaseDuplicateRetry,
                      style: TextStyle(
                        fontSize: screen.sp(11.5),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final cases = duplicates;
    return _BannerShell(
      color: AppColors.accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.content_copy_rounded,
                size: screen.scale(18),
                color: const Color(0xFF8A6D1F),
              ),
              SizedBox(width: screen.scale(8)),
              Expanded(
                child: Text(
                  strings.addCaseDuplicateFound(cases.length),
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: screen.sp(12),
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screen.scale(4)),
          Text(
            strings.addCaseDuplicateHint,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: screen.sp(11),
              height: 1.45,
            ),
          ),
          if (cases.isNotEmpty) ...[
            SizedBox(height: screen.scale(8)),
            Wrap(
              spacing: screen.scale(6),
              runSpacing: screen.scale(6),
              children: [
                for (final item in cases)
                  _DuplicateChip(duplicate: item),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DuplicateChip extends StatelessWidget {
  const _DuplicateChip({required this.duplicate});

  final CaseDuplicate duplicate;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final status = CaseStatus.values.firstWhere(
      (item) => item.backendValue == duplicate.status,
      orElse: () => CaseStatus.newCase,
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screen.scale(8),
        vertical: screen.scale(4),
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(screen.scale(8)),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.5)),
      ),
      child: Text(
        [
          if (duplicate.caseCode.isNotEmpty) duplicate.caseCode,
          status.label(context.strings.isArabic),
          if (duplicate.createdAt != null)
            formatDisplayDate(duplicate.createdAt),
        ].join(' · '),
        style: TextStyle(
          color: AppColors.text,
          fontSize: screen.sp(10.5),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _BannerShell extends StatelessWidget {
  const _BannerShell({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screen.scale(11)),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(screen.scale(12)),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: child,
    );
  }
}
