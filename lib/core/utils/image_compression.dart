import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

const int _maxBytes = 1024 * 1024; // 1 MB

/// Compresses [file] to under 1 MB (JPEG). Returns a new temp file or null on failure.
Future<File?> compressImageUnder1MB(File file) async {
  try {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    img.Image current = decoded;

    int quality = 85;
    List<int> encoded = img.encodeJpg(current, quality: quality);
    while (encoded.length > _maxBytes && quality > 20) {
      quality -= 10;
      encoded = img.encodeJpg(current, quality: quality);
    }
    if (encoded.length > _maxBytes) {
      current = img.copyResize(current, width: (current.width * 0.7).round(), height: (current.height * 0.7).round());
      encoded = img.encodeJpg(current, quality: 75);
    }
    while (encoded.length > _maxBytes && current.width > 100) {
      current = img.copyResize(current, width: (current.width * 0.8).round(), height: (current.height * 0.8).round());
      encoded = img.encodeJpg(current, quality: 70);
    }

    final out = File('${file.path}_compressed.jpg');
    await out.writeAsBytes(encoded);
    return out;
  } catch (e, st) {
    debugPrint('compressImageUnder1MB: $e');
    debugPrintStack(stackTrace: st);
    return null;
  }
}
