/// Reads a date from Firestore data, which may be a `Timestamp`, a
/// `DateTime`, an ISO-8601 string or milliseconds since epoch.
///
/// `Timestamp` is detected by duck typing (`toDate()`) so pure data models
/// do not need to import `cloud_firestore`.
DateTime? parseFlexibleDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  try {
    final dynamic timestamp = value;
    final date = timestamp.toDate();
    if (date is DateTime) return date;
  } catch (_) {
    // Not a Timestamp-like value.
  }
  return null;
}

/// Numeric fields may come back from Firestore as `int` or `double`.
double? parseDouble(Object? value) => switch (value) {
  final num number => number.toDouble(),
  final String text => double.tryParse(text),
  _ => null,
};

int? parseInt(Object? value) => switch (value) {
  final int number => number,
  final num number => number.toInt(),
  final String text => int.tryParse(text),
  _ => null,
};
