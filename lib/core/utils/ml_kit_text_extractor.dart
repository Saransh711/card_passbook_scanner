// lib/core/utils/ml_kit_text_extractor.dart
// core — ML Kit text recognition with script selection and blur gate.

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:scanner/core/constants/ocr_capture_config.dart';
import 'package:scanner/core/error/exceptions.dart';
import 'package:scanner/core/utils/ocr_image_preprocessor.dart';

/// Runs on-device OCR via ML Kit on a prepared image file.
final class MlKitTextExtractor {
  const MlKitTextExtractor({OcrImagePreprocessor? preprocessor})
      : _preprocessor = preprocessor ?? const OcrImagePreprocessor();

  final OcrImagePreprocessor _preprocessor;

  /// Recognises text using one or more [scripts] (e.g. Latin only, or Latin +
  /// Devanagari for bilingual passbooks). Block lines are merged in scan order.
  Future<String> extractText(
    String imagePath, {
    required List<TextRecognitionScript> scripts,
    bool enforceMinCharCount = true,
  }) async {
    final preparedPath = await _preprocessor.prepareForOcr(imagePath);
    final inputImage = InputImage.fromFilePath(preparedPath);

    final mergedLines = <String>[];
    final seenLines = <String>{};

    for (final script in scripts) {
      final recognizer = TextRecognizer(script: script);
      try {
        final recognized = await recognizer.processImage(inputImage);
        for (final block in recognized.blocks) {
          final line = block.text.trim();
          if (line.isEmpty || seenLines.contains(line)) {
            continue;
          }
          seenLines.add(line);
          mergedLines.add(line);
        }
      } finally {
        await recognizer.close();
      }
    }

    final text = mergedLines.join('\n');
    if (enforceMinCharCount &&
        text.length < OcrCaptureConfig.minRecognizerCharCount) {
      throw const OcrException(kOcrBlurOrNoTextMessage);
    }
    return text;
  }

  /// Latin-only OCR (cards and Latin-heavy passbook fields).
  Future<String> extractLatin(String imagePath) => extractText(
        imagePath,
        scripts: const [TextRecognitionScript.latin],
      );

  /// Latin + Devanagari for Indian passbooks (IFSC/account + Hindi labels).
  Future<String> extractLatinAndDevanagari(String imagePath) => extractText(
        imagePath,
        scripts: const [
          TextRecognitionScript.latin,
          TextRecognitionScript.devanagiri,
        ],
      );
}
