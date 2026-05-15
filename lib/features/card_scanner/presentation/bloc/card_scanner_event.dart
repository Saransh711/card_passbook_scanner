// lib/features/card_scanner/presentation/bloc/card_scanner_event.dart
// presentation layer

import 'package:equatable/equatable.dart';

/// Base type for card scanner BLoC events.
sealed class CardScanEvent extends Equatable {
  const CardScanEvent();

  @override
  List<Object?> get props => [];
}

/// Fired when the user enters the card scan flow (optional UI sync).
final class CardScanStarted extends CardScanEvent {
  const CardScanStarted();
}

/// Fired after a card image is available on disk at [imagePath].
final class CardImageCaptured extends CardScanEvent {
  const CardImageCaptured({required this.imagePath});

  final String imagePath;

  @override
  List<Object?> get props => [imagePath];
}

/// Clears scan state and returns to the initial screen state.
final class CardScanReset extends CardScanEvent {
  const CardScanReset();
}
