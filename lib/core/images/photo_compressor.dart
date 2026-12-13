import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

/// A photo made ready for upload: always JPEG, at most [PhotoCompressor.maxSide] px on its longest side.
class CompressedPhoto {
  const CompressedPhoto({required this.bytes, required this.width, required this.height, required this.originalSize});

  final Uint8List bytes;
  final int width;
  final int height;

  /// Size of the picked file before compression, for "8.4 MB → 620 KB".
  final int originalSize;

  static const contentType = 'image/jpeg';
}

/// Shrinks and re-encodes shop photos on the device before upload: small files upload fast on slow networks
/// and load fast for customers. The result is exactly what gets uploaded, so previews show it.
///
/// Decoding and scaling use the platform's image decoder (dart:ui, also on web); JPEG encoding uses
/// package:image in a background isolate (inline on web). Transparent areas become white. The new file has
/// no EXIF data, so no location is shared.
class PhotoCompressor {
  const PhotoCompressor({this.maxSide = 1280, this.quality = 75});

  final int maxSide;

  /// JPEG quality, 1–100.
  final int quality;

  /// Throws if [input] isn't an image the platform can decode.
  Future<CompressedPhoto> compress(Uint8List input) async {
    final codec = await ui.instantiateImageCodec(input);
    final source = (await codec.getNextFrame()).image;
    codec.dispose();

    final scale = math.min(1.0, maxSide / math.max(source.width, source.height));
    final w = math.max(1, (source.width * scale).round());
    final h = math.max(1, (source.height * scale).round());

    final recorder = ui.PictureRecorder();
    final dst = ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble());
    ui.Canvas(recorder)
      ..drawRect(dst, ui.Paint()..color = const ui.Color(0xFFFFFFFF))
      ..drawImageRect(
        source,
        ui.Rect.fromLTWH(0, 0, source.width.toDouble(), source.height.toDouble()),
        dst,
        ui.Paint()..filterQuality = ui.FilterQuality.high,
      );
    final picture = recorder.endRecording();
    final scaled = await picture.toImage(w, h);
    picture.dispose();
    source.dispose();
    final rgba = await scaled.toByteData(format: ui.ImageByteFormat.rawRgba);
    scaled.dispose();
    if (rgba == null) throw StateError('Could not read the image pixels');

    final jpeg = await compute(_encodeJpeg, (rgba.buffer.asUint8List(), w, h, quality));
    return CompressedPhoto(bytes: jpeg, width: w, height: h, originalSize: input.length);
  }
}

Uint8List _encodeJpeg((Uint8List, int, int, int) args) {
  final (pixels, w, h, quality) = args;
  final image = img.Image.fromBytes(width: w, height: h, bytes: pixels.buffer, numChannels: 4);
  return img.encodeJpg(image, quality: quality);
}

/// Swapped for a pass-through fake in widget tests.
final photoCompressorProvider = Provider<PhotoCompressor>((_) => const PhotoCompressor());

/// "620 KB", "8.4 MB".
String formatBytes(int bytes) {
  if (bytes < 1024 * 1024) return '${math.max(1, (bytes / 1024).round())} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
