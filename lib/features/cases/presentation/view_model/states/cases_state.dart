import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/utils/list_load_status.dart';

/// The loaded cases plus the search text and status filter applied to them.
@immutable
class CasesState {
  const CasesState({
    this.status = ListLoadStatus.loading,
    this.items = const <HouseholdCase>[],
    this.errorCode,
    this.cursor,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.query = '',
    this.statusFilter,
  });

  final ListLoadStatus status;
  final List<HouseholdCase> items;

  /// Why the first page failed (see `casesError`).
  final String? errorCode;
  final Object? cursor;
  final bool hasMore;
  final bool isLoadingMore;
  final String query;

  /// `null` shows every status.
  final CaseStatus? statusFilter;

  /// Statuses present in the loaded cases, in lifecycle order, with counts.
  Map<CaseStatus, int> get statusCounts {
    final counts = <CaseStatus, int>{};
    for (final item in items) {
      counts[item.status] = (counts[item.status] ?? 0) + 1;
    }
    return {
      for (final status in CaseStatus.values)
        if (counts.containsKey(status)) status: counts[status]!,
    };
  }

  /// [items] after the status filter and the search text.
  List<HouseholdCase> get visible {
    final text = query.trim().toLowerCase();
    final digits = text.replaceAll(RegExp(r'\D'), '');
    return items
        .where((item) {
          if (statusFilter != null && item.status != statusFilter) {
            return false;
          }
          if (text.isEmpty) return true;
          if (item.headFullName.toLowerCase().contains(text) ||
              item.caseCode.toLowerCase().contains(text)) {
            return true;
          }
          if (digits.isEmpty) return false;
          return item.nationalIdLast4 == digits ||
              _digitsOf(item.primaryPhone).contains(digits) ||
              _digitsOf(item.alternatePhone ?? '').contains(digits);
        })
        .toList(growable: false);
  }

  static String _digitsOf(String value) => value.replaceAll(RegExp(r'\D'), '');

  CasesState copyWith({
    ListLoadStatus? status,
    List<HouseholdCase>? items,
    String? errorCode,
    bool clearError = false,
    Object? cursor,
    bool? hasMore,
    bool? isLoadingMore,
    String? query,
    CaseStatus? statusFilter,
    bool clearStatusFilter = false,
  }) {
    return CasesState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
      cursor: cursor ?? this.cursor,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      query: query ?? this.query,
      statusFilter: clearStatusFilter
          ? null
          : statusFilter ?? this.statusFilter,
    );
  }
}
