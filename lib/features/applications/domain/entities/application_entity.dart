import 'package:equatable/equatable.dart';

enum ApplicationStatus { inProgress, actionRequired, completed }

enum ProcessingStatus { inReview, initiatedToCollege, paymentInProgress }

/// Account manager assigned to help with an application.
class ExpertEntity extends Equatable {
  const ExpertEntity({
    required this.name,
    required this.phone,
    required this.email,
  });

  final String name;
  final String phone;
  final String email;

  @override
  List<Object?> get props => [name, phone, email];
}

class ApplicationEntity extends Equatable {
  const ApplicationEntity({
    required this.id,
    required this.applicationNumber,
    required this.leadName,
    required this.collegeName,
    required this.stream,
    required this.subStream,
    required this.phone,
    required this.email,
    required this.status,
    required this.createdAt,
    this.receiptSubmittedDate,
    this.receiptFileName,
    this.receiptFileSize,
    this.processingStatus,
    this.receiptRejectedDate,
    this.conflictReason,
    this.assignedExpert,
  });

  final String id;
  final String applicationNumber;
  final String leadName;
  final String collegeName;
  final String stream;
  final String subStream;
  final String phone;
  final String email;
  final ApplicationStatus status;
  final DateTime createdAt;

  // Processing tab fields.
  final DateTime? receiptSubmittedDate;
  final String? receiptFileName;
  final int? receiptFileSize;
  final ProcessingStatus? processingStatus;

  // Conflict tab fields.
  final DateTime? receiptRejectedDate;
  final String? conflictReason;

  final ExpertEntity? assignedExpert;

  ApplicationEntity copyWith({
    ApplicationStatus? status,
    DateTime? receiptSubmittedDate,
    String? receiptFileName,
    int? receiptFileSize,
    ProcessingStatus? processingStatus,
  }) {
    return ApplicationEntity(
      id: id,
      applicationNumber: applicationNumber,
      leadName: leadName,
      collegeName: collegeName,
      stream: stream,
      subStream: subStream,
      phone: phone,
      email: email,
      status: status ?? this.status,
      createdAt: createdAt,
      receiptSubmittedDate: receiptSubmittedDate ?? this.receiptSubmittedDate,
      receiptFileName: receiptFileName ?? this.receiptFileName,
      receiptFileSize: receiptFileSize ?? this.receiptFileSize,
      processingStatus: processingStatus ?? this.processingStatus,
      receiptRejectedDate: receiptRejectedDate,
      conflictReason: conflictReason,
      assignedExpert: assignedExpert,
    );
  }

  @override
  List<Object?> get props => [
        id,
        applicationNumber,
        leadName,
        collegeName,
        stream,
        subStream,
        phone,
        email,
        status,
        createdAt,
        receiptSubmittedDate,
        receiptFileName,
        receiptFileSize,
        processingStatus,
        receiptRejectedDate,
        conflictReason,
        assignedExpert,
      ];
}
