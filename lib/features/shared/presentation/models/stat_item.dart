import 'package:flutter/material.dart';

class StatItem {
  const StatItem({
    required this.label,
    required this.value,
    required this.icon,
    this.tone = Colors.green,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tone;
}
