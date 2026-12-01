class DonorDonationsState {
  const DonorDonationsState({this.filter = 'all', this.selectedDonationId});

  final String filter;
  final String? selectedDonationId;

  DonorDonationsState copyWith({String? filter, String? selectedDonationId}) =>
      DonorDonationsState(
        filter: filter ?? this.filter,
        selectedDonationId: selectedDonationId ?? this.selectedDonationId,
      );
}
