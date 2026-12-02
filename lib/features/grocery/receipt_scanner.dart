import 'package:flutter/foundation.dart';

import '../../core/models/provider_types.dart';

// Resolves to the mobile implementation only where dart:io exists. The web
// build compiles the stub instead, so ML Kit — which takes dart:io File types
// and therefore cannot be compiled for web at all — never enters the bundle.
import 'receipt_scanner_stub.dart'
    if (dart.library.io) 'receipt_scanner_mobile.dart' as impl;

/// Whether this device can scan receipts.
///
/// kIsWeb is checked first and deliberately: opening the web app in Chrome on
/// a phone reports TargetPlatform.android, so a platform-only check would show
/// a scan button that cannot work.
bool get canScanReceipts =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Captures a receipt and returns the lines parsed from it.
///
/// Returns an empty list if the user cancelled. Throws
/// [UnsupportedError] where [canScanReceipts] is false.
Future<List<ParsedReceiptLine>> scanReceipt() => impl.scanReceipt();
