import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// One picked receipt image, in memory.
class PickedReceipt {
  final Uint8List bytes;

  /// An `image/*` type the Claude API accepts.
  final String mediaType;

  final String fileName;

  const PickedReceipt({
    required this.bytes,
    required this.mediaType,
    required this.fileName,
  });
}

/// Media types the vision API accepts, by file extension.
const Map<String, String> _mediaTypes = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'gif': 'image/gif',
  'webp': 'image/webp',
};

/// Whether a receipt can be uploaded here.
///
/// True everywhere: `file_picker` has a web implementation, which is what
/// makes the desktop/web build the primary place to do this. The import screen
/// already relies on the same `withData: true` path for .xlsx files.
bool get canUploadReceipt => true;

/// Asks the user for a receipt image. Returns null if they cancelled.
///
/// Throws [FormatException] if the file came back without bytes, which on web
/// means the browser refused to read it.
Future<PickedReceipt?> pickReceiptImage() async {
  // allowedExtensions rather than FileType.image, because the extension is
  // also what the media type is derived from — FileType.image would let
  // through a HEIC from an iPhone, which the API does not accept, and the
  // failure would then come back as an opaque 400 from the server.
  final result = await FilePicker.platform.pickFiles(
    dialogTitle: 'Select a receipt photo',
    type: FileType.custom,
    allowedExtensions: _mediaTypes.keys.toList(),
    // Required on web, where there is no file path to read from afterwards.
    withData: true,
  );
  if (result == null || result.files.isEmpty) return null;

  final file = result.files.first;
  final bytes = file.bytes;
  if (bytes == null) {
    throw const FormatException('Could not read that image.');
  }

  final extension = (file.extension ?? '').toLowerCase();
  final mediaType = _mediaTypes[extension];
  if (mediaType == null) {
    throw FormatException(
      'FinLife can read JPG, PNG, GIF and WebP receipts. '
      '${extension.isEmpty ? 'That file' : '.$extension'} is not supported — '
      'on an iPhone, set Settings → Camera → Formats to "Most Compatible".',
    );
  }

  return PickedReceipt(
    bytes: bytes,
    mediaType: mediaType,
    fileName: file.name,
  );
}
