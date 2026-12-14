import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/edit_requests_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';

/// Asks for the decision note. Required for reject and clarification,
/// optional for approve. Resolves to the trimmed note, or `null` when
/// dismissed.
Future<String?> askEditDecisionNote(
  BuildContext context,
  EditRequestStatus status,
) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _DecisionSheet(status: status),
  );
}

class _DecisionSheet extends StatefulWidget {
  const _DecisionSheet({required this.status});

  final EditRequestStatus status;

  @override
  State<_DecisionSheet> createState() => _DecisionSheetState();
}

/// Stateful only to own the text controller and the form key.
class _DecisionSheetState extends State<_DecisionSheet> {
  final TextEditingController _note = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  bool get _optional => widget.status == EditRequestStatus.approved;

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
              _optional
                  ? strings.editRequestApproveTitle
                  : strings.editRequestDecisionTitle(
                      widget.status == EditRequestStatus.rejected,
                    ),
              style: TextStyle(
                color: AppColors.text,
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 6.r),
            Text(
              _optional
                  ? strings.editRequestApproveHint
                  : strings.editRequestDecisionBody,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12.5.sp,
                height: 1.5,
              ),
            ),
            SizedBox(height: 14.r),
            AppTextField(
              key: const ValueKey('edit-request-decision-note'),
              tone: AppInputTone.light,
              controller: _note,
              label: _optional
                  ? strings.editRequestApproveNoteHint
                  : strings.editRequestDecisionHint,
              prefixIcon: Icons.edit_note_rounded,
              maxLines: 4,
              minLines: 2,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                final length = (value ?? '').trim().length;
                final min = _optional ? 0 : EditRequest.decisionNoteMin;
                return length < min || length > EditRequest.decisionNoteMax
                    ? strings.editRequestNoteLength(
                        EditRequest.decisionNoteMin,
                        EditRequest.decisionNoteMax,
                      )
                    : null;
              },
            ),
            SizedBox(height: 16.r),
            FilledButton(
              key: const ValueKey('edit-request-decision-submit'),
              onPressed: _submit,
              child: Text(strings.editRequestSend),
            ),
          ],
        ),
      ),
    );
  }
}
