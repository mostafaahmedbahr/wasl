import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/donor_cases_repository.dart';
import '../states/donor_cases_state.dart';

class DonorCasesCubit extends Cubit<DonorCasesState> {
  DonorCasesCubit(DonorCasesRepository repository)
      : _repository = repository,
        super(const DonorCasesState());

  final DonorCasesRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: DonorCasesStatus.loading));
    try {
      await _repository.fetch();
      emit(state.copyWith(status: DonorCasesStatus.loaded));
    } catch (_) {
      emit(state.copyWith(status: DonorCasesStatus.error));
    }
  }
}
