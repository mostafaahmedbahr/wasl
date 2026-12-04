import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';

/// One page of a charity's cases, newest first.
@immutable
class CasesPage {
  const CasesPage({required this.items, this.cursor, this.hasMore = false});

  final List<HouseholdCase> items;

  /// Opaque position of the last item; pass it back to read the next page.
  final Object? cursor;
  final bool hasMore;
}
