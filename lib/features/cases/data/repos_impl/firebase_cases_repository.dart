import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/repos/org_cases_repository.dart';
import 'package:wasl/features/cases/data/models/cases_page.dart';
import 'package:wasl/features/cases/data/repos/cases_repository.dart';

/// Cases list over the shared [OrgCasesRepository], which already pages the
/// organization's `households` with the `(ownerOrgId, createdAt desc)`
/// index the rules require.
class FirebaseCasesRepository implements CasesRepository {
  const FirebaseCasesRepository(this._cases);

  final OrgCasesRepository _cases;

  @override
  Future<CasesPage> organizationCases({Object? after, int limit = 20}) async {
    final page = await _cases.page(after: after, limit: limit);
    return CasesPage(
      items: page.items,
      cursor: page.cursor,
      hasMore: page.hasMore,
    );
  }

  @override
  Future<HouseholdCase?> caseById(String id) => _cases.byId(id);
}
