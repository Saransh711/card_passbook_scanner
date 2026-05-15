// lib/features/passbook_scanner/domain/repositories/passbook_repository.dart
// domain layer

import 'package:dartz/dartz.dart';
import 'package:scanner/core/error/failures.dart';
import 'package:scanner/features/passbook_scanner/domain/entities/bank_details.dart';

/// Contract for OCR extraction and passbook parsing (implemented in the data layer).
abstract class PassbookRepository {
  /// Runs text recognition on the image at [imagePath] and returns raw OCR text.
  Future<Either<Failure, String>> extractTextFromImage(String imagePath);

  /// Parses structured [BankDetails] from [rawText] produced by OCR or tests.
  Future<Either<Failure, BankDetails>> parsePassbookFromText(String rawText);
}
