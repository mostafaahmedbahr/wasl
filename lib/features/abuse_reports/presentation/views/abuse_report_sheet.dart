import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/abuse_reports_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_selectable_chip.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';
import 'package:wasl/features/abuse_reports/data/repos/abuse_reports_repository.dart';
import 'package:wasl/features/abuse_reports/presentation/view_model/cubit/abuse_report_form_cubit.dart';
import 'package:wasl/features/abuse_reports/presentation/view_model/states/abuse_report_form_state.dart';

/// Opens the donor's report sheet for the published case [caseId] of the
/// charity [orgId] (REP-1). Shows a toast once the report is sent.
Future<void> showAbuseReportSheet(
  BuildContext context, {
  required String caseId,
  required String orgId,
  required String reporterName,
  AbuseReportsRepository? repository,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => BlocProvider(
      create: (_) => AbuseReportFormCubit(
        repository ?? sl<AbuseReportsRepository>(),
        caseId: caseId,
        orgId: orgId,
        reporterName: reporterName,
      )..load(),
      child: const _AbuseReportSheet(),
    ),
  );
  if ((sent ?? false) && context.mounted) {
    AppToast.show(context, message: context.stringsNow.reportSent);
  }
}

class _AbuseReportSheet extends StatefulWidget {
  const _AbuseReportSheet();

  @override
  State<_AbuseReportSheet> createState() => _AbuseReportSheetState();
}

/// Stateful only to own the details controller and the form key.
class _AbuseReportSheetState extends State<_AbuseReportSheet> {
  final TextEditingController _details = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState?.validate() ?? false) {
      context.read<AbuseReportFormCubit>().submit(_details.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final titleStyle = TextStyle(
      color: AppColors.text,
      fontSize: 13.sp,
      fontWeight: FontWeight.w700,
    );

    return BlocConsumer<AbuseReportFormCubit, AbuseReportFormState>(
      listenWhen: (previous, current) =>
          previous.submitted == null && current.submitted != null,
      listener: (context, state) => Navigator.of(context).pop(true),
      builder: (context, state) {
        final cubit = context.read<AbuseReportFormCubit>();
        final existing = state.existingForTarget;

        return Padding(
          padding: EdgeInsets.fromLTRB(
            18.r,
            0,
            18.r,
            18.r + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.reportSheetTitle,
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 6.r),
                  Text(
                    strings.reportSheetBody,
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 12.5.sp,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 14.r),
                  Text(strings.reportAbout, style: titleStyle),
                  SizedBox(height: 8.r),
                  Wrap(
                    spacing: 8.r,
                    runSpacing: 8.r,
                    children: [
                      for (final target in AbuseReportTarget.values)
                        AppSelectableChip(
                          key: ValueKey('report-target-${target.name}'),
                          tone: AppInputTone.light,
                          label: strings.reportTargetLabel(target),
                          selected: state.target == target,
                          onTap: () => cubit.selectTarget(target),
                        ),
                    ],
                  ),
                  SizedBox(height: 16.r),
                  if (state.isLoading)
                    const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  else if (existing != null)
                    _Notice(
                      key: const ValueKey('report-already-sent'),
                      text: strings.reportAlreadySent(existing.status),
                    )
                  else ...[
                    Text(strings.reportReason, style: titleStyle),
                    SizedBox(height: 8.r),
                    // A list, not chips: the longer reasons must wrap.
                    for (final reason in AbuseReportReason.values)
                      _ReasonTile(
                        key: ValueKey('report-reason-${reason.name}'),
                        label: strings.reportReasonLabel(reason),
                        selected: state.reason == reason,
                        onTap: () => cubit.selectReason(reason),
                      ),
                    SizedBox(height: 14.r),
                    AppTextField(
                      key: const ValueKey('report-details'),
                      tone: AppInputTone.light,
                      controller: _details,
                      label: strings.reportDetails,
                      hint: strings.reportDetailsHint(state.detailsRequired),
                      prefixIcon: Icons.edit_note_rounded,
                      maxLines: 5,
                      minLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (value) {
                        final reason = state.reason;
                        if (reason == null) return null;
                        return AbuseReport.detailsError(reason, value ?? '') ==
                                null
                            ? null
                            : strings.reportError('invalid_details');
                      },
                    ),
                    if (state.errorCode != null) ...[
                      SizedBox(height: 10.r),
                      Text(
                        strings.reportError(state.errorCode),
                        style: TextStyle(
                          color: AppColors.error,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                    SizedBox(height: 16.r),
                    FilledButton.icon(
                      key: const ValueKey('report-submit'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.error,
                        padding: EdgeInsets.symmetric(vertical: 12.r),
                      ),
                      onPressed: state.reason == null || state.isSubmitting
                          ? null
                          : _submit,
                      icon: state.isSubmitting
                          ? SizedBox.square(
                              dimension: 18.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.onAccent,
                              ),
                            )
                          : const Icon(Icons.flag_rounded),
                      label: Text(strings.reportSend),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.r, horizontal: 4.r),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 20.r,
                color: selected ? AppColors.error : AppColors.muted,
              ),
              SizedBox(width: 10.r),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 13.sp,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.warning,
            size: 18.r,
          ),
          SizedBox(width: 8.r),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.text, fontSize: 12.5.sp),
            ),
          ),
        ],
      ),
    );
  }
}
