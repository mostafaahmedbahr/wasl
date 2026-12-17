import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/abuse_reports_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/abuse_reports/data/models/abuse_report.dart';

/// Asks for the decision note (REP-5); resolves to the trimmed note, or
/// `null` when dismissed.
Future<String?> askAbuseReportNote(
  BuildContext context,
  AbuseReportStatus decision,
) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _NoteSheet(decision: decision),
  );
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.decision});

  final AbuseReportStatus decision;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

/// Stateful only to own the text controller and the form key.
class _NoteSheetState extends State<_NoteSheet> {
  final TextEditingController _note = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_note.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final resolve = widget.decision == AbuseReportStatus.resolved;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18.r,
        0,
        18.r,
        18.r + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.reportDecisionTitle(widget.decision),
              style: TextStyle(
                color: AppColors.text,
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 6.r),
            Text(
              strings.reportDecisionBody,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12.5.sp,
                height: 1.5,
              ),
            ),
            SizedBox(height: 14.r),
            AppTextField(
              key: const ValueKey('report-decision-note'),
              tone: AppInputTone.light,
              controller: _note,
              label: strings.reportDecisionHint,
              prefixIcon: Icons.edit_note_rounded,
              maxLines: 4,
              minLines: 2,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => AbuseReport.isValidNote(value ?? '')
                  ? null
                  : strings.reportNoteLength(
                      AbuseReport.noteMin,
                      AbuseReport.noteMax,
                    ),
            ),
            SizedBox(height: 16.r),
            FilledButton(
              key: const ValueKey('report-decision-submit'),
              style: FilledButton.styleFrom(
                backgroundColor: resolve ? AppColors.primary : AppColors.muted,
                padding: EdgeInsets.symmetric(vertical: 12.r),
              ),
              onPressed: _submit,
              child: Text(
                resolve ? strings.reportResolve : strings.reportDismiss,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
