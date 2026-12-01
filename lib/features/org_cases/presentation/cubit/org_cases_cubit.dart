import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/org_cases_repository.dart';
import '../states/org_cases_state.dart';

class OrgCasesCubit extends Cubit<OrgCasesState> {
  OrgCasesCubit(OrgCasesRepository repository)
      : _repository = repository,
        super(const OrgCasesState());

  final OrgCasesRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: OrgCasesStatus.loading));
    try {
      await _repository.fetch();
      emit(state.copyWith(status: OrgCasesStatus.loaded));
    } catch (_) {
      emit(state.copyWith(status: OrgCasesStatus.error));
    }
  }
}
