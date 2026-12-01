import 'package:flutter_bloc/flutter_bloc.dart';

import 'form_fields_state.dart';

/// Holds lightweight form text without TextEditingControllers or setState.
class FormFieldsCubit extends Cubit<FormFieldsState> {
  FormFieldsCubit() : super(const FormFieldsState());

  void changed(String key, String value) =>
      emit(state.copyWith(key, value.trim()));
}
