// lib/features/card_scanner/data/repositories/card_repository_impl.dart
// data layer

import 'package:dartz/dartz.dart';
import 'package:scanner/core/error/exceptions.dart';
import 'package:scanner/core/error/failures.dart';
import 'package:scanner/core/utils/logger.dart';
import 'package:scanner/features/card_scanner/data/datasources/card_ocr_datasource.dart';
import 'package:scanner/features/card_scanner/data/parsers/card_parser.dart';
import 'package:scanner/features/card_scanner/domain/entities/card_details.dart';
import 'package:scanner/features/card_scanner/domain/repositories/card_repository.dart';

/// [CardRepository] backed by ML Kit OCR and the pure-Dart card parser.
final class CardRepositoryImpl implements CardRepository {
  CardRepositoryImpl({
    required CardOcrDataSource ocrDataSource,
    required CardParser cardParser,
  })  : _ocrDataSource = ocrDataSource,
        _cardParser = cardParser;

  final CardOcrDataSource _ocrDataSource;
  final CardParser _cardParser;

  @override
  Future<Either<Failure, String>> extractTextFromImage(String imagePath) async {
    try {
      final text = await _ocrDataSource.extractText(imagePath);
      return Right(text);
    } on OcrException catch (e) {
      AppLogger.e('Card OCR failed', error: e);
      if (e.message == kOcrBlurOrNoTextMessage) {
        return const Left(BlurOcrFailure());
      }
      return Left(OcrFailure(e.message));
    } catch (e, st) {
      AppLogger.e('Card OCR unexpected error', error: e, stackTrace: st);
      return Left(OcrFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CardDetails>> parseCardFromText(
    String rawText,
  ) async {
    try {
      final details = _cardParser.parseCard(rawText);
      return Right(details);
    } on ParseException catch (e) {
      AppLogger.w('Card parse failed: ${e.message}');
      return Left(ParseFailure(e.message));
    } catch (e, st) {
      AppLogger.e('Card parse unexpected error', error: e, stackTrace: st);
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
