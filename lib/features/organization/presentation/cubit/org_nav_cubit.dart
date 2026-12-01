import 'package:flutter_bloc/flutter_bloc.dart';

import '../states/org_nav_state.dart';

class OrgNavCubit extends Cubit<OrgNavState> {
  OrgNavCubit() : super(const OrgNavState(OrgTab.home));

  void open(OrgTab tab) => emit(OrgNavState(tab));
}