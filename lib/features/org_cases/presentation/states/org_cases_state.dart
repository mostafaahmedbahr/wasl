import '../../data/models/org_case.dart';

enum OrgCasesStatus { initial, loading, loaded, error }

class OrgCasesState {
  const OrgCasesState({
    this.status = OrgCasesStatus.initial,
    this.cases = const <OrgCase>[],
  });

  final OrgCasesStatus status;
  final List<OrgCase> cases;

  OrgCasesState copyWith({
    OrgCasesStatus? status,
    List<OrgCase>? cases,
  }) =>
      OrgCasesState(
        status: status ?? this.status,
        cases: cases ?? this.cases,
      );
}