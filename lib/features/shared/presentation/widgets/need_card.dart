import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../extensions/ui_context_extension.dart';
import '../models/need_item.dart';
import '../utils/category_style.dart';
import '../utils/status_style.dart';
import '../utils/wasl_format.dart';
import 'progress_meter.dart';
import 'status_chip.dart';

class NeedCard extends StatelessWidget {
  const NeedCard({required this.item, required this.onTap, super.key});

  final NeedItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final tone = CategoryStyle.tone(item.category);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: tone.withValues(alpha: 0.12),
                    child: Icon(CategoryStyle.icon(item.category), color: tone, size: 19),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                  ),
                  StatusChip(
                    label: ui.label(item.priority),
                    color: item.priority == 'high' ? WaslColors.error : StatusStyle.color(item.status),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${ui.needsHousehold}: ${item.householdRef}',
                style: const TextStyle(fontSize: 11.5, color: WaslColors.muted),
              ),
              const SizedBox(height: 12),
              ProgressMeter(progress: item.progress, color: tone),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${ui.needsCollected}: ${WaslFormat.money(item.collected, arabic: ui.isArabic)}',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    '${ui.needsRemaining}: ${WaslFormat.money(item.remaining, arabic: ui.isArabic)}',
                    style: const TextStyle(fontSize: 11.5, color: WaslColors.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
