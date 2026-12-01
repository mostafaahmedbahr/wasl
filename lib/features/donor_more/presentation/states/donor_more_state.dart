enum DonorMoreStatus { initial, loading, loaded, error }

class DonorMoreState {
  const DonorMoreState({this.status = DonorMoreStatus.initial});

  final DonorMoreStatus status;

  DonorMoreState copyWith({ DonorMoreStatus? status }) =>
      DonorMoreState(status: status ?? this.status);
}
