import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/donor_home_repository.dart';
import '../states/donor_home_state.dart';

class DonorHomeCubit extends Cubit<DonorHomeState> {
  DonorHomeCubit(DonorHomeRepository repository)
      : _repository = repository,
        super(const DonorHomeState());

  final DonorHomeRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: DonorHomeStatus.loading));
    try {
      await _repository.fetch();
      emit(state.copyWith(status: DonorHomeStatus.loaded));
    } catch (_) {
      emit(state.copyWith(status: DonorHomeStatus.error));
    }
  }
}
