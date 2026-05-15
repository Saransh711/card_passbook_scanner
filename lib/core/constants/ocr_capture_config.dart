// lib/core/constants/ocr_capture_config.dart
// core — shared capture / OCR tuning for ML Kit pipelines.

/// Limits picked image size so embossed text stays ~16–24 px tall without OOM.
abstract final class OcrCaptureConfig {
  /// Max width for image_picker (height scales proportionally).
  static const double pickMaxWidth = 1920;

  /// JPEG quality for camera / gallery picks (0–100).
  static const int pickImageQuality = 85;

  /// Minimum recognised character count before treating the frame as unusable.
  static const int minRecognizerCharCount = 10;

  /// Contrast multiplier applied after grayscale preprocessing.
  static const double preprocessContrast = 1.15;
}
