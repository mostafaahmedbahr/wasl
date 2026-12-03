import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/data/case_validators.dart';
import 'package:wasl/features/add_new_case/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/models/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_date_field.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_dropdown_field.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_form_card.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_switch_field.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_text_field.dart';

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
    final screen = context.screen;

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
            minimumSize: Size.fromHeight(screen.scale(46)),
            foregroundColor: AppColors.primary,
            side: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.35),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screen.scale(13)),
            ),
            textStyle: TextStyle(
              fontSize: screen.sp(12.5),
              fontWeight: FontWeight.w700,
            ),
          ),
          icon: Icon(Icons.add_rounded, size: screen.scale(17)),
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
          CaseDateField(
            label: strings.addCaseLastAidDate,
            value: form.lastAidDate,
            hint: 'DD/MM/YYYY',
            clearable: true,
            lastDate: DateTime.now(),
            onChanged: (value) {
              form.lastAidDate = value;
              onFormChanged();
            },
          ),
          CaseResponsiveRow(
            first: CaseTextField(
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
            second: CaseTextField(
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
    final screen = context.screen;
    final isArabic = strings.isArabic;

    return Container(
      margin: EdgeInsets.only(bottom: screen.scale(10)),
      padding: EdgeInsets.all(screen.scale(12)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(screen.scale(16)),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: screen.scale(24),
                height: screen.scale(24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: screen.sp(11),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(width: screen.scale(8)),
              Expanded(
                child: Text(
                  '${strings.addCaseNeedNumber} ${index + 1}',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: screen.sp(12.5),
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
                    size: screen.scale(18),
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
          SizedBox(height: screen.scale(8)),
          CaseDropdownField<String>(
            label: strings.addCaseNeedType,
            value: need.typeId,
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
          SizedBox(height: screen.scale(10)),
          CaseTextField(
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
          SizedBox(height: screen.scale(10)),
          CaseResponsiveRow(
            first: CaseTextField(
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
            second: CaseDropdownField<NeedUnit>(
              label: strings.addCaseUnit,
              value: need.unit,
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
          SizedBox(height: screen.scale(10)),
          CaseDropdownField<NeedPriority>(
            label: strings.addCasePriority,
            value: need.priority,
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
