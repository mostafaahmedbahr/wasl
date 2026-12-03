import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';

/// Date picker field that participates in [Form] validation.
class AppDateField extends StatelessWidget {
  const AppDateField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.tone = AppInputTone.dark,
    this.hint,
    this.helperText,
    this.validator,
    this.enabled = true,
    this.clearable = false,
    this.clearTooltip,
    this.firstDate,
    this.lastDate,
    super.key,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final AppInputTone tone;
  final String? hint;
  final String? helperText;
  final FormFieldValidator<DateTime>? validator;
  final bool enabled;
  final bool clearable;
  final String? clearTooltip;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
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

        void clear() {
          field.didChange(null);
          onChanged(null);
        }

        return InkWell(
          borderRadius: BorderRadius.circular(AppInputStyle.radius(tone)),
          onTap: pick,
          child: InputDecorator(
            decoration: AppInputStyle.decoration(
              tone: tone,
              label: label,
              hint: hint,
              helperText: helperText,
              prefixIcon: Icon(Icons.calendar_month_outlined, size: 19.r),
              suffixIcon: clearable && field.value != null
                  ? IconButton(
                      tooltip: clearTooltip,
                      onPressed: clear,
                      icon: Icon(Icons.close_rounded, size: 18.r),
                    )
                  : null,
            ).copyWith(errorText: field.errorText),
            child: Text(
              field.value == null
                  ? (hint ?? '')
                  : formatDisplayDate(field.value),
              style: field.value == null
                  ? AppInputStyle.hintStyle(tone)
                  : AppInputStyle.textStyle(tone),
            ),
          ),
        );
      },
    );
  }
}
