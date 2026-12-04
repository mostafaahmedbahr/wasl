import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/cases/data/models/cases_page.dart';

/// Reads the cases of the signed-in user's organization.
///
/// Failures are [CaseFailure]s with the codes listed in `casesError`.
abstract interface class CasesRepository {
  /// Newest first; [after] is the previous page's `cursor`.
  Future<CasesPage> organizationCases({Object? after, int limit = 20});
}
