import 'package:equatable/equatable.dart';

class RevertAlertEntity extends Equatable {
  final String id;
  final String applicationId;
  final String studentName;
  final String collegeName;
  final String reason;
  final DateTime revertMarkedAt;

  const RevertAlertEntity({
    required this.id,
    required this.applicationId,
    required this.studentName,
    required this.collegeName,
    required this.reason,
    required this.revertMarkedAt,
  });

  /// Members get a 7-day window to act on a revert before it auto-resolves.
  Duration get timeRemaining {
    final deadline = revertMarkedAt.add(const Duration(days: 7));
    final remaining = deadline.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  @override
  List<Object?> get props => [id, applicationId, studentName, collegeName, reason, revertMarkedAt];
}
