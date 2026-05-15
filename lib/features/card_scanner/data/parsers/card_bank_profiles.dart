// lib/features/card_scanner/data/parsers/card_bank_profiles.dart
// data layer — Indian issuer phrases and BIN hints for card OCR parsing.

import 'package:scanner/features/card_scanner/domain/entities/card_details.dart';

/// Bank / issuer phrases embossed or printed on Indian cards (lowercase keys).
const Map<String, String> kIndianCardBankPhraseToName = {
  'state bank of india': 'State Bank of India',
  'sbi card': 'State Bank of India',
  'hdfc bank': 'HDFC Bank',
  'icici bank': 'ICICI Bank',
  'axis bank': 'Axis Bank',
  'punjab national bank': 'Punjab National Bank',
  'bank of baroda': 'Bank of Baroda',
  'kotak mahindra bank': 'Kotak Mahindra Bank',
  'yes bank': 'Yes Bank',
  'indusind bank': 'IndusInd Bank',
  'idfc first bank': 'IDFC FIRST Bank',
  'canara bank': 'Canara Bank',
  'union bank': 'Union Bank of India',
  'bank of india': 'Bank of India',
  'federal bank': 'Federal Bank',
  'rbl bank': 'RBL Bank',
  'au small finance bank': 'AU Small Finance Bank',
};

/// Network keywords in OCR (checked before BIN when PAN is missing).
const Map<String, CardType> kOcrNetworkKeywordToType = {
  'RUPAY': CardType.rupay,
  'VISA': CardType.visa,
  'MASTERCARD': CardType.mastercard,
  'MASTER CARD': CardType.mastercard,
  'AMERICAN EXPRESS': CardType.amex,
  'AMEX': CardType.amex,
};

/// First-four-digit prefixes commonly seen on RuPay cards issued in India.
const List<String> kRupayPanPrefix4 = [
  '5085',
  '5086',
  '5087',
  '5088',
  '5089',
  '6069',
  '6070',
  '6071',
  '6072',
  '6073',
  '6074',
  '6075',
  '6080',
  '6081',
  '6082',
  '6083',
  '6084',
  '6085',
  '6521',
  '6522',
  '6529',
  '8170',
  '8171',
  '8180',
];

/// PAN prefixes that often come from OCR bleed (dates, branch codes), not cards.
const Set<String> kPanBleedPrefix4 = {
  '2299',
  '6680',
  '3503',
  '1031',
  '1132',
};

/// True when [digits] matches published NPCI / RuPay IIN ranges (6+ digits checked).
bool isLikelyIndianRupayBin(String digits) {
  if (digits.length < 4) {
    return false;
  }
  final p4 = digits.substring(0, 4);
  if (kRupayPanPrefix4.contains(p4)) {
    return true;
  }
  if (digits.startsWith('607') ||
      digits.startsWith('608') ||
      digits.startsWith('609') ||
      digits.startsWith('606')) {
    return true;
  }
  if (digits.startsWith('817') || digits.startsWith('818')) {
    return true;
  }
  if (digits.length >= 4) {
    final n = int.tryParse(p4);
    if (n != null && n >= 5085 && n <= 5089) {
      return true;
    }
  }
  return false;
}

/// Infers [CardType] from OCR text when PAN is absent or ambiguous.
CardType cardTypeHintFromOcr(String rawUpper) {
  for (final entry in kOcrNetworkKeywordToType.entries) {
    if (rawUpper.contains(entry.key)) {
      return entry.value;
    }
  }
  if (rawUpper.contains('RUPAY')) {
    return CardType.rupay;
  }
  return CardType.unknown;
}

/// Extra score when OCR bank phrase aligns with PAN BIN family.
int scorePanWithOcrContext(String pan, String rawUpper) {
  var bonus = 0;
  final type = CardType.fromNumber(pan);
  final hint = cardTypeHintFromOcr(rawUpper);
  if (hint != CardType.unknown && hint == type) {
    bonus += 28;
  }
  if (isLikelyIndianRupayBin(pan) && rawUpper.contains('RUPAY')) {
    bonus += 22;
  }
  if (pan.startsWith('4') &&
      (rawUpper.contains('VISA') ||
          rawUpper.contains('HDFC') ||
          rawUpper.contains('ICICI') ||
          rawUpper.contains('AXIS'))) {
    bonus += 12;
  }
  if ((pan.startsWith('5') || _isMastercardBin(pan)) &&
      rawUpper.contains('MASTERCARD')) {
    bonus += 12;
  }
  final lower = rawUpper.toLowerCase();
  for (final phrase in kIndianCardBankPhraseToName.keys) {
    if (lower.contains(phrase)) {
      if (phrase.contains('sbi') && isLikelyIndianRupayBin(pan)) {
        bonus += 8;
      }
      break;
    }
  }
  return bonus;
}

bool _isMastercardBin(String digits) {
  if (digits.length < 2) {
    return false;
  }
  final two = int.tryParse(digits.substring(0, 2));
  if (two != null && two >= 51 && two <= 55) {
    return true;
  }
  if (digits.length >= 4) {
    final four = int.tryParse(digits.substring(0, 4));
    if (four != null && four >= 2221 && four <= 2720) {
      return true;
    }
  }
  return false;
}
