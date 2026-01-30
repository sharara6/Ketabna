import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:ketabna/core/utils/image_compression.dart';

void main() {
  group('compressImageUnder1MB', () {
    test('returns non-null for valid small image', () async {
      // Create a tiny 10x10 JPEG in a temp file
      final image = img.Image(width: 10, height: 10);
      for (var y = 0; y < 10; y++) {
        for (var x = 0; x < 10; x++) {
          image.setPixelRgba(x, y, 100, 150, 200, 255);
        }
      }
      final bytes = img.encodeJpg(image);
      final tempDir = Directory.systemTemp.createTempSync('ketabna_test_');
      final file = File('${tempDir.path}/test.jpg')..writeAsBytesSync(bytes);

      addTearDown(() {
        try {
          tempDir.deleteSync(recursive: true);
        } catch (_) {}
      });

      final result = await compressImageUnder1MB(file);
      expect(result, isNotNull);
      expect(result!.existsSync(), isTrue);
      final size = await result.length();
      expect(size, lessThanOrEqualTo(1024 * 1024)); // <= 1 MB
    });

    test('returns file with .jpg in path', () async {
      final image = img.Image(width: 5, height: 5);
      final bytes = img.encodeJpg(image);
      final tempDir = Directory.systemTemp.createTempSync('ketabna_img_');
      final file = File('${tempDir.path}/test.jpg')..writeAsBytesSync(bytes);
      addTearDown(() {
        try {
          tempDir.deleteSync(recursive: true);
        } catch (_) {}
      });

      final result = await compressImageUnder1MB(file);
      expect(result, isNotNull);
      expect(result!.path, contains('_compressed'));
      expect(result.path, endsWith('.jpg'));
    });
  });
}
