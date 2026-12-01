import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({required this.icon, required this.message, this.hint, super.key});

  final IconData icon;
  final String message;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
      decoration: BoxDecoration(
        color: (Theme.of(context).cardTheme.color ?? Colors.white),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: WaslColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: WaslColors.secondary),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, color: WaslColors.text),
          ),
          if (hint != null) ...[
            const SizedBox(height: 6),
            Text(
              hint!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: WaslColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}
