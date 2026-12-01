import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/donor_donations_repository.dart';
import '../states/donor_donations_state.dart';

class DonorDonationsCubit extends Cubit<DonorDonationsState> {
  DonorDonationsCubit(DonorDonationsRepository repository)
      : _repository = repository,
        super(const DonorDonationsState());

  final DonorDonationsRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: DonorDonationsStatus.loading));
    try {
      await _repository.fetch();
      emit(state.copyWith(status: DonorDonationsStatus.loaded));
    } catch (_) {
      emit(state.copyWith(status: DonorDonationsStatus.error));
    }
  }
}
