import '../../core/models/provider_types.dart';

/// Web build. Receipt scanning needs on-device OCR, which has no web
/// implementation, so the UI hides the entry point via `canScanReceipts`
/// and this is never reached.
Future<List<ParsedReceiptLine>> scanReceipt() async {
  throw UnsupportedError('Receipt scanning is only available on Android/iOS.');
}
