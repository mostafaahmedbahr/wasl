import 'package:flutter_bloc/flutter_bloc.dart';

import '../states/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(const SettingsState());

  void caseAlertsToggled() =>
      emit(state.copyWith(caseAlerts: !state.caseAlerts));

  void privacyMaskToggled() =>
      emit(state.copyWith(privacyMask: !state.privacyMask));
}
