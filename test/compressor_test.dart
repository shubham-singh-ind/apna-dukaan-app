import 'dart:math';

import 'package:apna_dukaan_app/core/images/photo_compressor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  testWidgets('a large photo becomes a 1280 px JPEG, much smaller than the original', (tester) async {
    // Like a camera photo: 3000×2000, smooth colours with sensor-like noise, saved as a high-quality JPEG.
    final rnd = Random(1);
    final source = img.Image(width: 3000, height: 2000);
    for (final p in source) {
      final n = rnd.nextInt(24);
      p
        ..r = (p.x * 255 ~/ 3000 + n).clamp(0, 255)
        ..g = (p.y * 255 ~/ 2000 + n).clamp(0, 255)
        ..b = (128 + 60 * sin(p.x / 90) + n).round().clamp(0, 255);
    }
    final original = img.encodeJpg(source, quality: 95);

    final photo = (await tester.runAsync(() => const PhotoCompressor().compress(original)))!;

    expect(photo.width, 1280);
    expect(photo.height, 853);
    expect(photo.bytes.sublist(0, 3), [0xFF, 0xD8, 0xFF], reason: 'JPEG header');
    expect(photo.originalSize, original.length);
    expect(photo.bytes.length, lessThan(original.length ~/ 4));
    final decoded = img.decodeJpg(photo.bytes)!;
    expect((decoded.width, decoded.height), (1280, 853));
  });

  testWidgets('a small photo keeps its size; transparency becomes white', (tester) async {
    final source = img.Image(width: 400, height: 300, numChannels: 4); // fully transparent
    final photo = (await tester.runAsync(() => const PhotoCompressor().compress(img.encodePng(source))))!;
    expect((photo.width, photo.height), (400, 300));
    final px = img.decodeJpg(photo.bytes)!.getPixel(200, 150);
    expect(px.r, greaterThan(245));
    expect(px.g, greaterThan(245));
    expect(px.b, greaterThan(245));
  });

  test('formatBytes', () {
    expect(formatBytes(500), '1 KB');
    expect(formatBytes(620 * 1024), '620 KB');
    expect(formatBytes((8.4 * 1024 * 1024).round()), '8.4 MB');
  });
}
