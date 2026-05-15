// lib/features/passbook_scanner/presentation/bloc/passbook_scanner_state.dart
// presentation layer

import 'package:equatable/equatable.dart';
import 'package:scanner/features/passbook_scanner/domain/entities/bank_details.dart';

/// Base type for passbook scanner BLoC states.
sealed class PassbookScanState extends Equatable {
  const PassbookScanState();

  @override
  List<Object?> get props => [];
}

/// No scan in progress; ready for capture or idle.
final class PassbookScanInitial extends PassbookScanState {
  const PassbookScanInitial();
}

/// OCR / parse pipeline is running.
final class PassbookScanLoading extends PassbookScanState {
  const PassbookScanLoading();
}

/// Parsed bank details and the source image path for preview.
final class PassbookScanSuccess extends PassbookScanState {
  const PassbookScanSuccess({
    required this.bankDetails,
    required this.imagePath,
  });

  final BankDetails bankDetails;
  final String imagePath;

  @override
  List<Object?> get props => [bankDetails, imagePath];
}

/// Scan or parse failed with a user-facing [message].
final class PassbookScanFailure extends PassbookScanState {
  const PassbookScanFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
