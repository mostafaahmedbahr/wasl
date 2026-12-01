enum OrgReportsStatus { initial, loading, loaded, error }

class OrgReportsState {
  const OrgReportsState({this.status = OrgReportsStatus.initial});

  final OrgReportsStatus status;

  OrgReportsState copyWith({ OrgReportsStatus? status }) =>
      OrgReportsState(status: status ?? this.status);
}
