// lib/features/card_scanner/presentation/bloc/card_scanner_bloc.dart
// presentation layer

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scanner/core/constants/app_strings.dart';
import 'package:scanner/core/error/failures.dart';
import 'package:scanner/features/card_scanner/domain/usecases/parse_card_usecase.dart';

import 'card_scanner_event.dart';
import 'card_scanner_state.dart';

/// Coordinates card image capture → OCR → parse using [ParseCardUseCase].
final class CardScannerBloc extends Bloc<CardScanEvent, CardScanState> {
  CardScannerBloc({required ParseCardUseCase parseCardUseCase})
      : _parseCardUseCase = parseCardUseCase,
        super(const CardScanInitial()) {
    on<CardScanStarted>(_onCardScanStarted);
    on<CardImageCaptured>(_onCardImageCaptured);
    on<CardScanReset>(_onCardScanReset);
  }

  final ParseCardUseCase _parseCardUseCase;

  /// Last successfully parsed PAN (digits) to block immediate re-scan of the same card.
  String? _lastScannedRawNumber;

  void _onCardScanStarted(
    CardScanStarted event,
    Emitter<CardScanState> emit,
  ) {
    emit(const CardScanInitial());
  }

  Future<void> _onCardImageCaptured(
    CardImageCaptured event,
    Emitter<CardScanState> emit,
  ) async {
    emit(const CardScanLoading());
    final result = await _parseCardUseCase(
      ParseCardParams(imagePath: event.imagePath),
    );
    result.fold(
      (failure) {
        final message = failure is BlurOcrFailure
            ? AppStrings.imageTooBlurry
            : failure.message;
        emit(CardScanFailure(message: message));
      },
      (cardDetails) {
        final raw = cardDetails.rawNumber;
        if (raw != null && raw == _lastScannedRawNumber) {
          emit(
            const CardScanFailure(message: AppStrings.duplicateScanDetected),
          );
          return;
        }
        _lastScannedRawNumber = raw;
        emit(
          CardScanSuccess(
            cardDetails: cardDetails,
            imagePath: event.imagePath,
          ),
        );
      },
    );
  }

  void _onCardScanReset(
    CardScanReset event,
    Emitter<CardScanState> emit,
  ) {
    _lastScannedRawNumber = null;
    emit(const CardScanInitial());
  }
}
