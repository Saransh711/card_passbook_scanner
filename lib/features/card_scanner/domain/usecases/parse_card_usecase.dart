// lib/features/card_scanner/domain/usecases/parse_card_usecase.dart
// domain layer

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:scanner/core/error/failures.dart';
import 'package:scanner/core/usecases/usecase.dart';
import 'package:scanner/features/card_scanner/domain/entities/card_details.dart';
import 'package:scanner/features/card_scanner/domain/repositories/card_repository.dart';

/// Input for [ParseCardUseCase]: filesystem path to a card image.
final class ParseCardParams extends Equatable {
  const ParseCardParams({required this.imagePath});

  final String imagePath;

  @override
  List<Object?> get props => [imagePath];
}

/// Runs OCR on [ParseCardParams.imagePath], then parses [CardDetails] from the text.
final class ParseCardUseCase extends UseCase<CardDetails, ParseCardParams> {
  ParseCardUseCase(this._repository);

  final CardRepository _repository;

  @override
  Future<Either<Failure, CardDetails>> call(ParseCardParams params) async {
    final textEither =
        await _repository.extractTextFromImage(params.imagePath);
    return textEither.fold(
      (Failure failure) async => Left<Failure, CardDetails>(failure),
      _repository.parseCardFromText,
    );
  }
}
