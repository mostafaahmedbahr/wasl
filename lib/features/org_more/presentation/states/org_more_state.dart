enum OrgMoreStatus { initial, loading, loaded, error }

class OrgMoreState {
  const OrgMoreState({this.status = OrgMoreStatus.initial});

  final OrgMoreStatus status;

  OrgMoreState copyWith({ OrgMoreStatus? status }) =>
      OrgMoreState(status: status ?? this.status);
}
