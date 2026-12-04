import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableCaseDetailsRepository implements CaseDetailsRepository {
  const UnavailableCaseDetailsRepository();

  @override
  Future<HouseholdCase> caseById(String id) async =>
      throw const CaseFailure('firebase_unavailable');
}
