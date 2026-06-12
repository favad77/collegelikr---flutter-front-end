import 'package:equatable/equatable.dart';

/// Base type for the four wallet-transaction card variants. The
/// `WalletTransactionCard` widget switches on the concrete subtype.
sealed class WalletTransactionEntity extends Equatable {
  const WalletTransactionEntity({required this.id, required this.date, required this.status});

  final String id;
  final DateTime date;
  final String status;

  @override
  List<Object?> get props => [id, date, status];
}

/// Wallet recharge — status "Account Recharge", CTA: Share Payment Invoice.
class WalletRechargeTransaction extends WalletTransactionEntity {
  const WalletRechargeTransaction({
    required super.id,
    required super.date,
    required this.baseAmount,
    required this.extraCredit,
    required this.invoiceNumber,
  }) : super(status: 'Account Recharge');

  final int baseAmount; // ex-GST
  final int extraCredit;
  final String invoiceNumber;

  @override
  List<Object?> get props => [...super.props, baseAmount, extraCredit, invoiceNumber];
}

/// Lead picked & paid from the wallet — status "Lead Picked".
class LeadPickedWalletTransaction extends WalletTransactionEntity {
  const LeadPickedWalletTransaction({
    required super.id,
    required super.date,
    required this.leadName,
    required this.amountPaid,
    required this.pickedDate,
  }) : super(status: 'Lead Picked');

  final String leadName;
  final double amountPaid;
  final String paymentMethod = 'Wallet';
  final DateTime pickedDate;

  @override
  List<Object?> get props => [...super.props, leadName, amountPaid, pickedDate];
}

/// Lead picked & paid online — status "Lead Picked", CTA: Share Invoice.
class LeadPickedOnlineTransaction extends WalletTransactionEntity {
  const LeadPickedOnlineTransaction({
    required super.id,
    required super.date,
    required this.leadName,
    required this.amountPaid,
    required this.invoiceNumber,
  }) : super(status: 'Lead Picked');

  final String leadName;
  final double amountPaid; // base, ex-GST
  final String invoiceNumber;

  @override
  List<Object?> get props => [...super.props, leadName, amountPaid, invoiceNumber];
}

/// Commission refund adjusted from the wallet — status "Account Deducted",
/// CTA: Download Credit Note.
class CommissionRefundWalletTransaction extends WalletTransactionEntity {
  const CommissionRefundWalletTransaction({
    required super.id,
    required super.date,
    required this.amountDeducted,
    required this.applicationNumber,
    required this.creditNoteNumber,
    required this.invoiceNumber,
  }) : super(status: 'Account Deducted');

  final double amountDeducted;
  final String applicationNumber;
  final String creditNoteNumber;
  final String invoiceNumber;

  @override
  List<Object?> get props => [...super.props, amountDeducted, applicationNumber, creditNoteNumber, invoiceNumber];
}
