import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/date_parsing.dart';

/// Aid the household got before it was registered (`previousAid`).
@immutable
class PreviousAid {
  const PreviousAid({
    this.received = false,
    this.lastDate,
    this.lastValue,
    this.description = '',
  });

  final bool received;
  final DateTime? lastDate;
  final double? lastValue;
  final String description;

  factory PreviousAid.fromMap(Map<String, dynamic> map) {
    return PreviousAid(
      received: map['received'] == true,
      lastDate: parseFlexibleDate(map['lastDate']),
      lastValue: parseDouble(map['lastValue']),
      description: map['description'] as String? ?? '',
    );
  }
}
