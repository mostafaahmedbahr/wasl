enum DonorDonationsStatus { initial, loading, loaded, error }

class DonorDonationsState {
  const DonorDonationsState({this.status = DonorDonationsStatus.initial});

  final DonorDonationsStatus status;

  DonorDonationsState copyWith({ DonorDonationsStatus? status }) =>
      DonorDonationsState(status: status ?? this.status);
}
