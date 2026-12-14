import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/add_case_state.dart';

import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/core/lang/edit_requests_strings.dart';

/// Inline duplicate lookup feedback shown under the national-ID field.
class CaseDuplicateBanner extends StatelessWidget {
  const CaseDuplicateBanner({
    required this.status,
    required this.duplicates,
    required this.onRetry,
    this.errorCode,
    this.onRequestEdit,
    super.key,
  });

  /// Opens the edit-request form for a household of another charity.
  final ValueChanged<CaseDuplicate>? onRequestEdit;

  final DuplicateStatus status;
  final List<CaseDuplicate> duplicates;
  final VoidCallback onRetry;
  final String? errorCode;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    if (status == DuplicateStatus.idle) return const SizedBox.shrink();

    if (status == DuplicateStatus.checking) {
      return _BannerShell(
        color: AppColors.primary,
        child: Row(
          children: [
            SizedBox(
              width: 16.r,
              height: 16.r,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: 8.r),
            Expanded(
              child: Text(
                strings.addCaseDuplicateChecking,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 12.sp,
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
            Icon(Icons.verified_outlined, size: 18.r, color: AppColors.primary),
            SizedBox(width: 8.r),
            Expanded(
              child: Text(
                strings.addCaseDuplicateClear,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 12.sp,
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
              size: 18.r,
              color: AppColors.error,
            ),
            SizedBox(width: 8.r),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.addCaseError(errorCode ?? 'case_lookup_failed'),
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 12.sp,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: 4.r),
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
                        fontSize: 11.5.sp,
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

    final cases = [
      for (final item in duplicates)
        if (!item.ownedByOtherOrg) item,
    ];
    final otherOrg = [
      for (final item in duplicates)
        if (item.ownedByOtherOrg) item,
    ];
    if (cases.isEmpty) return _OtherOrgBlock(otherOrg, onRequestEdit);
    final own = _BannerShell(
      color: AppColors.accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.content_copy_rounded,
                size: 18.r,
                color: const Color(0xFF8A6D1F),
              ),
              SizedBox(width: 8.r),
              Expanded(
                child: Text(
                  strings.addCaseDuplicateFound(cases.length),
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 12.sp,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.r),
          Text(
            strings.addCaseDuplicateHint,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11.sp,
              height: 1.45,
            ),
          ),
          if (cases.isNotEmpty) ...[
            SizedBox(height: 8.r),
            Wrap(
              spacing: 6.r,
              runSpacing: 6.r,
              children: [
                for (final item in cases) _DuplicateChip(duplicate: item),
              ],
            ),
          ],
        ],
      ),
    );
    if (otherOrg.isEmpty) return own;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        own,
        SizedBox(height: 8.r),
        _OtherOrgBlock(otherOrg, onRequestEdit),
      ],
    );
  }
}

/// MATCH-4: another charity holds this family. Its file is not readable,
/// so only the file code shows, with a way to ask the owner for an edit.
class _OtherOrgBlock extends StatelessWidget {
  const _OtherOrgBlock(this.matches, this.onRequestEdit);

  final List<CaseDuplicate> matches;
  final ValueChanged<CaseDuplicate>? onRequestEdit;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return _BannerShell(
      color: AppColors.warning,
      child: Column(
        key: const ValueKey('case-duplicate-other-org'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.apartment_rounded,
                size: 18.r,
                color: AppColors.warning,
              ),
              SizedBox(width: 8.r),
              Expanded(
                child: Text(
                  strings.addCaseOtherOrgFound,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 12.sp,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.r),
          Text(
            strings.addCaseOtherOrgHint,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11.sp,
              height: 1.45,
            ),
          ),
          for (final match in matches) ...[
            SizedBox(height: 8.r),
            Row(
              children: [
                Expanded(
                  child: Text(
                    match.caseCode,
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onRequestEdit != null)
                  OutlinedButton.icon(
                    key: ValueKey('case-request-edit-${match.id}'),
                    onPressed: () => onRequestEdit!(match),
                    icon: Icon(Icons.edit_note_rounded, size: 18.r),
                    label: Text(strings.addCaseRequestEdit),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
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
    final status = CaseStatus.values.firstWhere(
      (item) => item.backendValue == duplicate.status,
      orElse: () => CaseStatus.newCase,
    );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 4.r),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8.r),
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
          fontSize: 10.5.sp,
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
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(11.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: child,
    );
  }
}
