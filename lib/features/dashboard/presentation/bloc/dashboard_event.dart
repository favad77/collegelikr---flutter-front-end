import 'package:equatable/equatable.dart';

import '../../../kyc/domain/entities/kyc_document_entity.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Loads/refreshes the dashboard (metrics, notifications, revert alerts).
class DashboardDataRequested extends DashboardEvent {}

class CompleteProfileSubmitted extends DashboardEvent {
  final String? fullName;
  final String? email;
  final String? phone;
  final String? companyName;

  const CompleteProfileSubmitted({this.fullName, this.email, this.phone, this.companyName});

  @override
  List<Object?> get props => [fullName, email, phone, companyName];
}

class RaiseConcernSubmitted extends DashboardEvent {
  final String concernType;
  final String comment;
  final String? filePath;

  const RaiseConcernSubmitted({required this.concernType, required this.comment, this.filePath});

  @override
  List<Object?> get props => [concernType, comment, filePath];
}

class WalletRechargeConfirmed extends DashboardEvent {
  final int totalCredited;

  const WalletRechargeConfirmed(this.totalCredited);

  @override
  List<Object?> get props => [totalCredited];
}

/// A mandatory KYC document (Aadhaar/PAN) was submitted from the dashboard's
/// KYC Status section.
class DashboardKycDocSubmitted extends DashboardEvent {
  final DocumentType docType;
  final String docNumber;
  final String fileName;

  const DashboardKycDocSubmitted({
    required this.docType,
    required this.docNumber,
    required this.fileName,
  });

  @override
  List<Object?> get props => [docType, docNumber, fileName];
}
