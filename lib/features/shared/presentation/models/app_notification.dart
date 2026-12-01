import 'package:flutter/material.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.read,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final IconData icon;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        title: title,
        body: body,
        time: time,
        icon: icon,
        read: read ?? this.read,
      );
}
