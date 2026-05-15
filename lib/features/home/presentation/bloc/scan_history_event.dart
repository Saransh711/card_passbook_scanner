// lib/features/home/presentation/bloc/scan_history_event.dart
// presentation layer

import 'package:equatable/equatable.dart';
import 'package:scanner/features/card_scanner/domain/entities/card_details.dart';
import 'package:scanner/features/passbook_scanner/domain/entities/bank_details.dart';

/// Events for the scan history BLoC.
sealed class ScanHistoryEvent extends Equatable {
  const ScanHistoryEvent();

  @override
  List<Object?> get props => [];
}

/// Append a card scan to the front of the rolling history (max 10).
final class ScanHistoryCardRecorded extends ScanHistoryEvent {
  const ScanHistoryCardRecorded(this.details);

  final CardDetails details;

  @override
  List<Object?> get props => [details];
}

/// Append a passbook scan to the front of the rolling history (max 10).
final class ScanHistoryPassbookRecorded extends ScanHistoryEvent {
  const ScanHistoryPassbookRecorded(this.details);

  final BankDetails details;

  @override
  List<Object?> get props => [details];
}
