import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

const int _maxBytes = 1024 * 1024; // 1 MB

/// Max dimension (width or height) for book cover / uploads.
const int _maxDimension = 1024;

/// Target max bytes for uploads (keep under 1 MB to avoid limits).
const int _targetMaxBytes = 800 * 1024; // 800 KB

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

/// Compresses image for upload: resize to max [_maxDimension], then JPEG under [_targetMaxBytes].
/// Returns a new temp file with the compressed bytes, or null on failure.
/// Use this for all uploads so we never send large files.
Future<File?> compressImageForUpload(File file) async {
  try {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    img.Image current = decoded;

    // Resize so longest side is _maxDimension
    if (current.width > _maxDimension || current.height > _maxDimension) {
      final w = current.width;
      final h = current.height;
      if (w >= h) {
        current = img.copyResize(
          current,
          width: _maxDimension,
          height: (h * _maxDimension / w).round().clamp(1, 4096),
        );
      } else {
        current = img.copyResize(
          current,
          width: (w * _maxDimension / h).round().clamp(1, 4096),
          height: _maxDimension,
        );
      }
    }

    int quality = 82;
    List<int> encoded = img.encodeJpg(current, quality: quality);
    while (encoded.length > _targetMaxBytes && quality > 25) {
      quality -= 10;
      encoded = img.encodeJpg(current, quality: quality);
    }
    while (encoded.length > _targetMaxBytes && current.width > 200) {
      current = img.copyResize(
        current,
        width: (current.width * 0.85).round(),
        height: (current.height * 0.85).round(),
      );
      encoded = img.encodeJpg(current, quality: quality);
    }

    final out = File('${file.path}_upload.jpg');
    await out.writeAsBytes(encoded);
    return out;
  } catch (e, st) {
    debugPrint('compressImageForUpload: $e');
    debugPrintStack(stackTrace: st);
    return null;
  }
}
