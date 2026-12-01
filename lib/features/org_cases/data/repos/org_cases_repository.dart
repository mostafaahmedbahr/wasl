import '../models/org_case.dart';

abstract interface class OrgCasesRepository {
  Future<List<OrgCase>> fetchCases({String? orgId});
}