// lib/features/card_scanner/data/datasources/card_ocr_datasource_impl.dart
// data layer

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:scanner/core/error/exceptions.dart';
import 'package:scanner/core/utils/logger.dart';
import 'package:scanner/core/utils/ml_kit_text_extractor.dart';
import 'package:scanner/features/card_scanner/data/datasources/card_ocr_datasource.dart';

/// ML Kit–backed OCR for card images on file (Latin script, preprocessed).
final class CardOcrDataSourceImpl implements CardOcrDataSource {
  CardOcrDataSourceImpl({MlKitTextExtractor? textExtractor})
      : _textExtractor = textExtractor ?? const MlKitTextExtractor();

  final MlKitTextExtractor _textExtractor;

  @override
  Future<String> extractText(String imagePath) async {
    try {
      return await _textExtractor.extractText(
        imagePath,
        scripts: const [
          TextRecognitionScript.latin,
          TextRecognitionScript.devanagiri,
        ],
      );
    } on OcrException {
      rethrow;
    } on Exception catch (e) {
      AppLogger.w('Card ML Kit OCR exception: $e');
      throw OcrException(e.toString());
    } catch (e, st) {
      AppLogger.e('Card ML Kit OCR failed', error: e, stackTrace: st);
      throw OcrException('OCR failed: $e');
    }
  }
}
