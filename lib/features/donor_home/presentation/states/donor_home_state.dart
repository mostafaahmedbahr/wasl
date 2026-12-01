enum DonorHomeStatus { initial, loading, loaded, error }

class DonorHomeState {
  const DonorHomeState({this.status = DonorHomeStatus.initial});

  final DonorHomeStatus status;

  DonorHomeState copyWith({ DonorHomeStatus? status }) =>
      DonorHomeState(status: status ?? this.status);
}
