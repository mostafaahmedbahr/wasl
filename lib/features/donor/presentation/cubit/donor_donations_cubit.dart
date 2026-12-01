import 'package:flutter_bloc/flutter_bloc.dart';

import '../states/donor_donations_state.dart';

class DonorDonationsCubit extends Cubit<DonorDonationsState> {
  DonorDonationsCubit() : super(const DonorDonationsState());

  void filterChanged(String filter) => emit(state.copyWith(filter: filter));

  void donationSelected(String id) =>
      emit(state.copyWith(selectedDonationId: id));
}
