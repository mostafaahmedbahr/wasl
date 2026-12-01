import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/org_add_case_repository.dart';
import '../states/org_add_case_state.dart';

class OrgAddCaseCubit extends Cubit<OrgAddCaseState> {
  OrgAddCaseCubit(OrgAddCaseRepository repository)
      : _repository = repository,
        super(const OrgAddCaseState());

  final OrgAddCaseRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: OrgAddCaseStatus.loading));
    try {
      await _repository.fetch();
      emit(state.copyWith(status: OrgAddCaseStatus.loaded));
    } catch (_) {
      emit(state.copyWith(status: OrgAddCaseStatus.error));
    }
  }
}
