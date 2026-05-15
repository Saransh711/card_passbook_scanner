// lib/core/utils/scan_image_picker.dart
// core — tuned [ImagePicker] settings for OCR-friendly captures.

import 'package:image_picker/image_picker.dart';
import 'package:scanner/core/constants/ocr_capture_config.dart';

/// Picks gallery / camera images sized for ML Kit (not full sensor resolution).
final class ScanImagePicker {
  ScanImagePicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<XFile?> pick(ImageSource source) => _picker.pickImage(
        source: source,
        maxWidth: OcrCaptureConfig.pickMaxWidth,
        imageQuality: OcrCaptureConfig.pickImageQuality,
      );
}
