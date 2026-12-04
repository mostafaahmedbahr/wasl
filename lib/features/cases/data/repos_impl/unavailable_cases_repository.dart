import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/cases/data/models/cases_page.dart';
import 'package:wasl/features/cases/data/repos/cases_repository.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableCasesRepository implements CasesRepository {
  const UnavailableCasesRepository();

  static const _failure = CaseFailure('firebase_unavailable');

  @override
  Future<CasesPage> organizationCases({Object? after, int limit = 20}) async =>
      throw _failure;

  @override
  Future<HouseholdCase?> caseById(String id) async => throw _failure;
}
