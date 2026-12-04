import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/public_cases/data/models/public_case_item.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailablePublicCasesRepository implements PublicCasesRepository {
  const UnavailablePublicCasesRepository();

  static const _failure = CaseFailure('firebase_unavailable');

  @override
  Future<PublicCasesPage> publishedCases({
    Object? after,
    int limit = 30,
  }) async => throw _failure;

  @override
  Future<PublicCaseItem> caseById(String id) async => throw _failure;
}
