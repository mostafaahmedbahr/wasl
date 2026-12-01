import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../extensions/ui_context_extension.dart';
import '../models/modification_request.dart';
import '../utils/status_style.dart';
import 'status_chip.dart';

class ModificationRequestCard extends StatelessWidget {
  const ModificationRequestCard({
    required this.item,
    required this.onTap,
    required this.onApprove,
    required this.onReject,
    super.key,
  });

  final ModificationRequest item;
  final VoidCallback onTap;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final canDecide = item.direction == 'incoming' && item.status == 'pending';
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 13, 15, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.field,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                  ),
                  StatusChip(
                    label: ui.label(item.status),
                    color: StatusStyle.color(item.status),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                '${item.householdRef} · ${ui.label(item.direction)} · ${item.date}',
                style: const TextStyle(fontSize: 11.5, color: WaslColors.muted),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Text(
                    '${item.oldValue} → ${item.newValue}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: WaslColors.text,
                    ),
                  ),
                ],
              ),
              if (canDecide) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: onReject,
                      child: Text(
                        ui.requestsReject,
                        style: const TextStyle(color: WaslColors.error),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: onApprove,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(90, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: Text(ui.requestsApprove),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
