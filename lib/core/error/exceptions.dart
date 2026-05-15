// lib/core/error/exceptions.dart

/// Raw exceptions thrown by data sources before mapping to domain failures.
///
/// Dart’s [Exception] only exposes factory constructors, so it cannot be
/// subclassed with a generative constructor. These types implement
/// [Exception] and carry a [message] instead.
final class CameraException implements Exception {
  const CameraException(this.message);

  final String message;

  @override
  String toString() => 'CameraException: $message';
}

/// Message used when ML Kit returns too little text (blur / empty frame).
///
/// Card repository maps this value to a dedicated blur failure for the UI.
const String kOcrBlurOrNoTextMessage = 'Image too blurry or no text detected';

final class OcrException implements Exception {
  const OcrException(this.message);

  final String message;

  @override
  String toString() => 'OcrException: $message';
}

final class ParseException implements Exception {
  const ParseException(this.message);

  final String message;

  @override
  String toString() => 'ParseException: $message';
}

final class PermissionException implements Exception {
  const PermissionException(this.message);

  final String message;

  @override
  String toString() => 'PermissionException: $message';
}
