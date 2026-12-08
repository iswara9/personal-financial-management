import '../../core/models/provider_types.dart';

/// Regex parsing of raw receipt text into candidate stock lines.
///
/// Not currently wired to anything. Receipts are now read by Claude from the
/// photo itself (see receipt_ai.dart), which works on web — where on-device
/// OCR does not exist at all — and gets the per-unit price and the product
/// name right far more often than a regex over OCR output can.
///
/// Kept, and kept tested, because it is the half of an offline path that is
/// hard to write: if an on-device OCR engine is ever added for Android, this
/// is what turns its text into lines, with no network and no API key.

/// Turns raw OCR text into candidate stock lines.
///
/// Split out from capture so it can be unit-tested against real receipt text
/// without a camera. Receipt layouts vary widely between retailers, so this is
/// best-effort by design — every result is meant to pass through a review
/// screen before being written to stock.
List<ParsedReceiptLine> parseReceiptText(String raw) {
  final lines = raw
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  // Skips totals, tax, change and similar summary rows, which otherwise parse
  // as if they were products.
  final summary = RegExp(
    r'\b(total|subtotal|sub total|tunai|kembali|kembalian|ppn|pajak|'
    r'diskon|discount|bayar|cash|change|npwp|kasir|struk)\b',
    caseSensitive: false,
  );

  // "<name> <qty> x <price>" or "<name> <qty> <price>", price allowing
  // Indonesian thousands separators (12.500 or 12,500).
  final withQty = RegExp(
    r'^(.+?)\s+(\d+(?:[.,]\d+)?)\s*(?:x|@|\*)?\s*([\d][\d.,]{2,})$',
    caseSensitive: false,
  );

  final results = <ParsedReceiptLine>[];
  for (final line in lines) {
    if (summary.hasMatch(line)) continue;

    final m = withQty.firstMatch(line);
    if (m == null) continue;

    final name = m.group(1)!.trim();
    if (name.length < 2) continue;

    final qty = double.tryParse(m.group(2)!.replaceAll(',', '.')) ?? 1;
    final price = int.tryParse(m.group(3)!.replaceAll(RegExp(r'[.,]'), ''));

    results.add(
      ParsedReceiptLine(
        name: name,
        quantity: qty <= 0 ? 1 : qty,
        unit: 'pcs',
        unitPrice: price,
      ),
    );
  }
  return results;
}
