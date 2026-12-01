import 'package:flutter/material.dart';

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
}
