import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/cases/data/models/cases_page.dart';

/// Reads the cases of the signed-in user's organization.
///
/// Failures are [CaseFailure]s with the codes listed in `casesError`.
abstract interface class CasesRepository {
  /// Newest first; [after] is the previous page's `cursor`.
  Future<CasesPage> organizationCases({Object? after, int limit = 20});

  /// One case, or `null` when it is gone. Used to patch a single row when
  /// a case changes instead of reloading the list.
  Future<HouseholdCase?> caseById(String id);
}
