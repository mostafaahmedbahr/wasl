import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../models/app_notification.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({required this.item, required this.onTap, super.key});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: item.read
            ? WaslColors.border
            : WaslColors.primary.withValues(alpha: 0.12),
        child: Icon(
          item.icon,
          size: 20,
          color: item.read ? WaslColors.muted : WaslColors.primary,
        ),
      ),
      title: Text(
        item.title,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: item.read ? FontWeight.w500 : FontWeight.w800,
        ),
      ),
      subtitle: Text(
        '${item.body} · ${item.time}',
        style: const TextStyle(fontSize: 11.5, color: WaslColors.muted),
      ),
      trailing: item.read
          ? null
          : Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: WaslColors.accent,
                shape: BoxShape.circle,
              ),
            ),
      onTap: onTap,
    );
  }
}
