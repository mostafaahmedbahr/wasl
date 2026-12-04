import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/presentation/widgets/case_avatar.dart';
import 'package:wasl/core/cases/presentation/widgets/case_status_badge.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/services/phone_dialer.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/case_details/presentation/widgets/case_details_format.dart';

/// Branded top of the details screen: back and refresh, an initials avatar,
/// the head of household with the case code and status, three key figures
/// and a call button. [householdCase] is `null` while nothing is loaded yet.
class CaseDetailsHeader extends StatelessWidget {
  const CaseDetailsHeader({
    required this.householdCase,
    required this.onRefresh,
    this.isRefreshing = false,
    super.key,
  });

  final HouseholdCase? householdCase;
  final VoidCallback? onRefresh;
  final bool isRefreshing;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final item = householdCase;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColors.splashTop,
            AppColors.splashMiddle,
            AppColors.primary,
          ],
          stops: [0, 0.45, 1],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32.r)),
      ),
      child: Stack(
        children: [
          // Soft gold glow behind the avatar.
          PositionedDirectional(
            top: -60.r,
            end: -40.r,
            child: Container(
              width: 200.r,
              height: 200.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accent.withValues(alpha: 0.22),
                    AppColors.accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(8.r, 4.r, 8.r, 20.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const BackButton(color: AppColors.onSplash),
                      Expanded(
                        child: Text(
                          strings.caseDetailsTitle,
                          style: TextStyle(
                            color: AppColors.onSplashMuted,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (isRefreshing)
                        Padding(
                          padding: EdgeInsets.all(12.r),
                          child: const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.onSplash,
                            ),
                          ),
                        )
                      else
                        IconButton(
                          onPressed: onRefresh,
                          tooltip: strings.refresh,
                          color: AppColors.onSplash,
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                    ],
                  ),
                  if (item != null)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.r),
                      child: _Identity(item: item),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.item});

  final HouseholdCase item;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final balance = item.assessment.monthlyBalance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CaseAvatar(
              name: item.headFullName,
              color: AppColors.onSplash,
              size: 60,
              onDark: true,
            ),
            SizedBox(width: 14.r),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.headFullName,
                    style: TextStyle(
                      color: AppColors.onSplash,
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 8.r),
                  Wrap(
                    spacing: 8.r,
                    runSpacing: 6.r,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _CodeChip(code: item.caseCode),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: CaseStatusBadge(status: item.status),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 18.r),
        Row(
          children: [
            _Figure(
              icon: Icons.groups_2_rounded,
              value: '${item.family.size}',
              label: strings.caseDetailsFamilyMembers,
            ),
            SizedBox(width: 8.r),
            _Figure(
              icon: Icons.volunteer_activism_rounded,
              value: '${item.needs.length}',
              label: strings.caseDetailsNeedsShort,
            ),
            SizedBox(width: 8.r),
            _Figure(
              icon: balance < 0
                  ? Icons.trending_down_rounded
                  : Icons.trending_up_rounded,
              value: formatCaseAmount(balance, strings, withCurrency: false),
              label: strings.caseDetailsBalance,
              valueColor: balance < 0
                  ? AppColors.onSplashError
                  : AppColors.secondary,
            ),
          ],
        ),
        if (item.primaryPhone.trim().isNotEmpty) ...[
          SizedBox(height: 14.r),
          _CallButton(phone: item.primaryPhone.trim()),
        ],
      ],
    );
  }
}

/// The case code; tap to copy.
class _CodeChip extends StatelessWidget {
  const _CodeChip({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accent.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: code));
          if (!context.mounted) return;
          AppToast.show(
            context,
            message: context.stringsNow.caseDetailsCodeCopied,
          );
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 4.r),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                code,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: AppColors.accent,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              SizedBox(width: 4.r),
              Icon(Icons.copy_rounded, size: 12.r, color: AppColors.accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.icon,
    required this.value,
    required this.label,
    this.valueColor = AppColors.onSplash,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.r, horizontal: 8.r),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16.r, color: AppColors.accent),
            SizedBox(height: 4.r),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ),
            SizedBox(height: 2.r),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.onSplashMuted,
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({required this.phone});

  final String phone;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return FilledButton.icon(
      onPressed: () async {
        final opened = await sl<PhoneDialer>().dial(phone);
        if (opened || !context.mounted) return;
        AppToast.error(
          context,
          message: context.stringsNow.caseDetailsCallFailed,
        );
      },
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        minimumSize: Size.fromHeight(44.r),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
      ),
      icon: const Icon(Icons.call_rounded),
      label: Text(
        strings.caseDetailsCallHead,
        style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w800),
      ),
    );
  }
}
