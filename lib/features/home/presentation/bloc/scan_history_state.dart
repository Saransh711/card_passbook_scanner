// lib/features/home/presentation/bloc/scan_history_state.dart
// presentation layer

import 'package:equatable/equatable.dart';
import 'package:scanner/features/home/presentation/models/scan_history_entry.dart';

/// In-memory recent scans (newest first, capped at 10).
final class ScanHistoryState extends Equatable {
  const ScanHistoryState({this.entries = const []});

  final List<ScanHistoryEntry> entries;

  @override
  List<Object?> get props => [entries];
}
