import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/core/widgets/inputs/app_dropdown_field.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/features/add_new_case/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/models/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_form_card.dart';

/// Stage 2: governorate, city, housing type and rent.
class CaseAddressStep extends StatelessWidget {
  const CaseAddressStep({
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
    final areas = RegistrationCatalog.areasFor(form.governorate);

    return CaseFormCard(
      title: strings.addCaseAddressTitle,
      subtitle: strings.addCaseAddressSubtitle,
      icon: Icons.home_work_outlined,
      children: [
        CaseResponsiveRow(
          first: AppDropdownField<String>(
            tone: AppInputTone.light,
            syncWithValue: true,
            label: strings.addCaseGovernorate,
            initialValue: form.governorate,
            prefixIcon: Icons.map_outlined,
            hint: strings.addCaseGovernorate,
            items: [
              for (final governorate in RegistrationCatalog.governorates)
                DropdownMenuItem(
                  value: governorate.id,
                  child: Text(governorate.label(isArabic)),
                ),
            ],
            onChanged: (value) {
              form.setGovernorate(value);
              onFormChanged();
            },
            validator: (value) =>
                value == null ? strings.addCaseGovernorateRequired : null,
          ),
          second: AppDropdownField<String>(
            tone: AppInputTone.light,
            syncWithValue: true,
            key: ValueKey('city-${form.governorate}'),
            label: strings.addCaseCity,
            initialValue: form.city,
            prefixIcon: Icons.location_city_outlined,
            hint: form.governorate == null
                ? strings.addCaseGovernorateRequired
                : strings.addCaseCityHint,
            enabled: form.governorate != null,
            items: [
              for (final area in areas)
                DropdownMenuItem(
                  value: area.id,
                  child: Text(area.label(isArabic)),
                ),
            ],
            onChanged: (value) {
              form.city = value;
              onFormChanged();
            },
            validator: (value) =>
                value == null ? strings.addCaseCityRequired : null,
          ),
        ),
        AppTextField(
          tone: AppInputTone.light,
          controller: form.addressDetails,
          label:
              '${strings.addCaseAddressDetails} (${strings.addCaseOptional})',
          hint: strings.addCaseAddressDetailsHint,
          prefixIcon: Icons.place_outlined,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.sentences,
        ),
        AppDropdownField<HousingType>(
          tone: AppInputTone.light,
          syncWithValue: true,
          label: strings.addCaseHousingType,
          initialValue: form.housingType,
          prefixIcon: Icons.apartment_rounded,
          hint: strings.addCaseHousingType,
          items: [
            for (final type in HousingType.values)
              DropdownMenuItem(value: type, child: Text(type.label(isArabic))),
          ],
          onChanged: (value) {
            form.housingType = value;
            onFormChanged();
          },
          validator: (value) =>
              value == null ? strings.addCaseHousingRequired : null,
        ),
        if (form.housingType == HousingType.rented)
          AppTextField(
            tone: AppInputTone.light,
            controller: form.rentAmount,
            label: strings.addCaseRentAmount,
            hint: strings.addCaseRentAmountHint,
            prefixIcon: Icons.payments_outlined,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            ltr: true,
            validator: (value) {
              final amount = parseAmount(value);
              if (amount == null || amount <= 0) {
                return strings.addCaseRentRequired;
              }
              return null;
            },
          ),
      ],
    );
  }
}
