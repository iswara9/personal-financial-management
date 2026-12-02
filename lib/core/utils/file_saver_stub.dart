import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<void> downloadBytes(String fileName, Uint8List bytes) async {
  await FilePicker.platform.saveFile(
    dialogTitle: 'Save $fileName',
    fileName: fileName,
    bytes: bytes,
    type: FileType.custom,
    allowedExtensions: ['xlsx'],
  );
}

Future<void> saveFileAs(
  String fileName,
  Uint8List bytes,
  List<String> extensions,
) async {
  await FilePicker.platform.saveFile(
    dialogTitle: 'Save $fileName',
    fileName: fileName,
    bytes: bytes,
    type: FileType.custom,
    allowedExtensions: extensions,
  );
}
