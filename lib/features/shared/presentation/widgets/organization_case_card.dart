import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../extensions/ui_context_extension.dart';
import '../models/organization_case.dart';
import '../utils/category_style.dart';
import '../utils/status_style.dart';
import 'status_chip.dart';

class OrganizationCaseCard extends StatelessWidget {
  const OrganizationCaseCard({required this.item, required this.onTap, super.key});

  final OrganizationCase item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        leading: CircleAvatar(
          backgroundColor: CategoryStyle.tone(item.category).withValues(alpha: 0.12),
          child: Icon(
            CategoryStyle.icon(item.category),
            color: CategoryStyle.tone(item.category),
            size: 20,
          ),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${item.householdRef} · ${ui.label(item.category)} · ${item.createdAt}',
          style: const TextStyle(fontSize: 11.5, color: WaslColors.muted),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            StatusChip(
              label: ui.label(item.status),
              color: StatusStyle.color(item.status),
            ),
            const SizedBox(height: 6),
            Text(
              '${item.needsCount} ${ui.orgCaseNeeds}',
              style: const TextStyle(fontSize: 10.5, color: WaslColors.muted),
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
