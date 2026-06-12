import 'package:equatable/equatable.dart';

import '../../domain/entities/kyc_document_entity.dart';

abstract class KycEvent extends Equatable {
  const KycEvent();

  @override
  List<Object?> get props => [];
}

class KycStatusRequested extends KycEvent {
  const KycStatusRequested();
}

class MandatoryKycSubmitted extends KycEvent {
  const MandatoryKycSubmitted({
    required this.aadhaarNumber,
    required this.aadhaarFileName,
    required this.panNumber,
    required this.panFileName,
  });
  final String aadhaarNumber;
  final String aadhaarFileName;
  final String panNumber;
  final String panFileName;

  @override
  List<Object?> get props => [aadhaarNumber, aadhaarFileName, panNumber, panFileName];
}

class OptionalDocSubmitted extends KycEvent {
  const OptionalDocSubmitted({
    required this.docType,
    required this.docNumber,
    required this.fileName,
  });
  final DocumentType docType;
  final String docNumber;
  final String fileName;

  @override
  List<Object?> get props => [docType, docNumber, fileName];
}
