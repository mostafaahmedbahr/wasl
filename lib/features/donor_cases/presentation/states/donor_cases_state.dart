enum DonorCasesStatus { initial, loading, loaded, error }

class DonorCasesState {
  const DonorCasesState({this.status = DonorCasesStatus.initial});

  final DonorCasesStatus status;

  DonorCasesState copyWith({ DonorCasesStatus? status }) =>
      DonorCasesState(status: status ?? this.status);
}
