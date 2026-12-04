import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/case_manage_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/utils/money_format.dart';

/// One delivery in a case's aid record. A [corrected] record is struck
/// through; a correction says so.
class AidRecordTile extends StatelessWidget {
  const AidRecordTile({
    required this.record,
    required this.corrected,
    this.onCorrect,
    this.onOpenProof,
    super.key,
  });

  final AidRecord record;
  final bool corrected;
  final VoidCallback? onCorrect;
  final VoidCallback? onOpenProof;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final amount = [
      if (record.value != null)
        '${formatMoney(record.value!)} ${isArabic ? 'جنيه' : 'EGP'}',
      if (record.quantity != null)
        '${strings.aidFieldQuantity}: ${formatMoney(record.quantity!)}',
    ].join(' · ');
    final lineStyle = TextStyle(
      color: corrected ? AppColors.muted : AppColors.text,
      decoration: corrected ? TextDecoration.lineThrough : null,
    );

    return Container(
      key: ValueKey('aid-${record.id}'),
      margin: EdgeInsets.only(top: 8.r),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  record.type.label(isArabic),
                  style: lineStyle.copyWith(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (corrected)
                _Tag(text: strings.aidCorrected, color: AppColors.muted)
              else if (record.isCorrection)
                _Tag(text: strings.aidCorrection, color: AppColors.warning),
            ],
          ),
          SizedBox(height: 4.r),
          if (amount.isNotEmpty)
            Text(amount, style: lineStyle.copyWith(fontSize: 13.sp)),
          Text(
            '${formatDisplayDate(record.date)} · ${record.deliveryMethod.label(isArabic)}',
            style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
          ),
          if ((record.notes ?? '').isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: 4.r),
              child: Text(
                record.notes!,
                style: TextStyle(color: AppColors.text, fontSize: 12.5.sp),
              ),
            ),
          if (record.deliveredByName.isNotEmpty)
            Text(
              strings.aidBy(record.deliveredByName),
              style: TextStyle(color: AppColors.muted, fontSize: 11.5.sp),
            ),
          if (onOpenProof != null || onCorrect != null)
            Row(
              children: [
                if (onOpenProof != null)
                  TextButton.icon(
                    onPressed: onOpenProof,
                    icon: const Icon(Icons.image_outlined, size: 18),
                    label: Text(strings.aidProof),
                  ),
                const Spacer(),
                if (onCorrect != null)
                  TextButton.icon(
                    key: ValueKey('aid-correct-${record.id}'),
                    onPressed: onCorrect,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(strings.aidCorrect),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 3.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
