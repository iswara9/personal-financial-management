// Month names are ALWAYS English, regardless of device locale (AC-12).
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "25-Jan-2026" – used in tables, forms and PDF.
String formatTableDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}-${_months[d.month - 1]}-${d.year}';

/// Parses a "DD-MMM-YYYY" string back to DateTime.
DateTime parseTableDate(String s) {
  final parts = s.split('-');
  final day = int.parse(parts[0]);
  final month = _months.indexOf(parts[1]) + 1;
  final year = int.parse(parts[2]);
  return DateTime(year, month, day);
}

/// "Feb-26" – passthrough; period codes are already in this format.
String formatPeriodLabel(String periodCode) => periodCode;

/// "25-Jan-2026 14:30" – used in PDF export timestamp.
String formatExportTimestamp(DateTime d) {
  final date = formatTableDate(d);
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '$date $hh:$mm';
}

/// Converts a DateTime to an ISO-8601 date string "YYYY-MM-DD".
String toIsoDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Parses an ISO-8601 date string "YYYY-MM-DD" to DateTime (midnight local).
DateTime fromIsoDate(String s) {
  final parts = s.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
}
