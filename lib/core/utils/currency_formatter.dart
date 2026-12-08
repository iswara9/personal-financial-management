import 'package:flutter/services.dart';

/// Formats an integer with '.' as thousands separator and no prefix.
/// e.g. 1000000 → "1.000.000", 50000 → "50.000", 0 → "0"
String formatNumber(int n) {
  final abs = n.abs();
  final s = abs.toString();
  final buf = StringBuffer();
  final start = s.length % 3;
  if (start > 0) buf.write(s.substring(0, start));
  for (var i = start; i < s.length; i += 3) {
    if (buf.isNotEmpty) buf.write('.');
    buf.write(s.substring(i, i + 3));
  }
  final formatted = buf.isEmpty ? '0' : buf.toString();
  return n < 0 ? '-$formatted' : formatted;
}

/// Formats an integer rupiah amount as "Rp 1.000.000".
String formatRupiah(int amount) =>
    '${amount < 0 ? '-' : ''}Rp ${formatNumber(amount.abs())}';

/// Parses "Rp 35.000.000" (or plain "35.000.000") back to an integer.
/// Returns null if unparseable.
int? parseRupiah(String formatted) {
  final cleaned = formatted
      .replaceAll('Rp', '')
      .replaceAll('.', '')
      .replaceAll(' ', '')
      .replaceAll('-', '');
  final value = int.tryParse(cleaned);
  if (value == null) return null;
  return formatted.trimLeft().startsWith('-') ? -value : value;
}

/// TextInputFormatter that formats digits with '.' as thousands separator.
/// Replaces FilteringTextInputFormatter.digitsOnly on amount fields.
/// Reading back: strip dots with .replaceAll('.', '') before int.parse().
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Everything that is not a digit goes, not just the separators this
    // formatter itself inserts. `keyboardType: number` only changes which
    // keyboard a phone offers — on desktop, and with a hardware keyboard,
    // letters reach the field and would sit there until the validator
    // rejected them on save.
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final formatted = _insertDots(digitsOnly);

    // Keep cursor after the same number of digits as before formatting
    final cursorOffset = newValue.selection.end.clamp(0, newValue.text.length);
    final digitsBeforeCursor =
        newValue.text.substring(0, cursorOffset).replaceAll('.', '').length;

    int newCursor = formatted.length;
    int counted = 0;
    for (var i = 0; i < formatted.length; i++) {
      if (formatted[i] != '.') {
        counted++;
        if (counted == digitsBeforeCursor) {
          newCursor = i + 1;
          break;
        }
      }
    }
    if (digitsBeforeCursor == 0) newCursor = 0;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newCursor),
    );
  }

  static String _insertDots(String digits) {
    final buf = StringBuffer();
    final start = digits.length % 3;
    if (start > 0) buf.write(digits.substring(0, start));
    for (var i = start; i < digits.length; i += 3) {
      if (buf.isNotEmpty) buf.write('.');
      buf.write(digits.substring(i, i + 3));
    }
    return buf.isEmpty ? '' : buf.toString();
  }
}
