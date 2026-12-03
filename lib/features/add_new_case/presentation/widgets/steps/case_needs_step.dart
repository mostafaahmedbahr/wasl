import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/core/widgets/inputs/app_dropdown_field.dart';
import 'package:wasl/core/widgets/inputs/app_date_field.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/features/add_new_case/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/models/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_form_card.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_switch_field.dart';

/// Stage 5: one or more support needs plus previous-aid history.
class CaseNeedsStep extends StatelessWidget {
  const CaseNeedsStep({
    required this.form,
    required this.onFormChanged,
    super.key,
  });

  final AddCaseFormData form;
  final VoidCallback onFormChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return CaseFormCard(
      title: strings.addCaseNeedsTitle,
      subtitle: strings.addCaseNeedsSubtitle,
      icon: Icons.volunteer_activism_outlined,
      children: [
        for (var index = 0; index < form.needs.length; index++)
          _NeedCard(
            key: ObjectKey(form.needs[index]),
            index: index,
            need: form.needs[index],
            canRemove: form.needs.length > 1,
            onChanged: onFormChanged,
            onRemove: () {
              form.removeNeed(index);
              onFormChanged();
            },
          ),
        OutlinedButton.icon(
          onPressed: () {
            form.addNeed();
            onFormChanged();
          },
          style: OutlinedButton.styleFrom(
            minimumSize: Size.fromHeight(46.r),
            foregroundColor: AppColors.primary,
            side: BorderSide(color: AppColors.primary.withValues(alpha: 0.35)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13.r),
            ),
            textStyle: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          icon: Icon(Icons.add_rounded, size: 17.r),
          label: Text(strings.addCaseAddNeed),
        ),
        CaseSubsectionTitle(strings.addCasePreviousAidSection),
        CaseSwitchField(
          title: strings.addCaseReceivedAidBefore,
          value: form.receivedAidBefore,
          onChanged: (value) {
            form.receivedAidBefore = value;
            onFormChanged();
          },
        ),
        if (form.receivedAidBefore) ...[
          AppDateField(
            tone: AppInputTone.light,
            label: strings.addCaseLastAidDate,
            value: form.lastAidDate,
            hint: 'DD/MM/YYYY',
            clearable: true,
            clearTooltip: context.strings.addCaseRemove,
            lastDate: DateTime.now(),
            onChanged: (value) {
              form.lastAidDate = value;
              onFormChanged();
            },
          ),
          CaseResponsiveRow(
            first: AppTextField(
              tone: AppInputTone.light,
              controller: form.lastAidValue,
              label: strings.addCaseLastAidValue,
              prefixIcon: Icons.payments_outlined,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              ltr: true,
              validator: (value) {
                if ((value ?? '').trim().isEmpty) return null;
                final amount = parseAmount(value);
                if (amount == null || amount < 0) {
                  return strings.addCaseAmountInvalid;
                }
                return null;
              },
            ),
            second: AppTextField(
              tone: AppInputTone.light,
              controller: form.lastAidDescription,
              label: strings.addCaseLastAidDescription,
              prefixIcon: Icons.receipt_long_outlined,
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
        ],
      ],
    );
  }
}

class _NeedCard extends StatelessWidget {
  const _NeedCard({
    required this.index,
    required this.need,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final int index;
  final NeedInput need;
  final bool canRemove;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;

    return Container(
      margin: EdgeInsets.only(bottom: 10.r),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 24.r,
                height: 24.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(width: 8.r),
              Expanded(
                child: Text(
                  '${strings.addCaseNeedNumber} ${index + 1}',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (canRemove)
                IconButton(
                  onPressed: onRemove,
                  tooltip: strings.addCaseRemove,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18.r,
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.r),
          AppDropdownField<String>(
            tone: AppInputTone.light,
            syncWithValue: true,
            label: strings.addCaseNeedType,
            initialValue: need.typeId,
            prefixIcon: Icons.category_outlined,
            hint: strings.addCaseNeedType,
            items: [
              for (final type in RegistrationCatalog.aidTypes)
                DropdownMenuItem(
                  value: type.id,
                  child: Text(type.label(isArabic)),
                ),
            ],
            onChanged: (value) {
              need.typeId = value;
              onChanged();
            },
            validator: (value) =>
                value == null ? strings.addCaseNeedTypeRequired : null,
          ),
          SizedBox(height: 10.r),
          AppTextField(
            tone: AppInputTone.light,
            controller: need.description,
            label: strings.addCaseNeedDescription,
            hint: strings.addCaseNeedDescriptionHint,
            prefixIcon: Icons.description_outlined,
            maxLines: 2,
            minLines: 1,
            textCapitalization: TextCapitalization.sentences,
            validator: (value) {
              if ((value ?? '').trim().isEmpty) {
                return strings.addCaseNeedDescriptionRequired;
              }
              return null;
            },
          ),
          SizedBox(height: 10.r),
          CaseResponsiveRow(
            first: AppTextField(
              tone: AppInputTone.light,
              controller: need.quantity,
              label: strings.addCaseQuantity,
              prefixIcon: Icons.numbers_rounded,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              ltr: true,
              validator: (value) {
                final quantity = parseAmount(value);
                if (quantity == null) return strings.addCaseQuantityRequired;
                if (quantity <= 0) return strings.addCaseQuantityInvalid;
                return null;
              },
            ),
            second: AppDropdownField<NeedUnit>(
              tone: AppInputTone.light,
              syncWithValue: true,
              label: strings.addCaseUnit,
              initialValue: need.unit,
              prefixIcon: Icons.straighten_rounded,
              hint: strings.addCaseUnit,
              items: [
                for (final unit in NeedUnit.values)
                  DropdownMenuItem(
                    value: unit,
                    child: Text(unit.label(isArabic)),
                  ),
              ],
              onChanged: (value) {
                need.unit = value;
                onChanged();
              },
              validator: (value) =>
                  value == null ? strings.addCaseUnitRequired : null,
            ),
          ),
          SizedBox(height: 10.r),
          AppDropdownField<NeedPriority>(
            tone: AppInputTone.light,
            syncWithValue: true,
            label: strings.addCasePriority,
            initialValue: need.priority,
            prefixIcon: Icons.flag_outlined,
            hint: strings.addCasePriority,
            items: [
              for (final priority in NeedPriority.values)
                DropdownMenuItem(
                  value: priority,
                  child: Text(priority.label(isArabic)),
                ),
            ],
            onChanged: (value) {
              need.priority = value;
              onChanged();
            },
            validator: (value) =>
                value == null ? strings.addCasePriorityRequired : null,
          ),
        ],
      ),
    );
  }
}
