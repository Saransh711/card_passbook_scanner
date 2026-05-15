// lib/core/error/failures.dart

import 'package:equatable/equatable.dart';

/// Domain-level failure with a user- or log-facing [message].
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class CameraFailure extends Failure {
  const CameraFailure(super.message);
}

final class OcrFailure extends Failure {
  const OcrFailure(super.message);
}

/// OCR ran but the image appears too blurry or devoid of readable text.
final class BlurOcrFailure extends Failure {
  const BlurOcrFailure() : super('');
}

final class ParseFailure extends Failure {
  const ParseFailure(super.message);
}

final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
