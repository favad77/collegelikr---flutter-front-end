import 'package:equatable/equatable.dart';

enum ConcernTicketStatus { open, inProgress, resolved, closed }

class ConcernTicketEntity extends Equatable {
  const ConcernTicketEntity({
    required this.id,
    required this.ticketNumber,
    required this.concernType,
    required this.comment,
    required this.status,
    required this.createdAt,
    this.adminResponse,
  });

  final String id;
  final String ticketNumber;
  final String concernType;
  final String comment;
  final ConcernTicketStatus status;
  final DateTime createdAt;
  final String? adminResponse;

  @override
  List<Object?> get props => [id, ticketNumber, concernType, comment, status, createdAt, adminResponse];
}
