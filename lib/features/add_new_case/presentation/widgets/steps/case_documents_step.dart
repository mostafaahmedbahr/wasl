import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_form_card.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_image_field.dart';

/// Stage 6: the national ID images (required) and the optional supporting
/// documents, laid out two per row on every screen size.
class CaseDocumentsStep extends StatelessWidget {
  const CaseDocumentsStep({
    required this.form,
    required this.onPickImage,
    required this.onRemoveImage,
    super.key,
  });

  final AddCaseFormData form;
  final ValueChanged<CaseImageSlot> onPickImage;
  final ValueChanged<CaseImageSlot> onRemoveImage;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    Widget tile(CaseImageSlot slot, String label, {bool required = false}) {
      return CaseImageFormField(
        label: label,
        file: form.imageFor(slot),
        required: required,
        aspectRatio: 1.1,
        onPick: () => onPickImage(slot),
        onRemove: () => onRemoveImage(slot),
        validator: required
            ? (value) => value == null ? strings.addCaseImageRequired : null
            : null,
      );
    }

    return CaseFormCard(
      title: strings.addCaseDocumentsTitle,
      subtitle: strings.addCaseDocumentsSubtitle,
      icon: Icons.folder_copy_outlined,
      children: [
        CaseSubsectionTitle(strings.addCaseIdCardSection),
        _TwoPerRow(
          first: tile(
            CaseImageSlot.idFront,
            strings.addCaseIdFront,
            required: true,
          ),
          second: tile(
            CaseImageSlot.idBack,
            strings.addCaseIdBack,
            required: true,
          ),
        ),
        CaseSubsectionTitle(strings.addCaseOtherDocumentsSection),
        _TwoPerRow(
          first: tile(
            CaseImageSlot.medicalDocument,
            strings.addCaseMedicalDocument,
          ),
          second: tile(
            CaseImageSlot.socialResearch,
            strings.addCaseSocialResearch,
          ),
        ),
      ],
    );
  }
}

class _TwoPerRow extends StatelessWidget {
  const _TwoPerRow({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        SizedBox(width: 10.r),
        Expanded(child: second),
      ],
    );
  }
}
