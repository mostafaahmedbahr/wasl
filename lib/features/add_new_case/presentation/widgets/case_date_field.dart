import 'package:flutter/material.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/data/case_validators.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_input_style.dart';

import '../add_case_strings.dart';

/// Date picker field that participates in [Form] validation.
class CaseDateField extends StatelessWidget {
  const CaseDateField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
    this.helperText,
    this.validator,
    this.enabled = true,
    this.clearable = false,
    this.firstDate,
    this.lastDate,
    super.key,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String? hint;
  final String? helperText;
  final FormFieldValidator<DateTime>? validator;
  final bool enabled;
  final bool clearable;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return FormField<DateTime>(
      key: ValueKey('$label-${value?.toIso8601String()}'),
      initialValue: value,
      validator: validator,
      enabled: enabled,
      builder: (field) {
        Future<void> pick() async {
          if (!enabled) return;
          final now = DateTime.now();
          final picked = await showDatePicker(
            context: context,
            initialDate: field.value ?? lastDate ?? now,
            firstDate: firstDate ?? DateTime(1900),
            lastDate: lastDate ?? now,
            helpText: label,
          );
          if (picked == null) return;
          field.didChange(picked);
          onChanged(picked);
        }

        return InkWell(
          borderRadius: BorderRadius.circular(screen.scale(14)),
          onTap: pick,
          child: InputDecorator(
            decoration: caseInputDecoration(
              context: context,
              label: label,
              hint: hint,
              helperText: helperText,
              prefixIcon: Icon(
                Icons.calendar_month_outlined,
                size: screen.scale(19),
              ),
              suffixIcon: clearable && field.value != null
                  ? IconButton(
                      tooltip: context.strings.addCaseRemove,
                      onPressed: () {
                        field.didChange(null);
                        onChanged(null);
                      },
                      icon: Icon(
                        Icons.close_rounded,
                        size: screen.scale(18),
                      ),
                    )
                  : null,
            ).copyWith(errorText: field.errorText),
            child: Text(
              field.value == null
                  ? (hint ?? '')
                  : formatDisplayDate(field.value),
              style: TextStyle(
                color: field.value == null
                    ? AppColors.muted.withValues(alpha: 0.55)
                    : AppColors.text,
                fontSize: screen.sp(14),
              ),
            ),
          ),
        );
      },
    );
  }
}
