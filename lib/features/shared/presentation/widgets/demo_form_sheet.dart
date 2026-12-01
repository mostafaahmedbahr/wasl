import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/form_fields_cubit.dart';
import '../cubit/form_fields_state.dart';
import '../models/form_field_spec.dart';

/// Generic read/write sheet: fields live in a Cubit, never in widget state.
class DemoFormSheet extends StatelessWidget {
  const DemoFormSheet({
    required this.title,
    required this.fields,
    required this.onSubmit,
    this.submitLabel = 'حفظ',
    super.key,
  });

  final String title;
  final List<FormFieldSpec> fields;
  final void Function(Map<String, String> values) onSubmit;
  final String submitLabel;

  static Future<void> show({
    required BuildContext context,
    required String title,
    required List<FormFieldSpec> fields,
    required void Function(Map<String, String> values) onSubmit,
    String submitLabel = 'حفظ',
  }) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => DemoFormSheet(
          title: title,
          fields: fields,
          onSubmit: onSubmit,
          submitLabel: submitLabel,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FormFieldsCubit(),
      child: BlocBuilder<FormFieldsCubit, FormFieldsState>(
        builder: (context, state) {
          final cubit = context.read<FormFieldsCubit>();
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 720),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ...fields.map(
                        (field) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: field.options == null
                              ? TextField(
                                  keyboardType: field.keyboardType,
                                  maxLines: field.maxLines,
                                  onChanged: (value) => cubit.changed(field.key, value),
                                  decoration: InputDecoration(
                                    labelText: field.label,
                                    hintText: field.hint,
                                  ),
                                )
                              : DropdownButtonFormField<String>(
                                  initialValue: state.valueOf(field.key).isEmpty
                                      ? null
                                      : state.valueOf(field.key),
                                  items: field.options!.entries
                                      .map(
                                        (entry) => DropdownMenuItem<String>(
                                          value: entry.value,
                                          child: Text(entry.key),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) =>
                                      cubit.changed(field.key, value ?? ''),
                                  decoration: InputDecoration(labelText: field.label),
                                ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      FilledButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onSubmit(Map<String, String>.from(state.values));
                        },
                        child: Text(submitLabel),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
