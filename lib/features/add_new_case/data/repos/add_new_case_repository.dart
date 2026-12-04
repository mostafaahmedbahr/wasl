import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';

/// Data contract for creating and editing a household case.
abstract interface class AddNewCaseRepository {
  /// Looks for existing cases with the same national ID.
  ///
  /// Returns candidates only; matching never merges or deletes records.
  Future<List<CaseDuplicate>> findDuplicates(String nationalId);

  /// Allocates the next `CASE-00001` code and writes the case document.
  Future<CreatedCase> createCase(CaseDraft draft);

  /// Writes [draft]'s editable fields over [original] (HH-7). Fails with
  /// `case_changed` when the stored case is no longer [original]'s version,
  /// `permission_denied` or `case_update_failed`.
  Future<void> updateCase(HouseholdCase original, CaseDraft draft);
}
