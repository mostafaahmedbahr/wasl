import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';

/// Reads one household case.
///
/// Failures are [CaseFailure]s: `permission_denied`, `case_not_found`,
/// `case_load_failed`, `not_signed_in`, `firebase_unavailable`.
abstract interface class CaseDetailsRepository {
  Future<HouseholdCase> caseById(String id);
}
