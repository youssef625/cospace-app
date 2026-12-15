import 'dart:convert';
import 'dart:typed_data';

Future<String> compressImageToDataUri(
  Uint8List bytes, {
  String mimeType = 'image/jpeg',
  int maxWidth = 800,
  int maxHeight = 600,
  double quality = 0.65,
}) async {
  return 'data:image/jpeg;base64,${base64Encode(bytes)}';
}
