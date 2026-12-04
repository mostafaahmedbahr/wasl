import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/case_details/data/models/case_donations_summary.dart';

/// Reads one household case and moves its status (HH-8, HH-9).
///
/// Failures are [CaseFailure]s: `permission_denied`, `case_not_found`,
/// `case_load_failed`, `not_signed_in`, `firebase_unavailable`, plus
/// `case_changed`, `status_not_allowed` and `status_change_failed` for
/// [changeStatus].
abstract interface class CaseDetailsRepository {
  Future<HouseholdCase> caseById(String id);

  /// The public copy and its funding; [CaseDonationsSummary.none] when the
  /// case was never published or the read failed (it is only a hint).
  Future<CaseDonationsSummary> donationsSummary(String caseId);

  /// Moves [item] to [next] along the state machine and appends the change
  /// to its history. Closing it (`completed`, `rejected`, `archived`) also
  /// closes its public copy. Fails with `case_changed` when the stored case
  /// is no longer [item]'s version. Returns the case as stored.
  Future<HouseholdCase> changeStatus(
    HouseholdCase item,
    CaseStatus next, {
    String? reason,
  });
}
