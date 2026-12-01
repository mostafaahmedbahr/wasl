import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../extensions/ui_context_extension.dart';
import '../models/household.dart';
import '../utils/status_style.dart';
import 'status_chip.dart';

class HouseholdCard extends StatelessWidget {
  const HouseholdCard({required this.item, required this.onTap, super.key});

  final Household item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        leading: CircleAvatar(
          backgroundColor: WaslColors.primary.withValues(alpha: 0.12),
          child: Text(
            item.headName.isEmpty ? '؟' : item.headName.substring(0, 1),
            style: const TextStyle(
              color: WaslColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        title: Text(
          item.headName,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${item.reference} · ${item.city} · ${item.membersCount} ${ui.householdsMembers}',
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
