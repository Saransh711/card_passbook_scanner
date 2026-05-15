// lib/features/home/presentation/bloc/scan_history_bloc.dart
// presentation layer

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scanner/features/card_scanner/domain/entities/card_details.dart';
import 'package:scanner/features/home/presentation/models/scan_history_entry.dart';
import 'package:scanner/features/passbook_scanner/domain/entities/bank_details.dart';

import 'scan_history_event.dart';
import 'scan_history_state.dart';

/// Keeps the last 10 successful scan results for the current app session.
final class ScanHistoryBloc extends Bloc<ScanHistoryEvent, ScanHistoryState> {
  ScanHistoryBloc() : super(const ScanHistoryState()) {
    on<ScanHistoryCardRecorded>(_onCardRecorded);
    on<ScanHistoryPassbookRecorded>(_onPassbookRecorded);
  }

  static const int _kMaxEntries = 10;

  void _onCardRecorded(
    ScanHistoryCardRecorded event,
    Emitter<ScanHistoryState> emit,
  ) {
    if (event.details == CardDetails.empty()) {
      return;
    }
    final entry = ScanHistoryCardEntry(details: event.details);
    _emitPrepended(emit, entry);
  }

  void _onPassbookRecorded(
    ScanHistoryPassbookRecorded event,
    Emitter<ScanHistoryState> emit,
  ) {
    if (event.details == BankDetails.empty()) {
      return;
    }
    final entry = ScanHistoryPassbookEntry(details: event.details);
    _emitPrepended(emit, entry);
  }

  void _emitPrepended(Emitter<ScanHistoryState> emit, ScanHistoryEntry entry) {
    final merged = <ScanHistoryEntry>[
      entry,
      ...state.entries,
    ].take(_kMaxEntries).toList(growable: false);
    emit(ScanHistoryState(entries: merged));
  }
}
