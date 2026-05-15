// lib/features/passbook_scanner/presentation/bloc/passbook_scanner_event.dart
// presentation layer

import 'package:equatable/equatable.dart';

/// Base type for passbook scanner BLoC events.
sealed class PassbookScanEvent extends Equatable {
  const PassbookScanEvent();

  @override
  List<Object?> get props => [];
}

/// Fired when the user enters the passbook scan flow (optional UI sync).
final class PassbookScanStarted extends PassbookScanEvent {
  const PassbookScanStarted();
}

/// Fired after a passbook image is available on disk at [imagePath].
final class PassbookImageCaptured extends PassbookScanEvent {
  const PassbookImageCaptured({required this.imagePath});

  final String imagePath;

  @override
  List<Object?> get props => [imagePath];
}

/// Clears scan state and returns to the initial screen state.
final class PassbookScanReset extends PassbookScanEvent {
  const PassbookScanReset();
}
