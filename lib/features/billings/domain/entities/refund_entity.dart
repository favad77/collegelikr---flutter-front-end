import 'package:equatable/equatable.dart';

/// An account-transfer refund processed (Refund Processed tab). Wallet-adjusted
/// refunds appear in the Wallet Transaction tab instead — never both.
class RefundEntity extends Equatable {
  const RefundEntity({
    required this.id,
    required this.applicationNumber,
    required this.studentName,
    required this.amount,
    required this.processedDate,
    required this.transactionId,
    required this.creditNoteNumber,
  });

  final String id;
  final String applicationNumber;
  final String studentName;
  final double amount;
  final DateTime processedDate;
  final String transactionId;
  final String creditNoteNumber;

  @override
  List<Object?> get props =>
      [id, applicationNumber, studentName, amount, processedDate, transactionId, creditNoteNumber];
}
