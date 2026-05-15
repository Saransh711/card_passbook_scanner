// lib/features/passbook_scanner/data/parsers/passbook_parser.dart
// data layer

import 'package:scanner/core/constants/app_strings.dart';
import 'package:scanner/core/error/exceptions.dart';
import 'package:scanner/features/card_scanner/data/parsers/luhn_validator.dart';
import 'package:scanner/features/passbook_scanner/data/parsers/passbook_bank_profiles.dart';
import 'package:scanner/features/passbook_scanner/domain/entities/bank_details.dart';

export 'passbook_bank_profiles.dart' show kIfscBankCodeToName;

/// RBI IFSC: 4 letters + `0` + 6 alphanumeric (tight).
final RegExp _kIfscPattern = RegExp(r'\b[A-Z]{4}0[A-Z0-9]{6}\b');

/// OCR may insert spaces around the fifth `0`.
final RegExp _kIfscSpacedPattern = RegExp(
  r'\b([A-Z]{4})\s*0\s*([A-Z0-9]{6})\b',
);

/// Lines mentioning an account number (English + common Hindi passbook labels).
final List<RegExp> _kAccountContextPatterns = [
  RegExp(r'\bA\s*/\s*C\b', caseSensitive: false),
  RegExp(r'\bA\s*/\s*C\s*NO', caseSensitive: false),
  RegExp(r'\bAC\s*NO\.?\b', caseSensitive: false),
  RegExp(r'\bA/C\s*NUMBER\b', caseSensitive: false),
  RegExp(r'\bACCOUNT\s*NO', caseSensitive: false),
  RegExp(r'\bACCOUNT\s*NUMBER\b', caseSensitive: false),
  RegExp(r'\bACCOUNT\b', caseSensitive: false),
  RegExp(r'\bACCT\b', caseSensitive: false),
  RegExp(r'\bSB\s+A/C\b', caseSensitive: false),
  RegExp(r'\bSAVINGS\s+A/C\b', caseSensitive: false),
  RegExp(r'\bखाता\s*सं', caseSensitive: false),
  RegExp(r'\bखाता\s*नं', caseSensitive: false),
  RegExp(r'\bखाता\s*नम्बर', caseSensitive: false),
  RegExp(r'\bखाता', caseSensitive: false),
  RegExp('अकाउंट'),
];

/// Lines that carry CIF / customer-id — digits here must not become the account number.
final List<RegExp> _kCifContextPatterns = [
  RegExp(r'\bCIF\b', caseSensitive: false),
  RegExp(r'\bCIF\s*NO', caseSensitive: false),
  RegExp(r'\bCUSTOMER\s+ID\b', caseSensitive: false),
  RegExp(r'\bCUST\s*ID\b', caseSensitive: false),
  RegExp(r'\bCKYC\b', caseSensitive: false),
];

/// MICR / branch codes — reject 9-digit MICR as account.
final List<RegExp> _kMicrContextPatterns = [
  RegExp(r'\bMICR\b', caseSensitive: false),
  RegExp(r'\bMICR\s*CODE\b', caseSensitive: false),
];

/// IFSC label lines (boost IFSC candidate on same / next line).
final List<RegExp> _kIfscContextPatterns = [
  RegExp(r'\bIFSC\b', caseSensitive: false),
  RegExp(r'\bIFS\s*CODE\b', caseSensitive: false),
  RegExp(r'\bIFSC\s*CODE\b', caseSensitive: false),
  RegExp('आईएफएससी'),
  RegExp('बैंक'),
];

// ignore: comment_references
/// Holder name introducers (English; OCR letter-safe patterns use [O0] where needed).
final List<RegExp> _kNameIntroPatterns = [
  RegExp(r'\bNAME\b', caseSensitive: false),
  RegExp(r'\bACC[O0]UNT\s+H[O0]LDER\b', caseSensitive: false),
  RegExp(r'\bA\s*/\s*C\s+H[O0]LDER\b', caseSensitive: false),
  RegExp(r'\bCUSTOMER\s+NAME\b', caseSensitive: false),
  RegExp(r'\bHOLDER\s+NAME\b', caseSensitive: false),
  RegExp(r'\bMR\.?\b', caseSensitive: false),
  RegExp(r'\bMRS\.?\b', caseSensitive: false),
  RegExp(r'\bMS\.?\b', caseSensitive: false),
  RegExp(r'\bश्री\b'),
  RegExp(r'\bश्रीमती\b'),
  RegExp(r'\bनाम\b'),
  RegExp(r'\bखाताधारक\b'),
];

const Set<String> _kNameExclusionTokens = {
  'VALID',
  'THRU',
  'FROM',
  'STATE',
  'BANK',
  'OF',
  'INDIA',
  'HDFC',
  'ICICI',
  'AXIS',
  'KOTAK',
  'MAHINDRA',
  'BARODA',
  'PUNJAB',
  'NATIONAL',
  'UNION',
  'BRANCH',
  'IFSC',
  'MICR',
  'CODE',
  'ACCOUNT',
  'HOLDER',
  'NUMBER',
  'PASSBOOK',
  'SAVINGS',
  'CURRENT',
  'DEPOSIT',
  'BALANCE',
  'DATE',
  'PAGE',
  'CIF',
  'CUSTOMER',
  'NOMINEE',
  'NOMINATION',
  'FATHER',
  'MOTHER',
  'HUSBAND',
  'WIFE',
  'SON',
  'DAUGHTER',
  'GUARDIAN',
  'JOINT',
  'PRIMARY',
  'ADDRESS',
  'MOBILE',
  'PHONE',
  'EMAIL',
  'PINCODE',
  'LOCATION',
  'SCHEME',
  'PRODUCT',
  'NAME',
};

final Set<String> _kNameExclusionPhrasesLower = {
  ...kPassbookBankPhraseToName.keys,
  'customer service point',
  'business correspondent',
};

/// Uppercase for label / name matching — **no** O→0 (keeps `ACCOUNT` readable).
String _normaliseOcrLetters(String raw) => raw.toUpperCase();

/// Uppercase + digit OCR fixes for IFSC / account fields (not used on IFSC letters).
String _normaliseOcrForDigits(String raw) {
  final buf = StringBuffer();
  for (final rune in raw.runes) {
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
      default:
        buf.write(ch);
    }
  }
  return buf.toString().toUpperCase();
}

String _flattenDigits(String input) => input.replaceAll(RegExp(r'\D'), '');

bool _isLikelyIndianMobile(String digits) {
  if (digits.length != 10) {
    return false;
  }
  final first = digits[0];
  return first == '6' || first == '7' || first == '8' || first == '9';
}

bool _isSixDigitPincode(String digits) => RegExp(r'^\d{6}$').hasMatch(digits);

bool _isNineDigitMicr(String digits) => digits.length == 9;

bool _isLuhnValid16DigitCard(String digits) {
  if (digits.length != 16) {
    return false;
  }
  return isValidCard(digits);
}

bool _lineMatchesAny(List<RegExp> patterns, String lineRaw, String lineUpper) {
  for (final re in patterns) {
    if (re.hasMatch(lineRaw) || re.hasMatch(lineUpper)) {
      return true;
    }
  }
  return false;
}

bool _lineHasAccountKeyword(String lineRaw, String lineUpper) =>
    _lineMatchesAny(_kAccountContextPatterns, lineRaw, lineUpper);

bool _lineHasCifKeyword(String lineRaw, String lineUpper) =>
    _lineMatchesAny(_kCifContextPatterns, lineRaw, lineUpper);

bool _lineHasMicrKeyword(String lineRaw, String lineUpper) =>
    _lineMatchesAny(_kMicrContextPatterns, lineRaw, lineUpper);

/// Collects digit strings from lines tagged as CIF / MICR so they are not used as A/C.
Set<String> _reservedDigitsFromLabelledLines(
  List<String> linesRaw,
  List<String> linesUpper,
) {
  final reserved = <String>{};
  for (var i = 0; i < linesRaw.length; i++) {
    final raw = linesRaw[i];
    final upper = linesUpper[i];
    final isCif = _lineHasCifKeyword(raw, upper);
    final isMicr = _lineHasMicrKeyword(raw, upper);
    if (!isCif && !isMicr) {
      continue;
    }
    // Same line only — value on the next line may be the real A/C number.
    for (final d in _extractDigitCandidates(upper, minLen: 6, maxLen: 18)) {
      reserved.add(d);
    }
  }
  return reserved;
}

List<String> _extractDigitCandidates(
  String text, {
  required int minLen,
  required int maxLen,
}) {
  final out = <String>[];
  final loose = RegExp(r'(?:\d[ \-]?){8,20}\d');
  for (final m in loose.allMatches(text)) {
    final raw = m.group(0);
    if (raw == null) {
      continue;
    }
    final flat = _flattenDigits(raw);
    if (flat.length >= minLen && flat.length <= maxLen) {
      out.add(flat);
    }
  }
  final tight = RegExp('\\d{$minLen,$maxLen}');
  for (final m in tight.allMatches(text)) {
    final g = m.group(0);
    if (g != null) {
      out.add(g);
    }
  }
  return out.toSet().toList();
}

bool _shouldRejectAccountDigits(
  String digits,
  String? ifsc,
  Set<String> reservedDigitStrings,
) {
  if (_isLikelyIndianMobile(digits)) {
    return true;
  }
  if (_isSixDigitPincode(digits)) {
    return true;
  }
  if (_isNineDigitMicr(digits)) {
    return true;
  }
  if (_isLuhnValid16DigitCard(digits)) {
    return true;
  }
  if (reservedDigitStrings.contains(digits)) {
    return true;
  }
  if (ifsc != null && ifsc.length == 11) {
    final branchPart = _flattenDigits(ifsc.substring(4));
    if (branchPart == digits) {
      return true;
    }
  }
  return false;
}

int _scoreAccountCandidate(String digits, String? bankCode) {
  var score = digits.length;
  if (bankCode != null) {
    final typical = kTypicalAccountLengthsByBank[bankCode];
    if (typical != null && typical.contains(digits.length)) {
      score += 35;
    }
  }
  if (digits.length >= 11 && digits.length <= 16) {
    score += 10;
  }
  return score;
}

String? _accountFromKeywordLines(
  List<String> linesRaw,
  List<String> linesUpper,
  String? ifsc,
  Set<String> reservedDigitStrings,
) {
  final bankCode =
      ifsc != null && ifsc.length >= 4 ? ifsc.substring(0, 4) : null;
  String? best;
  var bestScore = -1;

  for (var i = 0; i < linesRaw.length; i++) {
    final rawLine = linesRaw[i];
    final upperLine = linesUpper[i];
    if (!_lineHasAccountKeyword(rawLine, upperLine)) {
      continue;
    }
    if (_lineHasCifKeyword(rawLine, upperLine) &&
        !RegExp(r'\bA\s*/\s*C\b', caseSensitive: false).hasMatch(rawLine)) {
      continue;
    }

    final window = <String>[upperLine];
    if (i + 1 < linesUpper.length) {
      window.add(linesUpper[i + 1]);
    }
    for (final d
        in _extractDigitCandidates(window.join(' '), minLen: 9, maxLen: 18)) {
      if (_shouldRejectAccountDigits(d, ifsc, reservedDigitStrings)) {
        continue;
      }
      final score = _scoreAccountCandidate(d, bankCode);
      if (score > bestScore) {
        bestScore = score;
        best = d;
      }
    }
  }
  return best;
}

String? _accountFromFallback(
  String upperFlat,
  String? ifsc,
  Set<String> reservedDigitStrings,
) {
  final bankCode =
      ifsc != null && ifsc.length >= 4 ? ifsc.substring(0, 4) : null;
  final candidates = _extractDigitCandidates(upperFlat, minLen: 9, maxLen: 18);
  String? best;
  var bestScore = -1;
  for (final d in candidates) {
    if (_shouldRejectAccountDigits(d, ifsc, reservedDigitStrings)) {
      continue;
    }
    final score = _scoreAccountCandidate(d, bankCode);
    if (score > bestScore) {
      bestScore = score;
      best = d;
    }
  }
  return best;
}

List<String> _extractAllIfsc(String digitNormalised, String letterNormalised) {
  final found = <String>{};
  for (final m in _kIfscPattern.allMatches(digitNormalised)) {
    final g = m.group(0);
    if (g != null) {
      found.add(g);
    }
  }
  for (final m in _kIfscSpacedPattern.allMatches(letterNormalised)) {
    final bank = m.group(1);
    final branch = m.group(2);
    if (bank != null && branch != null) {
      found.add('${bank}0$branch');
    }
  }
  return found.toList();
}

int _scoreIfscCandidate(String code, String letterNormalised) {
  var score = 0;
  final idx = letterNormalised.indexOf(code);
  if (idx >= 0) {
    final start = idx > 40 ? idx - 40 : 0;
    final end = idx + code.length + 40 > letterNormalised.length
        ? letterNormalised.length
        : idx + code.length + 40;
    final ctx = letterNormalised.substring(start, end);
    if (_kIfscContextPatterns.any((re) => re.hasMatch(ctx))) {
      score += 50;
    }
  }
  if (kIfscBankCodeToName.containsKey(code.substring(0, 4))) {
    score += 20;
  }
  return score;
}

/// Selected IFSC and confidence score (`-1` when no candidate).
({String? ifsc, int score}) _pickBestIfscWithScore(
  List<String> candidates,
  String letterNormalised,
) {
  if (candidates.isEmpty) {
    return (ifsc: null, score: -1);
  }
  if (candidates.length == 1) {
    final code = candidates.first;
    return (ifsc: code, score: _scoreIfscCandidate(code, letterNormalised));
  }
  String? best;
  var bestScore = -1;
  for (final code in candidates) {
    final score = _scoreIfscCandidate(code, letterNormalised);
    if (score > bestScore) {
      bestScore = score;
      best = code;
    }
  }
  return (ifsc: best, score: bestScore);
}

bool _isValidIfscFormat(String ifsc) =>
    ifsc.length == 11 && _kIfscPattern.hasMatch(ifsc);

bool _textHasPassbookFieldLabels(String raw, String upper) {
  if (_lineHasAccountKeyword(raw, upper)) {
    return true;
  }
  return _kIfscContextPatterns.any(
    (re) => re.hasMatch(raw) || re.hasMatch(upper),
  );
}

bool _rawContainsPassbookProductCue(String upper) {
  const keywords = [
    'PASSBOOK',
    'SAVINGS',
    'CURRENT ACCOUNT',
    'SB ACCOUNT',
    'SAVING ACCOUNT',
    'BANK PASSBOOK',
  ];
  for (final kw in keywords) {
    if (upper.contains(kw)) {
      return true;
    }
  }
  final lower = upper.toLowerCase();
  for (final phrase in kPassbookBankPhraseToName.keys) {
    if (lower.contains(phrase)) {
      return true;
    }
  }
  return false;
}

bool _looksLikePassbookScan({
  required String ifsc,
  required int ifscScore,
  required String account,
  required bool accountFromKeyword,
  required String? bankName,
  required String rawText,
  required String letterNorm,
}) {
  if (accountFromKeyword) {
    return true;
  }
  if (bankName != null && _textHasPassbookFieldLabels(rawText, letterNorm)) {
    return true;
  }
  if (bankName != null && _rawContainsPassbookProductCue(letterNorm)) {
    return true;
  }
  if (ifscScore >= 50 && _textHasPassbookFieldLabels(rawText, letterNorm)) {
    return true;
  }
  if (ifscScore >= 50 &&
      kIfscBankCodeToName.containsKey(ifsc.substring(0, 4)) &&
      _rawContainsPassbookProductCue(letterNorm)) {
    return true;
  }
  return false;
}

void _validatePassbookScan({
  required String rawText,
  required String? ifsc,
  required int ifscScore,
  required String? account,
  required bool accountFromKeyword,
  required String? bankName,
  required String letterNorm,
}) {
  if (rawText.trim().isEmpty) {
    throw const ParseException(AppStrings.passbookScannerInvalidTryAgain);
  }
  if (ifsc == null || !_isValidIfscFormat(ifsc)) {
    throw const ParseException(AppStrings.passbookScannerErrorMissingIfsc);
  }
  final trimmedAccount = account?.trim();
  if (trimmedAccount == null || trimmedAccount.isEmpty) {
    throw const ParseException(AppStrings.passbookScannerErrorMissingAccountNumber);
  }
  if (!_looksLikePassbookScan(
    ifsc: ifsc,
    ifscScore: ifscScore,
    account: trimmedAccount,
    accountFromKeyword: accountFromKeyword,
    bankName: bankName,
    rawText: rawText,
    letterNorm: letterNorm,
  )) {
    throw const ParseException(AppStrings.passbookScannerInvalidTryAgain);
  }
}

String? _inferBankNameFromText(String letterNormalised, String? ifsc) {
  if (ifsc != null && ifsc.length >= 4) {
    final fromCode = kIfscBankCodeToName[ifsc.substring(0, 4)];
    if (fromCode != null) {
      return fromCode;
    }
  }
  final lower = letterNormalised.toLowerCase();
  for (final entry in kPassbookBankPhraseToName.entries) {
    if (lower.contains(entry.key)) {
      return entry.value;
    }
  }
  return null;
}

bool _matchesNameShape(String upperName) {
  final trimmed = upperName.trim();
  if (trimmed.length < 3 || trimmed.length > 40) {
    return false;
  }
  final words =
      trimmed.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.length < 2 || words.length > 4) {
    return false;
  }
  for (final w in words) {
    if (!RegExp(r'^[A-Z]+$').hasMatch(w)) {
      return false;
    }
    if (w.length < 3) {
      return false;
    }
    if (_kNameExclusionTokens.contains(w)) {
      return false;
    }
  }
  final lowerPhrase = trimmed.toLowerCase();
  if (_kNameExclusionPhrasesLower.contains(lowerPhrase)) {
    return false;
  }
  for (final bankName in kIfscBankCodeToName.values) {
    if (lowerPhrase == bankName.toLowerCase()) {
      return false;
    }
  }
  return true;
}

String? _extractHolderName(
  List<String> linesRaw,
  List<String> linesLetters,
) {
  final candidates = <String>[];

  for (var i = 0; i < linesLetters.length; i++) {
    final upper = linesLetters[i].trim();
    final raw = linesRaw[i].trim();
    if (upper.isEmpty || RegExp(r'\d').hasMatch(upper)) {
      continue;
    }

    for (final intro in _kNameIntroPatterns) {
      if (!intro.hasMatch(upper)) {
        continue;
      }
      final afterIntro = upper.split(intro).last.trim();
      if (_matchesNameShape(afterIntro)) {
        candidates.add(afterIntro);
      }
      if (i + 1 < linesLetters.length) {
        final next = linesLetters[i + 1].trim();
        if (!RegExp(r'\d').hasMatch(next) && _matchesNameShape(next)) {
          candidates.add(next);
        }
      }
      final rawUpper = raw.toUpperCase();
      if (_matchesNameShape(rawUpper)) {
        candidates.add(rawUpper);
      }
    }
  }

  for (final upper in linesLetters) {
    final trimmed = upper.trim();
    final m = RegExp(
      r'^(?:MR|MRS|MS)\.?\s+([A-Z](?:[A-Z]|\s){1,39})$',
    ).firstMatch(trimmed);
    if (m != null) {
      final rest = m.group(1)?.trim();
      if (rest != null && _matchesNameShape(rest)) {
        candidates.add(rest);
      }
    }
  }

  if (candidates.isEmpty) {
    return null;
  }
  candidates.sort((a, b) => b.length.compareTo(a.length));
  return candidates.first;
}

BankDetails _parsePassbook(String rawText) {
  final letterNorm = _normaliseOcrLetters(rawText);
  final digitNorm = _normaliseOcrForDigits(rawText);
  final linesRaw = rawText.split(RegExp(r'\r?\n'));
  final linesLetters = linesRaw.map(_normaliseOcrLetters).toList();
  final linesDigits = linesRaw.map(_normaliseOcrForDigits).toList();

  final ifscCandidates = _extractAllIfsc(digitNorm, letterNorm);
  final ifscSelection = _pickBestIfscWithScore(ifscCandidates, letterNorm);
  final ifsc = ifscSelection.ifsc;
  final bankName = _inferBankNameFromText(letterNorm, ifsc);

  final reservedDigitStrings = _reservedDigitsFromLabelledLines(
    linesRaw,
    linesDigits,
  );
  if (ifsc != null) {
    reservedDigitStrings.add(_flattenDigits(ifsc));
  }

  final accountFromKeywords = _accountFromKeywordLines(
    linesRaw,
    linesDigits,
    ifsc,
    reservedDigitStrings,
  );
  final accountFromKeyword = accountFromKeywords != null;
  final account = accountFromKeywords ??
      _accountFromFallback(digitNorm, ifsc, reservedDigitStrings);

  _validatePassbookScan(
    rawText: rawText,
    ifsc: ifsc,
    ifscScore: ifscSelection.score,
    account: account,
    accountFromKeyword: accountFromKeyword,
    bankName: bankName,
    letterNorm: letterNorm,
  );

  final holder = _extractHolderName(linesRaw, linesLetters);

  return BankDetails(
    accountHolderName: holder,
    accountNumber: account,
    ifscCode: ifsc,
    bankName: bankName,
  );
}

BankDetails parsePassbook(String rawText) => _parsePassbook(rawText);

final class PassbookParser {
  const PassbookParser();

  BankDetails parsePassbook(String rawText) => _parsePassbook(rawText);
}
