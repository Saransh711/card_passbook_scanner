// lib/features/card_scanner/data/datasources/card_ocr_datasource.dart
// data layer

/// Contract for on-device OCR over a card image file.
abstract class CardOcrDataSource {
  /// Returns raw text from the image at [imagePath] (newlines between blocks).
  Future<String> extractText(String imagePath);
}
