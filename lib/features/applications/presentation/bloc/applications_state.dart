import 'package:equatable/equatable.dart';

import '../../domain/entities/application_entity.dart';
import '../../domain/entities/revert_entity.dart';

abstract class ApplicationsState extends Equatable {
  const ApplicationsState();

  @override
  List<Object?> get props => [];
}

class ApplicationsInitial extends ApplicationsState {
  const ApplicationsInitial();
}

class ApplicationsLoading extends ApplicationsState {
  const ApplicationsLoading();
}

/// Unified state holding all four tabs. The visible lists are already filtered;
/// the `total*Count` fields drive the tab labels (unfiltered totals).
class ApplicationsLoaded extends ApplicationsState {
  const ApplicationsLoaded({
    required this.applications,
    required this.processingApps,
    required this.conflictApps,
    required this.reverts,
    required this.totalApplicationsCount,
    required this.totalProcessingCount,
    required this.totalConflictCount,
    required this.totalRevertCount,
    required this.walletBalance,
    this.applicationsFilter,
    this.processingFilter,
  });

  final List<ApplicationEntity> applications;
  final List<ApplicationEntity> processingApps;
  final List<ApplicationEntity> conflictApps;
  final List<RevertEntity> reverts;

  final int totalApplicationsCount;
  final int totalProcessingCount;
  final int totalConflictCount;
  final int totalRevertCount;

  final double walletBalance;
  final ApplicationStatus? applicationsFilter;
  final ProcessingStatus? processingFilter;

  @override
  List<Object?> get props => [
        applications,
        processingApps,
        conflictApps,
        reverts,
        totalApplicationsCount,
        totalProcessingCount,
        totalConflictCount,
        totalRevertCount,
        walletBalance,
        applicationsFilter,
        processingFilter,
      ];
}

/// Transient signal: receipt uploaded; the card moved to Processing.
class FeeReceiptUploaded extends ApplicationsState {
  const FeeReceiptUploaded(this.applicationId);
  final String applicationId;

  @override
  List<Object?> get props => [applicationId];
}

/// Transient signal: a payment link was generated (already copied to clipboard).
class PaymentLinkGenerated extends ApplicationsState {
  const PaymentLinkGenerated({required this.applicationId, required this.paymentLink});
  final String applicationId;
  final String paymentLink;

  @override
  List<Object?> get props => [applicationId, paymentLink];
}

/// Transient signal: revert settled (wallet adjust or account transfer submitted).
class RevertRefundSubmitted extends ApplicationsState {
  const RevertRefundSubmitted(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

/// Transient signal: revert settlement blocked by insufficient wallet balance.
class RevertWalletInsufficient extends ApplicationsState {
  const RevertWalletInsufficient({required this.revertId, required this.shortfall});
  final String revertId;
  final double shortfall;

  @override
  List<Object?> get props => [revertId, shortfall];
}

class ApplicationsError extends ApplicationsState {
  const ApplicationsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
