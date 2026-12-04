import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/public_cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/public_cases/data/models/public_case_item.dart';
import 'package:wasl/features/public_cases/presentation/widgets/funding_progress.dart';

/// A published case in the donor's list: type, title, place, charity and
/// the progress bar.
class PublicCaseCard extends StatelessWidget {
  const PublicCaseCard({required this.item, required this.onTap, super.key});

  final PublicCaseItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final publicCase = item.publicCase;
    final place = strings.location(publicCase.governorate, publicCase.area);
    final radius = BorderRadius.circular(18.r);

    return Material(
      color: AppColors.surface,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _Tag(text: publicCase.category.label(strings.isArabic)),
                  const Spacer(),
                  if (place.isNotEmpty)
                    Flexible(
                      child: Text(
                        place,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 11.5.sp,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 10.r),
              Text(
                publicCase.title,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4.r),
              Text(
                publicCase.story,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12.5.sp,
                  height: 1.45,
                ),
              ),
              SizedBox(height: 10.r),
              FundingProgress(item: item),
              if (publicCase.orgName.isNotEmpty) ...[
                SizedBox(height: 8.r),
                Row(
                  children: [
                    Icon(
                      Icons.apartment_rounded,
                      size: 15.r,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 5.r),
                    Expanded(
                      child: Text(
                        publicCase.orgName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 4.r),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.text,
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
