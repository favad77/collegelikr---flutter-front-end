import 'package:equatable/equatable.dart';

import '../../domain/entities/commission_entity.dart';
import '../../domain/entities/paid_application_entity.dart';
import '../../domain/entities/refund_entity.dart';
import '../../domain/entities/wallet_transaction_entity.dart';

abstract class BillingsState extends Equatable {
  const BillingsState();

  @override
  List<Object?> get props => [];
}

class BillingsInitial extends BillingsState {
  const BillingsInitial();
}

class BillingsLoading extends BillingsState {
  const BillingsLoading();
}

/// Unified state holding all four billing tabs.
class BillingsLoaded extends BillingsState {
  const BillingsLoaded({
    required this.transactions,
    required this.paidApplications,
    required this.commissions,
    required this.refunds,
  });

  final List<WalletTransactionEntity> transactions;
  final List<PaidApplicationEntity> paidApplications;
  final List<CommissionEntity> commissions;
  final List<RefundEntity> refunds;

  @override
  List<Object?> get props => [transactions, paidApplications, commissions, refunds];
}

class BillingsError extends BillingsState {
  const BillingsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
