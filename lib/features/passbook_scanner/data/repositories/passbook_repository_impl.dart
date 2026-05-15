// lib/features/passbook_scanner/data/repositories/passbook_repository_impl.dart
// data layer

import 'package:dartz/dartz.dart';
import 'package:scanner/core/error/exceptions.dart';
import 'package:scanner/core/error/failures.dart';
import 'package:scanner/core/utils/logger.dart';
import 'package:scanner/features/passbook_scanner/data/datasources/passbook_ocr_datasource.dart';
import 'package:scanner/features/passbook_scanner/data/parsers/passbook_parser.dart';
import 'package:scanner/features/passbook_scanner/domain/entities/bank_details.dart';
import 'package:scanner/features/passbook_scanner/domain/repositories/passbook_repository.dart';

/// [PassbookRepository] backed by ML Kit OCR and the pure-Dart passbook parser.
final class PassbookRepositoryImpl implements PassbookRepository {
  PassbookRepositoryImpl({
    required PassbookOcrDataSource ocrDataSource,
    required PassbookParser passbookParser,
  })  : _ocrDataSource = ocrDataSource,
        _passbookParser = passbookParser;

  final PassbookOcrDataSource _ocrDataSource;
  final PassbookParser _passbookParser;

  @override
  Future<Either<Failure, String>> extractTextFromImage(String imagePath) async {
    try {
      final text = await _ocrDataSource.extractText(imagePath);
      return Right(text);
    } on OcrException catch (e) {
      AppLogger.e('Passbook OCR failed', error: e);
      if (e.message == kOcrBlurOrNoTextMessage) {
        return const Left(BlurOcrFailure());
      }
      return Left(OcrFailure(e.message));
    } catch (e, st) {
      AppLogger.e('Passbook OCR unexpected error', error: e, stackTrace: st);
      return Left(OcrFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, BankDetails>> parsePassbookFromText(
    String rawText,
  ) async {
    try {
      final details = _passbookParser.parsePassbook(rawText);
      return Right(details);
    } on ParseException catch (e) {
      AppLogger.w('Passbook parse failed: ${e.message}');
      return Left(ParseFailure(e.message));
    } catch (e, st) {
      AppLogger.e('Passbook parse unexpected error', error: e, stackTrace: st);
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
