import 'package:equatable/equatable.dart';

/// A completed (paid) application shown in the Paid Applications tab.
class PaidApplicationEntity extends Equatable {
  const PaidApplicationEntity({
    required this.id,
    required this.applicationNumber,
    required this.studentName,
    required this.collegeName,
    required this.courseName,
    required this.amountPaid,
    required this.paidDate,
    required this.invoiceNumber,
  });

  final String id;
  final String applicationNumber;
  final String studentName;
  final String collegeName;
  final String courseName;
  final double amountPaid;
  final DateTime paidDate;
  final String invoiceNumber;

  @override
  List<Object?> get props =>
      [id, applicationNumber, studentName, collegeName, courseName, amountPaid, paidDate, invoiceNumber];
}
