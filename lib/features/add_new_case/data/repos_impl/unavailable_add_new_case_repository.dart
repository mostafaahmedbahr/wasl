import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableAddNewCaseRepository implements AddNewCaseRepository {
  const UnavailableAddNewCaseRepository();

  @override
  Future<List<CaseDuplicate>> findDuplicates(String nationalId) async =>
      const <CaseDuplicate>[];

  @override
  Future<CreatedCase> createCase(CaseDraft draft) async =>
      throw const CaseFailure('firebase_unavailable');
}
