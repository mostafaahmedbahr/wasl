import 'package:flutter/material.dart';

class FormFieldSpec {
  const FormFieldSpec({
    required this.key,
    required this.label,
    this.hint = '',
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.options,
  });

  final String key;
  final String label;
  final String hint;
  final TextInputType keyboardType;
  final int maxLines;
  final Map<String, String>? options;
}
