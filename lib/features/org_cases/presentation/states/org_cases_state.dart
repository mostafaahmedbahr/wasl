enum OrgCasesStatus { initial, loading, loaded, error }

class OrgCasesState {
  const OrgCasesState({this.status = OrgCasesStatus.initial});

  final OrgCasesStatus status;

  OrgCasesState copyWith({ OrgCasesStatus? status }) =>
      OrgCasesState(status: status ?? this.status);
}
