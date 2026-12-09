import 'package:excel/excel.dart' hide Border;

/// Readers for spreadsheet cells people filled in by hand.
///
/// Excel hands back the same value as a string, an int, a double or a date
/// depending on how the cell was typed and which program wrote the file, so
/// every read has to tolerate all of them.

String? sheetStr(List<Data?> row, int col) {
  if (col >= row.length) return null;
  return row[col]?.value?.toString();
}

String? sheetNonEmpty(String? s) =>
    (s == null || s.trim().isEmpty) ? null : s.trim();

/// True when every cell in [row] is empty.
///
/// Checking only for a null value is not enough: clearing a cell's contents in
/// Excel or Google Sheets leaves the cell behind holding an empty string, so a
/// row the user believes they deleted still arrives with cells in it. Treating
/// it as data produces an "Invalid date" error on a row that looks blank.
bool sheetRowIsBlank(List<Data?> row) =>
    row.every((c) => sheetNonEmpty(c?.value?.toString()) == null);

/// Reads a whole-rupiah amount, tolerating Indonesian thousands separators:
/// `1.000.000` and `1.000.000,50` both parse.
int? sheetInt(List<Data?> row, int col) {
  if (col >= row.length) return null;
  final v = row[col]?.value;
  if (v == null) return null;
  if (v is IntCellValue) return v.value;
  if (v is DoubleCellValue) return v.value.round();
  final s = v.toString().replaceAll('.', '').split(',').first.trim();
  return int.tryParse(s);
}

/// Reads a date as ISO-8601 `YYYY-MM-DD`. Returns the raw text unchanged when
/// it is not a date, so the caller can quote what the user actually typed in
/// the error message rather than a guess.
String? sheetDate(List<Data?> row, int col) {
  if (col >= row.length) return null;
  final v = row[col]?.value;
  if (v == null) return null;
  if (v is DateCellValue) {
    return '${v.year}-${v.month.toString().padLeft(2, '0')}-${v.day.toString().padLeft(2, '0')}';
  }
  if (v is DateTimeCellValue) {
    return '${v.year}-${v.month.toString().padLeft(2, '0')}-${v.day.toString().padLeft(2, '0')}';
  }
  final s = v.toString().trim();
  // A cleared cell reads as an empty string, not null. Returning it would make
  // a blank date look like an unparseable one and defeat any fallback.
  if (s.isEmpty) return null;
  if (RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(s)) return s.substring(0, 10);
  return s;
}
