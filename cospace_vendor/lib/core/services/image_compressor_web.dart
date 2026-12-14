import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:web/web.dart' as web;

/// Compresses picked image bytes on Flutter Web using an offscreen HTML canvas.
Future<String> compressImageToDataUri(
  Uint8List bytes, {
  String mimeType = 'image/jpeg',
  int maxWidth = 800,
  int maxHeight = 600,
  double quality = 0.65,
}) async {
  final resolvedMime = _resolveMimeType(bytes, mimeType);
  final blob = resolvedMime.isNotEmpty
      ? web.Blob(
          <JSUint8Array>[bytes.toJS].toJS,
          web.BlobPropertyBag(type: resolvedMime),
        )
      : web.Blob(<JSUint8Array>[bytes.toJS].toJS);
  final objectUrl = web.URL.createObjectURL(blob);

  try {
    final image = web.HTMLImageElement();
    final loadCompleter = Completer<void>();

    image.onLoad.first.then((_) {
      if (!loadCompleter.isCompleted) loadCompleter.complete();
    });
    image.onError.first.then((_) {
      if (!loadCompleter.isCompleted) {
        loadCompleter.completeError(
          Exception('Unable to decode selected image.'),
        );
      }
    });

    image.src = objectUrl;
    await loadCompleter.future;

    var dataUri = _renderJpegDataUri(
      image,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      quality: quality,
    );

    if (dataUri.length > 750000) {
      dataUri = _renderJpegDataUri(
        image,
        maxWidth: 640,
        maxHeight: 480,
        quality: 0.5,
      );
    }

    return dataUri;
  } finally {
    web.URL.revokeObjectURL(objectUrl);
  }
}

String _renderJpegDataUri(
  web.HTMLImageElement image, {
  required int maxWidth,
  required int maxHeight,
  required double quality,
}) {
  final naturalWidth = image.naturalWidth;
  final naturalHeight = image.naturalHeight;
  if (naturalWidth <= 0 || naturalHeight <= 0) {
    throw Exception('Selected image has invalid dimensions.');
  }

  final scale = math.min(
    1.0,
    math.min(maxWidth / naturalWidth, maxHeight / naturalHeight),
  );
  final targetWidth = math.max(1, (naturalWidth * scale).round());
  final targetHeight = math.max(1, (naturalHeight * scale).round());

  final canvas = web.HTMLCanvasElement()
    ..width = targetWidth
    ..height = targetHeight;

  final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
  if (ctx == null) {
    throw Exception('Canvas 2D context is unavailable.');
  }
  ctx.fillStyle = '#FFFFFF'.toJS;
  ctx.fillRect(0, 0, targetWidth.toDouble(), targetHeight.toDouble());
  ctx.drawImage(image, 0, 0, targetWidth.toDouble(), targetHeight.toDouble());
  return canvas.toDataURL('image/jpeg', quality.toJS);
}

String _resolveMimeType(Uint8List bytes, String hint) {
  if (bytes.length >= 4 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return 'image/png';
  }
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return 'image/jpeg';
  }
  if (bytes.length >= 4 &&
      bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x38) {
    return 'image/gif';
  }
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }
  final trimmedHint = hint.trim();
  if (trimmedHint.isNotEmpty) return trimmedHint;
  return '';
}
