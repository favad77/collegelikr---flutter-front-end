import 'package:equatable/equatable.dart';

import '../../domain/entities/application_entity.dart';

abstract class ApplicationsEvent extends Equatable {
  const ApplicationsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads all four tabs' data at once. (Named `...Requested` to avoid colliding
/// with the `ApplicationsLoaded` state.)
class ApplicationsRequested extends ApplicationsEvent {
  const ApplicationsRequested();
}

/// Applications-tab status filter. Null = "All".
class ApplicationsFilterApplied extends ApplicationsEvent {
  const ApplicationsFilterApplied(this.status);
  final ApplicationStatus? status;

  @override
  List<Object?> get props => [status];
}

/// Processing-tab status filter. Null = "All".
class ProcessingFilterApplied extends ApplicationsEvent {
  const ProcessingFilterApplied(this.status);
  final ProcessingStatus? status;

  @override
  List<Object?> get props => [status];
}

class FeeReceiptUploadRequested extends ApplicationsEvent {
  const FeeReceiptUploadRequested({
    required this.applicationId,
    required this.fileName,
    required this.fileSize,
  });
  final String applicationId;
  final String fileName;
  final int fileSize;

  @override
  List<Object?> get props => [applicationId, fileName, fileSize];
}

class PaymentLinkGenerateRequested extends ApplicationsEvent {
  const PaymentLinkGenerateRequested(this.applicationId);
  final String applicationId;

  @override
  List<Object?> get props => [applicationId];
}

/// Wallet was recharged via the shared recharge sheet; add [totalCredit].
class WalletCredited extends ApplicationsEvent {
  const WalletCredited(this.totalCredit);
  final int totalCredit;

  @override
  List<Object?> get props => [totalCredit];
}

/// Option A: settle a revert by adjusting the wallet balance.
class RevertWalletAdjustRequested extends ApplicationsEvent {
  const RevertWalletAdjustRequested(this.revertId);
  final String revertId;

  @override
  List<Object?> get props => [revertId];
}

/// Option B: settle a revert via a bank transfer the member made.
class RevertAccountTransferSubmitted extends ApplicationsEvent {
  const RevertAccountTransferSubmitted({
    required this.revertId,
    required this.transactionId,
    required this.paymentDate,
    required this.refundAmount,
  });
  final String revertId;
  final String transactionId;
  final DateTime paymentDate;
  final double refundAmount;

  @override
  List<Object?> get props => [revertId, transactionId, paymentDate, refundAmount];
}
