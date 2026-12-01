import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../extensions/ui_context_extension.dart';
import '../models/aid_record.dart';
import '../utils/category_style.dart';
import '../utils/status_style.dart';
import 'status_chip.dart';

class AidCard extends StatelessWidget {
  const AidCard({required this.item, required this.onTap, super.key});

  final AidRecord item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final tone = CategoryStyle.tone(item.type);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        leading: CircleAvatar(
          backgroundColor: tone.withValues(alpha: 0.12),
          child: Icon(CategoryStyle.icon(item.type), color: tone, size: 20),
        ),
        title: Text(
          '${ui.label(item.type)} · ${item.value}',
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${item.householdRef} · ${item.date} · ${item.beneficiaries} ${ui.aidBeneficiaries}',
          style: const TextStyle(fontSize: 11.5, color: WaslColors.muted),
        ),
        trailing: StatusChip(
          label: ui.label(item.status),
          color: StatusStyle.color(item.status),
        ),
        onTap: onTap,
      ),
    );
  }
}
