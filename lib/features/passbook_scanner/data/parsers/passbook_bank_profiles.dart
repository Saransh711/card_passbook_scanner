// lib/features/passbook_scanner/data/parsers/passbook_bank_profiles.dart
// data layer — IFSC bank codes and typical passbook field shapes (India).

/// IFSC bank code (first 4 characters) → display name.
///
/// Axis Bank uses `UTIB` in IFSC (legacy UTI Bank code), not `AXIS`.
const Map<String, String> kIfscBankCodeToName = {
  'SBIN': 'State Bank of India',
  'HDFC': 'HDFC Bank',
  'ICIC': 'ICICI Bank',
  'UTIB': 'Axis Bank',
  'PUNB': 'Punjab National Bank',
  'UBIN': 'Union Bank of India',
  'BARB': 'Bank of Baroda',
  'KKBK': 'Kotak Mahindra Bank',
  'IDIB': 'Indian Bank',
  'CNRB': 'Canara Bank',
  'BKID': 'Bank of India',
  'CBIN': 'Central Bank of India',
  'IDFB': 'IDFC FIRST Bank',
  'YESB': 'Yes Bank',
  'INDB': 'IndusInd Bank',
  'FDRL': 'Federal Bank',
  'IOBA': 'Indian Overseas Bank',
  'MAHB': 'Bank of Maharashtra',
  'UCBA': 'UCO Bank',
  'PSIB': 'Punjab & Sind Bank',
  'KVBL': 'Karur Vysya Bank',
  'RATN': 'RBL Bank',
  'SVCB': 'SVC Co-operative Bank',
  'TMBL': 'Tamilnad Mercantile Bank',
  'CSBK': 'Catholic Syrian Bank',
  'DBSS': 'DBS Bank India',
  'HSBC': 'HSBC',
  'SCBL': 'Standard Chartered',
  'CITI': 'Citibank',
  'AUBL': 'AU Small Finance Bank',
  'ESFB': 'Equitas Small Finance Bank',
  'UJVN': 'Ujjivan Small Finance Bank',
};

/// Typical savings-account number lengths per bank (for scoring, not hard rules).
const Map<String, List<int>> kTypicalAccountLengthsByBank = {
  'SBIN': [11, 17],
  'HDFC': [14],
  'ICIC': [12],
  'UTIB': [15],
  'PUNB': [16],
  'UBIN': [11, 15],
  'BARB': [14],
  'KKBK': [10, 14, 16],
  'IDIB': [9, 18],
  'CNRB': [13, 16],
  'BKID': [15],
  'CBIN': [10],
  'IDFB': [11],
  'YESB': [15],
  'INDB': [12],
};

/// English phrases printed on passbook front pages (lowercase keys for matching).
const Map<String, String> kPassbookBankPhraseToName = {
  'state bank of india': 'State Bank of India',
  'hdfc bank': 'HDFC Bank',
  'icici bank': 'ICICI Bank',
  'axis bank': 'Axis Bank',
  'punjab national bank': 'Punjab National Bank',
  'union bank of india': 'Union Bank of India',
  'bank of baroda': 'Bank of Baroda',
  'kotak mahindra bank': 'Kotak Mahindra Bank',
  'indian bank': 'Indian Bank',
  'canara bank': 'Canara Bank',
  'bank of india': 'Bank of India',
  'central bank of india': 'Central Bank of India',
  'idfc first bank': 'IDFC FIRST Bank',
  'yes bank': 'Yes Bank',
  'indusind bank': 'IndusInd Bank',
  'federal bank': 'Federal Bank',
  'rbl bank': 'RBL Bank',
};
