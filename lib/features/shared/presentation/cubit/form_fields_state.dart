class FormFieldsState {
  const FormFieldsState({this.values = const <String, String>{}});

  final Map<String, String> values;

  String valueOf(String key) => values[key] ?? '';

  FormFieldsState copyWith(String key, String value) => FormFieldsState(
        values: <String, String>{...values, key: value},
      );
}
