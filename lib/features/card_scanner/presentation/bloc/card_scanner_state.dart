// lib/features/card_scanner/presentation/bloc/card_scanner_state.dart
// presentation layer

import 'package:equatable/equatable.dart';
import 'package:scanner/features/card_scanner/domain/entities/card_details.dart';

/// Base type for card scanner BLoC states.
sealed class CardScanState extends Equatable {
  const CardScanState();

  @override
  List<Object?> get props => [];
}

/// No scan in progress; ready for capture or idle.
final class CardScanInitial extends CardScanState {
  const CardScanInitial();
}

/// OCR / parse pipeline is running.
final class CardScanLoading extends CardScanState {
  const CardScanLoading();
}

/// Parsed card details and the source image path for preview.
final class CardScanSuccess extends CardScanState {
  const CardScanSuccess({
    required this.cardDetails,
    required this.imagePath,
  });

  final CardDetails cardDetails;
  final String imagePath;

  @override
  List<Object?> get props => [cardDetails, imagePath];
}

/// Scan or parse failed with a user-facing [message].
final class CardScanFailure extends CardScanState {
  const CardScanFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
