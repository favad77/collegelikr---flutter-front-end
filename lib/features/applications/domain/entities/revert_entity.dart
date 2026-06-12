import 'package:equatable/equatable.dart';

enum RevertStatus { revert, inReview, error, refundReceived }

class RevertEntity extends Equatable {
  const RevertEntity({
    required this.id,
    required this.applicationNumber,
    required this.studentName,
    required this.collegeName,
    required this.stream,
    required this.subStream,
    required this.amountToRevert,
    required this.reason,
    required this.revertMarkedAt,
    required this.status,
    this.errorReason,
  });

  final String id;
  final String applicationNumber;
  final String studentName;
  final String collegeName;
  final String stream;
  final String subStream;
  final double amountToRevert;
  final String reason;

  /// Admin timestamp — the 7-day countdown is computed from here, client-side.
  final DateTime revertMarkedAt;
  final RevertStatus status;

  /// Populated when [status] is [RevertStatus.error] (Admin rejected the transfer).
  final String? errorReason;

  /// Days left in the 7-day window, computed live (no polling).
  int get daysRemaining {
    final deadline = revertMarkedAt.add(const Duration(days: 7));
    return deadline.difference(DateTime.now()).inDays.clamp(0, 7);
  }

  RevertEntity copyWith({RevertStatus? status, String? errorReason}) {
    return RevertEntity(
      id: id,
      applicationNumber: applicationNumber,
      studentName: studentName,
      collegeName: collegeName,
      stream: stream,
      subStream: subStream,
      amountToRevert: amountToRevert,
      reason: reason,
      revertMarkedAt: revertMarkedAt,
      status: status ?? this.status,
      errorReason: errorReason,
    );
  }

  @override
  List<Object?> get props => [
        id,
        applicationNumber,
        studentName,
        collegeName,
        stream,
        subStream,
        amountToRevert,
        reason,
        revertMarkedAt,
        status,
        errorReason,
      ];
}
