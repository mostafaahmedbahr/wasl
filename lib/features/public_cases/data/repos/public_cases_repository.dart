import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/public_cases/data/models/public_case_item.dart';

/// Published cases as donors see them (DONOR-1, DONOR-6). Failures are
/// [CaseFailure]s: `public_cases_load_failed`, `case_not_found`,
/// `firebase_unavailable`.
abstract interface class PublicCasesRepository {
  /// Published cases, newest first, each with its collected amount.
  Future<PublicCasesPage> publishedCases({Object? after, int limit = 30});

  /// One case (published or paused) with its collected amount.
  Future<PublicCaseItem> caseById(String id);
}
