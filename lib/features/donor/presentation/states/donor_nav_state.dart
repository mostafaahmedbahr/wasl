enum DonorTab { home, cases, donations, profile }

class DonorNavState {
  const DonorNavState(this.tab);

  final DonorTab tab;

  DonorNavState copyWith(DonorTab tab) => DonorNavState(tab);
}
