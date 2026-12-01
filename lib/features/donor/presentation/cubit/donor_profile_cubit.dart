import 'package:flutter_bloc/flutter_bloc.dart';

import '../states/donor_profile_state.dart';

class DonorProfileCubit extends Cubit<DonorProfileState> {
  DonorProfileCubit() : super(const DonorProfileState());

  void alertsToggled() =>
      emit(state.copyWith(donationAlerts: !state.donationAlerts));
}
