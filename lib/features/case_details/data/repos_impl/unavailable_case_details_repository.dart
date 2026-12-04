import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/case_details/data/models/case_donations_summary.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableCaseDetailsRepository implements CaseDetailsRepository {
  const UnavailableCaseDetailsRepository();

  @override
  Future<HouseholdCase> caseById(String id) async =>
      throw const CaseFailure('firebase_unavailable');

  @override
  Future<CaseDonationsSummary> donationsSummary(String caseId) async =>
      CaseDonationsSummary.none;

  @override
  Future<HouseholdCase> changeStatus(
    HouseholdCase item,
    CaseStatus next, {
    String? reason,
  }) async => throw const CaseFailure('firebase_unavailable');
}
