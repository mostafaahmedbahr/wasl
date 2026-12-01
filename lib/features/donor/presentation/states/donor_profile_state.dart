class DonorProfileState {
  const DonorProfileState({this.donationAlerts = true});

  final bool donationAlerts;

  DonorProfileState copyWith({bool? donationAlerts}) =>
      DonorProfileState(donationAlerts: donationAlerts ?? this.donationAlerts);
}
