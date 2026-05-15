// lib/features/passbook_scanner/data/datasources/passbook_ocr_datasource.dart
// data layer

/// Abstraction over on-device OCR for passbook images.
abstract class PassbookOcrDataSource {
  /// Returns concatenated text from the image at [imagePath].
  Future<String> extractText(String imagePath);
}
