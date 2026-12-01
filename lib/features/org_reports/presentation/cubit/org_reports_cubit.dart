import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/org_reports_repository.dart';
import '../states/org_reports_state.dart';

class OrgReportsCubit extends Cubit<OrgReportsState> {
  OrgReportsCubit(OrgReportsRepository repository)
      : _repository = repository,
        super(const OrgReportsState());

  final OrgReportsRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: OrgReportsStatus.loading));
    try {
      await _repository.fetch();
      emit(state.copyWith(status: OrgReportsStatus.loaded));
    } catch (_) {
      emit(state.copyWith(status: OrgReportsStatus.error));
    }
  }
}
