import 'package:wasl/core/cases/data/models/household_case.dart';

/// One page of the signed-in organization's households, newest first.
class OrgCasesPage {
  const OrgCasesPage({
    required this.items,
    required this.cursor,
    required this.hasMore,
  });

  final List<HouseholdCase> items;

  /// Opaque cursor for the next page.
  final Object? cursor;
  final bool hasMore;
}

/// Reads the signed-in organization's households for the shared
/// `OrgCasesStore`. Failures are `CaseFailure`s (codes in `casesError`).
abstract interface class OrgCasesRepository {
  /// Uid of the signed-in account, so the store can drop another account's
  /// cases after a sign-out. `null` when signed out.
  String? get currentUid;

  Future<OrgCasesPage> page({Object? after, required int limit});

  /// One household by id, or `null` when it is gone or no longer readable.
  Future<HouseholdCase?> byId(String id);
}
