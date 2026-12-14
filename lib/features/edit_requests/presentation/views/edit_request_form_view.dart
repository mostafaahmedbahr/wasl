import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/edit_requests_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/edit_requests/presentation/view_model/cubit/edit_request_form_cubit.dart';
import 'package:wasl/features/edit_requests/presentation/view_model/states/edit_request_form_state.dart';

/// Asks the owning charity to correct a household it holds (OWN-1/2).
/// Pops `true` once the request is sent.
class EditRequestFormView extends StatelessWidget {
  const EditRequestFormView({
    required this.draft,
    this.parent,
    this.repository,
    super.key,
  });

  final EditRequestDraft draft;

  /// The request the owner asked to clarify, when this is a new version.
  final EditRequest? parent;
  final EditRequestsRepository? repository;

  static Route<bool> route(
    EditRequestDraft draft, {
    EditRequest? parent,
    EditRequestsRepository? repository,
  }) => MaterialPageRoute<bool>(
    builder: (_) => EditRequestFormView(
      draft: draft,
      parent: parent,
      repository: repository,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EditRequestFormCubit(
        repository ?? sl<EditRequestsRepository>(),
        draft,
      ),
      child: _FormScreen(parent: parent, initial: draft),
    );
  }
}

class _FormScreen extends StatefulWidget {
  const _FormScreen({required this.parent, required this.initial});

  final EditRequest? parent;
  final EditRequestDraft initial;

  @override
  State<_FormScreen> createState() => _FormScreenState();
}

/// Stateful only to own the text controllers and the form key.
class _FormScreenState extends State<_FormScreen> {
  late final TextEditingController _note = TextEditingController(
    text: widget.initial.note,
  );
  late final TextEditingController _reason = TextEditingController(
    text: widget.initial.reason,
  );
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _note.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    context.read<EditRequestFormCubit>().submit(
      note: _note.text,
      reason: _reason.text,
    );
  }

  String? _length(String? value, int min, int max) {
    final length = (value ?? '').trim().length;
    return length < min || length > max
        ? context.stringsNow.editRequestNoteLength(min, max)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final parent = widget.parent;

    return BlocConsumer<EditRequestFormCubit, EditRequestFormState>(
      listener: (context, state) {
        if (state.status == EditRequestFormStatus.sent) {
          AppToast.show(context, message: strings.editRequestSent);
          Navigator.of(context).pop(true);
        } else if (state.status == EditRequestFormStatus.failure) {
          AppToast.error(
            context,
            message: strings.editRequestError(state.errorCode),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: Text(strings.editRequestFormTitle)),
          body: Form(
            key: _form,
            child: ListView(
              padding: EdgeInsets.all(16.r),
              children: [
                Text(
                  strings.editRequestFormIntro(widget.initial.caseCode),
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12.5.sp,
                    height: 1.5,
                  ),
                ),
                if (parent != null && parent.decisionNote.isNotEmpty) ...[
                  SizedBox(height: 12.r),
                  Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Text(
                      '${strings.editRequestFormParent}\n${parent.decisionNote}',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 12.5.sp,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: 16.r),
                AppTextField(
                  key: const ValueKey('edit-request-note'),
                  tone: AppInputTone.light,
                  controller: _note,
                  label: strings.editRequestNoteLabel,
                  hint: strings.editRequestFormNoteHint,
                  prefixIcon: Icons.edit_note_rounded,
                  maxLines: 6,
                  minLines: 3,
                  enabled: !state.isSending,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) =>
                      _length(value, EditRequest.noteMin, EditRequest.noteMax),
                ),
                SizedBox(height: 12.r),
                AppTextField(
                  key: const ValueKey('edit-request-reason'),
                  tone: AppInputTone.light,
                  controller: _reason,
                  label: strings.editRequestReasonLabel,
                  prefixIcon: Icons.help_outline_rounded,
                  maxLines: 3,
                  minLines: 1,
                  enabled: !state.isSending,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) => _length(
                    value,
                    EditRequest.reasonMin,
                    EditRequest.reasonMax,
                  ),
                ),
                SizedBox(height: 20.r),
                FilledButton.icon(
                  key: const ValueKey('edit-request-submit'),
                  onPressed: state.isSending ? null : _submit,
                  icon: state.isSending
                      ? SizedBox(
                          width: 16.r,
                          height: 16.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(strings.editRequestSend),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
