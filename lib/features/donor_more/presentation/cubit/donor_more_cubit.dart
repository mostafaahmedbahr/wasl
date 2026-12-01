import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/donor_more_repository.dart';
import '../states/donor_more_state.dart';

class DonorMoreCubit extends Cubit<DonorMoreState> {
  DonorMoreCubit(DonorMoreRepository repository)
      : _repository = repository,
        super(const DonorMoreState());

  final DonorMoreRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: DonorMoreStatus.loading));
    try {
      await _repository.fetch();
      emit(state.copyWith(status: DonorMoreStatus.loaded));
    } catch (_) {
      emit(state.copyWith(status: DonorMoreStatus.error));
    }
  }
}
