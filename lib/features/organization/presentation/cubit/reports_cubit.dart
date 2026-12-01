import 'package:flutter_bloc/flutter_bloc.dart';

import '../states/reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit() : super(const ReportsState());

  void typeChanged(String type) => emit(state.copyWith(type: type));

  void periodChanged(String period) => emit(state.copyWith(period: period));
}
