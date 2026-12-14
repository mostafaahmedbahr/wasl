import 'package:flutter/foundation.dart';

import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/activity_log/data/models/activity_entry.dart';

@immutable
class ActivityLogState {
  const ActivityLogState({
    this.status = ListLoadStatus.loading,
    this.entries = const [],
    this.group = ActivityGroup.all,
    this.errorCode,
  });

  final ListLoadStatus status;
  final List<ActivityEntry> entries;
  final ActivityGroup group;
  final String? errorCode;

  List<ActivityEntry> get visible => group == ActivityGroup.all
      ? entries
      : [
          for (final entry in entries)
            if (entry.kind.group == group) entry,
        ];

  ActivityLogState copyWith({
    ListLoadStatus? status,
    List<ActivityEntry>? entries,
    ActivityGroup? group,
    String? errorCode,
  }) => ActivityLogState(
    status: status ?? this.status,
    entries: entries ?? this.entries,
    group: group ?? this.group,
    errorCode: errorCode ?? this.errorCode,
  );
}
