// lib/features/card_scanner/domain/repositories/card_repository.dart
// domain layer

import 'package:dartz/dartz.dart';
import 'package:scanner/core/error/failures.dart';
import 'package:scanner/features/card_scanner/domain/entities/card_details.dart';

/// Contract for OCR extraction and card parsing (implemented in the data layer).
abstract class CardRepository {
  /// Runs text recognition on the image at [imagePath] and returns raw OCR text.
  Future<Either<Failure, String>> extractTextFromImage(String imagePath);

  /// Parses structured [CardDetails] from [rawText] produced by OCR or tests.
  Future<Either<Failure, CardDetails>> parseCardFromText(String rawText);
}
