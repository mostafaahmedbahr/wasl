import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/public_cases/data/models/public_case_item.dart';

/// Published cases plus the donor's type / governorate filters (DONOR-6).
@immutable
class PublicCasesState {
  const PublicCasesState({
    this.status = ListLoadStatus.loading,
    this.items = const <PublicCaseItem>[],
    this.errorCode,
    this.cursor,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.category,
    this.governorate,
  });

  final ListLoadStatus status;
  final List<PublicCaseItem> items;
  final String? errorCode;
  final Object? cursor;
  final bool hasMore;
  final bool isLoadingMore;

  /// `null` = every type / every governorate.
  final NeedType? category;
  final String? governorate;

  /// Governorates present in the loaded cases, in first-seen order.
  List<String> get governorates => {
    for (final item in items)
      if (item.publicCase.governorate.isNotEmpty) item.publicCase.governorate,
  }.toList(growable: false);

  /// Types present in the loaded cases, in enum order.
  List<NeedType> get categories {
    final present = {for (final item in items) item.publicCase.category};
    return [
      for (final type in NeedType.values)
        if (present.contains(type)) type,
    ];
  }

  List<PublicCaseItem> get visible => items
      .where(
        (item) =>
            (category == null || item.publicCase.category == category) &&
            (governorate == null || item.publicCase.governorate == governorate),
      )
      .toList(growable: false);

  PublicCasesState copyWith({
    ListLoadStatus? status,
    List<PublicCaseItem>? items,
    String? errorCode,
    bool clearError = false,
    Object? cursor,
    bool? hasMore,
    bool? isLoadingMore,
    NeedType? category,
    bool clearCategory = false,
    String? governorate,
    bool clearGovernorate = false,
  }) => PublicCasesState(
    status: status ?? this.status,
    items: items ?? this.items,
    errorCode: clearError ? null : errorCode ?? this.errorCode,
    cursor: cursor ?? this.cursor,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    category: clearCategory ? null : category ?? this.category,
    governorate: clearGovernorate ? null : governorate ?? this.governorate,
  );
}
