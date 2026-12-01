enum OrgHomeStatus { initial, loading, loaded, error }

class OrgHomeState {
  const OrgHomeState({this.status = OrgHomeStatus.initial});

  final OrgHomeStatus status;

  OrgHomeState copyWith({ OrgHomeStatus? status }) =>
      OrgHomeState(status: status ?? this.status);
}
