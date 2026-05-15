// lib/features/passbook_scanner/data/datasources/passbook_ocr_datasource_impl.dart
// data layer

import 'package:scanner/core/error/exceptions.dart';
import 'package:scanner/core/utils/logger.dart';
import 'package:scanner/core/utils/ml_kit_text_extractor.dart';
import 'package:scanner/features/passbook_scanner/data/datasources/passbook_ocr_datasource.dart';

/// ML Kit–backed OCR for passbook images (Latin + Devanagari, preprocessed).
final class PassbookOcrDataSourceImpl implements PassbookOcrDataSource {
  PassbookOcrDataSourceImpl({MlKitTextExtractor? textExtractor})
      : _textExtractor = textExtractor ?? const MlKitTextExtractor();

  final MlKitTextExtractor _textExtractor;

  @override
  Future<String> extractText(String imagePath) async {
    try {
      return await _textExtractor.extractLatinAndDevanagari(imagePath);
    } on OcrException {
      rethrow;
    } on Exception catch (e) {
      AppLogger.w('Passbook ML Kit OCR exception: $e');
      throw OcrException(e.toString());
    } catch (e, st) {
      AppLogger.e('Passbook ML Kit OCR failed', error: e, stackTrace: st);
      throw OcrException('OCR failed: $e');
    }
  }
}
