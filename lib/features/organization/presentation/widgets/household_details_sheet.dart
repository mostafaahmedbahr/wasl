import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/household.dart';
import '../../../shared/presentation/utils/status_style.dart';
import '../../../shared/presentation/widgets/detail_sheet.dart';
import '../../../shared/presentation/widgets/info_row.dart';
import '../../../shared/presentation/widgets/status_chip.dart';

class HouseholdDetailsSheet extends StatelessWidget {
  const HouseholdDetailsSheet({required this.item, super.key});

  final Household item;

  static Future<void> show({required BuildContext context, required Household item}) =>
      DetailSheet.show(
        context: context,
        title: item.headName,
        child: HouseholdDetailsSheet(item: item),
      );

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusChip(
          label: ui.label(item.status),
          color: StatusStyle.color(item.status),
        ),
        const SizedBox(height: 14),
        InfoRow(label: ui.householdsReference, value: item.reference),
        InfoRow(label: ui.fieldIdLast4, value: '•••• $idLast4'),
        InfoRow(label: ui.householdsCity, value: item.city),
        InfoRow(label: ui.householdsPhone, value: item.phone),
        InfoRow(label: ui.householdsMembers, value: item.membersCount.toString()),
        if (item.notes.isNotEmpty)
          InfoRow(label: ui.householdsNotes, value: item.notes),
        const SizedBox(height: 16),
        Text(
          ui.householdsMembers,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ...item.members.map(
          (member) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFEAF2DF),
              child: Icon(Icons.person_outline, size: 18, color: WaslColors.primary),
            ),
            title: Text(member.name, style: const TextStyle(fontSize: 13)),
            subtitle: Text(
              '${member.relation} · ${member.age}',
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          ui.householdsDocuments,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ...item.documents.map(
          (document) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              document.verified ? Icons.verified_outlined : Icons.pending_outlined,
              color: document.verified ? WaslColors.primary : WaslColors.accent,
              size: 20,
            ),
            title: Text(document.title, style: const TextStyle(fontSize: 13)),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.lock_outline, size: 15, color: WaslColors.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                ui.privacyNote,
                style: const TextStyle(fontSize: 11.5, color: WaslColors.muted),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String get idLast4 => item.idLast4.length > 4
      ? item.idLast4.substring(item.idLast4.length - 4)
      : item.idLast4;
}
