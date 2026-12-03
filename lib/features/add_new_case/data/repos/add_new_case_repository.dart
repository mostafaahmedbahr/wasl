import 'package:wasl/features/add_new_case/data/models/case_draft.dart';

/// Data contract for creating a household case.
abstract interface class AddNewCaseRepository {
  /// Looks for existing cases with the same national ID.
  ///
  /// Returns candidates only; matching never merges or deletes records.
  Future<List<CaseDuplicate>> findDuplicates(String nationalId);

  /// Allocates the next `CASE-00001` code and writes the case document.
  Future<CreatedCase> createCase(CaseDraft draft);
}
