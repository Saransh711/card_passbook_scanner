// lib/core/usecases/usecase.dart

// Layer: core — shared contract for all feature use cases.

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:scanner/core/error/failures.dart';

/// Single entry point for a use case: one [call] with [Params], [Either] result.
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Marker params for use cases that take no input; use `const NoParams()`.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => const <Object?>[];
}
