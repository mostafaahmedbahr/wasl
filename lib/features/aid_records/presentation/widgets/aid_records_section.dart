import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/role_permissions.dart';
import 'package:wasl/core/auth/data/services/org_access.dart';
import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/case_manage_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/features/aid_records/data/repos/aid_records_repository.dart';
import 'package:wasl/features/aid_records/presentation/view_model/cubit/aid_records_cubit.dart';
import 'package:wasl/features/aid_records/presentation/view_model/states/aid_records_state.dart';
import 'package:wasl/features/aid_records/presentation/views/aid_record_form_view.dart';
import 'package:wasl/features/aid_records/presentation/widgets/aid_record_tile.dart';

/// «سجل المساعدات» on the owning charity's case details (AID-7): the list,
/// the total delivered, and recording or correcting a delivery.
class AidRecordsSection extends StatelessWidget {
  const AidRecordsSection({
    required this.householdCase,
    required this.onOpenProof,
    this.repository,
    this.picker,
    super.key,
  });

  final HouseholdCase householdCase;

  /// Opens a proof photo full screen.
  final void Function(String title, String url) onOpenProof;

  /// Optional injection for tests; the app resolves from `sl`.
  final AidRecordsRepository? repository;
  final AidProofPicker? picker;

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? sl<AidRecordsRepository>();
    return BlocProvider(
      create: (_) => AidRecordsCubit(repo, householdCase)..load(),
      child: _Section(
        repository: repo,
        picker: picker,
        onOpenProof: onOpenProof,
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.repository,
    required this.picker,
    required this.onOpenProof,
  });

  final AidRecordsRepository repository;
  final AidProofPicker? picker;
  final void Function(String title, String url) onOpenProof;

  Future<void> _open(BuildContext context, {AidRecord? correcting}) async {
    final cubit = context.read<AidRecordsCubit>();
    final saved = await Navigator.of(context).push(
      AidRecordFormView.route(
        cubit.householdCase,
        correcting: correcting,
        repository: repository,
        picker: picker,
      ),
    );
    if (saved ?? false) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    // Recording aid needs the "disburse" role (docs v1.9).
    final canAdd =
        OrgAccess.can(CasePermission.disburse) &&
        !context.read<AidRecordsCubit>().householdCase.status.isFinal;
    return BlocBuilder<AidRecordsCubit, AidRecordsState>(
      builder: (context, state) {
        final history = state.history;
        return Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.volunteer_activism_rounded,
                    color: AppColors.primary,
                    size: 20.r,
                  ),
                  SizedBox(width: 8.r),
                  Expanded(
                    child: Text(
                      strings.aidTitle,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (canAdd)
                    FilledButton.tonalIcon(
                      key: const ValueKey('aid-add'),
                      // The theme makes filled buttons full width; in a Row
                      // that is an unbounded width.
                      style: FilledButton.styleFrom(minimumSize: Size(0, 40.r)),
                      onPressed: () => _open(context),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(strings.aidAdd),
                    ),
                ],
              ),
              SizedBox(height: 8.r),
              if (state.isLoading && history.isEmpty)
                Padding(
                  padding: EdgeInsets.all(12.r),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (state.errorCode != null && history.isEmpty)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.caseManageError(state.errorCode),
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12.5.sp,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: context.read<AidRecordsCubit>().load,
                      child: Text(strings.retry),
                    ),
                  ],
                )
              else if (history.isEmpty)
                Text(
                  strings.aidEmpty,
                  style: TextStyle(color: AppColors.muted, fontSize: 12.5.sp),
                )
              else ...[
                if (history.totalValue > 0)
                  Padding(
                    padding: EdgeInsets.only(bottom: 6.r),
                    child: Text(
                      strings.aidTotal(formatMoney(history.totalValue)),
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                for (final record in history.records)
                  AidRecordTile(
                    record: record,
                    corrected: history.isCorrected(record),
                    onCorrect: canAdd && !history.isCorrected(record)
                        ? () => _open(context, correcting: record)
                        : null,
                    onOpenProof: record.proofUrl == null
                        ? null
                        : () => onOpenProof(strings.aidProof, record.proofUrl!),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}
