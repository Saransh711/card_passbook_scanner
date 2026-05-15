// test/features/passbook_scanner/domain/passbook_parser_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:scanner/core/constants/app_strings.dart';
import 'package:scanner/core/error/exceptions.dart';
import 'package:scanner/features/passbook_scanner/data/parsers/passbook_parser.dart';

void main() {
  const parser = PassbookParser();

  group('PassbookParser', () {
    test(
      'given random non-passbook text when parsePassbook then throws',
      () {
        const raw = '''
        Team lunch at the cafe was great today.
        Project deadline moved to next Friday.
        Weather forecast shows rain this weekend.
        ''';

        expect(() => parser.parsePassbook(raw), throwsA(isA<ParseException>()));
      },
    );

    test(
      'given empty OCR text when parsePassbook then throws ParseException',
      () {
        expect(
          () => parser.parsePassbook('  '),
          throwsA(
            isA<ParseException>().having(
              (e) => e.message,
              'message',
              AppStrings.passbookScannerInvalidTryAgain,
            ),
          ),
        );
      },
    );

    test(
      'given IFSC and account digits without passbook cues when parsePassbook then throws',
      () {
        const raw = 'SBIN0001234 98765432101';

        expect(
          () => parser.parsePassbook(raw),
          throwsA(
            isA<ParseException>().having(
              (e) => e.message,
              'message',
              AppStrings.passbookScannerInvalidTryAgain,
            ),
          ),
        );
      },
    );

    test(
      'given passbook OCR when parsePassbook then returns bank details',
      () {
        const raw = '''
        STATE BANK OF INDIA
        PASSBOOK
        NAME JOHN SMITH
        A/C NO. 12345678901
        IFSC CODE SBIN0001234
        ''';

        final details = parser.parsePassbook(raw);

        expect(details.ifscCode, 'SBIN0001234');
        expect(details.accountNumber, '12345678901');
        expect(details.bankName, 'State Bank of India');
        expect(details.accountHolderName, 'JOHN SMITH');
      },
    );
  });
}
