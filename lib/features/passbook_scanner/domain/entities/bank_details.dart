// lib/features/passbook_scanner/domain/entities/bank_details.dart
// domain layer

import 'package:equatable/equatable.dart';

/// Parsed passbook / bank account data from OCR or manual entry (domain model).
class BankDetails extends Equatable {
  const BankDetails({
    this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
    this.bankName,
  });

  /// Placeholder instance before scan or after reset.
  factory BankDetails.empty() {
    return const BankDetails(
      accountHolderName: null,
      accountNumber: null,
      ifscCode: null,
      bankName: null,
    );
  }

  final String? accountHolderName;

  /// Raw extracted account number (may include spaces or noise from OCR).
  final String? accountNumber;

  final String? ifscCode;

  /// Bank name when inferable from IFSC bank code prefix, otherwise null.
  final String? bankName;

  @override
  List<Object?> get props => [
        accountHolderName,
        accountNumber,
        ifscCode,
        bankName,
      ];
}
