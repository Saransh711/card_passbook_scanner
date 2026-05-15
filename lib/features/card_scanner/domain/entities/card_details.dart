// lib/features/card_scanner/domain/entities/card_details.dart
// domain layer

import 'package:equatable/equatable.dart';

/// Issuer family inferred from the primary account number (PAN) prefix.
enum CardType {
  visa,
  mastercard,
  amex,
  rupay,
  unknown;

  /// Detects card network from [number] using common BIN / IIN prefix rules.
  ///
  /// Non-digit characters are ignored. Empty or unrecognized input yields
  /// [CardType.unknown].
  static CardType fromNumber(String number) {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return CardType.unknown;
    }

    // American Express: 34 or 37 (15-digit PAN; check before other 3x rules).
    if (digits.startsWith('34') || digits.startsWith('37')) {
      return CardType.amex;
    }

    // Visa: first digit 4.
    if (digits.startsWith('4')) {
      return CardType.visa;
    }

    // Mastercard: 51–55 or 2221–2720 (ISO/IEC 7812 ranges).
    if (digits.length >= 2) {
      final two = int.tryParse(digits.substring(0, 2));
      if (two != null && two >= 51 && two <= 55) {
        return CardType.mastercard;
      }
    }
    if (digits.length >= 4) {
      final four = int.tryParse(digits.substring(0, 4));
      if (four != null && four >= 2221 && four <= 2720) {
        return CardType.mastercard;
      }
    }

    // RuPay (NPCI) — domestic Indian debit/credit/prepaid IIN ranges.
    if (digits.startsWith('6521') ||
        digits.startsWith('6522') ||
        digits.startsWith('6529') ||
        digits.startsWith('606') ||
        digits.startsWith('607') ||
        digits.startsWith('608') ||
        digits.startsWith('609')) {
      return CardType.rupay;
    }
    if (digits.length >= 4) {
      final prefix4 = int.tryParse(digits.substring(0, 4));
      if (prefix4 != null && prefix4 >= 5085 && prefix4 <= 5089) {
        return CardType.rupay;
      }
    }
    if (digits.startsWith('817') || digits.startsWith('818')) {
      return CardType.rupay;
    }

    return CardType.unknown;
  }
}

/// Parsed card data from OCR or manual entry (domain model).
class CardDetails extends Equatable {
  const CardDetails({
    required this.maskedNumber,
    this.rawNumber,
    this.expiryDate,
    this.cardHolderName,
    this.cardType = CardType.unknown,
  });

  /// Placeholder instance before scan or after reset.
  factory CardDetails.empty() {
    return const CardDetails(
      maskedNumber: 'XXXX XXXX XXXX XXXX',
      rawNumber: null,
      expiryDate: null,
      cardHolderName: null,
      cardType: CardType.unknown,
    );
  }

  /// Display-safe number, e.g. `"XXXX XXXX XXXX 1234"`.
  final String maskedNumber;

  /// Full PAN when available; must not be shown in UI.
  final String? rawNumber;

  /// Expiry in `MM/YY` form when parsed successfully.
  final String? expiryDate;

  final String? cardHolderName;

  final CardType cardType;

  @override
  List<Object?> get props => [
        maskedNumber,
        rawNumber,
        expiryDate,
        cardHolderName,
        cardType,
      ];
}
