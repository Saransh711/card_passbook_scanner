// lib/features/home/presentation/models/scan_history_entry.dart
// presentation layer

import 'package:equatable/equatable.dart';
import 'package:scanner/features/card_scanner/domain/entities/card_details.dart';
import 'package:scanner/features/passbook_scanner/domain/entities/bank_details.dart';

/// One item in the in-memory recent-scan list (card or passbook).
sealed class ScanHistoryEntry extends Equatable {
  const ScanHistoryEntry();

  @override
  List<Object?> get props => [];
}

/// Successful card scan summary for history.
final class ScanHistoryCardEntry extends ScanHistoryEntry {
  const ScanHistoryCardEntry({required this.details});

  final CardDetails details;

  @override
  List<Object?> get props => [details];
}

/// Successful passbook scan summary for history.
final class ScanHistoryPassbookEntry extends ScanHistoryEntry {
  const ScanHistoryPassbookEntry({required this.details});

  final BankDetails details;

  @override
  List<Object?> get props => [details];
}
