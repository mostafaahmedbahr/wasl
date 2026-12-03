/// Enums whose values are persisted by a stable string (never `name`, so
/// Dart renames never break stored data).
abstract interface class BackendEnum {
  String get backendValue;
}

/// Parses a stored value back into an enum, falling back to [fallback] for
/// unknown or missing data. [aliases] maps legacy stored values.
T enumFromBackend<T extends BackendEnum>(
  List<T> values,
  Object? raw, {
  required T fallback,
  Map<String, T> aliases = const {},
}) {
  if (raw is! String) return fallback;
  for (final value in values) {
    if (value.backendValue == raw) return value;
  }
  return aliases[raw] ?? fallback;
}

/// Nullable variant for optional fields.
T? enumFromBackendOrNull<T extends BackendEnum>(List<T> values, Object? raw) {
  if (raw is! String) return null;
  for (final value in values) {
    if (value.backendValue == raw) return value;
  }
  return null;
}
