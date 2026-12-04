import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/case_manage_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_image_source_sheet.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/inputs/app_date_field.dart';
import 'package:wasl/core/widgets/inputs/app_dropdown_field.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/aid_records/data/repos/aid_records_repository.dart';
import 'package:wasl/features/aid_records/presentation/view_model/cubit/aid_record_form_cubit.dart';
import 'package:wasl/features/aid_records/presentation/view_model/states/aid_record_form_state.dart';

/// Picks the proof photo; injectable for tests.
typedef AidProofPicker = Future<XFile?> Function(ImageSource source);

/// Records aid delivered to a case, or corrects [correcting] (AID-7).
/// Pops `true` once saved.
class AidRecordFormView extends StatelessWidget {
  const AidRecordFormView({
    required this.householdCase,
    this.correcting,
    this.repository,
    this.picker,
    super.key,
  });

  final HouseholdCase householdCase;
  final AidRecord? correcting;

  /// Optional injection for tests; the app resolves from `sl`.
  final AidRecordsRepository? repository;
  final AidProofPicker? picker;

  static Route<bool> route(
    HouseholdCase householdCase, {
    AidRecord? correcting,
    AidRecordsRepository? repository,
    AidProofPicker? picker,
  }) => MaterialPageRoute<bool>(
    builder: (_) => AidRecordFormView(
      householdCase: householdCase,
      correcting: correcting,
      repository: repository,
      picker: picker,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AidRecordFormCubit(
        repository ?? sl<AidRecordsRepository>(),
        householdCase,
        correcting: correcting,
      ),
      child: _AidRecordFormScreen(
        correcting: correcting,
        picker:
            picker ??
            (source) => ImagePicker().pickImage(
              source: source,
              imageQuality: 85,
              maxWidth: 2000,
            ),
      ),
    );
  }
}

class _AidRecordFormScreen extends StatefulWidget {
  const _AidRecordFormScreen({required this.correcting, required this.picker});

  final AidRecord? correcting;
  final AidProofPicker picker;

  @override
  State<_AidRecordFormScreen> createState() => _AidRecordFormScreenState();
}

/// Stateful only to own the text controllers and the form key.
class _AidRecordFormScreenState extends State<_AidRecordFormScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _value;
  late final TextEditingController _quantity;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final old = widget.correcting;
    _value = TextEditingController(text: _plain(old?.value));
    _quantity = TextEditingController(text: _plain(old?.quantity));
    _notes = TextEditingController(text: old?.notes ?? '');
  }

  static String _plain(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble() ? '${value.toInt()}' : '$value';
  }

  @override
  void dispose() {
    _value.dispose();
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  static double? _number(String text) => double.tryParse(text.trim());

  Future<void> _pick() async {
    final cubit = context.read<AidRecordFormCubit>();
    final choice = await showAppImageSourceSheet(context);
    final source = choice?.source;
    if (source == null || !mounted || !cubit.startPicking()) return;
    try {
      await cubit.setProof(await widget.picker(source));
    } catch (_) {
      cubit.pickFailed();
    }
  }

  void _save() {
    if (!(_form.currentState?.validate() ?? false)) return;
    context.read<AidRecordFormCubit>().save(
      value: _number(_value.text),
      quantity: _number(_quantity.text),
      notes: _notes.text,
    );
  }

  void _onResult(BuildContext context, AidRecordFormState state) {
    final strings = context.stringsNow;
    if (state.saved) {
      AppToast.show(context, message: strings.aidSavedToast);
      Navigator.of(context).pop(true);
      return;
    }
    AppToast.error(
      context,
      message: state.errorCode == 'image_pick_failed'
          ? strings.aidImagePickFailed
          : strings.caseManageError(state.errorCode),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final cubit = context.read<AidRecordFormCubit>();

    String? positive(String? text) {
      final raw = (text ?? '').trim();
      if (raw.isEmpty) return null;
      final number = double.tryParse(raw);
      return number == null || number <= 0 ? strings.aidNumberInvalid : null;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          widget.correcting == null
              ? strings.aidFormTitle
              : strings.aidFormCorrectTitle,
        ),
      ),
      body: BlocConsumer<AidRecordFormCubit, AidRecordFormState>(
        listenWhen: (previous, current) => previous.serial != current.serial,
        listener: _onResult,
        builder: (context, state) => Form(
          key: _form,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.r, 4.r, 16.r, 32.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.correcting != null) ...[
                  _Hint(text: strings.aidFormCorrectHint),
                  SizedBox(height: 14.r),
                ],
                AppDropdownField<NeedType>(
                  tone: AppInputTone.light,
                  initialValue: state.type,
                  label: strings.aidFieldType,
                  prefixIcon: Icons.category_rounded,
                  items: [
                    for (final type in NeedType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Text(type.label(isArabic)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) cubit.setType(value);
                  },
                ),
                SizedBox(height: 12.r),
                AppTextField(
                  key: const ValueKey('aid-value'),
                  tone: AppInputTone.light,
                  controller: _value,
                  label: strings.aidFieldValue,
                  prefixIcon: Icons.payments_rounded,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  ltr: true,
                  validator: (v) {
                    final error = positive(v);
                    if (error != null) return error;
                    final none =
                        (v ?? '').trim().isEmpty &&
                        _quantity.text.trim().isEmpty;
                    return none ? strings.aidValueOrQuantity : null;
                  },
                ),
                SizedBox(height: 12.r),
                AppTextField(
                  key: const ValueKey('aid-quantity'),
                  tone: AppInputTone.light,
                  controller: _quantity,
                  label: strings.aidFieldQuantity,
                  prefixIcon: Icons.inventory_2_outlined,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  ltr: true,
                  validator: positive,
                ),
                SizedBox(height: 12.r),
                AppDateField(
                  tone: AppInputTone.light,
                  label: strings.aidFieldDate,
                  value: state.date,
                  lastDate: DateTime.now(),
                  onChanged: cubit.setDate,
                  validator: (v) => v == null ? strings.aidDateRequired : null,
                ),
                SizedBox(height: 12.r),
                AppDropdownField<DeliveryMethod>(
                  tone: AppInputTone.light,
                  initialValue: state.deliveryMethod,
                  label: strings.aidFieldMethod,
                  prefixIcon: Icons.local_shipping_outlined,
                  items: [
                    for (final method in DeliveryMethod.values)
                      DropdownMenuItem(
                        value: method,
                        child: Text(method.label(isArabic)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) cubit.setMethod(value);
                  },
                ),
                SizedBox(height: 12.r),
                AppTextField(
                  key: const ValueKey('aid-notes'),
                  tone: AppInputTone.light,
                  controller: _notes,
                  label: strings.aidFieldNotes,
                  prefixIcon: Icons.edit_note_rounded,
                  maxLines: 3,
                  validator: (v) => (v ?? '').trim().length > 500
                      ? strings.caseStatusReasonInvalid(0, 500)
                      : null,
                ),
                SizedBox(height: 12.r),
                _ProofBox(
                  state: state,
                  onPick: state.isSaving ? null : _pick,
                  onRemove: state.isSaving ? null : cubit.removeProof,
                ),
                SizedBox(height: 20.r),
                FilledButton.icon(
                  key: const ValueKey('aid-save'),
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 14.r),
                  ),
                  onPressed: state.isSaving ? null : _save,
                  icon: state.isSaving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(strings.aidSave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProofBox extends StatelessWidget {
  const _ProofBox({
    required this.state,
    required this.onPick,
    required this.onRemove,
  });

  final AidRecordFormState state;
  final VoidCallback? onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final bytes = state.proofBytes;
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.aidFieldProof,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (bytes != null) ...[
            SizedBox(height: 8.r),
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Image.memory(
                bytes,
                height: 160.r,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => SizedBox(
                  height: 60.r,
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            ),
          ],
          SizedBox(height: 8.r),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('aid-proof'),
                  onPressed: state.isPicking ? null : onPick,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(strings.aidPickProof),
                ),
              ),
              if (bytes != null) ...[
                SizedBox(width: 8.r),
                TextButton(
                  onPressed: onRemove,
                  child: Text(strings.aidRemoveProof),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        text,
        style: TextStyle(color: AppColors.text, fontSize: 12.5.sp, height: 1.5),
      ),
    );
  }
}
