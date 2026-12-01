import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../extensions/ui_context_extension.dart';
import '../utils/category_style.dart';

class CategoryTile extends StatelessWidget {
  const CategoryTile({required this.categoryKey, required this.onTap, super.key});

  final String categoryKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = CategoryStyle.tone(categoryKey);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: WaslColors.border),
        ),
        child: Column(
          children: [
            Icon(CategoryStyle.icon(categoryKey), color: tone, size: 26),
            const SizedBox(height: 8),
            Text(
              context.ui.label(categoryKey),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: WaslColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
