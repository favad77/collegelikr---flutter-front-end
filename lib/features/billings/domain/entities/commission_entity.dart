import 'package:equatable/equatable.dart';

/// A commission earned, shown in the Commissions tab.
class CommissionEntity extends Equatable {
  const CommissionEntity({
    required this.id,
    required this.applicationNumber,
    required this.studentName,
    required this.collegeName,
    required this.courseName,
    required this.commissionAmount,
    required this.creditedDate,
    required this.invoiceNumber,
  });

  final String id;
  final String applicationNumber;
  final String studentName;
  final String collegeName;
  final String courseName;
  final double commissionAmount;
  final DateTime creditedDate;
  final String invoiceNumber;

  @override
  List<Object?> get props =>
      [id, applicationNumber, studentName, collegeName, courseName, commissionAmount, creditedDate, invoiceNumber];
}
