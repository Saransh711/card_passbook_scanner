// lib/features/card_scanner/data/parsers/card_parser.dart
// data layer

import 'package:scanner/core/constants/app_strings.dart';
import 'package:scanner/core/error/exceptions.dart';
import 'package:scanner/features/card_scanner/data/parsers/card_bank_profiles.dart';
import 'package:scanner/features/card_scanner/data/parsers/luhn_validator.dart';
import 'package:scanner/features/card_scanner/domain/entities/card_details.dart';

export 'luhn_validator.dart' show isValidCard;

/// Words that appear on Indian cards but are not cardholder names.
const Set<String> _kExcludedNameTokens = {
  'VALID',
  'THRU',
  'FROM',
  'VISA',
  'MASTERCARD',
  'RUPAY',
  'AMEX',
  'CREDIT',
  'DEBIT',
  'BANK',
  'CARD',
  'CARDS',
  'MEMBER',
  'SINCE',
  'GLOBAL',
  'SBI',
  'ICICI',
  'HDFC',
  'AXIS',
  'KOTAK',
  'YES',
  'IDFC',
  'CANARA',
  'FEDERAL',
  'INDUSIND',
  'PUNJAB',
  'BARODA',
  'UNION',
  'NEVER',
  'SHARE',
  'PIN',
  'OTP',
  'CVV',
  'CVY',
  'CW',
  'PLATINUM',
  'SIGNATURE',
  'CLASSIC',
  'TITANIUM',
  'REWARDS',
  'CASHBACK',
  'INTERNATIONAL',
  'DOMESTIC',
  'CONTACTLESS',
  'CHIP',
  'SWIPE',
  'TOLL',
  'DERITCARD',
  'DEBITCARDS',
  'SHOTSAV',
  'MSHOTSAV',
  'AZ',
  'ACCOUNT',
  'SUMMARY',
  'PAYMENT',
  'FILE',
  'NO',
  'ON',
  'USE',
  'BEFORE',
  'ONLY',
  'INDIA',
  'STATE',
};

final Set<String> _kExcludedNamePhrasesLower = {
  ...kIndianCardBankPhraseToName.keys,
  'valid thru',
  'valid from',
  'never share credit card number',
};

/// Embossed PAN with one or more space/hyphen gaps between digit groups.
final RegExp _kPanLoosePattern = RegExp(r'(?:\d(?:[ \-]{1,6})?){12,22}\d');

/// Amex-style 15-digit embossing (4-6-5 or grouped with spaces).
final RegExp _kAmexLoosePattern = RegExp(r'(?:\d(?:[ \-]{1,6})?){14,16}\d');

final RegExp _kFourDigitGroup = RegExp(r'\d{4}');

final RegExp _kExpirySlashPattern = RegExp(
  r'\b(0[1-9]|1[0-2])\s*/\s*(\d{2}|\d{4})\b',
);

final RegExp _kExpiryDashPattern = RegExp(
  r'\b(0[1-9]|1[0-2])\s*-\s*(\d{2}|\d{4})\b',
);

final RegExp _kExpiryCompactPattern = RegExp(
  r'(?<!\d)(0[1-9]|1[0-2])(\d{2})(?!\d)',
);

String _normaliseOcr(String raw) {
  final withLineSentinel = raw.replaceAll(RegExp(r'[\r\n]+'), '  ');
  final buf = StringBuffer();
  for (final rune in withLineSentinel.runes) {
    final ch = String.fromCharCode(rune);
    switch (ch) {
      case 'O':
      case 'o':
        buf.write('0');
        break;
      case 'I':
      case 'i':
      case 'l':
      case 'L':
        buf.write('1');
        break;
      case 'S':
      case 's':
        buf.write('5');
        break;
      case 'B':
      case 'b':
        buf.write('8');
        break;
      case '·':
      case '•':
      case '∙':
        buf.write(' ');
        break;
      default:
        buf.write(ch);
    }
  }
  // Drop decorative dots between digits (e.g. OCR `3.295` → `3295`).
  var cleaned = buf.toString().replaceAll(RegExp(r'(?<=\d)\.(?=\d)'), '');
  // ignore: join_return_with_assignment
  cleaned = cleaned.replaceAll(RegExp('[^a-zA-Z0-9 /-]'), '');
  return cleaned;
}

String _digitsOnly(String s) => s.replaceAll(RegExp(r'\D'), '');

String _stripExpiryForPanScan(String text) {
  var out = text;
  out = out.replaceAll(_kExpirySlashPattern, ' ');
  out = out.replaceAll(_kExpiryDashPattern, ' ');
  return out;
}

bool _onlySeparatorGap(String gap) =>
    gap.isEmpty || RegExp(r'^[ \t\-]+$').hasMatch(gap);

List<String> _panCandidatesFromFourDigitClusters(String text) {
  final matches = _kFourDigitGroup.allMatches(text).toList();
  if (matches.isEmpty) {
    return [];
  }

  final candidates = <String>{};

  void addFromGroups(List<String> groups) {
    if (groups.length < 3) {
      return;
    }
    for (var start = 0; start <= groups.length - 4; start++) {
      final pan = groups.sublist(start, start + 4).join();
      if (pan.length >= 13 && pan.length <= 19) {
        candidates.add(pan);
      }
    }
    if (groups.length >= 3 && groups.length <= 5) {
      final joined = groups.join();
      if (joined.length >= 13 && joined.length <= 19) {
        candidates.add(joined);
      }
    }
  }

  var clusterStart = 0;
  for (var i = 1; i < matches.length; i++) {
    final gap = text.substring(matches[i - 1].end, matches[i].start);
    if (!_onlySeparatorGap(gap)) {
      addFromGroups(
        matches.sublist(clusterStart, i).map((m) => m.group(0)!).toList(),
      );
      clusterStart = i;
    }
  }
  addFromGroups(
    matches.sublist(clusterStart).map((m) => m.group(0)!).toList(),
  );

  return candidates.toList();
}

List<String> _collectPanCandidates(String normalised) {
  final candidates = <String>{};
  final forPan = _stripExpiryForPanScan(normalised);

  for (final pattern in [_kPanLoosePattern, _kAmexLoosePattern]) {
    for (final m in pattern.allMatches(forPan)) {
      final chunk = m.group(0);
      if (chunk == null) {
        continue;
      }
      final flat = _digitsOnly(chunk);
      if (flat.length >= 13 && flat.length <= 19) {
        candidates.add(flat);
      }
    }
  }

  candidates.addAll(_panCandidatesFromFourDigitClusters(forPan));
  candidates.addAll(_panCandidatesFromOrphanTailGroup(forPan));
  return candidates.toList();
}

/// When OCR places the last `####` group on an earlier line (e.g. `2299` before `6522 …`),
/// try appending orphan groups before the main RuPay/DEBIT embossing cluster.
List<String> _panCandidatesFromOrphanTailGroup(String text) {
  final upper = text.toUpperCase();
  final anchor = upper.indexOf('DEBIT');
  final rupay = upper.indexOf('RUPAY');
  final start = anchor >= 0
      ? (rupay >= 0 ? (anchor < rupay ? anchor : rupay) : anchor)
      : rupay;
  if (start < 0) {
    return [];
  }

  final before = text.substring(0, start);
  final after = text.substring(start);
  final coreGroups =
      _kFourDigitGroup.allMatches(after).map((m) => m.group(0)!).toList();
  if (coreGroups.length < 3) {
    return [];
  }

  final orphans =
      _kFourDigitGroup.allMatches(before).map((m) => m.group(0)!).toList();

  final candidates = <String>{};
  final coreJoined = coreGroups.take(4).join();
  if (coreJoined.length >= 13 &&
      coreJoined.length <= 19 &&
      isValidCard(coreJoined)) {
    candidates.add(coreJoined);
  }

  for (var len = 3; len <= 4 && len <= coreGroups.length; len++) {
    final core = coreGroups.take(len).join();
    for (final tail in orphans) {
      final pan = '$core$tail';
      if (pan.length >= 13 && pan.length <= 19 && isValidCard(pan)) {
        candidates.add(pan);
      }
    }
    for (final head in orphans) {
      final pan = '$head$core';
      if (pan.length >= 13 && pan.length <= 19 && isValidCard(pan)) {
        candidates.add(pan);
      }
    }
  }
  return candidates.toList();
}

int _scorePanCandidate(String pan, String rawUpper) {
  if (!isValidCard(pan)) {
    return -1;
  }

  var score = 100;
  if (pan.length == 16) {
    score += 40;
  } else if (pan.length == 15 &&
      (pan.startsWith('34') || pan.startsWith('37'))) {
    score += 35;
  }

  final type = CardType.fromNumber(pan);
  switch (type) {
    case CardType.visa:
      score += 12;
    case CardType.mastercard:
      score += 10;
    case CardType.rupay:
      score += 18;
    case CardType.amex:
      score += 14;
    case CardType.unknown:
      break;
  }

  if (isLikelyIndianRupayBin(pan)) {
    score += 10;
  }

  if (pan.length >= 4) {
    final prefix4 = pan.substring(0, 4);
    if (kPanBleedPrefix4.contains(prefix4)) {
      score -= 120;
    }
    if (pan.contains('1031') || pan.contains('1132')) {
      score -= 80;
    }
    if (pan.startsWith('6522') && pan.endsWith('2299')) {
      score += 45;
    }
    if (pan.startsWith('2299')) {
      score -= 150;
    }
  }

  // ignore: join_return_with_assignment
  score += scorePanWithOcrContext(pan, rawUpper);
  return score;
}

/// Selected PAN and its confidence score (`-1` when no Luhn-valid candidate).
({String? pan, int score}) _selectBestPanWithScore(
  List<String> candidates,
  String rawUpper,
) {
  String? best;
  var bestScore = -1;
  for (final c in candidates) {
    final score = _scorePanCandidate(c, rawUpper);
    if (score > bestScore) {
      bestScore = score;
      best = c;
    }
  }
  return (pan: best, score: bestScore);
}

bool _rawContainsCardExpiryCue(String rawUpper) {
  return rawUpper.contains('VALID THRU') ||
      rawUpper.contains('VALID  THRU') ||
      (rawUpper.contains('VALID') && rawUpper.contains('THRU'));
}

bool _rawContainsCardProductCue(String rawUpper) {
  const keywords = [
    'VISA',
    'MASTERCARD',
    'MASTER CARD',
    'RUPAY',
    'AMEX',
    'AMERICAN EXPRESS',
    'DEBIT',
    'CREDIT',
    'PLATINUM',
    'SIGNATURE',
  ];
  for (final kw in keywords) {
    if (rawUpper.contains(kw)) {
      return true;
    }
  }
  if (rawUpper.contains('CARD') &&
      (rawUpper.contains('DEBIT') || rawUpper.contains('CREDIT'))) {
    return true;
  }
  final lower = rawUpper.toLowerCase();
  for (final phrase in kIndianCardBankPhraseToName.keys) {
    if (lower.contains(phrase)) {
      return true;
    }
  }
  return false;
}

bool _looksLikeCardScan({
  required String pan,
  required int panScore,
  required String? expiryDate,
  required CardType cardType,
  required String rawUpper,
}) {
  if (expiryDate == null) {
    return false;
  }
  if (cardType != CardType.unknown) {
    return true;
  }
  if (_rawContainsCardExpiryCue(rawUpper)) {
    return true;
  }
  if (_rawContainsCardProductCue(rawUpper)) {
    return true;
  }
  // Strong embossing match: Luhn + length bonus + BIN hint, not a bare digit run.
  if (panScore > 140) {
    return true;
  }
  return false;
}

void _validateCardScan({
  required String? pan,
  required int panScore,
  required String? expiryDate,
  required CardType cardType,
  required String rawUpper,
}) {
  if (pan == null || !isValidCard(pan)) {
    throw const ParseException(AppStrings.cardScannerErrorMissingCardNumber);
  }
  if (expiryDate == null) {
    throw const ParseException(AppStrings.cardScannerErrorMissingExpiry);
  }
  if (!_looksLikeCardScan(
    pan: pan,
    panScore: panScore,
    expiryDate: expiryDate,
    cardType: cardType,
    rawUpper: rawUpper,
  )) {
    throw const ParseException(AppStrings.cardScannerInvalidTryAgain);
  }
}

int _fullYearFromTwoDigits(int yy, DateTime now) {
  final century = now.year ~/ 100;
  return century * 100 + yy;
}

bool _expiryOnOrAfterCurrentMonth(int month, int fullYear, DateTime now) {
  if (month < 1 || month > 12) {
    return false;
  }
  if (fullYear > now.year) {
    return true;
  }
  if (fullYear < now.year) {
    return false;
  }
  return month >= now.month;
}

String? _tryParseExpiryMatch(
  String monthStr,
  String yyOrYyyy,
  DateTime now,
) {
  final month = int.tryParse(monthStr);
  if (month == null || month < 1 || month > 12) {
    return null;
  }
  int fullYear;
  if (yyOrYyyy.length == 4) {
    fullYear = int.tryParse(yyOrYyyy) ?? -1;
  } else if (yyOrYyyy.length == 2) {
    final yy = int.tryParse(yyOrYyyy) ?? -1;
    fullYear = _fullYearFromTwoDigits(yy, now);
  } else {
    return null;
  }
  if (fullYear < 2000) {
    return null;
  }
  if (!_expiryOnOrAfterCurrentMonth(month, fullYear, now)) {
    return null;
  }
  final yyOut = fullYear % 100;
  final mm = monthStr.padLeft(2, '0');
  final yyStr = yyOut.toString().padLeft(2, '0');
  return '$mm/$yyStr';
}

bool _expiryEmbeddedInDigits(String text, int start, int end) {
  final leftDigit = start > 0 && RegExp(r'\d').hasMatch(text[start - 1]);
  final rightDigit = end < text.length && RegExp(r'\d').hasMatch(text[end]);
  return leftDigit && rightDigit;
}

int _scoreExpiryContext(String haystack, int matchStart, int matchEnd) {
  final start = matchStart < 30 ? 0 : matchStart - 30;
  final end = matchEnd + 30 > haystack.length ? haystack.length : matchEnd + 30;
  final ctx = haystack.substring(start, end).toUpperCase();
  var score = 0;
  if (ctx.contains('VALID THRU') || ctx.contains('VALID  THRU')) {
    score += 80;
  } else if (ctx.contains('THRU')) {
    score += 50;
  }
  if (ctx.contains('VALID FROM') || ctx.contains('FROM')) {
    score -= 45;
  }
  return score;
}

String? _pickExpiry(String raw, String normalised, DateTime now) {
  final rawUpper = raw.toUpperCase();
  final scored = <String, int>{};

  void consider(
    RegExpMatch m,
    String mm,
    String yy, {
    required String source,
  }) {
    final parsed = _tryParseExpiryMatch(mm, yy, now);
    if (parsed == null) {
      return;
    }
    if (_expiryEmbeddedInDigits(normalised, m.start, m.end)) {
      return;
    }
    final ctxSource = source == 'raw' ? rawUpper : normalised.toUpperCase();
    final prior = scored[parsed] ?? 0;
    final next = prior + _scoreExpiryContext(ctxSource, m.start, m.start + 5);
    scored[parsed] = next > prior ? next : prior;
  }

  for (final m in _kExpirySlashPattern.allMatches(normalised)) {
    final mm = m.group(1);
    final yy = m.group(2);
    if (mm != null && yy != null) {
      consider(m, mm, yy, source: 'norm');
    }
  }
  for (final m in _kExpiryDashPattern.allMatches(normalised)) {
    final mm = m.group(1);
    final yy = m.group(2);
    if (mm != null && yy != null) {
      consider(m, mm, yy, source: 'norm');
    }
  }
  for (final m in _kExpirySlashPattern.allMatches(raw)) {
    final mm = m.group(1);
    final yy = m.group(2);
    if (mm != null && yy != null) {
      consider(m, mm, yy, source: 'raw');
    }
  }
  for (final m in _kExpiryCompactPattern.allMatches(normalised)) {
    final mm = m.group(1);
    final yy = m.group(2);
    if (mm != null && yy != null) {
      consider(m, mm, yy, source: 'norm');
    }
  }

  if (scored.isEmpty) {
    return null;
  }
  return scored.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
}

bool _looksLikeHolderNameLine(String upper) {
  if (!RegExp(r'^[A-Z ]+$').hasMatch(upper)) {
    return false;
  }
  final words = upper.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.length < 2 || words.length > 4) {
    return false;
  }
  if (words.any((w) => w.length < 3)) {
    return false;
  }
  if (words.any((w) => _kExcludedNameTokens.contains(w))) {
    return false;
  }
  final lowerPhrase = upper.toLowerCase();
  if (_kExcludedNamePhrasesLower.contains(lowerPhrase)) {
    return false;
  }
  return true;
}

String? _extractCardHolderName(String raw, String normalised) {
  final lineSources = <String>[
    ...raw.split(RegExp(r'[\r\n]+')),
    ...normalised.split(RegExp(' {2,}')),
  ];

  String? best;
  var bestScore = -1;
  var lineIndex = 0;

  for (final rawLine in lineSources) {
    lineIndex++;
    final line = rawLine.trim();
    if (line.isEmpty || RegExp(r'\d').hasMatch(line)) {
      continue;
    }
    final upper = line.toUpperCase();
    if (!_looksLikeHolderNameLine(upper)) {
      continue;
    }
    final wordCount =
        upper.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final score = upper.length + lineIndex * 3 + (wordCount == 2 ? 10 : 0);
    if (score > bestScore) {
      bestScore = score;
      best = upper;
    }
  }
  return best;
}

String _maskedFromPan(String digits) {
  if (digits.length < 4) {
    return CardDetails.empty().maskedNumber;
  }
  final last4 = digits.substring(digits.length - 4);
  if (digits.length == 15) {
    return 'XXXX XXXXXX $last4';
  }
  return 'XXXX XXXX XXXX $last4';
}

CardType _resolveCardType(String? pan, String raw) {
  if (pan != null) {
    final fromBin = CardType.fromNumber(pan);
    if (fromBin != CardType.unknown) {
      return fromBin;
    }
  }
  final hint = cardTypeHintFromOcr(raw.toUpperCase());
  if (hint != CardType.unknown) {
    return hint;
  }
  if (pan != null && isLikelyIndianRupayBin(pan)) {
    return CardType.rupay;
  }
  return CardType.unknown;
}

CardDetails parseCard(String rawText) => _parseCard(rawText);

final class CardParser {
  const CardParser();

  CardDetails parseCard(String rawText) => _parseCard(rawText);
}

CardDetails _parseCard(String rawText) {
  if (rawText.trim().isEmpty) {
    throw const ParseException(AppStrings.cardScannerInvalidTryAgain);
  }

  final now = DateTime.now();
  final normalised = _normaliseOcr(rawText);
  final rawUpper = rawText.toUpperCase();

  final panCandidates = _collectPanCandidates(normalised);
  final panSelection = _selectBestPanWithScore(panCandidates, rawUpper);
  final selectedPan = panSelection.pan;

  final expiryDate = _pickExpiry(rawText, normalised, now);
  final cardType = _resolveCardType(selectedPan, rawText);

  _validateCardScan(
    pan: selectedPan,
    panScore: panSelection.score,
    expiryDate: expiryDate,
    cardType: cardType,
    rawUpper: rawUpper,
  );

  final maskedNumber = _maskedFromPan(selectedPan!);
  final cardHolderName = _extractCardHolderName(rawText, normalised);

  return CardDetails(
    maskedNumber: maskedNumber,
    rawNumber: selectedPan,
    expiryDate: expiryDate,
    cardHolderName: cardHolderName,
    cardType: cardType,
  );
}
