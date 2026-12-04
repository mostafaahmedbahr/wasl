import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/repos/org_cases_repository.dart';
import 'package:wasl/core/error/failure.dart';

/// Fallback used when Firebase could not be initialized.
class UnavailableOrgCasesRepository implements OrgCasesRepository {
  const UnavailableOrgCasesRepository();

  static const _failure = CaseFailure('firebase_unavailable');

  @override
  String? get currentUid => null;

  @override
  Future<OrgCasesPage> page({Object? after, required int limit}) async =>
      throw _failure;

  @override
  Future<HouseholdCase?> byId(String id) async => throw _failure;
}
