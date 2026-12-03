import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/core/widgets/inputs/app_dropdown_field.dart';
import 'package:wasl/core/widgets/inputs/app_date_field.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/features/add_new_case/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/models/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_form_card.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_switch_field.dart';

/// Stage 4: social/economic assessment and field-visit notes.
class CaseAssessmentStep extends StatelessWidget {
  const CaseAssessmentStep({
    required this.form,
    required this.onFormChanged,
    super.key,
  });

  final AddCaseFormData form;
  final VoidCallback onFormChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;

    return CaseFormCard(
      title: strings.addCaseAssessmentTitle,
      subtitle: strings.addCaseAssessmentSubtitle,
      icon: Icons.analytics_outlined,
      children: [
        AppDropdownField<CaseClassification>(
          tone: AppInputTone.light,
          syncWithValue: true,
          label: strings.addCaseClassification,
          initialValue: form.classification,
          prefixIcon: Icons.label_important_outline_rounded,
          hint: strings.addCaseClassification,
          items: [
            for (final classification in CaseClassification.values)
              DropdownMenuItem(
                value: classification,
                child: Text(classification.label(isArabic)),
              ),
          ],
          onChanged: (value) {
            form.classification = value;
            onFormChanged();
          },
          validator: (value) =>
              value == null ? strings.addCaseClassificationRequired : null,
        ),
        AppTextField(
          tone: AppInputTone.light,
          controller: form.socialStatusDetails,
          label: strings.addCaseSocialStatusDetails,
          hint: strings.addCaseSocialStatusHint,
          prefixIcon: Icons.notes_rounded,
          maxLines: 3,
          minLines: 2,
          textCapitalization: TextCapitalization.sentences,
          validator: (value) {
            if ((value ?? '').trim().isEmpty) {
              return strings.addCaseSocialStatusRequired;
            }
            return null;
          },
        ),
        AppTextField(
          tone: AppInputTone.light,
          controller: form.incomeSource,
          label: strings.addCaseIncomeSource,
          hint: strings.addCaseIncomeSourceHint,
          prefixIcon: Icons.source_outlined,
          textCapitalization: TextCapitalization.sentences,
          validator: (value) {
            if ((value ?? '').trim().isEmpty) {
              return strings.addCaseIncomeSourceRequired;
            }
            return null;
          },
        ),
        CaseResponsiveRow(
          first: AppTextField(
            tone: AppInputTone.light,
            controller: form.monthlyIncome,
            label: strings.addCaseMonthlyIncome,
            prefixIcon: Icons.trending_up_rounded,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ltr: true,
            validator: (value) {
              final amount = parseAmount(value);
              if (amount == null || amount < 0) {
                return strings.addCaseIncomeRequired;
              }
              return null;
            },
          ),
          second: AppTextField(
            tone: AppInputTone.light,
            controller: form.monthlyExpenses,
            label: strings.addCaseMonthlyExpenses,
            prefixIcon: Icons.trending_down_rounded,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ltr: true,
            validator: (value) {
              final amount = parseAmount(value);
              if (amount == null || amount < 0) {
                return strings.addCaseExpensesRequired;
              }
              return null;
            },
          ),
        ),
        CaseSwitchField(
          title: strings.addCaseHasDebts,
          value: form.hasDebts,
          onChanged: (value) {
            form.hasDebts = value;
            onFormChanged();
          },
        ),
        if (form.hasDebts)
          AppTextField(
            tone: AppInputTone.light,
            controller: form.debtsAmount,
            label: '${strings.addCaseDebtsAmount} (${strings.addCaseOptional})',
            prefixIcon: Icons.request_quote_outlined,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
        CaseSwitchField(
          title: strings.addCaseHasBreadwinner,
          value: form.hasBreadwinner,
          onChanged: (value) {
            form.hasBreadwinner = value;
            onFormChanged();
          },
        ),
        CaseSwitchField(
          title: strings.addCaseHasHealthIssues,
          value: form.hasHealthIssues,
          onChanged: (value) {
            form.hasHealthIssues = value;
            onFormChanged();
          },
        ),
        if (form.hasHealthIssues)
          AppTextField(
            tone: AppInputTone.light,
            controller: form.healthDetails,
            label: strings.addCaseHealthDetails,
            prefixIcon: Icons.medical_information_outlined,
            maxLines: 2,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
            validator: (value) {
              if ((value ?? '').trim().isEmpty) {
                return strings.addCaseHealthDetailsRequired;
              }
              return null;
            },
          ),
        AppTextField(
          tone: AppInputTone.light,
          controller: form.researcherNotes,
          label:
              '${strings.addCaseResearcherNotes} (${strings.addCaseOptional})',
          hint: strings.addCaseResearcherNotesHint,
          prefixIcon: Icons.edit_note_rounded,
          maxLines: 3,
          minLines: 2,
          textCapitalization: TextCapitalization.sentences,
        ),
        CaseSubsectionTitle(strings.addCaseVisitSection),
        AppDateField(
          tone: AppInputTone.light,
          label: strings.addCaseVisitDate,
          value: form.visitDate,
          hint: 'DD/MM/YYYY',
          clearable: true,
          clearTooltip: context.strings.addCaseRemove,
          lastDate: DateTime.now(),
          onChanged: (value) {
            form.visitDate = value;
            onFormChanged();
          },
        ),
        AppTextField(
          tone: AppInputTone.light,
          controller: form.visitResult,
          label: strings.addCaseVisitResult,
          hint: strings.addCaseVisitResultHint,
          prefixIcon: Icons.fact_check_outlined,
          maxLines: 2,
          minLines: 1,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }
}
