// lib/core/utils/ocr_image_preprocessor.dart
// core — normalise scan images before ML Kit (orientation, contrast).

import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:scanner/core/constants/ocr_capture_config.dart';
import 'package:scanner/core/utils/logger.dart';

/// Bakes EXIF orientation, converts to grayscale, and boosts contrast for OCR.
final class OcrImagePreprocessor {
  const OcrImagePreprocessor();
  /// Returns a path suitable for ML Kit: a new JPEG next to [sourcePath], or
  /// [sourcePath] when decode/preprocess fails.
  Future<String> prepareForOcr(String sourcePath) async {
    try {
      final bytes = await File(sourcePath).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        AppLogger.w('OCR preprocess: could not decode $sourcePath');
        return sourcePath;
      }

      final oriented = img.bakeOrientation(decoded);
      final grey = img.grayscale(oriented);
      final enhanced = img.adjustColor(
        grey,
        contrast: OcrCaptureConfig.preprocessContrast,
      );

      final encoded = img.encodeJpg(enhanced, quality: 92);
      final outPath = p.join(
        p.dirname(sourcePath),
        '${p.basenameWithoutExtension(sourcePath)}_ocr_prep.jpg',
      );
      await File(outPath).writeAsBytes(encoded, flush: true);
      return outPath;
    } catch (e, st) {
      AppLogger.e('OCR preprocess failed, using original', error: e, stackTrace: st);
      return sourcePath;
    }
  }
}
