import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../models/activity_item.dart';

class ActivityTile extends StatelessWidget {
  const ActivityTile({required this.item, super.key});

  final ActivityItem item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: WaslColors.primary.withValues(alpha: 0.10),
        child: Icon(item.icon, color: WaslColors.primary, size: 20),
      ),
      title: Text(
        item.title,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(item.subtitle, style: const TextStyle(fontSize: 11.5)),
      trailing: Text(
        item.time,
        style: const TextStyle(fontSize: 10.5, color: WaslColors.muted),
      ),
    );
  }
}
