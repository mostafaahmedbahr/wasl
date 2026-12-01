enum OrgAddCaseStatus { initial, loading, loaded, error }

class OrgAddCaseState {
  const OrgAddCaseState({this.status = OrgAddCaseStatus.initial});

  final OrgAddCaseStatus status;

  OrgAddCaseState copyWith({ OrgAddCaseStatus? status }) =>
      OrgAddCaseState(status: status ?? this.status);
}
