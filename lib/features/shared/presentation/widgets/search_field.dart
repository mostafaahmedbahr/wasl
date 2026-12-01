import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

class SearchField extends StatelessWidget {
  const SearchField({required this.hint, required this.onChanged, super.key});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search, color: WaslColors.muted),
        filled: true,
        fillColor: Theme.of(context).cardTheme.color ?? Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}
