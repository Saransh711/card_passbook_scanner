// lib/features/passbook_scanner/presentation/bloc/passbook_scanner_bloc.dart
// presentation layer

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scanner/core/constants/app_strings.dart';
import 'package:scanner/core/error/failures.dart';
import 'package:scanner/features/passbook_scanner/domain/usecases/parse_passbook_usecase.dart';

import 'passbook_scanner_event.dart';
import 'passbook_scanner_state.dart';

/// Coordinates passbook image capture → OCR → parse using [ParsePassbookUseCase].
final class PassbookScannerBloc extends Bloc<PassbookScanEvent, PassbookScanState> {
  PassbookScannerBloc({required ParsePassbookUseCase parsePassbookUseCase})
      : _parsePassbookUseCase = parsePassbookUseCase,
        super(const PassbookScanInitial()) {
    on<PassbookScanStarted>(_onPassbookScanStarted);
    on<PassbookImageCaptured>(_onPassbookImageCaptured);
    on<PassbookScanReset>(_onPassbookScanReset);
  }

  final ParsePassbookUseCase _parsePassbookUseCase;

  void _onPassbookScanStarted(
    PassbookScanStarted event,
    Emitter<PassbookScanState> emit,
  ) {
    emit(const PassbookScanInitial());
  }

  Future<void> _onPassbookImageCaptured(
    PassbookImageCaptured event,
    Emitter<PassbookScanState> emit,
  ) async {
    emit(const PassbookScanLoading());
    final result = await _parsePassbookUseCase(
      ParsePassbookParams(imagePath: event.imagePath),
    );
    result.fold(
      (failure) {
        final message = failure is BlurOcrFailure
            ? AppStrings.imageTooBlurry
            : failure.message;
        emit(PassbookScanFailure(message: message));
      },
      (bankDetails) => emit(
        PassbookScanSuccess(
          bankDetails: bankDetails,
          imagePath: event.imagePath,
        ),
      ),
    );
  }

  void _onPassbookScanReset(
    PassbookScanReset event,
    Emitter<PassbookScanState> emit,
  ) {
    emit(const PassbookScanInitial());
  }
}
