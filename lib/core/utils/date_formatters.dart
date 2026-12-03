/// Date formats shared by forms, Firestore documents and summaries.
library;

/// `YYYY-MM-DD` for Firestore and stable display.
String formatDateOnly(DateTime? date) {
  if (date == null) return '';
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

/// `DD/MM/YYYY` for the Arabic-first UI.
String formatDisplayDate(DateTime? date) {
  if (date == null) return '';
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year.toString().padLeft(4, '0')}';
}
