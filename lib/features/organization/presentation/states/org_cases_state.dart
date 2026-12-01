import '../../../shared/presentation/data/demo_catalog.dart';
import '../../../shared/presentation/models/organization_case.dart';

class OrgCasesState {
  const OrgCasesState({
    this.status = 'all',
    this.query = '',
    this.items = DemoCatalog.organizationCases,
    this.selectedId,
  });

  final String status;
  final String query;
  final List<OrganizationCase> items;
  final String? selectedId;

  OrgCasesState copyWith({
    String? status,
    String? query,
    List<OrganizationCase>? items,
    String? selectedId,
  }) =>
      OrgCasesState(
        status: status ?? this.status,
        query: query ?? this.query,
        items: items ?? this.items,
        selectedId: selectedId ?? this.selectedId,
      );
}
