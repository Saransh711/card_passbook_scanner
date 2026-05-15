// lib/features/passbook_scanner/domain/usecases/parse_passbook_usecase.dart
// domain layer

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:scanner/core/error/failures.dart';
import 'package:scanner/core/usecases/usecase.dart';
import 'package:scanner/features/passbook_scanner/domain/entities/bank_details.dart';
import 'package:scanner/features/passbook_scanner/domain/repositories/passbook_repository.dart';

/// Input for [ParsePassbookUseCase]: filesystem path to a passbook image.
final class ParsePassbookParams extends Equatable {
  const ParsePassbookParams({required this.imagePath});

  final String imagePath;

  @override
  List<Object?> get props => [imagePath];
}

/// Runs OCR on [ParsePassbookParams.imagePath], then parses [BankDetails] from the text.
final class ParsePassbookUseCase extends UseCase<BankDetails, ParsePassbookParams> {
  ParsePassbookUseCase(this._repository);

  final PassbookRepository _repository;

  @override
  Future<Either<Failure, BankDetails>> call(ParsePassbookParams params) async {
    final textEither =
        await _repository.extractTextFromImage(params.imagePath);
    return textEither.fold(
      (Failure failure) async => Left<Failure, BankDetails>(failure),
      _repository.parsePassbookFromText,
    );
  }
}
