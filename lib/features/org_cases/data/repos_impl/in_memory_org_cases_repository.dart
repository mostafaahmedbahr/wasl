import '../models/org_case.dart';
import '../repos/org_cases_repository.dart';

class InMemoryOrgCasesRepository implements OrgCasesRepository {
  @override
  Future<List<OrgCase>> fetchCases({String? orgId}) async {
    // Demo data so the org workspace is not empty in demo mode.
    return const <OrgCase>[
      OrgCase(
        id: 'demo-1',
        title: 'مساعدة طبية عاجلة',
        category: 'medical',
        governorate: 'baghdad',
        area: 'kadhimiya',
        status: 'published',
        needLevel: 'urgent',
        estimatedCost: 1200000,
      ),
      OrgCase(
        id: 'demo-2',
        title: 'إيجار سكن لعائلة',
        category: 'housing',
        governorate: 'basra',
        area: 'ashar',
        status: 'published',
        needLevel: 'medium',
        estimatedCost: 800000,
      ),
      OrgCase(
        id: 'demo-3',
        title: 'مستلزمات مدرسية',
        category: 'education',
        governorate: 'mosul',
        area: 'left',
        status: 'paused',
        needLevel: 'normal',
        estimatedCost: 350000,
      ),
      OrgCase(
        id: 'demo-4',
        title: 'طرد غذائي شهري',
        category: 'food',
        governorate: 'erbil',
        area: 'center',
        status: 'closed',
        needLevel: 'normal',
        estimatedCost: 500000,
      ),
    ];
  }
}