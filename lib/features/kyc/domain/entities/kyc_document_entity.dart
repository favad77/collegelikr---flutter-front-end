import 'package:equatable/equatable.dart';

enum KycStatus { notAdded, awaitingReview, error, verified }

enum DocumentType { aadhaar, pan, gst, cin, tan }

extension DocumentTypeX on DocumentType {
  String get label {
    switch (this) {
      case DocumentType.aadhaar:
        return 'Aadhaar';
      case DocumentType.pan:
        return 'PAN';
      case DocumentType.gst:
        return 'GST';
      case DocumentType.cin:
        return 'CIN';
      case DocumentType.tan:
        return 'TAN';
    }
  }

  bool get isMandatory => this == DocumentType.aadhaar || this == DocumentType.pan;

  String get description {
    switch (this) {
      case DocumentType.aadhaar:
        return 'Upload clear image of your Aadhaar Card';
      case DocumentType.pan:
        return 'Upload clear image of your PAN Card';
      case DocumentType.gst:
        return 'Upload clear image of your GST Certificate';
      case DocumentType.cin:
        return 'Upload clear image of your CIN Certificate';
      case DocumentType.tan:
        return 'Upload clear image of your TAN Certificate';
    }
  }
}

class KycDocumentEntity extends Equatable {
  const KycDocumentEntity({
    required this.type,
    required this.status,
    this.documentNumber,
    this.fileName,
    this.rejectionReason,
  });

  final DocumentType type;
  final KycStatus status;
  final String? documentNumber;
  final String? fileName;
  final String? rejectionReason;

  KycDocumentEntity copyWith({
    KycStatus? status,
    String? documentNumber,
    String? fileName,
    String? rejectionReason,
  }) {
    return KycDocumentEntity(
      type: type,
      status: status ?? this.status,
      documentNumber: documentNumber ?? this.documentNumber,
      fileName: fileName ?? this.fileName,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  @override
  List<Object?> get props => [type, status, documentNumber, fileName, rejectionReason];
}
